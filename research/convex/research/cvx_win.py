import argparse, json, math, os
import numpy as np
import pandas as pd

DATA = r"D:\RiskManagedGrid_v2\convex\data\XAU_M1.csv"
OUT = r"D:\RiskManagedGrid_v2\convex\research\out"
POINT = 0.01
CONTRACT = 1.0
VPP = 0.01
START_EQ = 50.0

def load_m5():
    df = pd.read_csv(DATA)
    df["time"] = pd.to_datetime(df["time"])
    df = df.sort_values("time").dropna().reset_index(drop=True)
    h1 = df.set_index("time").resample("1h", label="right", closed="right").agg(
        {"open": "first", "high": "max", "low": "min", "close": "last"}).dropna()
    h1["ema_f"] = h1.close.ewm(span=50, adjust=False).mean()
    h1["ema_s"] = h1.close.ewm(span=200, adjust=False).mean()
    h1["ema_p"] = h1.close.ewm(span=20, adjust=False).mean()
    tr = pd.concat([h1.high - h1.low, (h1.high - h1.close.shift()).abs(), (h1.low - h1.close.shift()).abs()], axis=1).max(axis=1)
    h1["atr"] = tr.ewm(alpha=1/14, adjust=False).mean()
    h1["c2"] = h1.close.shift(1); h1["ep2"] = h1.ema_p.shift(1)
    m5 = df.set_index("time").resample("5min", label="right", closed="right").agg(
        {"open": "first", "high": "max", "low": "min", "close": "last", "spread": "last"}).dropna()
    m5 = m5.reset_index()
    m5["time"] = m5["time"] - pd.Timedelta(minutes=5)
    m5 = m5[m5.time >= df.time.iloc[0]].reset_index(drop=True)
    m15 = df.set_index("time").resample("15min", label="right", closed="right").agg(
        {"open": "first", "high": "max", "low": "min", "close": "last"}).dropna().reset_index()
    m15["date"] = m15.time.dt.normalize(); m15["hm"] = m15.time.dt.hour * 60 + m15.time.dt.minute
    rng = {}
    for d, g in m15.groupby("date"):
        w = g[(g.hm > 120) & (g.hm <= 540)]
        if len(w) >= 4:
            rng[d.to_datetime64()] = (float(w.high.max()), float(w.low.min()), float(w.high.max() - w.low.min()))
    d1 = df.set_index("time").resample("1D", label="right", closed="right").agg(
        {"open": "first", "high": "max", "low": "min", "close": "last"}).dropna()
    d1["ema"] = d1.close.ewm(span=200, adjust=False).mean()
    d1t = d1.index.values
    h1t = h1.index.values
    t = m5.time.values
    ar = np.clip(np.searchsorted(h1t, t, side="right") - 1, 0, len(h1) - 1)
    dr = np.clip(np.searchsorted(d1t, t, side="right") - 1, 0, len(d1) - 1)
    return m5, h1, ar, rng, d1.close.values[dr], d1.ema.values[dr]

def floor_lot(x, vmin=0.01, vmax=100.0, step=0.01):
    if x <= 0: return 0.0
    v = math.floor(x / step + 1e-9) * step
    v = min(v, vmax); v = round(v, 2)
    return v if v >= vmin - 1e-9 else 0.0

def parse_ratchet(s):
    out = []
    if s:
        for p in s.split(","):
            if ":" in p:
                a, b = p.split(":"); out.append((float(a), float(b)))
    out.sort(); return out

def ratchet_mult(eq, r):
    f = 1.0
    for m, v in r:
        if eq >= m: f = v
    return f

def vol_factor(a, target):
    if target <= 0 or a <= 0: return 1.0
    return max(0.5, min(1.5, target / a))

