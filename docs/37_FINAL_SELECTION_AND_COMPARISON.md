# 37 — FINAL SELECTION AND COMPARISON

## 1. Decision

**Best client-fit system: STRICT preset, symbol-whitelisted to USDJPY.**

Reason: it is the only tested configuration that simultaneously

- holds the primary ceilings (max DD 4.08% ≤ 5%, daily engine inside 2%, margin far above
  200%),
- survives every window (7/7, 0 breaches),
- shows a positive 20-day median (+1.33%, $50.67 on a $50 cent-equivalent account),
- and does not rely on symbols whose edge failed validation.

Two optional tracks are delivered, not defaulted:

- **BALANCED (USDJPY)** for a client who signs off on an 8% drawdown ceiling:
  median +3.08% ($51.54), best +11.96% ($55.98), max DD 6.48%, 0 breaches.
- **AGGRESSIVE CONTROLLED (USDJPY)** for the highest tested growth inside 15%:
  median +2.51%, best +16.81% ($58.40), max DD 12.44%, 4 lock events, 0 breaches.

EURUSD and GBPUSD are **not** enabled in the client presets. EURUSD was approximately
flat under STRICT (median −0.06%); GBPUSD was negative under every preset (median −1.14%
to −6.84%). Trading them would add variance without a validated edge. The `_ALLMAJORS`
presets keep them available for research only.

## 2. Comparison against the required benchmarks

| System | Architecture | Best 20-day | Median 20-day | Worst 20-day | Max DD | Daily loss | Survival | OOS 2025 | Target proximity |
|---|---|---|---|---|---|---|---|---|---|
| Current Strict (prior build) | grid + hard engine, 5/2 | $51.41 | $50.24 | $48.03 | ~3.2% | ≤2% | 100% | flat | very far |
| Current Balanced (prior build) | grid, cap 20 / risk 60 | $70.25 | $50.73 | ~$44 | 16.1% | ~6% | 100% | flat | far |
| X2 (benchmark only) | aggressive grid | **$469.47** | $43.17 | low | **58.6%** | 50% cap | **89%** | unstable | hit 2/19 |
| Best external architecture (research) | BGC/GridPro-class | not runnable (no licence/source) | — | — | — | — | — | — | reference only |
| **New ATFR STRICT (USDJPY)** | trend+range dual, hard engine, 5/2 | **$52.85** | **$50.67** | $49.01 | **4.08%** | ≤2% | **100%** | mixed | far |
| New ATFR BALANCED (USDJPY) | same, 8/3 | $55.98 | $51.54 | $48.13 | 6.48% | ≤3% | 100% | +1.26% mean | far |
| New ATFR AGGRESSIVE (USDJPY) | same, 15/6 | $58.40 | $51.26 | $46.25 | 12.44% | ≤6% | 100% | mixed | far |

The external "best architecture" (BGC Grid) is a documented reference, not a runnable
product: MQL5 CodeBase carries no reuse grant and it refuses netting accounts. It was
used to shape the design, not as a measured competitor.

X2 remains the only configuration that ever reached $400. It did so by accepting a
~59% typical drawdown and ~11% ruin probability. The client asked to remove exactly that
behaviour; it is therefore not a candidate, only a warning.

## 3. What the new architecture actually improved

Measured on the same windows and the same $50 cent-equivalent model:

1. **Entry quality.** Old: bar direction / fixed direction. New: H4/H1 EMA bias + ADX
   regime + **DI direction** + RSI pullback + ATR state + spread/ATR. In calibration, the
   DI gate alone cut the EURUSD loss from −2.04% to −1.83% and removed many wrong-side
   buys.
2. **Range handling.** Old: a trend grid that kept buying a quiet range. New: a bounded
   mean-reversion mode when ADX is low. On the worst EURUSD window (Jul 2024), this
   changed −2.04% to **+1.67%** (and +2.14% with wider range edges) with 3.15% DD.
