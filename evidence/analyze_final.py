import csv, glob, os, re, statistics, json
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

CF = r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"
OUT = r"D:\RiskManagedGrid_v2\evidence"
PRESETS = ["STRICT_ATFR", "BALANCED_ATFR", "AGGRESSIVE_CONTROLLED_ATFR"]
SYMS = ["EURUSD", "GBPUSD", "USDJPY"]

def f(r, k, d=0.0):
    try:
        return float(r.get(k) or d)
    except Exception:
        return d

def load():
    rows = []
    for p in glob.glob(os.path.join(CF, "RMG_H_SUM_*.csv")):
        b = os.path.basename(p)
        for pre in PRESETS:
            if b.startswith("RMG_H_SUM_" + pre + "_"):
                with open(p, newline="", encoding="utf-8", errors="ignore") as fh:
                    for row in csv.DictReader(fh):
                        if not row.get("tag"):
                            continue
                        tag = row["tag"]
                        m = re.match(r"(.+)_(EURUSD|GBPUSD|USDJPY)_(\d{4})(\d{2})", tag)
                        if not m:
                            continue
                        row["preset"] = m.group(1)
                        row["sym"] = m.group(2)
                        row["year"] = m.group(3)
                        row["win"] = m.group(4)
                        rows.append(row)
    return rows

def agg(rs):
    n = [f(r, "net_pct") for r in rs]
    d = [f(r, "dd_pct") for r in rs]
    return {
        "n": len(rs),
        "mean": statistics.mean(n) if n else 0.0,
        "median": statistics.median(n) if n else 0.0,
        "best": max(n) if n else 0.0,
        "worst": min(n) if n else 0.0,
        "dd_mean": statistics.mean(d) if d else 0.0,
        "dd_max": max(d) if d else 0.0,
        "pf_mean": statistics.mean([f(r, "pf") for r in rs]) if rs else 0.0,
        "win_rate": statistics.mean([f(r, "win_rate") for r in rs]) if rs else 0.0,
        "trades": statistics.mean([f(r, "trades") for r in rs]) if rs else 0.0,
        "breaches": sum(int(f(r, "breaches")) for r in rs),
        "locks": sum(int(f(r, "lock_events")) for r in rs),
        "min_margin": min([f(r, "min_margin_level", 1e9) for r in rs] or [0]),
        "survived": all(f(r, "final_equity") > 1.0 for r in rs),
        "targets": sum(1 for r in rs if r.get("target_reached") == "yes"),
        "final_med": statistics.median([f(r, "final_equity") / 100.0 for r in rs]) if rs else 0.0,
    }

