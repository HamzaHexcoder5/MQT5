#!/usr/bin/env python3
"""Analyze TARGET-mode runs ($50 -> $400 in 20 trading days)."""
import glob, os, re
import pandas as pd, numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

CF = r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"
OUT = r"D:\RiskManagedGrid_v2\evidence\h"
os.makedirs(OUT, exist_ok=True)

files = glob.glob(os.path.join(CF, "RMG_H_SUM_*.csv"))
frames = []
for f in files:
    try: frames.append(pd.read_csv(f))
    except Exception: pass
m = pd.concat(frames, ignore_index=True).drop_duplicates(subset=["tag"], keep="last")
m.to_csv(os.path.join(OUT, "target_master.csv"), index=False)

def md(df, title):
    if df.empty: return f"### {title}\n\n_(none)_\n"
    cols=list(df.columns)
    o=[f"### {title}","", "| "+" | ".join(cols)+" |", "|"+"|".join(["---"]*len(cols))+"|"]
    for _,r in df.iterrows():
        o.append("| "+" | ".join(str(r[c]) for c in cols)+" |")
    return "\n".join(o)+"\n"

# ---- grid config search (GA / GB) ----
search = m[m["tag"].str.match(r"^G[AB]\d")].copy()
search_rows=[]
for _,r in search.iterrows():
    search_rows.append({"Tag":r["tag"],"Net %":round(float(r["net_pct"]),1),"MaxDD %":round(float(r["dd_pct"]),1),
                        "Trades":int(r["trades"]),"Win%":round(float(r["win_rate"]),0),"PF":round(float(r["pf"]),2),
                        "MaxLots":round(float(r["max_lots"]),1),"Final $":round(float(r["final_equity"])/float(r["scale"]),2) if float(r["scale"])>0 else 0,
                        "Margin%":round(float(r["max_margin_pct"]),0),"Breaches":int(r["breaches"]),"Surv":r["survived"]})
sdf=pd.DataFrame(search_rows)
if len(sdf): sdf=sdf.sort_values("Final $",ascending=False)

# ---- robustness sweep (GR_<sym>_<year>_Wk) ----
gr = m[m["tag"].str.startswith("GR_")].copy()
rows=[]
for _,r in gr.iterrows():
    tag=r["tag"]; mt=re.search(r"_W(\d+)$",tag); w=mt.group(1) if mt else "?"
    rows.append({"Window":tag.replace("GR_",""),"Pair":r["symbol"],"W":w,
                 "Net %":round(float(r["net_pct"]),1),"MaxDD %":round(float(r["dd_pct"]),1),
                 "Trades":int(r["trades"]),"Win%":round(float(r["win_rate"]),0),"PF":round(float(r["pf"]),2),
                 "Final $":round(float(r["final_equity"])/float(r["scale"]),2) if float(r["scale"])>0 else 0,
                 "Hit $400":r["target_reached"],"Day":int(r["target_day"]),"Surv":r["survived"],
                 "Streak":int(r["max_loss_streak"]),"Breach":int(r["breaches"])})
gdf=pd.DataFrame(rows)
if len(gdf): gdf=gdf.sort_values("Final $",ascending=False)

summary_md="### Robustness summary (TARGET-GRID, risk 75%, 36 windows)\n\n"
if len(gdf):
    n=len(gdf); hits=(gdf["Hit $400"]=="yes").sum(); surv=(gdf["Surv"]=="yes").sum()
    final=gdf["Final $"]
    summary_md+=f"- Windows tested: **{n}**\n- Reached $400: **{hits}** ({100*hits/n:.0f}%)\n"
    summary_md+=f"- Survived (equity > 30% of start): **{surv}** ({100*surv/n:.0f}%)\n"
    summary_md+=f"- Final balance: best **${final.max():.2f}**, median **${final.median():.2f}**, worst **${final.min():.2f}**, mean **${final.mean():.2f}**\n"
    summary_md+=f"- Max drawdown: median **{gdf['MaxDD %'].median():.0f}%**, worst **{gdf['MaxDD %'].max():.0f}%**\n"
    summary_md+=f"- Nearest-to-target (non-hit): ${gdf[gdf['Hit $400']!='yes']['Final $'].max():.2f}\n\n"

with open(os.path.join(OUT,"target_report.md"),"w",encoding="utf-8") as fh:
    fh.write("# TARGET MODE — $50 → $400 / 20 trading days\n\n")
    fh.write(summary_md)
    fh.write(md(sdf,"Grid config search (EURUSD 2024 W1)"))
    fh.write("\n")
    fh.write(md(gdf,"36-window robustness (sorted by final balance)"))

# chart: final balance per window
if len(gdf):
    d=gdf.sort_values("Final $",ascending=True)
    fig,ax=plt.subplots(figsize=(10,max(5,0.28*len(d)+1.5)),dpi=150)
    colors=["#22c55e" if x=="yes" else "#3b82f6" for x in d["Hit $400"]]
    ax.barh(range(len(d)), d["Final $"], color=colors)
    ax.set_yticks(range(len(d))); ax.set_yticklabels(d["Window"], fontsize=7)
    ax.axvline(400, color="#111827", ls="--", lw=1.2, label="Target $400")
    ax.axvline(50, color="#9ca3af", ls=":", lw=1, label="Start $50")
    ax.set_xlabel("Final balance ($) after 20 trading days")
    ax.set_title("TARGET-GRID risk 75% — final balance across 36 real 20-day windows ($50 cent)")
    ax.legend(fontsize=8); ax.grid(True,axis="x",alpha=0.25)
    fig.tight_layout(); fig.savefig(os.path.join(OUT,"target_windows.png")); plt.close(fig)

print("GR windows:", len(gdf), "hits:", (gdf['Hit $400']=='yes').sum() if len(gdf) else 0)
print("Wrote target_report.md / target_windows.png")
