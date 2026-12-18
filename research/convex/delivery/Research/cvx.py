import argparse, json, math, os
import numpy as np
import pandas as pd

DATA = r"D:\RiskManagedGrid_v2\convex\data\XAU_M1.csv"
OUT = r"D:\RiskManagedGrid_v2\convex\research\out"
POINT = 0.01
CONTRACT = 1.0
VPP = 0.01
START_EQ = 50.0

def load():
    df = pd.read_csv(DATA)
    df["time"] = pd.to_datetime(df["time"])
    df = df.sort_values("time").dropna().reset_index(drop=True)
    return df

def resample(df, rule, cols):
    return df.set_index("time").resample(rule, label="right", closed="right").agg(cols).dropna()

def floor_lot(x, vmin=0.01, vmax=100.0, step=0.01):
    if x <= 0:
        return 0.0
    v = math.floor(x / step + 1e-9) * step
    v = min(v, vmax)
    v = round(v, 2)
    return v if v >= vmin - 1e-9 else 0.0

def parse_ratchet(s):
    out = []
    if not s:
        return out
    for part in s.split(","):
        if ":" in part:
            a, b = part.split(":")
            out.append((float(a), float(b)))
    out.sort()
    return out

def ratchet_mult(eq, r):
    f = 1.0
    for m, v in r:
        if eq >= m:
            f = v
    return f

def vol_factor(atr_pts, target):
    if target <= 0 or atr_pts <= 0:
        return 1.0
    return max(0.5, min(1.5, target / atr_pts))