TRAIL_ATR = 2.0
PARTIAL_AT_R = 2.0
def run_window(m5, h1, ar, rng, i0, days, arch, risk_pct, dd_cap, daily_cap, vol_target,
               ratchet_map, daily_lock, close_all_lock, max_adds=2, add_frac=0.5,
               trail_atr=None, partial_at_r=None, partial_pct=50.0, max_risk=3.0,
               max_lots=5.0, max_pos=6, break_stop_atr=0.6, mom_stop_atr=1.0,
               spread_max=80, commission=0.07, slip_pts=5.0, swap_long=-0.02, swap_short=-0.01, htf_filter=False, d1c=None, d1e=None):
    if trail_atr is None: trail_atr = TRAIL_ATR
    if partial_at_r is None: partial_at_r = PARTIAL_AT_R
    t = m5.time.values; o = m5.open.values.astype(float); hh = m5.high.values.astype(float)
    ll = m5.low.values.astype(float); cc = m5.close.values.astype(float); sp = m5.spread.values.astype(float)
    hours = (t.astype("datetime64[h]").astype(np.int64) % 24)
    mins = (t.astype("datetime64[m]").astype(np.int64) % 60)
    dates = t.astype("datetime64[D]")
    h_atr = h1.atr.values[ar]; h_ef = h1.ema_f.values[ar]; h_es = h1.ema_s.values[ar]
    h_ep = h1.ema_p.values[ar]; h_c1 = h1.close.values[ar]; h_c2 = h1.c2.values[ar]; h_ep2 = h1.ep2.values[ar]
    ratchet = parse_ratchet(ratchet_map)
    balance = START_EQ; equity = START_EQ; peak = START_EQ; day_base = START_EQ
    cur_date = dates[i0]; locked = False; day_locked = False
    positions = []; setup = None; trades_out = []
    day_trades = 0; bought = sold = False; trades_today = 0
    end_date = None; day_index = 0; eq20 = None; dd20 = None; dl20 = None
    win_peak = START_EQ; win_dd = 0.0
    daily = []
    eq_before = equity
    last_i = i0

    def leg(p, price): return p["dir"] * (price - p["entry"]) / POINT * VPP * p["lots"]

    def close_pos(p, price, when, reason):
        nonlocal balance
        gross = leg(p, price)
        secs = max(1.0, float((when - p["opened"]) / np.timedelta64(1, "s")))
        nights = max(1, int(math.ceil(secs / 86400.0)))
        comm = commission * p["lots"]; slip = 2.0 * slip_pts * VPP * p["lots"]
        swap = nights * p["lots"] * (swap_long if p["dir"] > 0 else swap_short)
        bb = balance
        balance += gross - comm - slip + swap
        trades_out.append({"net": gross - comm - slip + swap, "ret": (gross - comm - slip + swap) / max(bb, 1e-9),
                           "dir": p["dir"], "lots": p["lots"], "reason": reason, "close": str(when)})

    def close_all(i, reason):
        bid = cc[i]; ask = bid + sp[i] * POINT
        for p in list(positions):
            close_pos(p, bid if p["dir"] > 0 else ask, t[i], reason); positions.remove(p)

    def margin_ok(lots, price):
        need = lots * CONTRACT * price / 500.0
        used = sum(p["lots"] * CONTRACT * p["entry"] / 500.0 for p in positions)
        free = equity - used
        if need > free * 0.6: return False
        lvl = equity / (used + need) * 100.0 if (used + need) > 0 else 1e9
        return lvl >= 220.0

    def open_new(i, d, stop_pts, when, eq):
        nonlocal setup
        price = o[i] + (sp[i] * POINT if d > 0 else 0.0)
        if htf_filter and d1c is not None:
            if d > 0 and not (d1c[i] > d1e[i]): return False
            if d < 0 and not (d1c[i] < d1e[i]): return False
        lots = floor_lot(eq * (risk_pct * vol_factor(h_atr[i] / POINT, vol_target) * ratchet_mult(eq, ratchet)) / 100.0 / (stop_pts * VPP))
        if lots <= 0: return False
        total = sum(p["lots"] for p in positions)
        lots = floor_lot(min(lots, max_lots - total))
        if lots <= 0 or len(positions) >= max_pos or not margin_ok(lots, price): return False
        stop = price - d * stop_pts * POINT
        p = {"dir": d, "entry": price, "stop": stop, "risk": stop_pts * POINT, "lots": lots,
             "adds": 0, "partial": False, "opened": t[i]}
        positions.append(p)
        setup = {"dir": d, "entry0": price, "risk0": stop_pts * POINT, "adds": 0, "extreme": price}
        if d > 0 and ll[i] <= stop:
            close_pos(p, min(stop, o[i]), when, "SL"); positions.remove(p); setup = None; return False
        if d < 0 and hh[i] >= stop:
            close_pos(p, max(stop, o[i]), when, "SL"); positions.remove(p); setup = None; return False
        return True

    def maybe_add(i, when, eq):
        nonlocal setup
        if setup is None or not positions: return
        d = setup["dir"]; price = cc[i] if d > 0 else cc[i] + sp[i] * POINT
        if setup["risk0"] <= 0: return
        r = d * (price - setup["entry0"]) / setup["risk0"]
        if setup["adds"] >= max_adds or r < 1.0 * (setup["adds"] + 1): return
        stop_pts = setup["risk0"] / POINT
        lots = floor_lot(eq * (risk_pct * add_frac * vol_factor(h_atr[i] / POINT, vol_target) * ratchet_mult(eq, ratchet)) / 100.0 / (stop_pts * VPP))
        if lots <= 0: return
        total = sum(p["lots"] for p in positions)
        lots = floor_lot(min(lots, max_lots - total))
        if lots <= 0 or len(positions) >= max_pos or not margin_ok(lots, price): return
        p = {"dir": d, "entry": price, "stop": setup["entry0"], "risk": setup["risk0"],
             "lots": lots, "adds": setup["adds"] + 1, "partial": False, "opened": t[i]}
        positions.append(p); setup["adds"] += 1
        for q in positions: q["stop"] = setup["entry0"]

    i = i0
    n = len(t)
    while i < n:
        when = t[i]; d = dates[i]
        if d != cur_date:
            eq_end = balance + sum(leg(p, cc[i-1] if p["dir"] > 0 else cc[i-1] + sp[i-1] * POINT) for p in positions)
            dd = (win_peak - eq_end) / win_peak * 100 if win_peak > 0 else 0
            dl = max(0.0, (day_base - eq_end) / day_base * 100) if day_base > 0 else 0
            daily.append((str(cur_date)[:10], eq_end, dd, dl))
            if eq_end > win_peak: win_peak = eq_end
            if dd > win_dd: win_dd = dd
            day_index += 1
            if day_index == 20: eq20 = eq_end; dd20 = win_dd; dl20 = dl
            if day_index >= days: break
            cur_date = d
            day_base = balance + sum(leg(p, cc[i] if p["dir"] > 0 else cc[i] + sp[i] * POINT) for p in positions)
            locked = False; day_locked = False; bought = sold = False; trades_today = 0
            if setup is not None and not positions: setup = None

        bid = cc[i]; ask = bid + sp[i] * POINT
        for p in list(positions):
            if p["dir"] > 0 and ll[i] <= p["stop"]:
                close_pos(p, min(p["stop"], o[i]), when, "SL"); positions.remove(p)
                if setup and not positions: setup = None
            elif p["dir"] < 0 and hh[i] >= p["stop"]:
                close_pos(p, max(p["stop"], o[i]), when, "SL"); positions.remove(p)
                if setup and not positions: setup = None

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
                    if p["partial"]: continue
                    rp = p["dir"] * ((bid if p["dir"] > 0 else ask) - p["entry"]) / p["risk"] if p["risk"] > 0 else 0
                    if rp >= partial_at_r:
                        cv = floor_lot(p["lots"] * partial_pct / 100.0)
                        if 0 < cv < p["lots"]:
                            pp = dict(p); pp["lots"] = cv
                            close_pos(pp, bid if p["dir"] > 0 else ask, when, "partial")
                            p["lots"] = round(p["lots"] - cv, 2); p["partial"] = True

        equity = balance + sum(leg(p, bid if p["dir"] > 0 else ask) for p in positions)
        if equity > peak: peak = equity
        dd = (peak - equity) / peak * 100 if peak > 0 else 0
        loss = max(0.0, (day_base - equity) / day_base * 100) if day_base > 0 else 0
        used = sum(p["lots"] * CONTRACT * p["entry"] / 500.0 for p in positions)
        ml = equity / used * 100.0 if used > 0 else 0.0
        if dd >= dd_cap or loss >= daily_cap or (positions and ml <= 200.0):
            close_all(i, "breach"); locked = True; setup = None
            equity = balance
            if equity > peak: peak = equity
            i += 1; last_i = i; continue
        if locked: i += 1; last_i = i; continue
        if daily_lock > 0 and not day_locked and equity >= day_base * (1 + daily_lock / 100.0):
            day_locked = True
            if close_all_lock: close_all(i, "daylock"); setup = None
            i += 1; last_i = i; continue

        hour = hours[i]
        if 9 <= hour < 20:
            if arch in ("A", "C") and 9 <= hour < 18 and i > i0:
                k = i - 1
                r = rng.get(d)
                if r is not None:
                    hi, lo, w = r
                    atr_pts = h_atr[k] / POINT if h_atr[k] > 0 else 0
                    if atr_pts > 0 and 0.5 * atr_pts <= w / POINT <= 2.5 * atr_pts:
                        buf = 0.15 * atr_pts * POINT
                        c5 = cc[k]
                        if (not bought) and trades_today < 2 and c5 >= hi + buf and sp[i] <= spread_max:
                            stop_pts = max(30.0, min(0.6 * atr_pts, 0.5 * w / POINT))
                            if open_new(i, 1, stop_pts, when, equity):
                                bought = True; trades_today += 1
                        elif (not sold) and trades_today < 2 and c5 <= lo - buf and sp[i] <= spread_max:
                            stop_pts = max(30.0, min(0.6 * atr_pts, 0.5 * w / POINT))
                            if open_new(i, -1, stop_pts, when, equity):
                                sold = True; trades_today += 1
            if arch in ("B", "C") and mins[i] == 0 and not positions and trades_today < 3 and sp[i] <= spread_max:
                c1 = h_c1[i]; c2 = h_c2[i]; ef = h_ef[i]; es = h_es[i]; ep = h_ep[i]; ep2 = h_ep2[i]
                atr_pts = h_atr[i] / POINT if h_atr[i] > 0 else 0
                sig = 0
                if c1 > es and ef > es and c1 > ep and c2 <= ep2: sig = 1
                elif c1 < es and ef < es and c1 < ep and c2 >= ep2: sig = -1
                if sig != 0 and atr_pts > 0:
                    stop_pts = max(30.0, mom_stop_atr * atr_pts)
                    if open_new(i, sig, stop_pts, when, equity): trades_today += 1
            if setup is not None:
                maybe_add(i, when, equity)
        i += 1; last_i = i
    eq_end = balance + sum(leg(p, cc[last_i-1] if p["dir"] > 0 else cc[last_i-1] + sp[last_i-1] * POINT) for p in positions)
    if eq_end > win_peak: win_peak = eq_end
    dd_end = (win_peak - eq_end) / win_peak * 100 if win_peak > 0 else 0
    if dd_end > win_dd: win_dd = dd_end
    return {"final20": eq20 if eq20 is not None else eq_end,
            "final30": eq_end, "dd20": dd20 if dd20 is not None else win_dd,
            "dd30": win_dd, "dl20": dl20 or 0.0, "trades": trades_out}

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--arch", default="A")
    ap.add_argument("--risk", type=float, default=2.0)
    ap.add_argument("--dd", type=float, default=10.0)
    ap.add_argument("--vol", type=float, default=0.0)
    ap.add_argument("--ratchet", default="")
    ap.add_argument("--daylock", type=float, default=0.0)
    ap.add_argument("--tag", default=None)
    ap.add_argument("--step", type=int, default=15)
    ap.add_argument("--htf", type=int, default=0)
    ap.add_argument("--trail", type=float, default=2.0)
    ap.add_argument("--partial", type=float, default=2.0)
    ap.add_argument("--start", default="2021-01-01")
    ap.add_argument("--end", default="2026-11-01")
    args = ap.parse_args()
    tag = args.tag or f"W_{args.arch}_{args.risk}_{args.dd}"
    global TRAIL_ATR, PARTIAL_AT_R
    TRAIL_ATR = args.trail; PARTIAL_AT_R = args.partial
    m5, h1, ar, rng, d1c, d1e = load_m5()
    dates = m5.time.values.astype("datetime64[D]")
    start_i = int(np.searchsorted(dates, np.datetime64(args.start)))
    end_i = int(np.searchsorted(dates, np.datetime64(args.end)))
    uniq = np.unique(dates[start_i:end_i])
    starts = uniq[::args.step]
    rows = []
    trades_all = []
    for sd in starts:
        i0 = int(np.searchsorted(dates, sd))
        if i0 <= 0: continue
        r = run_window(m5, h1, ar, rng, i0, 30, args.arch, args.risk, args.dd, 2.0,
                       args.vol, args.ratchet, args.daylock, False, htf_filter=args.htf, d1c=d1c, d1e=d1e)
        r["start"] = str(sd)[:10]
        allt = r.pop("trades")
        for dt in allt:
            dt["start"] = str(sd)[:10]
        trades_all.extend(allt)
        rows.append(r)
    df = pd.DataFrame(rows)
    os.makedirs(OUT, exist_ok=True)
    df.to_csv(os.path.join(OUT, f"WIN_{tag}.csv"), index=False)
    if trades_all:
        pd.DataFrame(trades_all).to_csv(os.path.join(OUT, f"WINTRADES_{tag}.csv"), index=False)
    print(tag, "windows", len(df), "med20", round(df.final20.median(), 2), "med30", round(df.final30.median(), 2),
          "p300_20", round((df.final20 >= 300).mean() * 100, 2), "p300_30", round((df.final30 >= 300).mean() * 100, 2),
          "maxdd", round(df.dd30.max(), 2))

if __name__ == "__main__":
    main()
