#!/usr/bin/env python3
"""Parse RMG_H_SUM_*.csv from the MT5 common folder, build tables and charts."""
import glob, os, re, json
import pandas as pd
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

CF = r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"
OUT = r"D:\RiskManagedGrid_v2\evidence\h"
RAW = os.path.join(OUT, "raw")
os.makedirs(RAW, exist_ok=True)

files = sorted(glob.glob(os.path.join(CF, "RMG_H_SUM_*.csv")))
frames = []
for f in files:
    try:
        df = pd.read_csv(f)
        frames.append(df)
    except Exception as e:
        print("skip", f, e)
if not frames:
    raise SystemExit("No summaries found")

m = pd.concat(frames, ignore_index=True).drop_duplicates(subset=["tag"], keep="last")
m.to_csv(os.path.join(OUT, "master_summary.csv"), index=False)
# archive raw copies
for f in files:
    try:
        pd.read_csv(f).to_csv(os.path.join(RAW, os.path.basename(f)), index=False)
    except Exception:
        pass

front = m[m["tag"].str.startswith("F_")].copy()
def split_tag(t):
    parts = t.split("_")
    # F_<acct>_<preset>_<period>
    return pd.Series({"acct": parts[1] if len(parts)>1 else "", "preset": parts[2] if len(parts)>2 else "", "period": parts[3] if len(parts)>3 else ""})
front = pd.concat([front, front["tag"].apply(split_tag)], axis=1)

acct_order = ["50std","50cent","200","1000","10000"]
preset_order = ["cons","bal","agg","growth"]
preset_label = {"cons":"Conservative","bal":"Balanced","agg":"Aggressive","growth":"Growth*"}
acct_label = {"50std":"$50 std","50cent":"$50 cent","200":"$200","1000":"$1,000","10000":"$10,000"}

def table_for(period):
    d = front[front["period"]==period].copy()
    rows = []
    for a in acct_order:
        if a not in set(d["acct"]): continue
        for p in preset_order:
            r = d[(d["acct"]==a)&(d["preset"]==p)]
            if len(r)==0: continue
            r = r.iloc[0]
            rows.append({
                "Account": acct_label.get(a,a), "Preset": preset_label.get(p,p),
                "Net %": round(float(r["net_pct"]),2),
                "MaxDD %": round(float(r["dd_pct"]),2),
                "PF": round(float(r["pf"]),2),
                "Trades": int(r["trades"]),
                "Breaches": int(r["breaches"]),
                "Feasible": str(r["feasible"]),
                "MaxSafeLvls": int(r["max_safe_levels"]),
                "WorstCase%": round(float(r["worst_case_cfg_pct"]),2),
            })
    return pd.DataFrame(rows)

t20 = table_for("20")
tfull = table_for("full")
t20.to_csv(os.path.join(OUT,"frontier_20d.csv"), index=False)
tfull.to_csv(os.path.join(OUT,"frontier_full.csv"), index=False)

def md_table(df, title):
    if df.empty: return f"### {title}\n\n_(no runs)_\n"
    cols = list(df.columns)
    out = [f"### {title}", "", "| " + " | ".join(cols) + " |", "|" + "|".join(["---"]*len(cols)) + "|"]
    for _,r in df.iterrows():
        out.append("| " + " | ".join(str(r[c]) for c in cols) + " |")
    return "\n".join(out) + "\n"

with open(os.path.join(OUT,"frontier_tables.md"),"w",encoding="utf-8") as fh:
    fh.write("# Return vs Drawdown frontier (real MT5 Strategy Tester)\n\n")
    fh.write("Window 20d = 2026.09.15–2026.10.05; full = 2026.09.14–2026.12.04. "
             "1-minute OHLC, EURUSD_RMG, leverage 1:500. Growth* = above-checklist profile (ack on).\n\n")
    fh.write(md_table(t20,"20-day window"))
    fh.write("\n")
    fh.write(md_table(tfull,"Full available period"))

# ---------- chart 1: frontier scatter (20d) ----------
colors = {"50std":"#ef4444","50cent":"#8b5cf6","200":"#f59e0b","1000":"#3b82f6","10000":"#22c55e"}
markers = {"cons":"o","bal":"s","agg":"^","growth":"D"}
fig, ax = plt.subplots(figsize=(9,5.6), dpi=160)
for _, r in front[front["period"]=="20"].iterrows():
    a = r["acct"]; p = r["preset"]
    ax.scatter(r["dd_pct"], r["net_pct"], s=70, color=colors.get(a,"gray"),
               marker=markers.get(p,"o"), edgecolor="black", linewidth=0.5, zorder=3)