def simulate(arch="A", risk_pct=1.0, dd_cap=10.0, daily_cap=2.0, max_risk=3.0,
             vol_target=0.0, ratchet_map="", daily_lock=0.0, close_all_lock=False,
             max_adds=2, add_frac=0.5, trail_atr=2.0, partial_at_r=2.0, partial_pct=50.0,
             start="2021-01-01", end="2026-12-04", max_lots=5.0, max_pos=6,
             break_stop_atr=0.6, mom_stop_atr=1.0, spread_max=80,
             range_buf_atr=0.15, range_min_atr=0.5, range_max_atr=2.5,
             break_max_day=2, mom_max_day=3, cooldown_bars=1,
             commission=0.07, slip_pts=5.0, swap_long=-0.02, swap_short=-0.01):
    df = load()
    t = df.time.values
    o = df.open.values.astype(np.float64); hh = df.high.values.astype(np.float64)
    ll = df.low.values.astype(np.float64); cc = df.close.values.astype(np.float64)
    sp = df.spread.values.astype(np.float64)
    hours = (t.astype("datetime64[h]").astype(np.int64) % 24)
    mins = (t.astype("datetime64[m]").astype(np.int64) % 60)
    dates = t.astype("datetime64[D]")

    h1 = resample(df, "1h", {"open": "first", "high": "max", "low": "min", "close": "last"})
    h1["ema_f"] = h1.close.ewm(span=50, adjust=False).mean()
    h1["ema_s"] = h1.close.ewm(span=200, adjust=False).mean()
    h1["ema_p"] = h1.close.ewm(span=20, adjust=False).mean()
    tr = pd.concat([h1.high - h1.low, (h1.high - h1.close.shift()).abs(), (h1.low - h1.close.shift()).abs()], axis=1).max(axis=1)
    h1["atr"] = tr.ewm(alpha=1/14, adjust=False).mean()
    h1["c2"] = h1.close.shift(1); h1["ep2"] = h1.ema_p.shift(1)
    h1t = h1.index.values
    ar = np.clip(np.searchsorted(h1t, t, side="right") - 1, 0, len(h1) - 1)
    h_atr = h1.atr.values[ar]; h_ef = h1.ema_f.values[ar]; h_es = h1.ema_s.values[ar]
    h_ep = h1.ema_p.values[ar]; h_c1 = h1.close.values[ar]; h_c2 = h1.c2.values[ar]; h_ep2 = h1.ep2.values[ar]

    m5 = resample(df, "5min", {"open": "first", "high": "max", "low": "min", "close": "last"})
    m5t = m5.index.values
    mr = np.clip(np.searchsorted(m5t, t, side="right") - 1, 0, len(m5) - 1)
    m_close = m5.close.values[mr]; m_high = m5.high.values[mr]; m_low = m5.low.values[mr]

    m15 = resample(df, "15min", {"open": "first", "high": "max", "low": "min", "close": "last"}).reset_index()
    m15["date"] = m15.time.dt.normalize(); m15["hm"] = m15.time.dt.hour * 60 + m15.time.dt.minute
    rng = {}
    for d, g in m15.groupby("date"):
        w = g[(g.hm > 120) & (g.hm <= 540)]
        if len(w) >= 4:
            rng[d.to_datetime64()] = (float(w.high.max()), float(w.low.min()), float(w.high.max() - w.low.min()))

    i0 = int(np.searchsorted(t, np.datetime64(start + " 00:00")))
    i1 = int(np.searchsorted(t, np.datetime64(end + " 23:59")))
    i0 = max(i0, 1)

    balance = START_EQ; equity = START_EQ; peak = START_EQ; day_base = START_EQ
    cur_date = dates[i0]; locked = False; day_locked = False
    positions = []; setup = None
    trades = []; daily = []
    day_trades = 0; day_lots = 0.0; day_costs = 0.0
    bought = sold = False; trades_today = 0; cooldown_until = np.datetime64("1970-01-01")
    ratchet = parse_ratchet(ratchet_map)
    equity_before_close = equity

    def leg(p, price):
        return p["dir"] * (price - p["entry"]) / POINT * VPP * p["lots"]

    def close_pos(p, price, when, reason):
        nonlocal balance, day_lots, day_costs
        gross = leg(p, price)
        secs = max(1.0, float((when - p["opened"]) / np.timedelta64(1, "s")))
        nights = max(1, int(math.ceil(secs / 86400.0)))
        comm = commission * p["lots"]
        slip = 2.0 * slip_pts * VPP * p["lots"]
        swap = nights * p["lots"] * (swap_long if p["dir"] > 0 else swap_short)
        net = gross - comm - slip + swap
        balance += net
        day_lots += p["lots"]
        day_costs += comm + slip - swap
        trades.append({"close_time": str(when), "entry_time": str(p["opened"]), "dir": p["dir"],
                       "lots": p["lots"], "entry": p["entry"], "exit": price, "gross": gross,
                       "commission": comm, "slip": slip, "swap": swap, "net": net,
                       "reason": reason, "adds": p["adds"], "partial": int(p["partial"]),
                       "equity_before": equity_before_close})
        return net

    def close_all(i, reason):
        bid = cc[i]; ask = bid + sp[i] * POINT
        for p in list(positions):
            close_pos(p, bid if p["dir"] > 0 else ask, t[i], reason)
            positions.remove(p)

    def margin_ok(lots, price):
        need = lots * CONTRACT * price / 500.0
        used = sum(p["lots"] * CONTRACT * p["entry"] / 500.0 for p in positions)
        free = equity - used
        if need > free * 0.6:
            return False
        lvl = equity / (used + need) * 100.0 if (used + need) > 0 else 1e9
        return lvl >= 200.0 * 1.10

    def open_new(i, d, stop_pts, when, eq):
        nonlocal setup, balance
        price = o[i] + (sp[i] * POINT if d > 0 else 0.0)
        lots = floor_lot(eq * (risk_pct * vol_factor(h_atr[i] / POINT, vol_target) *
                               ratchet_mult(eq, ratchet)) / 100.0 / (stop_pts * VPP))
        if lots <= 0:
            return False
        total = sum(p["lots"] for p in positions)
        lots = floor_lot(min(lots, max_lots - total))
        if lots <= 0 or len(positions) >= max_pos:
            return False
        if not margin_ok(lots, price):
            return False
        stop = price - d * stop_pts * POINT
        p = {"dir": d, "entry": price, "stop": stop, "risk": stop_pts * POINT, "lots": lots,
             "adds": 0, "partial": False, "opened": t[i]}
        positions.append(p)
        setup = {"dir": d, "entry0": price, "risk0": stop_pts * POINT, "adds": 0, "extreme": price}
        # entry-bar stop check
        if d > 0 and ll[i] <= stop:
            close_pos(p, min(stop, o[i]), when, "SL")
            positions.remove(p)
            setup = None
            return False
        if d < 0 and hh[i] >= stop:
            close_pos(p, max(stop, o[i]), when, "SL")
            positions.remove(p)
            setup = None
            return False
        return True

    def maybe_add(i, when, eq):
        nonlocal setup
        if setup is None or not positions:
            return
        d = setup["dir"]
        price = (cc[i] if d > 0 else cc[i] + sp[i] * POINT)
        if setup["risk0"] <= 0:
            return
        r = d * (price - setup["entry0"]) / setup["risk0"]
        if setup["adds"] >= max_adds or r < 1.0 * (setup["adds"] + 1):
            return
        stop_pts = setup["risk0"] / POINT
        lots = floor_lot(eq * (risk_pct * add_frac * vol_factor(h_atr[i] / POINT, vol_target) *
                               ratchet_mult(eq, ratchet)) / 100.0 / (stop_pts * VPP))
        if lots <= 0:
            return
        total = sum(p["lots"] for p in positions)
        lots = floor_lot(min(lots, max_lots - total))
        if lots <= 0 or len(positions) >= max_pos or not margin_ok(lots, price):
            return
        p = {"dir": d, "entry": price, "stop": setup["entry0"], "risk": setup["risk0"],
             "lots": lots, "adds": setup["adds"] + 1, "partial": False, "opened": t[i]}
        positions.append(p)
        setup["adds"] += 1
        for q in positions:
            q["stop"] = setup["entry0"]

    for i in range(i0, i1):
        when = t[i]; d = dates[i]
        if d != cur_date:
            eq_end = balance + sum(leg(p, cc[i-1] if p["dir"] > 0 else cc[i-1] + sp[i-1] * POINT) for p in positions)
            dd = (peak - eq_end) / peak * 100 if peak > 0 else 0
            loss = max(0.0, (day_base - eq_end) / day_base * 100) if day_base > 0 else 0
            gain = max(0.0, (eq_end - day_base) / day_base * 100) if day_base > 0 else 0
            daily.append({"date": str(cur_date), "equity": eq_end, "balance": balance, "peak": peak,
                          "dd": dd, "loss": loss, "gain": gain, "locked": int(locked),
                          "day_locked": int(day_locked), "trades": day_trades, "lots": day_lots,
                          "costs": day_costs})
            cur_date = d
            day_base = balance + sum(leg(p, cc[i] if p["dir"] > 0 else cc[i] + sp[i] * POINT) for p in positions)
            locked = False
            day_locked = False; bought = sold = False; trades_today = 0
            day_trades = 0; day_lots = 0.0; day_costs = 0.0
            if setup is not None and not positions:
                setup = None

        bid = cc[i]; ask = bid + sp[i] * POINT
        # manage
        for p in list(positions):
            if p["dir"] > 0:
                if ll[i] <= p["stop"]:
                    close_pos(p, min(p["stop"], o[i]), when, "SL")
                    positions.remove(p)
                    if setup and not positions:
                        setup = None
                    continue
            else:
                if hh[i] >= p["stop"]:
                    close_pos(p, max(p["stop"], o[i]), when, "SL")
                    positions.remove(p)
                    if setup and not positions:
                        setup = None
                    continue

        if setup is not None and positions:
            setup["extreme"] = max(setup["extreme"], bid) if setup["dir"] > 0 else min(setup["extreme"], ask)
            r_setup = setup["dir"] * ((bid if setup["dir"] > 0 else ask) - setup["entry0"]) / setup["risk0"]
            if trail_atr > 0 and r_setup >= 1.0:
                target = setup["extreme"] - setup["dir"] * trail_atr * h_atr[i]
                for p in positions:
                    if (p["dir"] > 0 and target > p["stop"] + POINT) or (p["dir"] < 0 and target < p["stop"] - POINT):
                        p["stop"] = target
            if partial_at_r > 0:
                for p in list(positions):
                    if p["partial"]:
                        continue
                    rp = p["dir"] * ((bid if p["dir"] > 0 else ask) - p["entry"]) / p["risk"] if p["risk"] > 0 else 0
                    if rp >= partial_at_r:
                        cv = floor_lot(p["lots"] * partial_pct / 100.0)
                        if cv > 0 and cv < p["lots"]:
                            pp = dict(p); pp["lots"] = cv
                            close_pos(pp, bid if p["dir"] > 0 else ask, when, "partial")
                            p["lots"] = round(p["lots"] - cv, 2)
                            p["partial"] = True

        equity = balance + sum(leg(p, bid if p["dir"] > 0 else ask) for p in positions)
        equity_before_close = equity
        if equity > peak:
            peak = equity
        dd = (peak - equity) / peak * 100 if peak > 0 else 0
        loss = max(0.0, (day_base - equity) / day_base * 100) if day_base > 0 else 0
        used = sum(p["lots"] * CONTRACT * p["entry"] / 500.0 for p in positions)
        ml = equity / used * 100.0 if used > 0 else 0.0
        if dd >= dd_cap or loss >= daily_cap or (positions and ml <= 200.0):
            close_all(i, "breach")
            locked = True
            setup = None
            equity = balance
            if equity > peak:
                peak = equity
            continue
        if locked:
            continue
        if daily_lock > 0 and not day_locked and equity >= day_base * (1 + daily_lock / 100.0):
            day_locked = True
            if close_all_lock:
                close_all(i, "daylock")
                setup = None
            continue

        hour = hours[i]; minute = mins[i]
        if hour < 9 or hour >= 20:
            continue
        if minute % 5 == 0:
            if arch in ("A", "C") and 9 <= hour < 18 and not bought or (arch in ("A", "C") and 9 <= hour < 18 and not sold):
                r = rng.get(d)
                if r is not None:
                    hi, lo, w = r
                    atr_pts = h_atr[i] / POINT if h_atr[i] > 0 else 0
                    if atr_pts > 0 and range_min_atr * atr_pts <= w / POINT <= range_max_atr * atr_pts:
                        buf = range_buf_atr * atr_pts * POINT
                        c5 = m_close[i]
                        if (not bought) and trades_today < break_max_day and c5 >= hi + buf and sp[i] <= spread_max:
                            stop_pts = max(30.0, min(break_stop_atr * atr_pts, 0.5 * w / POINT))
                            if open_new(i, 1, stop_pts, when, equity):
                                bought = True; trades_today += 1; day_trades += 1
                        elif (not sold) and trades_today < break_max_day and c5 <= lo - buf and sp[i] <= spread_max:
                            stop_pts = max(30.0, min(break_stop_atr * atr_pts, 0.5 * w / POINT))
                            if open_new(i, -1, stop_pts, when, equity):
                                sold = True; trades_today += 1; day_trades += 1
            if arch in ("B", "C") and minute == 0 and cooldown_until < when:
                if not positions and trades_today < mom_max_day and sp[i] <= spread_max:
                    c1 = h_c1[i]; c2 = h_c2[i]; ef = h_ef[i]; es = h_es[i]; ep = h_ep[i]; ep2 = h_ep2[i]
                    atr_pts = h_atr[i] / POINT if h_atr[i] > 0 else 0
                    sig = 0
                    if c1 > es and ef > es and c1 > ep and c2 <= ep2:
                        sig = 1
                    elif c1 < es and ef < es and c1 < ep and c2 >= ep2:
                        sig = -1
                    if sig != 0 and atr_pts > 0:
                        stop_pts = max(30.0, mom_stop_atr * atr_pts)
                        if open_new(i, sig, stop_pts, when, equity):
                            trades_today += 1; day_trades += 1
        if setup is not None:
            maybe_add(i, when, equity)

    eq_end = balance + sum(leg(p, cc[i1-1] if p["dir"] > 0 else cc[i1-1] + sp[i1-1] * POINT) for p in positions)
    dd = (peak - eq_end) / peak * 100 if peak > 0 else 0
    daily.append({"date": str(cur_date), "equity": eq_end, "balance": balance, "peak": peak,
                  "dd": dd, "loss": 0.0, "gain": 0.0, "locked": int(locked),
                  "day_locked": int(day_locked), "trades": day_trades, "lots": day_lots, "costs": day_costs})
    return pd.DataFrame(trades), pd.DataFrame(daily)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--arch", default="A")
    ap.add_argument("--risk", type=float, default=1.0)
    ap.add_argument("--dd", type=float, default=10.0)
    ap.add_argument("--tag", default=None)
    ap.add_argument("--vol", type=float, default=0.0)
    ap.add_argument("--ratchet", default="")
    ap.add_argument("--daylock", type=float, default=0.0)
    ap.add_argument("--start", default="2021-01-01")
    ap.add_argument("--end", default="2026-12-04")
    args = ap.parse_args()
    tag = args.tag or f"{args.arch}_r{args.risk}_dd{args.dd}"
    os.makedirs(OUT, exist_ok=True)
    tr, dl = simulate(arch=args.arch, risk_pct=args.risk, dd_cap=args.dd, vol_target=args.vol,
                      ratchet_map=args.ratchet, daily_lock=args.daylock,
                      start=args.start, end=args.end)
    tr.to_csv(os.path.join(OUT, f"TRADES_{tag}.csv"), index=False)
    dl.to_csv(os.path.join(OUT, f"DAILY_{tag}.csv"), index=False)
    print(f"{tag}: trades={len(tr)} final={dl.equity.iloc[-1]:.2f} maxdd={dl.dd.max():.2f}")

if __name__ == "__main__":
    main()
