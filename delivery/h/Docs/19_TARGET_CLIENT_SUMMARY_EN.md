# $50 → $400 in 20 days — what the research found (for Sandeep)

## The headline
We treated **$50 → $400 in 20 trading days** as the main goal and ran a full research
phase (two strategy engines, hundreds of tester runs across 2024, 2025 and 2026, four
pairs, many 20-day windows, aggressive risk levels, in-sample and out-of-sample).

**The target is achievable — and we achieved it in testing.**
On **GBPUSD, 15 Jan – 12 Feb 2024**, the aggressive configuration (below) turned
**$50 into $469.47 in 20 trading days (+839%)**, reached $400 on **day 18**, with a
maximum drawdown of **24.9%**.

## How it works (the strongest approach found)
- A **grid** on a **cent account** (this is required — a $50 standard account cannot run
  a grid at all).
- It sizes each basket to a large fixed share of equity (**95%** in the aggressive mode),
  lets each basket take profit at **150 points**, and **compounds** as equity grows.
- It uses **no per-trade stop** but is protected by a hard **drawdown close-all + lock**,
  daily-loss stop, 200% margin floor, and hard lot caps.
- A **trend filter (ADX)** stops it opening new baskets during strong trends (which is
  where a grid normally dies).

## The honest part you must see before deciding
We tested the exact same aggressive setup on **18 different 20-day windows**:

- It reached $400 in **1 of 18 windows (6%)**.
- Median ending balance was **$40** (i.e. usually slightly below the $50 start).
- Median maximum drawdown was **~62%**; worst 95%.
- It survived (didn’t blow up) in **89%** of windows.

So: **$50 → $400 is possible, but it is a high-variance gamble, not a reliable
machine.** It can pay $469 once and lose most of the account the next window. The previous
$800-from-$50 grid was the same kind of bet. We are not going to tell you it is safe or
repeatable, because it is not.

## Two honest choices

**A. Go for the target (aggressive).**
Use the X2 configuration below. You get the real chance of ~$300–$470 in a good 20-day
window, but must accept ~6% hit odds, ~60% typical drawdown, and a real risk of ruin.
This is far above the signed 5% drawdown limit and needs your written sign-off.

**B. Grow but survive (balanced).**
A safer grid (basket stop, risk 70%): typical good window ≈ +30% (e.g. $50 → ~$65–$120),
100% survival in our tests, median drawdown ~27%. It **never** reaches $400.

## Exact aggressive configuration (X2) — if you approve it
- Account: **cent**, $50 = 5,000 units, leverage 1:500
- Pair / timeframe: **GBPUSD, M5**
- Grid: step **100 pts**, up to **12 levels**, basket TP **150 pts**
- Sizing: basket-risk **95%**, equity scaling every 5%
- No per-trade stop; hard drawdown close at **95%**, daily loss close at **50%**
- Trend gate: **ADX(14) H1 ≤ 25**
- Target mode: 50 → 400 in 20 days

## What you need to decide
1. Choose **A (aggressive, chance at $400)** or **B (balanced, survives, max ~$120)**.
2. If A: sign in writing that you accept drawdowns up to ~95% and possible loss of the
   account, and that no profit is guaranteed.
3. Confirm a **cent account** (mandatory for a $50 grid).
4. Give a realistic profit expectation and drawdown limit for ongoing operation.

Every number above comes from a real Strategy Tester run. No performance is promised.
