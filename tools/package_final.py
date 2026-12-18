import os, shutil, hashlib, glob

ROOT = r"D:\RiskManagedGrid_v2"
OUT = os.path.join(ROOT, "delivery_final")

FILES = {
    "EA": [
        "src/RiskManagedGridEA.mq5",
        "src/RMG_Math.mqh",
        "src/RiskManagedGridEA.ex5",
    ],
    "Presets": [
        "presets/STRICT_ATFR.set",
        "presets/BALANCED_ATFR.set",
        "presets/AGGRESSIVE_CONTROLLED_ATFR.set",
        "presets/STRICT_ATFR_ALLMAJORS.set",
        "presets/BALANCED_ATFR_ALLMAJORS.set",
        "presets/AGGRESSIVE_CONTROLLED_ATFR_ALLMAJORS.set",
        "presets/profiles.json",
    ],
    "Docs": [
        "docs/02_INPUT_REFERENCE.md",
        "docs/33_EXTERNAL_RESEARCH_FINAL.md",
        "docs/34_ARCHITECTURE_ATFR.md",
        "docs/35_FINAL_BACKTEST_REPORT.md",
        "docs/36_OOS_WALKFORWARD_REPORT.md",
        "docs/37_FINAL_SELECTION_AND_COMPARISON.md",
        "docs/38_USER_GUIDE_ATFR.md",
        "docs/39_CLIENT_SUMMARY_EN.md",
        "docs/40_CLIENT_SUMMARY_ROMAN_URDU.md",
        "docs/41_INTEGRATION_ATTRIBUTION.md",
    ],
    "Tests": [
        "tests/RMG_Tests.mq5",
        "tests/RMG_Tests.ex5",
        "tests/spec_integration.txt",
        "tests/spec_final.txt",
        "evidence/unit_results_final.txt",
        "evidence/integration_results.txt",
    ],
    "Evidence": [
        "evidence/final_results.csv",
        "evidence/final_summary.md",
        "evidence/final_summary.json",
        "evidence/chart_presets.png",
        "evidence/chart_risk_return.png",
        "evidence/chart_symbols.png",
        "evidence/wf_results.csv",
        "evidence/wf_summary.md",
        "evidence/logs/exit_sweep.log",
        "evidence/logs/exit2_sweep.log",
        "evidence/logs/range_sweep.log",
        "evidence/logs/wide_sweep.log",
        "evidence/logs/strong_sweep.log",
        "evidence/logs/strong3_sweep.log",
        "evidence/logs/final_sweep.log",
        "evidence/logs/wf_sweep.log",
        "evidence/logs/compile_v4.log",
        "evidence/logs/compile_tests.log",
    ],
    "Screenshots": [
        "evidence/screenshots/dashboard_v4.png",
    ],
}

def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()

def main():
    if os.path.isdir(OUT):
        shutil.rmtree(OUT)
    os.makedirs(OUT)
    copied = 0
    for folder, files in FILES.items():
        d = os.path.join(OUT, folder)
        os.makedirs(d, exist_ok=True)
        for rel in files:
            src = os.path.join(ROOT, rel)
            if not os.path.exists(src):
                print("MISSING", rel)
                continue
            dst = os.path.join(d, os.path.basename(rel))
            shutil.copy2(src, dst)
            copied += 1
    # raw final summaries
    raw = os.path.join(OUT, "Evidence", "raw_summaries")
    os.makedirs(raw, exist_ok=True)
    cf = r"C:\Users\Hamza\AppData\Roaming\MetaQuotes\Terminal\Common\Files"
    for name in ["STRICT_ATFR", "BALANCED_ATFR", "AGGRESSIVE_CONTROLLED_ATFR"]:
        for p in glob.glob(os.path.join(cf, f"RMG_H_SUM_{name}_*.csv")):
            shutil.copy2(p, raw)
            copied += 1
    # README
    readme = """RISK-MANAGED GRID EA - ATFR-CBG v4.00 - FINAL BUILD
MetaTrader 5 (MQL5) - December 2026

CONTENTS
  EA/            source + RMG_Math.mqh + compiled ex5
  Presets/       STRICT / BALANCED / AGGRESSIVE_CONTROLLED (USDJPY whitelist)
                 + _ALLMAJORS research twins + profiles.json
  Docs/          research, architecture, backtest, OOS/WF, selection, guide,
                 client summary (EN + Roman Urdu), input reference
  Tests/         unit-test source, integration spec, results
  Evidence/      final_results.csv, final_summary.md, charts, WF results,
                 calibration + compile logs, raw 63 summary CSVs
  Screenshots/   real EA dashboard
  MANIFEST.txt   SHA-256 of every file

QUICK START
  1. MT5 File -> Open Data Folder
  2. EA/*.mq5 + *.mqh -> MQL5\\Experts ; Presets/*.set -> MQL5\\Presets
  3. Compile (F7) or use the ex5
  4. Enable Algo Trading (global + EA)
  5. Attach to USDJPY, Inputs -> Load -> STRICT_ATFR.set
  6. Confirm the dashboard and the Init log (5% / 2% / 200%)

HONEST STATUS
  Compile 0 errors / 0 warnings; 109/109 unit tests; 10/10 integration checks.
  63 real Strategy Tester runs (3 presets x 3 pairs x 7 windows, 2024-2026).
  STRICT USDJPY: median +1.33%/20d, best +5.69%, worst -1.98%, max DD 4.08%,
  0 breaches, 100% survival. BALANCED USDJPY: median +3.08%, max DD 6.48%.
  The $50 -> $400 reference is NOT supported under a 5% DD ceiling. No
  profitability is promised. Read docs/35 and docs/37 before going live.
"""
    open(os.path.join(OUT, "README.txt"), "w", encoding="utf-8").write(readme)
    lines = []
    for dp, _, fn in os.walk(OUT):
        for f in sorted(fn):
            if f == "MANIFEST.txt":
                continue
            full = os.path.join(dp, f)
            rel = os.path.relpath(full, OUT)
            lines.append(f"{sha(full)}  {rel}")
    open(os.path.join(OUT, "MANIFEST.txt"), "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print(f"packaged {copied} files + README + MANIFEST ({len(lines)} hashes) -> {OUT}")

if __name__ == "__main__":
    main()
