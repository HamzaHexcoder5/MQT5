# 39 — CLIENT SUMMARY (ENGLISH)

## What you have

A rebuilt MT5 robot — **Adaptive Trend-Filtered Risk-Capped Basket Grid (v4.00)** — that
keeps the grid growth idea from X2 but removes the uncontrolled averaging that caused the
drawdown.

The EA now:
- only enters when trend, ADX direction, RSI pullback, volatility, spread, session and news
  all agree;
- never keeps adding against an invalidated trend;
- manages each basket with an average, target, stop and hard risk budget;
- enforces **5% peak-equity drawdown, 2% daily loss and 200% minimum margin** with a
  verified close-all and lock;
- refuses to trade pairs that did not pass validation.

## What was tested

- **109 automated unit tests** — all pass.
- **10 integration checks** — forced drawdown breach, daily-loss breach, level cap,
  duplicate-basket prevention, spread block, news block, margin floor, close-all, lock and
  next-day release — all pass.
- **63 real Strategy Tester runs**: 3 presets × 3 pairs × 7 independent 20-day windows
  across 2024, 2025 and 2026.

## The measured results

Primary track — **STRICT (5% / 2%)**, on **USDJPY** (the only pair that passed):

| | Result per 20 days |
|---|---|
| Median | **+1.33%** ($50.00 → $50.67) |
| Best | +5.69% ($52.85) |
| Worst | −1.98% ($49.01) |
| Maximum drawdown | **4.08%** (cap 5%) |
| Hard breaches | **0** |
| Survival | 7 / 7 windows |

Optional — **BALANCED (8% / 3%)**, same pair: median +3.08%, best +11.96%, worst −3.74%,
max drawdown 6.48%, 0 breaches.

Optional — **AGGRESSIVE CONTROLLED (15% / 6%)**: median +2.51%, best +16.81% ($58.40),
max drawdown 12.44%, 0 breaches, 4 temporary locks.

## The honest part

**We did not reach $400.** The best tested 20-day result is $58.40, and that requires a
12.4% drawdown. Under a 5% drawdown ceiling, the arithmetic of a $50 account does not
allow an 8× return in 20 days. X2 reached $469 once, but with about 59% typical drawdown,
a $43 median and an ~11% chance of ruin — exactly the behaviour you asked us to remove.

EURUSD was approximately flat under STRICT; GBPUSD was negative. They are therefore
disabled in the client presets. You can still test them with the `_ALLMAJORS` presets.

Also disclosed: 2025 out-of-sample was negative across the three majors. A dedicated
walk-forward test (24 runs) confirmed that every parameter variant lost its 2024 edge in
2025 — the shipped USDJPY variant went from +4.70% in-sample to −0.03% out-of-sample.
The 2026 windows are positive but few. This is a capital-protective system with a small,
real but unstable edge — not a guaranteed compounder. It must be forward-tested on your
broker before any real capital.

## What to do next

1. Install `RiskManagedGridEA.ex5` and the `STRICT_ATFR.set` preset.
2. Attach it to **USDJPY** on a **cent demo account** on your own broker.
3. Confirm the dashboard shows the 5%/2%/200% ceilings, the symbol is whitelisted, and no
   `[FEAS]` refusal appears.
4. Forward-test for at least 20 trading days, then compare with the numbers above.
5. Only if you accept an 8% drawdown ceiling, try BALANCED. Treat AGGRESSIVE as a written
   opt-in.

All source code, presets, tests, reports, CSVs, charts and this summary are in the
delivery package. No profitability is promised; the numbers above are what the tester
actually produced.
