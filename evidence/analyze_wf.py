import csv, glob, os, statistics

CF = r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"
OUT = r"D:\RiskManagedGrid_v2\evidence"

rows = []
for p in glob.glob(os.path.join(CF, "RMG_H_SUM_WF_H*.csv")):
    for r in csv.DictReader(open(p, encoding="utf-8", errors="ignore")):
        t = r.get("tag", "")
        parts = t.split("_")
        if len(parts) != 4:
            continue
        try:
            net = float(r.get("net_pct") or 0)
            dd = float(r.get("dd_pct") or 0)
        except Exception:
            continue
        rows.append({"variant": parts[1], "sym": parts[2], "win": parts[3],
                     "net": net, "dd": dd, "pf": r.get("pf"), "trades": r.get("trades"),
                     "breaches": r.get("breaches")})
rows.sort(key=lambda x: (x["variant"], x["sym"], x["win"]))

with open(os.path.join(OUT, "wf_results.csv"), "w", newline="", encoding="utf-8") as fh:
    w = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
    w.writeheader()
    w.writerows(rows)

groups = {}
for r in rows:
    groups.setdefault((r["variant"], r["sym"]), {})[r["win"]] = r

lines = ["# WALK-FORWARD / OUT-OF-SAMPLE — range-mode variants", "",
         "Design: IS = 2024-01 + 2024-07; OOS = 2025-01 + 2025-07 (same rules, untouched).",
         "All runs use the STRICT 5%/2% risk configuration and the same engine; only the",
         "range-fade geometry differs (H1 = shipped, H2 = conservative, H3 = wide).", "",
         "| Variant | Symbol | IS mean % | OOS mean % | Change | IS DD max % | OOS DD max % |",
         "|---|---|---|---|---|---|---|"]
for (v, s), d in sorted(groups.items()):
    isw = [d[k]["net"] for k in ("202401", "202407") if k in d]
    osw = [d[k]["net"] for k in ("202501", "202507") if k in d]
    isd = [d[k]["dd"] for k in ("202401", "202407") if k in d]
    osd = [d[k]["dd"] for k in ("202501", "202507") if k in d]
    if not isw or not osw:
        continue
    im = statistics.mean(isw)
    om = statistics.mean(osw)
    lines.append("| {} | {} | {:+.2f} | {:+.2f} | {:+.2f} | {:.2f} | {:.2f} |".format(
        v, s, im, om, om - im, max(isd), max(osd)))
lines += ["", "## Reading", ""]
lines.append("- A positive IS and a negative OOS mean = no walk-forward support.")
lines.append("- The shipped variant (H1) is the balanced choice from the earlier calibration;")
lines.append("  this table shows whether that choice survived the next-year windows.")
lines.append("- No parameter set is adopted from OOS. If nothing survives, the correct")
lines.append("  conclusion is that the edge is not persistent, not that another filter exists.")
open(os.path.join(OUT, "wf_summary.md"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
print("\n".join(lines))
