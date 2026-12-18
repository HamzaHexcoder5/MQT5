import glob, json, math, os
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = r"D:\RiskManagedGrid_v2\convex\research\out"
REP = r"D:\RiskManagedGrid_v2\convex\research\report"
os.makedirs(REP, exist_ok=True)
ARCH = {"A": "Session breakout", "B": "Momentum pullback", "C": "Hybrid (A + ratchet + daily lock)"}

def load_win(tag):
    p = os.path.join(OUT, f"WIN_{tag}.csv")
    if not os.path.exists(p):
        return None
    return pd.read_csv(p)

def tables(tag):
    d = load_win(tag)
    if d is None or not len(d):
        return None
    tp = os.path.join(OUT, f"WINTRADES_{tag}.csv")
    if not os.path.exists(tp):
        tp = os.path.join(OUT, f"WINTRADES_{tag[0]}_2_10t.csv")
    tpd = 0.0
    if os.path.exists(tp):
        tr = pd.read_csv(tp)
        tpd = len(tr) / (len(d) * 30.0)
    def h(col, x): return float((d[col] >= x).mean() * 100)
    def obj(col_eq, col_dd, ddlim):
        return float(((d[col_eq] >= 300) & (d[col_dd] <= ddlim) & (d[col_dd] <= ddlim)).mean() * 100)
    return {
        "n": len(d),
        "median20": float(d.final20.median()), "median30": float(d.final30.median()),
        "p150_20": h("final20", 150), "p300_20": h("final20", 300), "p400_20": h("final20", 400),
        "p150_30": h("final30", 150), "p300_30": h("final30", 300), "p400_30": h("final30", 400),
        "meddd20": float(d.dd20.median()), "meddd30": float(d.dd30.median()),
        "p95dd20": float(d.dd20.quantile(0.95)), "p95dd30": float(d.dd30.quantile(0.95)),
        "ruin30": float(((d.final30 <= 5) | (d.dd30 >= 50)).mean() * 100),
        "tpd": tpd,
    }

def mc(tag, horizon=30, sims=5000, seed=11):
    tp = os.path.join(OUT, f"WINTRADES_{tag}.csv")
    if not os.path.exists(tp):
        return {}
    tr = pd.read_csv(tp)
    if not len(tr):
        return {}
    rng = np.random.default_rng(seed)
    rate = max(0.02, len(tr) / (102.0 * 30.0))
    rets = tr.ret.values
    finals = np.empty(sims); dds = np.empty(sims); dls = np.empty(sims)
    for s in range(sims):
        eq = 50.0; peak = eq; mdd = 0.0; mdl = 0.0
        for day in range(horizon):
            n = int(rng.poisson(rate))
            ds = eq
            for _ in range(n):
                eq *= (1.0 + float(rng.choice(rets)))
                if eq > peak: peak = eq
                d = (peak - eq) / peak * 100.0
                if d > mdd: mdd = d
            if ds > 0:
                dl = max(0.0, (ds - eq) / ds * 100.0)
                if dl > mdl: mdl = dl
            if eq <= 0: break
        finals[s] = eq; dds[s] = mdd; dls[s] = mdl
    ok10 = (finals >= 300) & (dds <= 10) & (dls <= 2)
    ok5 = (finals >= 300) & (dds <= 5) & (dls <= 2)
    return {"sims": sims, "h": horizon, "median": float(np.median(finals)),
            "p150": float((finals >= 150).mean() * 100), "p300": float((finals >= 300).mean() * 100),
            "p400": float((finals >= 400).mean() * 100),
            "obj10": float(ok10.mean() * 100), "obj5": float(ok5.mean() * 100),
            "meddd": float(np.median(dds)), "p95dd": float(np.percentile(dds, 95)),
            "ruin": float(((finals <= 5) | (dds > 50)).mean() * 100)}

