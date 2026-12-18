RISK-MANAGED GRID EA — DELIVERY
Version 2.00 · MetaTrader 5 (MQL5) · December 2026
Prepared for Sandeep

CONTENTS
  EA/RiskManagedGridEA.mq5       source (54 inputs)
  EA/RMG_Math.mqh                pure calculation helpers
  EA/RiskManagedGridEA.ex5       compiled EA (built from this source)
  Presets/                       conservative · balanced · aggressive
  Docs/                          scope & compliance, architecture, input reference,
                                 user guide, backtest report, test report,
                                 UI/UX report, support plan
  Tests/                         unit-test and QA build sources
  Screenshots/dashboard.png      real EA-rendered dashboard
  Screenshots/tester_report.png  real MT5 Strategy Tester report
  Screenshots/tester_equity.png  real tester equity curve
  Evidence/                      unit results, tester statistics, compile logs
  RiskManagedGridEA_LiveDemo.mp4  64-second live platform walkthrough
  MANIFEST.txt                   SHA-256 of every file

QUICK START
  1. MT5 → File → Open Data Folder
  2. EA/*.mq5 and *.mqh → MQL5\Experts; Presets/*.set → MQL5\Presets
  3. Compile (F7) or use the .ex5
  4. Enable algorithmic trading (global + EA Common tab)
  5. Attach to your chart, Inputs → Load → choose a preset
  6. Confirm the dashboard and the Init lines in the Experts log

STATUS — HONEST
  Compile: 0 errors, 0 warnings (5 builds)
  Unit tests: 41/41
  Real MT5 Strategy Tester, EURUSD H1, Jan–Dec 2026, 1-minute OHLC,
  100% history quality: +3.17% (316.81 on 10,000), max equity drawdown 0.38%,
  profit factor 1.17, Sharpe 3.42, 978 trades, 0 breaches.
  Outstanding: a tester run on the client's own broker/account; the 20-day
  demo (blank on the signed checklist); netting accounts; broker-rejection
  injection.

  No profitability is promised. The $800-from-$50 reference is a reference,
  not a target that this risk profile can guarantee.

SUPPORT
  Seven calendar days for defects in this scope — see Docs/07_SUPPORT.md.
