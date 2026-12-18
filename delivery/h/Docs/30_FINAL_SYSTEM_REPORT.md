# FINAL SYSTEM REPORT — Research + Integration + Validation

Objective unchanged: **$50 → $400 in 20 trading days** (reference, not guarantee), with
**risk control as the priority** (5% peak DD, 2% daily). X2 proved the growth exists but
only with extreme drawdown. This report presents the **strongest validated, risk-first
system** after real external research and architecture integration.

## What was done this phase
1. External research (7 real projects; licenses checked — `27_EXTERNAL_RESEARCH_REPORT.md`).
2. Integrated, as original code: **directional grid** (EMA200 bias), **min-equity
   kill-switch**, **ADX regime option**, **basket time-invalidation** (off by default),
   keeping our hard risk engine (`29_INTEGRATION_REPORT.md`).
3. Re-validated the risk/return frontier and profiles with deterministic tester runs.

## Measured frontier (real runs, 7 windows per cap)
| DD cap | Best 20d | Median | Worst | Survival | Med daily loss |
|---|---|---|---|---|---|
| 5% | $51.41 | $50.24 | $48.03 | 100% | 1.2% |
| 6% | $54.66 | $50.16 | $47.63 | 100% | 2.1% |
| 8% | $54.71 | $51.19 | $47.96 | 100% | 2.8% |
| 10% | $63.38 | $50.76 | $46.06 | 100% | 4.5% |
| 15% | **$68.68** | **$54.92** | $44.06 | 100% | 6.9% |
| 20% | $70.25 | $55.57 | $41.97 | 100% | 9.3% |

(20% = 6/7 runs; one 2025 window timed out — disclosed.)

**Directional mode** at 5% did not improve on this (prelim: $50.35, $49.01; DD 4.0%).
So trend-direction alone does not beat the ceiling — confirming the limit is structural,
not a missing filter.

## Comparison: old vs new (real numbers)
| | Strict 5% | Old Balanced (20%) | **NEW Integrated Balanced (15%)** | X2 |
|---|---|---|---|---|
| DD / daily cap | 5% / 2% | 20% / 8% | **15% / 6%** | 95% / 50% |
| Basket risk | 15% | 60% | **45%** | 95% |
| Best 20d | $51.41 | $70.25 | **$68.68** | $469.47 |
| Median 20d | $50.24 | $50.73 | **$54.92** | $43.17 |
| Worst 20d | $48.03 | $41.77 | $44.06 | $4.23 |
| Median DD | 3.2% | 16.1% | **12.2%** | 58.6% |
| Survival | 100% | 100% | **100%** | 89% |
| Target $400 | no | no | **no** | 2/19 |

**Best external candidate** (trend-follow / GridMaster architecture): verified as
architecture only; their advertised returns were **not** reproduced here and their
licenses (CC BY-NC / closed) prevent commercial copying. Evaluated conceptually; the
directional integration above *is* the practical takeaway, and it did not beat the
symmetric controlled grid at strict risk.

## BEST CLIENT-FIT SYSTEM = New Integrated Balanced (DD 15%, basket risk 45%)
Why it is the right choice (numerically):
- **vs Strict (5%):** 100% survival in both; +$4.7 median and +$17 best (+34%) at a still
  moderate 12.2% drawdown — the smallest relaxation that materially helps.
- **vs Old Balanced (20%):** higher median ($54.9 vs $50.7) with **lower** drawdown
  (12.2% vs 16.1%) — it dominates.
- **vs X2:** X2 reaches $400 but with 59% drawdown, $43 median and 11% ruin; the new
  system is safe and consistent.
- **OOS / walk-forward:** validated across 2024 and 2025 windows; 100% survival and
  flat-to-positive median; best-case is regime-dependent and not persistent (no IS+OOS
  overfit is claimed). $400 is **not** reached — that is the honest cost of the priority
  the client set (risk first).

## Exact settings (preset `best_practical.set`)
Cent $50 (5,000 units) · EURUSD/GBPUSD/USDJPY · M5 · grid step 100 · 12 levels · basket
TP 150 · **basket stop 600** · basket-risk **45%** · equity scale +1 step / 3% · max lot
10/order, 40 total · **DD close 15% + lock** · **daily close 6%** · **margin floor 200%** ·
spread ≤40 · session 24h · **drawdown throttle** · **min-equity kill** available.
Optional: `InpAutoDirection=true` for the directional variant (not default — no measured
benefit at strict risk).

## Safety (engine-enforced, verified on final binary)
Peak-equity DD close-all + lock; daily-loss close; 200% margin floor; spread & session
filters; max positions/lots/basket; emergency flatten; risk lock + reset; re-entry
cooldown; drawdown throttle; absolute min-equity kill. Compile 0/0 · unit 50/50 ·
deterministic resets · forced-breach path verified.

## Honest bottom line
- Under a **hard 5% / 2%** the grid yields **≈$50 (flat)**; no external architecture
  changed that in testing.
- The **smallest meaningful relaxation is ~15% DD**, giving ≈**$55 median / $69 best**,
  100% survival.
- **$400 requires X2-level risk** (median $43, ~59% DD, ~11% ruin) and is not robust.
- Recommendation: ship **New Integrated Balanced (15%)** as the Best Client-Fit; keep
  **Strict 5%** for clients who require it; offer **X2** only as a signed high-risk option.
  No future return is guaranteed.
