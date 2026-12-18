# Risk-Managed Grid EA — Plain-language summary for Sandeep

## What you asked for
A grid robot that can turn **$50 into $400 in 20 days** (8×), but with the drawdown
properly controlled. You said lower profit is fine — about $400 instead of $800 — as
long as the risk is managed.

## What was built
The same grid EA, upgraded so it (1) sizes its trades to the account instead of a fixed
tiny lot, (2) refuses to run settings that cannot fit the 5% drawdown limit, (3) works
properly on small **cent accounts**, and (4) has an optional higher-risk **Growth**
profile that is off by default and needs your written sign-off. It keeps every hard
limit: 5% drawdown, 2% daily loss, 200% margin, spread and session filters, and a
verified close-all plus lock if a limit is hit.

## The real numbers (measured in MetaTrader 5's Strategy Tester)
The test period was a strong EURUSD downtrend (−6.5%), which is hard for a grid.

| Account | Result over ~11 weeks | Best single 20-day result | Drawdown |
|---|---|---|---|
| $1,000 (normal account) | **+0.78%** | +3.63% | 3.2% |
| $50 cent account | +0.16% | +0.71% | 0.7% |
| $50 normal account | **cannot run** — 0.01 lot already risks 48–100% per basket | — | — |
| $10,000 | +0.08% | +0.36% | 0.3% |

## Why $50 → $400 in 20 days is not reachable at 5% drawdown
- $50 → $400 is **+700%** in 20 days — about **+10.9% every day**, compounded.
- Our best honest 20-day result at the 5% limit is **+3.63%** (on $1,000). That is about
  **190× short** of the target.
- A grid's profit grows roughly with how much it risks. To multiply +3.63% up to +700%
  you would need roughly **190× the risk**, i.e. a drawdown limit of roughly **600%+** —
  the account would be wiped out long before.
- On **$50 standard** it is worse: the smallest trade (0.01 lot) is already too big for a
  5% limit, so the EA refuses / sits out; in testing it breached **62 times** and was
  idle **96.9%** of the time.
- Adding risk does not help in a trend: in the 20-day down-move, raising the limit from
  5% to 50% made the result **worse** (−0.7% → −10.2%), not better.
- We also tested entry filters and dozens of jump/step/level settings: **none helped
  out-of-sample** — the best in-sample setting failed out-of-sample. There is no hidden
  tuning that unlocks the target.

In plain words: **the $800-from-$50 grid made money by accepting a very large
drawdown. You cannot keep the 5% safety limit and also get that growth. The two cannot
both be true.**

## Your options (you decide)
1. **Accept a realistic target** at 5% risk — roughly +0.2% to +0.8% per 20 days on a
   properly sized account (up to ~+3.6% in the best 20-day stretch), not 8×.
2. **Use a cent account** so a $50 balance can actually run the grid safely (it then
   trades normally instead of refusing). On a cent balance a USDJPY-class symbol
   supported the most levels (17).
3. **Longer time horizon** — small, steady gains instead of 8× in 20 days.
4. **Growth profile** — higher limits (12% drawdown / 4% daily). It is *not* safe and in
   our tests it lost *more* in the downtrend; it still does not reach $400.
5. **A different strategy** if 8× in 20 days is the hard requirement — a grid with a 5%
   drawdown limit is mathematically the wrong tool.

## Decisions needed from you
- Which of the options above do you want?
- If a cent account: confirm you will open one (this makes $50 tradeable).
- If Growth profile: sign the change request in writing; it stays off until then.
- Realistic profit target and drawdown limit you will approve going forward.

No profit is promised. Every figure above is from a real tester run; the full tables and
charts are in the report.
