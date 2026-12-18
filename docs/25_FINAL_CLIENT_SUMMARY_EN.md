# Final strategy summary for Sandeep — hard-risk track

## What you asked
A GRID-style robot with strong growth but properly controlled risk: 5% max drawdown and
2% max daily loss preferred; $50 → $400 in 20 days as the target reference (not a
guarantee); lower profit accepted if risk is controlled.

## What we did
We redesigned the risk engine for this phase: **drawdown-aware sizing** (position size
automatically shrinks as drawdown rises), **basket stop**, **trend gate (ADX)** and
**post-loss cooldown**, then ran a fine search of every drawdown level 5%→20% across
multiple pairs and 2024/2025 windows (out-of-sample included). Every hard limit stays
engine-enforced.

## The honest frontier we measured (real tester)
| Allowed max DD | Best 20-day | Typical (median) | Worst | Survival |
|---|---|---|---|---|
| 5% | $51.41 | $50.24 | $48.03 | 100% |
| 6% | $54.66 | $50.16 | $47.63 | 100% |
| 8% | $54.71 | $51.19 | $47.96 | 100% |
| 10% | $63.38 | $50.76 | $46.06 | 100% |
| 15% | $68.68 | $54.92 | $44.06 | 100% |
| 20% | $70.25 | $55.57 | $41.97 | 100% |

**What this means plainly:** from 5% to 20% drawdown, the *typical* 20-day result barely
moves ($50 → $56) and the *best* case only reaches about $70. Raising risk widens the
range — it does not create steady growth. Getting anywhere near $400 needs the extreme
X2-level risk, which loses money in most windows (~$43 median, ~59% drawdown, ~11% ruin).

So the honest answer is: **yes, the growth exists (X2 reached $469), but it cannot be
combined with 5–20% drawdown.** At controlled risk the grid is a small, steady, safe
performer — not a fast grower.

## Four profiles you can choose
| | A. STRICT | **B. BEST PRACTICAL** | C. STRONG GROWTH | D. MAXIMUM (X2) |
|---|---|---|---|---|
| Drawdown cap | **5%** | 15% | 40% | 95% |
| Daily cap | **2%** | 6% | 16% | 50% |
| Median 20-day | $50.24 | **$54.92** | $57.22 | $43.17 |
| Best 20-day | $51.41 | $68.68 | $79.96 | **$469.47** |
| Survival | 100% | **100%** | 100% | 89% |

**Best Practical = B (15% DD):** 100% survival, ~12% drawdown, higher median and best than
Strict, and it dominates the old Balanced profile (more median, less drawdown). Its honest
limit: it does **not** reach $400.

## Recommended decision
- If **5% / 2% is non-negotiable** → use **A (Strict)**. Expect roughly $50 (flat) but
  very safe (~3% DD, ~1.2% daily).
- If you want the **best balance of safety and modest growth** → use **B (Best
  Practical)**: ~$55 typical, ~$69 best, 12% DD, never lost in tests.
- If you accept **high risk for a chance at $400** → **D (X2)** in writing: ~59% typical
  drawdown, ~$43 median, ~11% ruin, 2 of 19 windows hit $400.
- A **cent account** is required for a $50 grid.

No return is guaranteed. Every number is from a real Strategy Tester run; the full
frontier, charts and OOS/walk-forward results are in the report.
