import csv, glob, json, os, statistics, re

CF = r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"

def load(prefix=None, contains=None):
    rows = []
    for p in glob.glob(os.path.join(CF, "RMG_H_SUM_*.csv")):
        name = os.path.basename(p)
        if prefix and not name.startswith("RMG_H_SUM_" + prefix):
            continue
        if contains and contains not in name:
            continue
        with open(p, newline="", encoding="utf-8", errors="ignore") as f:
            r = csv.DictReader(f)
            for row in r:
                if not row.get("tag"):
                    continue
                row["_file"] = name
                rows.append(row)
    return rows

def num(r, k, d=0.0):
    try:
        return float(r.get(k) or d)
    except Exception:
        return d

def summarize(rows):
    by = {}
    for r in rows:
        by.setdefault(r["tag"], []).append(r)
    out = []
    for tag, rs in sorted(by.items()):
        nets = [num(r, "net_pct") for r in rs]
        dds = [num(r, "dd_pct") for r in rs]
        out.append({
            "tag": tag,
            "n": len(rs),
            "net_mean": statistics.mean(nets),
            "net_median": statistics.median(nets),
            "net_best": max(nets),
            "net_worst": min(nets),
            "dd_mean": statistics.mean(dds),
            "dd_max": max(dds),
            "pf_mean": statistics.mean([num(r, "pf") for r in rs]),
            "trades_mean": statistics.mean([num(r, "trades") for r in rs]),
            "breaches": sum(int(num(r, "breaches")) for r in rs),
            "locks": sum(int(num(r, "lock_events")) for r in rs),
            "min_margin_min": min([num(r, "min_margin_level", 1e18) for r in rs] or [0]),
            "survived": all(num(r, "final_equity") > 1.0 for r in rs),
            "symbols": sorted(set(r["symbol"] for r in rs)),
        })
    return out

if __name__ == "__main__":
    import sys
    prefix = sys.argv[1] if len(sys.argv) > 1 else None
    rows = load(prefix=prefix)
    s = summarize(rows)
    print(f"{'tag':34s} {'n':>2s} {'mean%':>7s} {'med%':>7s} {'best%':>7s} {'worst%':>7s} {'ddAvg':>6s} {'ddMax':>6s} {'PF':>5s} {'trd':>5s} {'br':>3s} {'lk':>3s} {'minM':>6s}")
    for x in sorted(s, key=lambda z: -z["net_median"]):
        print(f"{x['tag']:34s} {x['n']:2d} {x['net_mean']:7.2f} {x['net_median']:7.2f} {x['net_best']:7.2f} {x['net_worst']:7.2f} {x['dd_mean']:6.2f} {x['dd_max']:6.2f} {x['pf_mean']:5.2f} {x['trades_mean']:5.0f} {x['breaches']:3d} {x['locks']:3d} {x['min_margin_min']:6.0f}")
