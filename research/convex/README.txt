CONVEX TREND EA - RESEARCH DELIVERABLE (NOT VALIDATED FOR LIVE CAPITAL)
XAUUSD · $50 cent-contract model · December 2026

CONTENTS
  EA/            ConvexTrendEA.mq5 (3 architectures), CM_Math.mqh, compiled ex5
  Presets/       A_CONSERVATIVE / A_BALANCED / A_AGGRESSIVE (.set)
  Tests/         CM_Tests.mq5, ex5, 63/63 unit results
  Docs/          52_CONVEX_REPORT.md, tables.md, tables.json, charts
  Research/      cvx.py (continuous M1), cvx_win.py (102 independent windows),
                 report_cvx.py (tables/MC/frontier), raw WIN_*.csv / WINTRADES_*.csv
  Tools/         CM_ExportM1.mq5 (exports broker M1 data with spread)
  MANIFEST.txt   SHA-256 of every file

VERDICT (from the report)
  0 of 306 independent 20/30-day windows and 0 of 15,000 Monte Carlo runs
  reached $150, $300 or $400. Median 30-day equity was $47.4-$48.8 at every
  risk level (1-5%) and at both 5% and 10% DD caps. The $50 -> $300-400 target
  is NOT supported by the data under a 2% daily loss cap.

  The presets are reproducible research artifacts, not a live system.

HOW THE NUMBERS WERE PRODUCED
  XAUUSD M1 2019-2026 exported from MetaQuotes-Demo (2.78m bars, historical
  variable spread). Cent contract: 1 oz/lot, $0.01/point/lot, min 0.01,
  commission $0.07/lot RT, slippage 5 pts/side, swap modelled, leverage 1:500.
  The MT5 Strategy Tester was blocked by a third-party VPN service holding
  TCP port 3000; the study was run in the faithful Python harness. The MQL5
  EA compiles 0 errors / 0 warnings and passes 63/63 unit tests. A real-tick
  MT5 confirmation is outstanding.

COMPILE / RUN
  1. Copy EA/*.mq5 + *.mqh to MQL5\Experts, Presets/*.set to MQL5\Presets
  2. Compile (F7) or use the ex5; enable Algo Trading
  3. Attach to XAUUSD, load a preset. For a cent broker the contract spec is
     read at runtime; a standard 100 oz contract will size differently/refuse.
  4. Read Docs/52_CONVEX_REPORT.md before doing anything else.