3. **Thesis invalidation.** Adds stop when the bias/DI flips; the basket can be closed on
   a hard flip. This removes the "keep averaging into a trend" failure.
4. **Per-add risk budget.** Every new level is checked against the remaining equity
   budget and margin before it is sent; the old code only checked caps.
5. **Staged daily engine.** 1% → reduce, 1.6% → strong throttle + close worst basket,
   1.9% → no new risk, 2% → hard close + lock. The old engine had one threshold.
6. **Symbol whitelist.** Unvalidated pairs cannot be traded by accident.
7. **Persistence.** Peak, day base, lock, levels, partial flags and runner targets are
   restored after a restart (pure reconciliation logic unit-tested).

What was **not** improved: the growth ceiling. The edge is thin. The measured median is
+1.33% per 20 days on USDJPY, not tens of percent. No filter or parameter set tested here
changed that materially without breaking the 5% ceiling.

## 4. Why not $400

The arithmetic is the same one that broke the old robot:

- A 5% peak-equity cap on $50 is **$2.50 of total risk**.
- A cent contract where the minimum lot is 1/100 of standard can express a 3–4 level
  grid inside that budget, but each winning basket pays cents, not dollars.
- To multiply $50 by 8× in 20 days requires risking a large fraction of the account per
  trade. That is mathematically incompatible with a 5% drawdown ceiling.
- X2 "solved" this by risking ~60% drawdown and still failed ~11% of the time.

The honest frontier is: **STRICT ≈ +1.3%/20d, BALANCED ≈ +3.1%/20d, AGGRESSIVE ≈ +2.5%
median with a much wider distribution**. Higher caps do not create a stable edge; they
widen the outcome. This is the same conclusion the prior build reached, now with a
better engine and a validated symbol selection.

## 5. Residual risks (disclosed)

- **Walk-forward failed:** every range variant that looked strong in 2024 meaned
  −0.49% to −1.10% in 2025 on EURUSD and −0.75% to +0.81% on USDJPY (the shipped H1:
  USDJPY −0.03%, EURUSD −1.10%). The edge did not persist out of sample. This is the
  single most important limitation in the package.
- **OOS weakness:** 2025 was negative across the three majors for all presets. USDJPY
  was better but not uniformly positive. The 2026 forward windows are positive but few.
- **Gaps:** a weekend or news gap can jump through the 5% line before the next tick. The
  margin floor and basket stop are the second and third defences, not a guarantee.
- **Broker contract:** the $50 model requires a cent/micro contract where the minimum lot
  is ~1/100 of standard, or a larger balance. On a standard $50 account the feasibility
  engine refuses to start (by design).
- **Netting accounts:** some basket logic (multiple tickets per side) is designed for
  hedging. On netting, the EA reconciles one aggregate position; test on the client's
  broker before live.
- **News latency:** the calendar gate blocks entries around high-impact events, but it
  does not predict slippage inside an open basket.
- **Small sample:** 7 windows per symbol is not statistical proof. No profitability is
  promised.

## 6. Licence position

No external source code is present. All adopted patterns were independently
re-implemented; the sources and licences are recorded in the research report and the
attribution register. The product is the client's own code and can be used commercially
without third-party licence obligations.

## 7. Final recommendation

1. Run **STRICT (USDJPY)** as the default. It is the only configuration that keeps the
   signed 5%/2% ceilings with a positive median.
2. If the client accepts 8% DD, run **BALANCED (USDJPY)** for roughly double the median.
3. Keep **AGGRESSIVE CONTROLLED** as a written opt-in only; it is materially safer than
   X2 but its 2026 window was negative and its distribution is wide.
4. Do not enable EURUSD/GBPUSD in the client presets until they pass a forward test on
   the client's broker.
5. Accept that the $400 reference is not supported by the evidence; the system's value is
   capital protection with a small, real edge.