ax.axvline(5.0, color="#111827", ls="--", lw=1.2, label="Approved 5% DD cap")
ax.axhline(0, color="#9ca3af", lw=0.8)
ax.set_xlabel("Max equity drawdown (%)"); ax.set_ylabel("Net return, 20 days (%)")
ax.set_title("Return vs Drawdown frontier — 20-day window (real MT5 tester)")
from matplotlib.lines import Line2D
h = [Line2D([0],[0], marker='o', color='w', markerfacecolor=colors[a], markeredgecolor='k', markersize=8, label=acct_label[a]) for a in acct_order]
h2 = [Line2D([0],[0], marker=markers[p], color='w', markerfacecolor='gray', markeredgecolor='k', markersize=8, label=preset_label[p]) for p in preset_order]
leg1 = ax.legend(handles=h, loc="upper left", fontsize=8, title="Account", framealpha=0.9)
ax.add_artist(leg1)
ax.legend(handles=h2, loc="lower right", fontsize=8, title="Preset", framealpha=0.9)
ax.grid(True, alpha=0.25)
fig.tight_layout(); fig.savefig(os.path.join(OUT,"frontier_scatter.png")); plt.close(fig)

# ---------- chart 2: grouped bars 20d ----------
fig, ax = plt.subplots(figsize=(10,5.4), dpi=160)
x = np.arange(len(acct_order)); w = 0.2
present = [a for a in acct_order if a in set(front["acct"])]
x = np.arange(len(present))
for i,p in enumerate(preset_order):
    vals=[]; 
    for a in present:
        r = front[(front["acct"]==a)&(front["preset"]==p)&(front["period"]=="20")]
        vals.append(float(r["net_pct"].iloc[0]) if len(r) else 0.0)
    ax.bar(x + (i-1.5)*w, vals, width=w, label=preset_label[p])
ax.axhline(0,color="#111827",lw=0.8)
ax.set_xticks(x); ax.set_xticklabels([acct_label.get(a,a) for a in present])
ax.set_ylabel("Net return, 20 days (%)")
ax.set_title("20-day return by account size and preset")
ax.legend(fontsize=8, ncol=4)
ax.grid(True, axis="y", alpha=0.25)
fig.tight_layout(); fig.savefig(os.path.join(OUT,"frontier_bars.png")); plt.close(fig)

# ---------- tiers from ladder ----------
lad = m[m["tag"].str.startswith("LAD_")].copy()
tiers_md = "### Return tiers (risk ladder)\n\n"
if len(lad):
    def lsplit(t):
        parts=t.split("_")
        return pd.Series({"acct":parts[1],"cap":parts[2],"period":parts[3]})
    lad = pd.concat([lad, lad["tag"].apply(lsplit)], axis=1)
    rows=[]
    for a in ["10000","50cent"]:
        d=lad[lad["acct"]==a]
        for _,r in d.iterrows():
            mult = 1.0 + float(r["net_pct"])/100.0
            rows.append({"Account":acct_label.get(a,a),"Cap %":r["cap"].replace("c",""),
                         "20d net %":round(float(r["net_pct"]),2),"Multiple x":round(mult,2),
                         "MaxDD %":round(float(r["dd_pct"]),2),"Breaches":int(r["breaches"]),
                         "Trades":int(r["trades"])})
    tdf=pd.DataFrame(rows)
    tdf.to_csv(os.path.join(OUT,"return_tiers.csv"),index=False)
    tiers_md += md_table(tdf,"Measured return vs drawdown-cap ladder (20-day)")
    # tier chart
    fig, ax = plt.subplots(figsize=(9,5.2), dpi=160)
    for a,col in [("10000","#3b82f6"),("50cent","#8b5cf6")]:
        d=lad[lad["acct"]==a].copy()
        if not len(d): continue
        d["capn"]=d["cap"].str.replace("c","").astype(float)
        d=d.sort_values("capn")
        ax.plot(d["capn"], d["net_pct"], marker="o", color=col, label=acct_label.get(a,a))
        for _,r in d.iterrows():
            ax.annotate(f"{r['dd_pct']:.1f}%", (r["capn"], r["net_pct"]), fontsize=7,
                        textcoords="offset points", xytext=(0,6), ha="center", color=col)
    for lvl,lab in [(100,"2x"),(300,"4x"),(700,"8x")]:
        ax.axhline(lvl, ls=":", color="#6b7280", lw=1)
        ax.text(ax.get_xlim()[0], lvl, lab, va="bottom", ha="left", fontsize=8, color="#374151")
    ax.axvline(5, ls="--", color="#111827", lw=1)
    ax.set_xlabel("Approved DD cap (%)"); ax.set_ylabel("Net return, 20 days (%)")
    ax.set_title("Return achieved vs drawdown cap (label = measured max DD)")
    ax.legend(fontsize=8); ax.grid(True, alpha=0.25)
    fig.tight_layout(); fig.savefig(os.path.join(OUT,"return_tiers.png")); plt.close(fig)
else:
    tiers_md += "_(ladder not run yet)_\n"

with open(os.path.join(OUT,"return_tiers.md"),"w",encoding="utf-8") as fh:
    fh.write(tiers_md)

print("Parsed", len(m), "runs;", len(front), "frontier rows")
print("Wrote:", OUT)
