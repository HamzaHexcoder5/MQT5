# Work Package H — Index and status

Risk-Managed Grid EA v2.10 · EURUSD · MetaTrader 5 Strategy Tester · December 2026

## Headline (all measured, hostile downtrend, 75 real runs)

- **$50 → $400 in 20 days (8×) is not reachable at a 5% drawdown limit.** Best feasible
  20-day result = **+3.63%** ($1,000 Balanced), about **190× short** of +700%.
- **Best honest result inside 5%:** Balanced = **+0.78%** on $1,000, +0.16% on a $50 cent
  account, +0.08% on $10,000, over 81 days.
- **$50 standard account cannot run** the grid inside 5% (0.01 lot = 48–100% risk per
  basket; 62 breaches, 96.9% idle). A **cent account** makes it feasible (13 levels;
  USDJPY 17).
- **More risk did not help:** a 20-day risk ladder fell from −0.70% at a 5% cap to
  −10.21% at a 50% cap.
- **No tuning helped out-of-sample:** best in-sample TP/step/level setting failed OOS;
  entry filters did not improve OOS.

## Deliverable map

| File | Contents |
|---|---|
| `docs/08_H_ROOT_CAUSE.md` (H1) | Why the old result was low, from real data |
| `docs/09_H_SMALL_ACCOUNT.md` (H2) | $50 problem, cent support, feasibility engine, suitability scan |
| `docs/10_H_GROWTH_ENGINE.md` (H3) | Sizing models, entry-filter IS/OOS, walk-forward |
| `docs/11_H_FRONTIER_AND_TIERS.md` (H4) | Frontier tables + charts + return tiers |
| `docs/12_H_GROWTH_PROFILE.md` (H5) | Growth profile (sign-off), banner, caps |
| `docs/13_H_GAP_AND_DECISIONS.md` (H6) | Gap vs target, what closed, what cannot, decisions |
| `docs/14_H_CLIENT_SUMMARY_EN.md` (H7) | Plain-language client summary (English) |
| `docs/15_H_CLIENT_SUMMARY_ROMAN_URDU.md` (H7) | Roman Urdu summary for the developer |
| `docs/16_H_ACCEPTANCE_TRACEABILITY.md` | Criterion → implementation → evidence |
| `docs/CHANGELOG_v210.md` | What changed in v2.10 |
| `src/RiskManagedGridEA.mq5`, `src/RMG_Math.mqh` | Source (compiles 0 errors / 0 warnings) |
| `presets/conservative|balanced|aggressive.set` | Client-approved 5% / 2% / 200% presets |
| `presets/growth.set` | Growth profile (12% / 4%, ack on) |
| `tools/RMG_Suitability.mq5` | Symbol suitability scanner |
| `evidence/h/master_summary.csv` | All 75 runs, every metric |
| `evidence/h/frontier_20d.csv`, `frontier_full.csv` | Frontier tables |
| `evidence/h/frontier_scatter.png`, `frontier_bars.png`, `return_tiers.png` | Charts |
| `evidence/h/return_tiers.csv` | Risk-ladder table |
| `evidence/h/Suitability.csv` | Real 5-symbol scan |
| `evidence/h/tester_journal_utf16.log` | Raw tester journal (input list per run + breach/lock proof) |

## Reproduce

1. Compile `src/RiskManagedGridEA.mq5` (MetaEditor, /include = MQL5 folder).
2. `tests/run_sweep.sh tests/all_spec.txt` drives the tester (resets persisted inputs per
   run, runs the 75-run matrix, writes one summary CSV per run to the common Files dir).
3. `python evidence/h/parse_and_chart.py` builds the tables and charts.

## Honest limitations

- Offline EURUSD series (real 5-min → M1), "1 minute OHLC" model — not real ticks.
- One symbol family, one broker-like feed, one (downtrend) window.
- Cent accounts modelled as a 100× balance on the same symbol (percentage-exact).
- The live "refuse on infeasible $50" path is enforced in code and shown in the tester as
  WARN + `INFEAS`; not exercised on a live $50 account here.
- The 20-day client demo was not run.
- No performance claim appears anywhere that is not backed by a run in `evidence/h/`.
