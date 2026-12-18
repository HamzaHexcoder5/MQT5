RISK-MANAGED GRID EA - ATFR-CBG v4.00 - FINAL BUILD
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
  2. EA/*.mq5 + *.mqh -> MQL5\Experts ; Presets/*.set -> MQL5\Presets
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
