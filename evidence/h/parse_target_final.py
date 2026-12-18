#!/usr/bin/env python3
"""Final TARGET analysis: rank all approaches, X2 robustness, comparison, charts."""
import glob, os, re
import pandas as pd, numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

CF = r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"
OUT = r"D:\RiskManagedGrid_v2\evidence\h"
os.makedirs(OUT, exist_ok=True)

frames=[]
for f in glob.glob(os.path.join(CF,"RMG_H_SUM_*.csv")):
    try: frames.append(pd.read_csv(f))
    except Exception: pass
m=pd.concat(frames,ignore_index=True).drop_duplicates(subset=["tag"],keep="last")
for c in ["final_equity","target_reached","target_day","survived","max_margin_pct","max_loss_streak","engine"]:
    if c not in m.columns: m[c]=np.nan
m["fin$"]=(pd.to_numeric(m["final_equity"],errors="coerce")).div(pd.to_numeric(m["scale"],errors="coerce"))
m.to_csv(os.path.join(OUT,"target_all.csv"),index=False)

def md(df,title):
    if df.empty: return f"### {title}\n\n_(none)_\n"
    cols=list(df.columns); o=[f"### {title}","","| "+" | ".join(cols)+" |","|"+"|".join(["---"]*len(cols))+"|"]
    for _,r in df.iterrows(): o.append("| "+" | ".join(str(r[c]) for c in cols)+" |")
    return "\n".join(o)+"\n"

# Top target-mode results (v3.0 runs have fin$ + target_reached)
tgt=m[m["target_reached"].notna() & m["fin$"].notna()].copy()
tgt=tgt[tgt["tag"].str.match(r"^(GA|GB|GR|ADX|X\d?_|X2_|CI_|RF|MOM|MG)")]
tgt["family"]=tgt["tag"].str.extract(r"^(X2|X\d|GA|GB|GR|ADX|CI|RF|MOM|MG)")[0]
top=tgt.sort_values("fin$",ascending=False).head(15)
rows=[]
for _,r in top.iterrows():
    rows.append({"Tag":r["tag"],"Pair":r["symbol"],"Net %":round(float(r["net_pct"]),1),
                 "Final $":round(float(r["fin$"]),2),"MaxDD %":round(float(r["dd_pct"]),1),
                 "PF":round(float(r["pf"]),2),"Trades":int(r["trades"]),"Win%":round(float(r["win_rate"]),0),
                 "Hit400":r["target_reached"],"Day":int(r["target_day"]) if pd.notna(r["target_day"]) else -1,
                 "Surv":r["survived"],"Margin%":round(float(r["max_margin_pct"]),0) if pd.notna(r["max_margin_pct"]) else ""})
topdf=pd.DataFrame(rows)

# X2 robustness across windows
x2=tgt[tgt["tag"].str.startswith("X2_")].copy()
xr=[]
for _,r in x2.sort_values("fin$",ascending=False).iterrows():
    xr.append({"Window":r["tag"].replace("X2_",""),"Final $":round(float(r["fin$"]),2),
               "Net %":round(float(r["net_pct"]),1),"MaxDD %":round(float(r["dd_pct"]),1),
               "PF":round(float(r["pf"]),2),"Trades":int(r["trades"]),"Hit400":r["target_reached"],
               "Day":int(r["target_day"]) if pd.notna(r["target_day"]) else -1,"Surv":r["survived"],
               "Streak":int(r["max_loss_streak"]) if pd.notna(r["max_loss_streak"]) else ""})
x2df=pd.DataFrame(xr)
x2sum="### X2 (best aggressive config) robustness — 18 windows\n\n"
if len(x2df):
    n=len(x2df); hits=(x2df["Hit400"]=="yes").sum(); surv=(x2df["Surv"]=="yes").sum()
    x2sum+=(f"- Windows: **{n}**  Reached $400: **{hits}** ({100*hits/n:.0f}%)  "
            f"Survived: **{surv}** ({100*surv/n:.0f}%)\n"
            f"- Final $: best **${x2df['Final $'].max():.2f}**, median **${x2df['Final $'].median():.2f}**, "
            f"mean **${x2df['Final $'].mean():.2f}**, worst **${x2df['Final $'].min():.2f}**\n"
            f"- Median MaxDD **{x2df['MaxDD %'].median():.0f}%**, worst **{x2df['MaxDD %'].max():.0f}%**\n\n")

# comparison of approach families
famrows=[]
for fam,label in [("X2","X2 aggressive + ADX gate (risk 95%)"),("X","Best-window refine (risk 80-95%)"),
                  ("ADX","Aggressive + ADX gate (risk 75%)"),("GR","Aggressive grid (risk 75%, no stop)"),
                  ("GB","Aggressive grid search (risk 45-90%)"),("CI","Basket-stop grid (risk 70%)"),
                  ("MG","Momentum/breakout"),("MOM","Momentum/breakout (M5)")]:
    d=tgt[tgt["family"]==fam]
    if not len(d): continue
    famrows.append({"Approach":label,"Runs":len(d),"Best $":round(float(d["fin$"].max()),2),
                    "Median $":round(float(d["fin$"].median()),2),"Hits":int((d["target_reached"]=="yes").sum()),
                    "Surv%":round(100*float((d["survived"]=="yes").mean()),0),
                    "MedianDD%":round(float(d["dd_pct"].median()),0)})
famdf=pd.DataFrame(famrows).sort_values("Best $",ascending=False)

with open(os.path.join(OUT,"target_final_report.md"),"w",encoding="utf-8") as fh:
    fh.write("# TARGET MODE — $50 → $400 in 20 trading days (final research)\n\n")
    fh.write(x2sum)
    fh.write(md(topdf,"Top 15 20-day results (all approaches, real runs)"))
    fh.write("\n")
    fh.write(md(x2df,"X2 best-aggressive config — all 18 windows"))
    fh.write("\n")
    fh.write(md(famdf,"Approach families compared"))

if len(x2df):
    d=x2df.sort_values("Final $")
    fig,ax=plt.subplots(figsize=(10,max(5,0.3*len(d)+1.5)),dpi=150)
    colors=["#22c55e" if x=="yes" else ("#ef4444" if s=="no" else "#3b82f6") for x,s in zip(d["Hit400"],d["Surv"])]
    ax.barh(range(len(d)),d["Final $"],color=colors)
    ax.set_yticks(range(len(d))); ax.set_yticklabels(d["Window"],fontsize=7)
    ax.axvline(400,color="#111827",ls="--",lw=1.3,label="Target $400")
    ax.axvline(50,color="#9ca3af",ls=":",lw=1,label="Start $50")
    ax.set_xlabel("Final balance ($) after 20 trading days")
    ax.set_title("X2 best-aggressive config — 18 real 20-day windows ($50 cent). Green=hit $400, red=ruined")
    ax.legend(fontsize=8); ax.grid(True,axis="x",alpha=0.25)
    fig.tight_layout(); fig.savefig(os.path.join(OUT,"target_x2_windows.png")); plt.close(fig)

print("families:",len(famdf)," x2 windows:",len(x2df)," hits:",(x2df['Hit400']=='yes').sum() if len(x2df) else 0)
