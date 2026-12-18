#!/usr/bin/env python3
"""Second-stage: Pareto frontier + three profiles + best-practical."""
import glob, os, re
import pandas as pd, numpy as np
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

CF=r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"
OUT=r"D:\RiskManagedGrid_v2\evidence\h"; os.makedirs(OUT,exist_ok=True)

fr=[]
for f in glob.glob(os.path.join(CF,"RMG_H_SUM_*.csv")):
    try: fr.append(pd.read_csv(f))
    except Exception: pass
m=pd.concat(fr,ignore_index=True).drop_duplicates(subset=["tag"],keep="last")
for c in ["final_equity","target_reached","target_day","survived","max_margin_pct","max_loss_streak"]:
    if c not in m.columns: m[c]=np.nan
m["fin$"]=pd.to_numeric(m["final_equity"],errors="coerce").div(pd.to_numeric(m["scale"],errors="coerce"))
t=m[m["fin$"].notna() & m["tag"].str.match(r"^(K1|B[123]|X2|ADX|GR|GA|GB|CI|RF|CAL|CG|G30|G40|MG|MOM)")].copy()
t["prof"]=t["tag"].str.extract(r"^(K1|B1|B2|B3|G30|G40|X2|ADX|GR|GA|GB|CI|RF|CAL|CG|MG|MOM)")[0]

def md(df,title):
    if df.empty: return f"### {title}\n\n_(none)_\n"
    cols=list(df.columns); o=[f"### {title}","","| "+" | ".join(cols)+" |","|"+"|".join(["---"]*len(cols))+"|"]
    for _,r in df.iterrows(): o.append("| "+" | ".join(str(r[c]) for c in cols)+" |")
    return "\n".join(o)+"\n"

# Pareto bands by realized DD
bands=[(0,5),(5,7.5),(7.5,10),(10,15),(15,20),(20,101)]
prow=[]
for lo,hi in bands:
    d=t[(t["dd_pct"]>=lo)&(t["dd_pct"]<hi)]
    if not len(d): continue
    best=d.sort_values("fin$",ascending=False).iloc[0]
    prow.append({"DD band %":f"{lo:g}-{hi:g}","Runs":len(d),
                 "Median $":round(float(d["fin$"].median()),2),
                 "P90 $":round(float(d["fin$"].quantile(0.9)),2),
                 "Best $":round(float(d["fin$"].max()),2),
                 "Median PF":round(float(d["pf"].median()),2),
                 "Surv%":round(100*float((d["survived"]=="yes").mean()),0),
                 "Best tag":best["tag"]})
pdf=pd.DataFrame(prow)

# profile stats
profs={"K1":"Conservative candidate (cap 5%, risk 15%)","B3":"Balanced- candidate (cap 10%, risk 40%)",
       "B2":"Balanced+ candidate (cap 15%, risk 50%)","B1":"Growth candidate (cap 20%, risk 60%)",
       "G30":"Controlled aggressive (cap 30%, risk 70%)","G40":"Controlled aggressive+ (cap 40%, risk 80%)","X2":"Aggressive X2 (cap 95%, risk 95%)"}
srow=[]
for key,lab in profs.items():
    d=t[t["prof"]==key]
    if not len(d): continue
    srow.append({"Profile":lab,"Runs":len(d),"Hits400":int((d["target_reached"]=="yes").sum()),
                 "Median $":round(float(d["fin$"].median()),2),"Best $":round(float(d["fin$"].max()),2),
                 "Worst $":round(float(d["fin$"].min()),2),"Surv%":round(100*float((d["survived"]=="yes").mean()),0),
                 "MedianDD%":round(float(d["dd_pct"].median()),1),"WorstDD%":round(float(d["dd_pct"].max()),1),
                 "MedianPF":round(float(d["pf"].median()),2)})
sdf=pd.DataFrame(srow)

# best practical score: survival>=90%, median DD<=25, maximize median $ + hit bonus
def score(r): return (r["Median $"] or 0) + 50*r["Hits400"] + 0.2*(r["Surv%"] or 0) - 0.5*(r["MedianDD%"] or 0)
cand=sdf.copy()
if len(cand):
    cand["score"]=cand.apply(score,axis=1)
    cand=cand.sort_values("score",ascending=False)

with open(os.path.join(OUT,"final_profiles.md"),"w",encoding="utf-8") as fh:
    fh.write("# Second-stage: risk-first profiles & Pareto frontier\n\n")
    fh.write(md(pdf,"Pareto frontier — return achieved by realized drawdown band (all real runs)"))
    fh.write("\n")
    fh.write(md(sdf,"Candidate profiles across windows"))
    fh.write("\n")
    fh.write(md(cand,"Best-practical ranking (survival + DD + return)"))
    fh.write("\n")

# scatter DD vs final $
if len(t):
    fig,ax=plt.subplots(figsize=(9,5.4),dpi=150)
    ax.scatter(t["dd_pct"],t["fin$"],s=30,alpha=0.6,color="#3b82f6",edgecolor="k",linewidth=0.3)
    ax.axvline(5,color="#111827",ls="--",lw=1,label="5% DD")
    ax.axhline(400,color="#ef4444",ls="--",lw=1,label="$400 target")
    ax.axhline(50,color="#9ca3af",ls=":",lw=1,label="$50 start")
    ax.set_xlabel("Max equity drawdown (%)"); ax.set_ylabel("Final balance ($), 20 days")
    ax.set_yscale("log"); ax.set_title("Pareto: final balance vs drawdown (all real 20-day runs)")
    ax.legend(fontsize=8); ax.grid(True,alpha=0.25)
    fig.tight_layout(); fig.savefig(os.path.join(OUT,"pareto.png")); plt.close(fig)

print("profiles:",len(sdf)," bands:",len(pdf))
print(sdf.to_string(index=False) if len(sdf) else "no profile data yet")
