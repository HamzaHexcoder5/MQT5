# Risk-Managed Grid EA — FINAL delivery (Research → Integration → Validation)

MetaTrader 5 (MQL5) · v3.00 · compile 0 errors / 0 warnings · unit tests 50/50 ·
deterministic tester (inputs reset every run) · forced-breach path verified.

## Client objective
GRID-style growth with controlled risk. Preferred hard limits: **5% DD / 2% daily**;
**$50 → $400 in 20 days** as a reference (not a guarantee); lower profit accepted for
lower risk.

## What this phase added (after real external research)
Researched 7 real MT5 projects (licenses checked — see `Docs/27_EXTERNAL_RESEARCH_REPORT.md`)
and integrated, as original code:
- **Directional grid** (trades only with the EMA200 trend) — optional.
- **ADX regime gate** and **ATR spacing**.
- **Min-equity kill-switch** (absolute safety floor).
- **Basket time-invalidation** — integrated but OFF by default (it caused re-entry churn).
All existing hard controls retained (DD close-all + lock, daily-loss close, 200% margin
floor, spread/session filters, lot/position/basket caps, emergency flatten, throttle,
cooldown).

## Validated result (real, multi-window)
| DD cap | Best 20d | Median | Worst | Survival | Med daily loss |
|---|---|---|---|---|---|
| 5% | $51.41 | $50.24 | $48.03 | 100% | 1.2% |
| 10% | $63.38 | $50.76 | $46.06 | 100% | 4.5% |
| 15% | **$68.68** | **$54.92** | $44.06 | 100% | 6.9% |
| 20% | $70.25 | $55.57 | $41.97 | 100% | 9.3% |

- Directional mode at 5% did **not** beat symmetric (prelim $50.35 / $49.01).
- **$400 only with X2-level risk**: $469 best but median $43, ~59% DD, ~11% ruin, 2/19 hits.

## Best Client-Fit = **New Integrated Balanced** (`Presets/best_practical.set`)
DD 15% / daily 6% · basket risk 45% · 100% survival · median ~$55 · best ~$69 · median
DD ~12%. It dominates the old cap-20 Balanced (higher median, lower DD) and is far safer
than X2. Honest limit: it does **not** reach $400.

Choose **`strict_5pct.set`** if 5%/2% is non-negotiable (~$50 flat, very safe).
**`maximum_growth_X2.set`** is the only path to $400 (high risk, written sign-off).

## Presets (`Presets/`)
`strict_5pct`, `best_practical` (recommended), `aggressive_controlled`, `maximum_growth_X2`,
plus `conservative|balanced|aggressive|growth` (signed 5% strategies), `directional_optional`,
`target_balanced`, `conservative_controlled`, `balanced_controlled`, `target_aggressive`.

## Documents (`Docs/`)
`27_EXTERNAL_RESEARCH_REPORT.md`, `29_INTEGRATION_REPORT.md`,
`30_FINAL_SYSTEM_REPORT.md`, `31/32` client summaries (EN / Roman Urdu),
`24_FINAL_OPTIMIZATION_REPORT.md`, `21/22/23` prior risk-first stage, `18/19/20` X2 target
stage, `08…17` Work Package H.

## Evidence (`Evidence/`)
`frontier_fine.md`, `dd_median.png`, `dd_best.png`, `dd_median_best.png`,
`daily_return.png`, `survival_return.png`, `pareto.png`, `final_profiles.md`,
`master_summary.csv`, `target_all.csv`, `Suitability.csv`, `tester_evidence_final.log`.

## Reproduce
Compile `EA/RiskManagedGridEA.mq5` (`/include` = MQL5 folder); `Tests/run_sweep.sh
Tests/<spec>` (resets inputs per run); rebuild tables/charts with `Tools/parse_*.py`.

## Limitations (stated, not hidden)
1-minute OHLC tester model (not real ticks); one broker-like feed; cent modelled as 100×
balance; results are historical; no future return guaranteed. External projects were used
for architecture only (no code copied — licenses: MIT/CC BY-NC/closed/none). The $400
result depends on a favourable regime and is not repeatable by design.

`MANIFEST.txt` = SHA-256 of every file.
