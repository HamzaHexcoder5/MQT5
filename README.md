# MQT5 — MetaTrader 5 Expert Advisor Research & Delivery

A complete, reproducible archive of the MetaTrader 5 (MQL5) expert-advisor work: the
**Risk-Managed Grid EA** (v2 → v4 ATFR), the **Convex Trend EA** research programme, all
supporting documentation, presets, evidence, screenshots and demo media.

> **Honest status.** These are research and delivery artifacts. No profitability is
> promised or implied. Every performance figure quoted in the reports came from real
> Strategy Tester runs or the documented Python harness — read the reports before use.
> Several documents state plainly that the `$50 → $400 in 20 days` reference is **not**
> reachable under a 5% drawdown ceiling.

---

## Repository layout

| Path | Contents |
|---|---|
| `ea/` | Risk-Managed Grid EA source (`RiskManagedGridEA.mq5`, `RMG_Math.mqh`) + compiled `.ex5` |
| `presets/` | `.set` input presets — strict / balanced / aggressive, ATFR variants, `profiles.json` |
| `docs/` | 43 reports: scope & compliance, architecture, input reference, user guides, backtest / OOS / walk-forward reports, research, client summaries (EN + Roman Urdu) |
| `tests/` | Unit-test sources (`RMG_Tests.mq5`), integration specs and 600+ generated tester `.ini` configurations |
| `tools/` | Data-audit / export / symbol-creation scripts, UI automation helpers, packaging utilities |
| `research/convex/` | Convex Trend EA (source, presets, docs, Python research harness, raw window results) |
| `evidence/` | Unit results, tester statistics, sweeps, walk-forward results, charts, screenshots, logs |
| `mt5/` | MT5-side deployment artifacts: compiled experts & scripts, chart template, tester profile, terminal logs |
| `delivery/` | Ready-to-ship packages — `v2-full`, `v4-final`, `h`, plus the original ZIP deliverables |
| `media/` | Demo videos and the video/asset build inputs (segments, stills, narration) |

## Highlights

- **Risk-Managed Grid EA v4.00 (ATFR-CBG)** — grid EA with an engine-enforced risk layer:
  peak-equity drawdown close-all + lock, daily-loss close, 200% margin floor, spread and
  session filters, lot/position/basket caps, emergency flatten, re-entry cooldown,
  drawdown throttle and an absolute min-equity kill switch.
- **Validation** — 63 real Strategy Tester runs (3 presets × 3 pairs × 7 windows,
  2024–2026), 109/109 unit tests, 10/10 integration checks, 0 compile errors/warnings.
- **Convex Trend EA** — separate XAUUSD research programme. Verdict in
  `research/convex/README.txt`: 0 of 306 independent windows and 0 of 15,000 Monte Carlo
  runs reached the target. Published as a reproducible negative result.

## Quick start (MT5)

1. In MetaTrader 5: **File → Open Data Folder**.
2. Copy `ea/*.mq5` and `ea/*.mqh` into `MQL5\Experts`; copy `presets/*.set` into `MQL5\Presets`.
3. Compile with **F7** in MetaEditor, or use the supplied `.ex5`.
4. Enable **Algo Trading** (terminal toolbar *and* the EA's Common tab).
5. Attach the EA to a chart, then **Inputs → Load** and pick a preset.
6. Confirm the on-chart dashboard and the `Init` lines in the Experts log.

Start with `docs/38_USER_GUIDE_ATFR.md` and `docs/35_FINAL_BACKTEST_REPORT.md`.

## Documentation entry points

| Question | Read |
|---|---|
| What was agreed and what is in scope? | `docs/00_SCOPE_AND_COMPLIANCE.md` |
| How does the EA work internally? | `docs/34_ARCHITECTURE_ATFR.md` |
| What does every input do? | `docs/02_INPUT_REFERENCE.md` |
| How do I install and run it? | `docs/38_USER_GUIDE_ATFR.md` |
| What did the backtests show? | `docs/35_FINAL_BACKTEST_REPORT.md` |
| Out-of-sample / walk-forward? | `docs/36_OOS_WALKFORWARD_REPORT.md` |
| Which preset should I choose? | `docs/37_FINAL_SELECTION_AND_COMPARISON.md` |
| Full report index | `docs/17_H_REPORT_INDEX.md` |

## Reproducing the evidence

Python 3 is required for the analysis scripts (`evidence/*.py`, `research/convex/**/*.py`).
The MQL5 sources compile with MetaEditor 5. Generated tester configurations live in
`tests/gen` and `tests/gen_cm`; each `.ini` is a self-contained Strategy Tester job.

## Scope and exclusions

This repository contains **project content**, not a redistributable MetaTrader 5
installation. The following were deliberately excluded:

- The MT5 terminal binaries and runtime data (`terminal64.exe`, `MetaEditor64.exe`,
  broker history `.hcc`, tick caches `.tkc`, `Bases/`, `Tester/` logs — ~3.1 GB).
  Install MT5 from your broker instead and copy in `ea/` + `presets/`.
- Bulk market-data exports that are re-derivable from a broker feed
  (`XAU_M1.csv`, 148 MB, present in two places).
- Files exceeding GitHub's 100 MB per-file limit (raw tester logs of 400–800 MB).
- Third-party software (`mt5setup.exe`) and Python bytecode caches.

## Disclaimer

Trading foreign exchange and CFDs on margin carries a high level of risk and can result
in the loss of all invested capital. Past performance, including all backtest results in
this repository, is not indicative of future results. Nothing here is financial advice.
