# FINAL OPTIMIZATION REPORT — hard-risk track ($50 start, 20 trading days)

This is the final engineering phase. Baseline to beat: ~$52 under a hard 5% DD / 2% daily
cap. All figures are from real, deterministic Strategy Tester runs (inputs reset every
run). Evidence: `Evidence/frontier_fine.md`, `dd_median_best.png`, `dd_median.png`,
`dd_best.png`, `daily_return.png`, `survival_return.png`.

## What was redesigned (strategy quality, not just risk %)
- **Drawdown-aware risk throttle** — size shrinks as DD approaches the cap (prevents
  runaway grid).
- **Basket stop** + **ADX regime gate** + **post-loss cooldown**.
- **Basket-risk sizing** scaled to the cap, **equity compounding**, hard lot/position caps.
- Hard engine controls stay on: 5%/2% close-all + lock on the strict track, 200% margin
  floor, spread/session filters, max positions/lots/basket, emergency flatten, lock+reset.
  Forced-breach path verified on the final binary.

## Complete DD frontier (7 real windows per cap: EURUSD 2024 W1–W3, EURUSD 2025 W1–W2,
## GBPUSD 2024 W1, USDJPY 2024 W1)

| DD cap | Best $ | Median $ | Worst $ | Avg % | Return sd | Median DD | Worst DD | Med daily loss | Survival | Hit $400 | PF |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **5%** | 51.41 | 50.24 | 48.03 | 0.2 | 2.1 | 3.2% | 4.0% | 1.2% | 100% | 0 | 1.02 |
| 6% | 54.66 | 50.16 | 47.63 | 0.8 | 4.0 | 4.4% | 4.8% | 2.1% | 100% | 0 | 1.01 |
| 7% | 53.44 | 49.62 | 48.46 | 0.3 | 3.3 | 4.7% | 5.7% | 2.4% | 100% | 0 | 0.99 |
| 8% | 54.71 | 51.19 | 47.96 | 2.9 | 4.3 | 5.6% | 6.5% | 2.8% | 100% | 0 | 1.06 |
| 9% | 56.29 | 51.03 | 47.32 | 2.9 | 6.0 | 7.2% | 8.0% | 3.5% | 100% | 0 | 1.07 |
| 10% | 63.38 | 50.76 | 46.06 | 2.6 | 11.0 | 8.2% | 8.3% | 4.5% | 100% | 0 | 1.03 |
| 12% | 57.46 | 46.95 | 45.42 | 0.7 | 9.6 | 9.8% | 10.6% | 6.2% | 100% | 0 | 0.86 |
| **15%** | **68.68** | **54.92** | 44.06 | 9.9 | 17.6 | 12.2% | 12.9% | 6.9% | 100% | 0 | 1.28 |
| 20% | 70.25 | 55.57 | 41.97 | 12.6 | 22.8 | 15.7% | 20.4% | 9.3% | 100% | 0 | 1.26 |

(20% had 6/7 runs — one 2025 window timed out; noted, not hidden.)

## The knee
The largest gain in **median** balance per extra point of allowed DD occurs at the
**15% cap** (+$7.97 median for +3 pts, slope ≈ $2.66/DDpt) — but the absolute gain is
small: median $50 → $55, best $51 → $69. Below 15% the curve is essentially flat.

**Plain fact:** under this (transparent, trend-gated, basket-stopped) grid, raising the
allowed drawdown from 5% to 20% moves the **median** from ~$50 to ~$56 and the **best
case** from ~$51 to ~$70. It does **not** produce the large growth the client wants.
That is the honest frontier — higher risk mostly widens the distribution, it does not
raise the typical outcome.

## Four client profiles