def main():
    rows = load()
    rows.sort(key=lambda r: (r["preset"], r["sym"], r["year"], r["win"]))
    if not rows:
        print("no rows")
        return
    with open(os.path.join(OUT, "final_results.csv"), "w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    lines = ["# FINAL MULTI-WINDOW RESULTS", ""]
    lines.append("Deposit 5000 units = $50 cent-equivalent (scale 100). Money shown as % and real $.")
    lines.append("")
    lines.append("## A. By preset (all 21 windows each)")
    lines.append("")
    lines.append("| Preset | n | Mean % | Median % | Best % | Worst % | DD avg % | DD max % | PF | Trades | Breaches | Locks | Median $50→ |")
    lines.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    summaries = {}
    for pre in PRESETS:
        rs = [r for r in rows if r["preset"] == pre]
        if not rs:
            continue
        a = agg(rs)
        summaries[pre] = a
        lines.append("| {} | {} | {:.2f} | {:.2f} | {:.2f} | {:.2f} | {:.2f} | {:.2f} | {:.2f} | {:.0f} | {} | {} | ${:.2f} |".format(
            pre, a["n"], a["mean"], a["median"], a["best"], a["worst"], a["dd_mean"], a["dd_max"],
            a["pf_mean"], a["trades"], a["breaches"], a["locks"], a["final_med"]))
    lines.append("")
    lines.append("## B. By preset and symbol")
    lines.append("")
    lines.append("| Preset | Symbol | n | Mean % | Median % | Best % | Worst % | DD max % | PF |")
    lines.append("|---|---|---|---|---|---|---|---|---|")
    for pre in PRESETS:
        for sym in SYMS:
            rs = [r for r in rows if r["preset"] == pre and r["sym"] == sym]
            if not rs:
                continue
            a = agg(rs)
            lines.append("| {} | {} | {} | {:.2f} | {:.2f} | {:.2f} | {:.2f} | {:.2f} | {:.2f} |".format(
                pre, sym, a["n"], a["mean"], a["median"], a["best"], a["worst"], a["dd_max"], a["pf_mean"]))
    lines.append("")
    lines.append("## C. In-sample (2024) vs out-of-sample (2025) vs forward (2026)")
    lines.append("")
    lines.append("| Preset | Period | n | Mean % | Median % | Worst % | DD max % |")
    lines.append("|---|---|---|---|---|---|---|")
    for pre in PRESETS:
        for label, years in [("IS 2024", ["2024"]), ("OOS 2025", ["2025"]), ("FWD 2026", ["2026"])]:
            rs = [r for r in rows if r["preset"] == pre and r["year"] in years]
            if not rs:
                continue
            a = agg(rs)
            lines.append("| {} | {} | {} | {:.2f} | {:.2f} | {:.2f} | {:.2f} |".format(
                pre, label, a["n"], a["mean"], a["median"], a["worst"], a["dd_max"]))
    lines.append("")
    lines.append("## D. Per-window detail")
    lines.append("")
    lines.append("| Preset | Symbol | Window | Net % | DD % | PF | Trades | Final $50→ | Breaches |")
    lines.append("|---|---|---|---|---|---|---|---|---|")
    for r in rows:
        lines.append("| {} | {} | {}-{} | {:+.2f} | {:.2f} | {:.2f} | {:.0f} | ${:.2f} | {} |".format(
            r["preset"], r["sym"], r["year"], r["win"], f(r, "net_pct"), f(r, "dd_pct"), f(r, "pf"),
            f(r, "trades"), f(r, "final_equity") / 100.0, int(f(r, "breaches"))))
    open(os.path.join(OUT, "final_summary.md"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
    json.dump(summaries, open(os.path.join(OUT, "final_summary.json"), "w"), indent=1)

    # Charts
    labels = PRESETS
    med = [summaries[p]["median"] for p in labels]
    best = [summaries[p]["best"] for p in labels]
    worst = [summaries[p]["worst"] for p in labels]
    x = range(len(labels))
    fig, ax = plt.subplots(figsize=(8, 4.2))
    ax.bar([i - 0.25 for i in x], med, 0.25, label="Median")
    ax.bar(list(x), best, 0.25, label="Best")
    ax.bar([i + 0.25 for i in x], worst, 0.25, label="Worst")
    ax.set_xticks(list(x))
    ax.set_xticklabels(["STRICT", "BALANCED", "AGGRESSIVE"], fontsize=9)
    ax.set_ylabel("20-day net return %")
    ax.set_title("ATFR-CBG — 21 windows per preset")
    ax.axhline(0, color="black", linewidth=0.6)
    ax.legend(fontsize=8)
    ax.grid(axis="y", alpha=0.3)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "chart_presets.png"), dpi=150)
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(6, 4.2))
    for p in labels:
        a = summaries[p]
        ax.scatter(a["dd_max"], a["median"], s=90, label=p.replace("_ATFR", ""))
        ax.annotate(p.replace("_ATFR", ""), (a["dd_max"], a["median"]), textcoords="offset points", xytext=(6, 4), fontsize=8)
    ax.axvline(5, color="red", linestyle="--", linewidth=1, label="5% hard cap")
    ax.set_xlabel("Maximum 20-day drawdown %")
    ax.set_ylabel("Median net return %")
    ax.set_title("Risk vs median return")
    ax.grid(alpha=0.3)
    ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "chart_risk_return.png"), dpi=150)
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(9, 4.2))
    w = 0.25
    for j, p in enumerate(labels):
        vals = []
        for s in SYMS:
            rs = [r for r in rows if r["preset"] == p and r["sym"] == s]
            vals.append(agg(rs)["median"] if rs else 0.0)
        ax.bar([i + (j - 1) * w for i in range(len(SYMS))], vals, w, label=p.replace("_ATFR", ""))
    ax.set_xticks(range(len(SYMS)))
    ax.set_xticklabels(SYMS)
    ax.set_ylabel("Median 20-day return %")
    ax.axhline(0, color="black", linewidth=0.6)
    ax.grid(axis="y", alpha=0.3)
    ax.legend(fontsize=8)
    ax.set_title("Median return by symbol")
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "chart_symbols.png"), dpi=150)
    plt.close(fig)

    print("analysis complete:", len(rows), "rows")
    for p in labels:
        a = summaries[p]
        print(f"{p:28s} med={a['median']:+.2f}% mean={a['mean']:+.2f}% worst={a['worst']:+.2f}% ddmax={a['dd_max']:.2f}% final=${a['final_med']:.2f}")

if __name__ == "__main__":
    main()
