#!/usr/bin/env python3
"""Final phase: fine DD frontier, knee, 4 profiles, required charts."""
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
for c in ["final_equity","survived","target_reached"]:
    if c not in m.columns: m[c]=np.nan
m["fin$"]=pd.to_numeric(m["final_equity"],errors="coerce").div(pd.to_numeric(m["scale"],errors="coerce"))

def max_daily_loss(tag):
    p=os.path.join(CF,f"RMG_H_TRADES_{tag}.csv")
    if not os.path.exists(p): return np.nan
    try: d=pd.read_csv(p)
    except Exception: return np.nan
    if "equity" not in d or not len(d): return np.nan
    d["t"]=pd.to_datetime(d["time"]); d=d.sort_values("t")
    best=0.0
    for _,g in d.groupby(d["t"].dt.date):
        eq=g["equity"].astype(float).values
        peak=eq[0]; 
        for v in eq:
            if v>peak: peak=v
            if peak>0:
                dl=(peak-v)/peak*100.0
                if dl>best: best=dl
    return best

fruns=m[m["tag"].str.match(r"^FR_c")].copy()
fruns["cap"]=fruns["tag"].str.extract(r"^FR_c(\d+)")[0].astype(float)
fruns["mdl"]=fruns["tag"].apply(max_daily_loss)
prow=[]
for cap,g in fruns.groupby("cap"):
    prow.append({"Cap %":int(cap),"Runs":len(g),"Best $":round(float(g["fin$"].max()),2),
                 "Median $":round(float(g["fin$"].median()),2),"Worst $":round(float(g["fin$"].min()),2),
                 "Mean %":round(float(g["net_pct"].mean()),1),"Return sd%":round(float(g["net_pct"].std(ddof=0)),1),
                 "MedDD%":round(float(g["dd_pct"].median()),1),"WorstDD%":round(float(g["dd_pct"].max()),1),
                 "MedDailyLoss%":round(float(g["mdl"].median()),1) if g["mdl"].notna().any() else "",
                 "Surv%":round(100*float((g["survived"]=="yes").mean()),0),
                 "Hits400":int((g["target_reached"]=="yes").sum()),
                 "MedPF":round(float(g["pf"].median()),2),"MedWin%":round(float(g["win_rate"].median()),0)})
fdf=pd.DataFrame(prow).sort_values("Cap %")

def md(df,title):
    if df.empty: return f"### {title}\n\n_(none)_\n"
    cols=list(df.columns); o=[f"### {title}","","| "+" | ".join(cols)+" |","|"+"|".join(["---"]*len(cols))+"|"]
    for _,r in df.iterrows(): o.append("| "+" | ".join(str(r[c]) for c in cols)+" |")
    return "\n".join(o)+"\n"

# knee: largest median improvement per extra DD% between consecutive caps
knee_txt=""
if len(fdf)>=3:
    fdf["dMed"]=fdf["Median $"].diff(); fdf["dCap"]=fdf["Cap %"].diff()
    fdf["slope"]=fdf["dMed"]/fdf["dCap"]
    k=fdf.iloc[1:].sort_values("slope",ascending=False).iloc[0]
    knee_txt=(f"Knee (best median-$ gain per +1% DD): around **{int(k['Cap %'])}% cap** "
              f"(median ${k['Median $']:.2f}, slope {k['slope']:.2f} $/DDpt).")

with open(os.path.join(OUT,"frontier_fine.md"),"w",encoding="utf-8") as fh:
    fh.write("# Final phase — fine DD frontier (hard-risk track)\n\n")
    fh.write("Policy: grid cent M5, step100/TP150/12lvl, basket stop, ADX gate, DD throttle, "
             "basket risk = 3x cap, daily = clamp(0.4xcap,2,8). Real runs.\n\n")
    fh.write(knee_txt+"\n\n")
    fh.write(md(fdf.drop(columns=["dMed","dCap","slope"],errors="ignore"),"Frontier by DD cap (7 windows each)"))
    fh.write("\n")

# charts
if len(fdf):
    x=fdf["Cap %"]
    plt.figure(figsize=(8,5),dpi=150); plt.plot(x,fdf["Median $"],"-o",label="Median final $")
    plt.plot(x,fdf["Best $"],"-s",label="Best final $"); plt.plot(x,fdf["Worst $"],"-^",label="Worst final $")
    plt.axhline(50,ls=":",color="gray",label="Start $50"); plt.axhline(400,ls="--",color="red",label="$400")
    plt.xlabel("Approved max DD (%)"); plt.ylabel("Final balance ($), 20 days"); plt.yscale("log")
    plt.title("Max DD vs final balance (median / best / worst)"); plt.legend(fontsize=8); plt.grid(alpha=.25)
    plt.tight_layout(); plt.savefig(os.path.join(OUT,"dd_median_best.png")); plt.close()
    plt.figure(figsize=(8,5),dpi=150); plt.plot(x,fdf["Median $"],"-o",color="#2563eb")
    plt.axhline(50,ls=":",color="gray"); plt.axhline(400,ls="--",color="red")
    plt.xlabel("Approved max DD (%)"); plt.ylabel("Median final balance ($)"); plt.title("Max DD ↔ Median 20-day balance")
    plt.grid(alpha=.25); plt.tight_layout(); plt.savefig(os.path.join(OUT,"dd_median.png")); plt.close()
    plt.figure(figsize=(8,5),dpi=150); plt.plot(x,fdf["Best $"],"-s",color="#16a34a")
    plt.axhline(400,ls="--",color="red"); plt.xlabel("Approved max DD (%)"); plt.ylabel("Best final balance ($)")
    plt.title("Max DD ↔ Best 20-day balance"); plt.grid(alpha=.25); plt.tight_layout(); plt.savefig(os.path.join(OUT,"dd_best.png")); plt.close()
    if fdf["MedDailyLoss%"].notna().any():
        plt.figure(figsize=(8,5),dpi=150); plt.plot(fdf["MedDailyLoss%"],fdf["Median $"],"-o",color="#9333ea")
        plt.axhline(50,ls=":",color="gray"); plt.axhline(400,ls="--",color="red")
        plt.xlabel("Realized median max daily loss (%)"); plt.ylabel("Median final balance ($)")
        plt.title("Daily-loss ↔ return"); plt.grid(alpha=.25); plt.tight_layout(); plt.savefig(os.path.join(OUT,"daily_return.png")); plt.close()
    plt.figure(figsize=(8,5),dpi=150); plt.plot(fdf["Surv%"],fdf["Median $"],"-o",color="#0ea5e9")
    plt.axhline(50,ls=":",color="gray"); plt.xlabel("Survival rate (%)"); plt.ylabel("Median final balance ($)")
    plt.title("Survival ↔ return"); plt.grid(alpha=.25); plt.tight_layout(); plt.savefig(os.path.join(OUT,"survival_return.png")); plt.close()

print("caps:",len(fdf)); print(fdf.to_string(index=False) if len(fdf) else "no data")
print(knee_txt)