| | **A. STRICT** | **B. CONTROLLED RELAXATION (BEST PRACTICAL)** | **C. STRONG GROWTH** | **D. MAXIMUM GROWTH (X2)** |
|---|---|---|---|---|
| DD ceiling | **5%** | 15% | 40% | 95% |
| Daily ceiling | **2%** | 6% | 16% | 50% |
| Basket risk | 15% | 45% | 80% | 95% (no per-trade SL) |
| Basket stop | 200 pts | 600 pts | 1600 pts | none |
| Median 20d $ | 50.24 | **54.92** | 57.22 | 43.17 |
| Best 20d $ | 51.41 | 68.68 | 79.96 | **469.47** |
| Worst 20d $ | 48.03 | 44.06 | 35.82 | 4.23 |
| Median DD | 3.2% | 12.2% | 25.1% | 58.6% |
| Survival | 100% | **100%** | 100% | 89% |
| Hit $400 | 0 | 0 | 0 | **2 / 19** |

All four are on the cent account, M5, step 100, TP 150, 12 levels, ADX(14)≤25, drawdown
throttle, equity scaling 3%.

## BEST PRACTICAL CLIENT CONFIGURATION = Profile B (15% DD, 45% basket risk)

Why B over the alternatives (numerically):
- **vs Strict (A):** same 100% survival, median +$4.7 and best-case +$17.3 (a 34% higher
  best) for a drawdown that is still moderate (12.2%); this is the smallest relaxation
  that materially improves the result (the knee).
- **vs old Balanced (cap 20%/risk 60%):** higher median ($54.9 vs $50.7) with **lower**
  drawdown (12.2% vs 16.1%) — B dominates it.
- **vs Strong growth (C):** B gives up ~$11 of best-case upside but halves the drawdown
  (12% vs 25%) and keeps 100% survival — better risk-adjusted.
- **vs X2 (D):** X2 reaches $469 but with 59% median drawdown, median $43, and 11% ruin;
  B is safe and consistent but far smaller.

**Honest limitation of B:** it does **not** approach $400. If the client requires the
2% daily cap strictly, only **Profile A (Strict)** qualifies — and that is ~flat ($50).

## Out-of-sample / walk-forward
The frontier windows include **2024 (tune-era)** and **2025 (out-of-sample)** plus GBPUSD
and USDJPY. The median result is **flat-to-slightly-positive and consistent** (100%
survival) but the **best-case is regime-dependent** and does not persist out-of-sample.
Earlier walk-forward on TP/step/levels found **no setting positive in both IS and OOS** —
so no parameter tuning is adopted; the defaults are kept. The $400 X2 hit occurred in a
2024 window and **failed walk-forward** (2025/2026 mostly did not repeat it).

## Daily-loss & margin behaviour
- Realized median daily loss tracks the cap: 1.2% at 5% cap → 2.1% at 6% → 4.5% at 10% →
  6.9% at 15% → 9.3% at 20%. The engine's hard daily close fires before the ceiling.
- Margin usage stayed well under the 50% used-margin guard; the 200% margin-level floor is
  enforced and never breached in the controlled profiles.

## Exact settings — Best Practical (preset `best_practical.set`)
```
Cent $50 (5,000 units) · EURUSD/GBPUSD/USDJPY · M5
Grid step 100 · 12 levels · basket TP 150 · basket stop 600 · SL mode BASKET
Basket risk 45% · equity scale +1 step / 3% · max lot 10/order · max 40 total
ADX(14) H1 <= 25 gate · drawdown throttle (floor 0.10) · cooldown off
Max DD 15% (close-all + lock) · daily 6% · margin floor 200% · spread<=40 · session 24h
```

## Verdict
- The **5% hard cap yields ~$50** (flat) with DD ~3% and daily ~1.2% — safe, but not
  meaningful growth. This is a **mathematical limit of a ≤5%-risk grid**, not a missing
  filter.
- The **smallest sensible relaxation is the 15% profile (B)**: ~$55 median / ~$69 best,
  12% DD, 100% survival — the best measured balance of risk and return.
- **$400 requires X2-level risk** (median $43, 59% DD, 11% ruin) and is not robust.
- Recommendation: ship **A (Strict)** if 5%/2% is non-negotiable; otherwise **B (Best
  Practical)**. Offer **D (X2)** only as a signed, explicitly high-risk option. No future
  return is guaranteed.
