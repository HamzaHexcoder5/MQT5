# Work Package H — Acceptance traceability

Each acceptance criterion → where it is implemented → where the real evidence is.
No item is marked done without a file or run behind it.

| # | Acceptance criterion | Implementation | Evidence |
|---|---|---|---|
| 1 | Root-cause analysis uses real tester data | `docs/08_H_ROOT_CAUSE.md` | `evidence/h/master_summary.csv`; v2.00 `evidence/logs/tester_stats.log`; identical-trades table from `F_1000/5000/10000_bal_full` |
| 2 | Frontier table + chart for all account sizes and presets, all from real runs | `docs/11_H_FRONTIER_AND_TIERS.md`; 40-run matrix `tests/frontier_spec.txt` | `evidence/h/frontier_tables.md`, `frontier_20d.csv`, `frontier_full.csv`, `frontier_scatter.png`, `frontier_bars.png` (40 real runs) |
| 3 | EA refuses or warns correctly on a $50 account when settings do not fit | `ComputeFeasibility()` + `InpFeasibilityMode` in `src/RiskManagedGridEA.mq5` | `[FEAS][WARN]` lines in `evidence/h/`; $50 std runs breach 62×, idle 96.9%; H2 doc |
| 4 | Default presets still respect 5% / 2% / 200% | `presets/conservative|balanced|aggressive.set` | verified: all three = `InpMaxDrawdownPct=5.0`, `InpDailyLossPct=2.0`, `InpMinMarginLevelPct=200.0` |
| 5 | Growth profile off by default, labelled, fully capped | `InpGrowthProfileAck` gate + red banner; `presets/growth.set` | `docs/12_H_GROWTH_PROFILE.md`; growth runs show `growth=yes`, DD under its 12% cap; live refuse path when ack=false |
| 6 | Out-of-sample results next to in-sample | filters + walk-forward specs (`tests/filters_spec.txt`, `tests/wf_spec.txt`) | `evidence/h/filters_*.csv`, `evidence/h/wf_*.csv`; `docs/10_H_GROWTH_ENGINE.md` |
| 7 | Client summary states gap honestly and lists decisions | `docs/14_H_CLIENT_SUMMARY_EN.md`, `docs/13_H_GAP_AND_DECISIONS.md`, Roman Urdu `docs/15_H_CLIENT_SUMMARY_ROMAN_URDU.md` | gap table from `frontier_*.csv` + 20-day distribution |
| 8 | No performance claim without a real run | all numbers sourced from `evidence/h/master_summary.csv` | every table references its CSV |

## Build / test status

| Check | Result |
|---|---|
| EA compile | 0 errors, 0 warnings (`evidence/logs/h_compile.log`) |
| Suitability tool compile | 0 errors, 0 warnings (`evidence/logs/h_compile_suit.log`) |
| Unit tests | **50 / 50 pass** (`evidence/logs/h_unit_run` / `MQL5/Files/unit_results.txt`) |
| Real tester runs | 40 frontier + ladder + filters + walk-forward + forced-breach |

## Known limitations (stated, not hidden)

- Research data is an offline EURUSD series built from real 5-minute bars expanded to
  M1, modelled "1 minute OHLC" (not real ticks). One symbol, one broker-like feed.
- The research window is a persistent downtrend; results are pessimistic and are not a
  forecast of ranging markets.
- Cent accounts are modelled as a 100× balance on the same symbol (percentage-exact);
  no live cent broker was connected in this session.
- The live "refuse on infeasible $50" path is enforced in code and shown in the tester
  as a WARN + `INFEAS` badge; it was not exercised on a live $50 account in this session.
- The 20-day client demo was not run.