def main():
    res = {}
    for arch in "ABC":
        for risk in [1, 2, 3, 5]:
            for dd in ([5, 10] if risk == 2 else [10]):
                tag = f"{arch}_{risk}_{dd}"
                t = tables(tag)
                if t is None:
                    continue
                t["mc20"] = mc(f"{arch}_{risk}_{dd}t", 20)
                t["mc30"] = mc(f"{arch}_{risk}_{dd}t", 30)
                res[tag] = t
    json.dump(res, open(os.path.join(REP, "tables.json"), "w"), indent=1)

    lines = ["# Convex architectures - window and Monte Carlo results", ""]
    lines.append("| Arch | Risk | DD cap | n | Med $ (30d) | P150 | P300 | P400 | Med DD | P95 DD | Ruin | Trades/day |")
    lines.append("|---|---|---|---|---|---|---|---|---|---|---|---|")
    for tag in sorted(res):
        a, r, d = tag.split("_")
        t = res[tag]
        lines.append(f"| {ARCH[a]} | {r}% | {d}% | {t['n']} | {t['median30']:.2f} | {t['p150_30']:.2f}% | {t['p300_30']:.2f}% | {t['p400_30']:.2f}% | {t['meddd30']:.2f}% | {t['p95dd30']:.2f}% | {t['ruin30']:.2f}% | {t['tpd']:.3f} |")
    lines += ["", "## Monte Carlo (trade resampling, 5000 runs, 30 days)", "",
              "| Arch | Risk | Median $ | P150 | P300 | P400 | P(300 & DD<=10 & daily<=2) | P(300 & DD<=5 & daily<=2) | P95 DD | Ruin |",
              "|---|---|---|---|---|---|---|---|---|---|"]
    for tag in sorted(res):
        a, r, d = tag.split("_")
        m = res[tag]["mc30"]
        if not m: continue
        lines.append(f"| {ARCH[a]} | {r}% | {m['median']:.2f} | {m['p150']:.2f}% | {m['p300']:.2f}% | {m['p400']:.2f}% | {m['obj10']:.3f}% | {m['obj5']:.3f}% | {m['p95dd']:.2f}% | {m['ruin']:.2f}% |")
    open(os.path.join(REP, "tables.md"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print("\n".join(lines[:30]))

    # charts
    tags = [f"{a}_2_{d}" for a in "ABC" for d in (5, 10) if f"{a}_2_{d}" in res]
    if tags:
        fig, ax = plt.subplots(figsize=(8, 4))
        med = [res[t]["median30"] for t in tags]
        lab = [t.replace("_", " ") for t in tags]
        ax.bar(range(len(tags)), med)
        ax.axhline(50, color="black", linewidth=0.8)
        ax.set_xticks(range(len(tags))); ax.set_xticklabels(lab, rotation=20, fontsize=8)
        ax.set_ylabel("Median final $ (30 days)")
        ax.set_title("Median final equity by architecture and DD cap")
        fig.tight_layout(); fig.savefig(os.path.join(REP, "median_final.png"), dpi=150); plt.close(fig)

        fig, ax = plt.subplots(figsize=(6, 4))
        for a in "ABC":
            xs, ys = [], []
            for L in [5, 6, 8, 10]:
                t = res.get(f"{a}_2_10")
                if not t: continue
                d = load_win(f"{a}_2_10")
                sub = d[d.dd30 <= L]
                if len(sub):
                    xs.append(L); ys.append(float(sub.final30.median()))
            if xs:
                ax.plot(xs, ys, marker="o", label=ARCH[a])
        ax.axhline(50, color="black", linewidth=0.8)
        ax.set_xlabel("Realized 30-day drawdown limit %")
        ax.set_ylabel("Median final $ among windows within limit")
        ax.set_title("Risk-return frontier (all points below $50 = no edge)")
        ax.legend(fontsize=8); ax.grid(alpha=0.3)
        fig.tight_layout(); fig.savefig(os.path.join(REP, "frontier.png"), dpi=150); plt.close(fig)

if __name__ == "__main__":
    main()
