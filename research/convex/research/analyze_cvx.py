import argparse, glob, json, math, os
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = r"D:\RiskManagedGrid_v2\convex\research\out"
REP = r"D:\RiskManagedGrid_v2\convex\research\report"
os.makedirs(REP, exist_ok=True)

def load(tag):
    d = pd.read_csv(os.path.join(OUT, f"DAILY_{tag}.csv"))
    t = pd.read_csv(os.path.join(OUT, f"TRADES_{tag}.csv"))
    d["date"] = pd.to_datetime(d.date)
    d = d.sort_values("date").reset_index(drop=True)
    if len(t):
        t["close_time"] = pd.to_datetime(t.close_time)
        t = t.sort_values("close_time").reset_index(drop=True)
    return d, t

def windows(d, n):
    eq = d.equity.values
    dates = d.date.values
    out = []
    for s in range(1, len(eq) - n + 1):
        e = s + n - 1
        base = eq[s-1]
        if base <= 0:
            continue
        sub = eq[s-1:e+1]
        peak = np.maximum.accumulate(sub)
        dd = float(np.max((peak - sub) / peak * 100.0))
        dl = 0.0
        for k in range(s, e+1):
            if eq[k-1] > 0:
                dl = max(dl, (eq[k-1] - eq[k]) / eq[k-1] * 100.0)
        final = float(eq[e])
        out.append({"start": str(dates[s])[:10], "end": str(dates[e])[:10],
                    "final": final, "ret": (final / base - 1.0) * 100.0,
                    "dd": dd, "daily": dl,
                    "h150": final >= 150.0, "h300": final >= 300.0, "h400": final >= 400.0})
    return pd.DataFrame(out)

def summarize(w):
    if not len(w):
        return {}
    return {
        "n": int(len(w)),
        "median_final": float(w.final.median()),
        "p90_final": float(w.final.quantile(0.90)),
        "p_hit150": float((w.final >= 150).mean() * 100),
        "p_hit300": float((w.final >= 300).mean() * 100),
        "p_hit400": float((w.final >= 400).mean() * 100),
        "median_dd": float(w.dd.median()),
        "p95_dd": float(w.dd.quantile(0.95)),
        "median_daily": float(w.daily.median()),
        "ruin": float(((w.final <= 5) | (w.dd >= 50)).mean() * 100),
    }

def mc(t, d, horizon=30, sims=5000, seed=7):
    if not len(t):
        return {}
    rng = np.random.default_rng(seed)
    t["date"] = t.close_time.dt.normalize()
    counts = t.groupby("date").size()
    dts = d.date.dt.normalize().values
    cnt = np.array([int(counts.get(pd.Timestamp(x), 0)) for x in dts], dtype=np.int64)
    cnt = cnt[np.isin(dts, t.date.values)]
    if len(cnt) == 0:
        cnt = np.array([max(1, int(round(len(t) / max(1, len(d)))))] * len(d))
    returns = (t.net.values / np.maximum(t.equity_before.values, 1e-9))
    finals = np.empty(sims); dds = np.empty(sims); dls = np.empty(sims)
    for s in range(sims):
        eq = 50.0; peak = eq; maxdd = 0.0; maxdl = 0.0
        for day in range(horizon):
            n = int(rng.choice(cnt))
            day_start = eq
            for _ in range(n):
                r = float(rng.choice(returns))
                eq *= (1.0 + r)
                if eq > peak:
                    peak = eq
                dd = (peak - eq) / peak * 100.0
                if dd > maxdd:
                    maxdd = dd
            if day_start > 0:
                dl = max(0.0, (day_start - eq) / day_start * 100.0)
                if dl > maxdl:
                    maxdl = dl
        finals[s] = eq; dds[s] = maxdd; dls[s] = maxdl
    ok10 = (finals >= 300) & (dds <= 10) & (dls <= 2)
    ok5 = (finals >= 300) & (dds <= 5) & (dls <= 2)
    return {
        "sims": sims, "horizon": horizon,
        "median_final": float(np.median(finals)),
        "p90_final": float(np.percentile(finals, 90)),
        "p_hit150": float((finals >= 150).mean() * 100),
        "p_hit300": float((finals >= 300).mean() * 100),
        "p_hit400": float((finals >= 400).mean() * 100),
        "p_obj10": float(ok10.mean() * 100),
        "p_obj5": float(ok5.mean() * 100),
        "median_dd": float(np.median(dds)),
        "p95_dd": float(np.percentile(dds, 95)),
        "ruin": float(((finals <= 5) | (dds > 50)).mean() * 100),
    }

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tags", default="A_r1,B_r1,C_r1")
    ap.add_argument("--extra", default="")
    args = ap.parse_args()
    tags = [x for x in (args.tags + "," + args.extra).split(",") if x]
    allres = {}
    for tag in tags:
        try:
            d, t = load(tag)
        except Exception as e:
            print("skip", tag, e)
            continue
        w20 = windows(d, 20); w30 = windows(d, 30)
        days = max(1, len(d))
        tpd = len(t) / days
        allres[tag] = {
            "w20": summarize(w20), "w30": summarize(w30),
            "mc20": mc(t, d, 20), "mc30": mc(t, d, 30),
            "trades_per_day": tpd, "final": float(d.equity.iloc[-1]),
            "maxdd": float(d.dd.max()), "days": int(days),
        }
        w20.to_csv(os.path.join(OUT, f"W20_{tag}.csv"), index=False)
        w30.to_csv(os.path.join(OUT, f"W30_{tag}.csv"), index=False)
        print(tag, "final", round(allres[tag]["final"], 2), "tpd", round(tpd, 2),
              "w20 median", round(allres[tag]["w20"].get("median_final", 0), 2))
    json.dump(allres, open(os.path.join(REP, "results.json"), "w"), indent=1)

if __name__ == "__main__":
    main()
