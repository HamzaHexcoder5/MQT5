# Risk-adjusted target strategy — final client summary (Sandeep)

## What we did in this stage
We took the aggressive result ($50 → $469 in 20 days) as a *performance ceiling* — it
proved the growth is possible — and rebuilt the engine around your real priority:
**protect capital first, then grow.** New controls added to the trading engine:
- **Drawdown throttle**: position size shrinks automatically as drawdown rises, so the
  account cannot run away.
- **Basket stop**: a losing basket is cut.
- **Trend gate (ADX)**: no new baskets during strong trends.
- All your hard limits stay active (drawdown close-all + lock, daily-loss close, 200%
  margin floor, spread/session filters, lot/position caps).

## The honest trade-off we measured (real tester, 20 windows)
We searched the whole return-vs-drawdown space. The frontier is steep:

| Drawdown you allow | Best 20-day result found | Typical (median) | Survival |
|---|---|---|---|
| ≤5% | ~$51.76 | ~$50 | 100% |
| ≤10% | ~$87.73 | ~$57 | 100% |
| ≤15% | ~$92.30 | ~$53 | 100% |
| ≤20% | ~$118.30 | ~$53 | 100% |
| ≤40% (controlled) | ~$80 (median $57) | $57 | 100% |
| ~60–95% (X2 extreme) | **$469** | **$43** | 89% |

**Conclusion:** under strong drawdown control the strategy is safe but the growth is
small; getting near **$400 needs X2-level risk**, which usually ends near or below $50
and sometimes ruins the account. There is no free lunch here — we are not going to
pretend otherwise.

## Three profiles (all 100% survival in testing)
| | Conservative | **Balanced (recommended)** | Aggressive |
|---|---|---|---|
| Drawdown cap / daily | 5% / 2% | 20% / 8% | 40% / 16% |
| Real risk | 15% basket | 60% basket | 80% basket |
| Median 20-day $ | $50.28 | $50.73 | $57.22 |
| Best 20-day $ | $51.76 | $70.25 | $79.96 |
| Median drawdown | 2.5% | 16.1% | 25.1% |
| Survival | 100% | 100% | 100% |

## BEST PRACTICAL STRATEGY = Balanced (20% DD cap, 60% basket risk)
It is better than X2 for you because: **100% survival** (vs 89%), **~16% median
drawdown** (vs 59%), positive median and PF, and it performed consistently across 2024
and 2025 windows. Its honest limit: it does **not** reach $400 — it grows modestly
(best window ~$70). That is the price of controlling drawdown, exactly as you said you
would accept.

X2 remains available as an explicit **Maximum Growth (high-risk)** preset — it is the
only configuration that reached $400 (in 2 of 19 windows), but it is **not safe** and
requires your written sign-off.

## What you must decide
1. Confirm the **Balanced** profile as your live default (recommended), or
2. Choose **Aggressive** (more upside ~$80, ~25% drawdown) if you accept more risk, or
3. Opt into **Maximum Growth (X2)** — sign in writing that you accept ~60% typical
   drawdown and possible account loss for a ~10% chance of reaching $400.
4. Confirm a **cent account** (required for $50).
5. Give the ongoing profit/drawdown expectation you will approve.

Every figure is from a real Strategy Tester run. No return is guaranteed.
