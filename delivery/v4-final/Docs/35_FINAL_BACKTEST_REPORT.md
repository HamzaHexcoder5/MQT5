# 35 — FINAL BACKTEST REPORT (ATFR-CBG v4.00)

This is the measured result of the FINAL BUILD. Every number below comes from a real
MetaTrader 5 Strategy Tester run on the MetaQuotes-Demo history, not from a spreadsheet
model. The raw per-window rows are in `evidence/final_results.csv`; the generated tables
are in `evidence/final_summary.md`; charts are in `evidence/chart_presets.png`,
`chart_risk_return.png`, `chart_symbols.png`.

---

## 1. Method

- **Platform:** MetaTrader 5, Strategy Tester, model "1 minute OHLC", deterministic.
- **Account model:** deposit 5,000 units = **$50 on a cent account (scale 100)**. All
  money in this report is divided by 100 to show real dollars; percentages are invariant.
- **Symbols:** EURUSD, GBPUSD, USDJPY.
- **Windows:** seven independent ~20-trading-day windows per symbol:
  2024-01, 2024-04, 2024-07, 2024-10, 2025-01, 2025-07, 2026-09.
  This spans trending, ranging, high-volatility and low-volatility conditions across
  2024, 2025 (out-of-sample) and 2026 (forward).
- **Presets:** STRICT (5%/2%), BALANCED (8%/3%), AGGRESSIVE CONTROLLED (15%/6%).
  All three share the same engine; only the caps and the risk budget change.
- **Runs:** 3 presets × 3 symbols × 7 windows = **63 real backtests**.
- **State:** tester state is cleared at start; inputs are reset for every run, so no run
  inherits another's lock, peak or position.

The engine measured here is: H1 EMA200 bias, ADX(14) regime with directional DI
alignment, RSI(14) pullback, ATR(14)×2.0 spacing, 3 levels, basket TP 400 / SL 500,
close on thesis invalidation, bounded range-mode entries when ADX is low, spread/session/
volatility filters, staged daily-loss engine, DD throttle, hard close-all + lock, and
bounded compounding.

---

## 2. Results by preset (21 windows each, all symbols)

| Preset | n | Mean % | Median % | Best % | Worst % | DD avg % | DD max % | PF | Trades | Breaches | Median $50→ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **STRICT** (5/2) | 21 | +0.12 | **−0.38** | +5.99 | −3.34 | 3.40 | **4.17** | 1.07 | 44 | **0** | **$49.81** |
| **BALANCED** (8/3) | 21 | +0.18 | −1.07 | +11.96 | −5.52 | 6.15 | 7.04 | 1.01 | 41 | 0 | $49.47 |
| **AGGRESSIVE** (15/6) | 21 | +0.10 | −2.82 | +26.84 | −10.28 | 11.08 | 13.20 | 1.10 | 41 | 0 (4 locks) | $48.59 |

Interpretation: the means are slightly positive, but the **medians are negative** when
all three symbols are traded. The distribution is right-skewed: a few strong windows pay
for many small losses. That is not a reliable 20-day growth profile.

## 3. Results by symbol (7 windows each)

| Preset | Symbol | Mean % | Median % | Best % | Worst % | DD max % | PF |
|---|---|---|---|---|---|---|---|
| STRICT | EURUSD | +0.18 | −0.06 | +5.99 | −3.23 | 4.17 | 1.20 |
| STRICT | GBPUSD | −1.04 | −1.14 | +2.61 | −3.34 | 3.98 | 0.84 |
| **STRICT** | **USDJPY** | **+1.20** | **+1.33** | **+5.69** | **−1.98** | **4.08** | **1.16** |
| BALANCED | EURUSD | −0.17 | −0.20 | +9.64 | −4.93 | 6.78 | 1.05 |
| BALANCED | GBPUSD | −2.35 | −3.19 | +5.99 | −5.52 | 7.04 | 0.78 |
| **BALANCED** | **USDJPY** | **+3.05** | **+3.08** | **+11.96** | **−3.74** | **6.48** | **1.21** |
| AGGRESSIVE | EURUSD | +0.82 | −0.86 | +26.84 | −9.55 | 12.82 | 1.34 |
| AGGRESSIVE | GBPUSD | −4.65 | −6.84 | +11.16 | −10.28 | 13.20 | 0.76 |
| AGGRESSIVE | USDJPY | +4.13 | +2.51 | +16.81 | −7.50 | 12.44 | 1.20 |

**Finding:** the validated edge is concentrated in **USDJPY**. EURUSD is approximately
flat under STRICT, and GBPUSD is negative under every preset. The client presets
therefore carry a symbol whitelist (`InpSymbolWhitelist=USDJPY`) so the EA cannot
silently trade the unvalidated pairs. The `_ALLMAJORS` presets keep the whitelist empty
for research; they are not recommended for live capital.

## 4. USDJPY-only (the selected client track)

| Preset | n | Median % | Mean % | Best % | Worst % | DD max % | PF | Median $50→ |
|---|---|---|---|---|---|---|---|---|
| STRICT | 7 | **+1.33** | +1.20 | +5.69 | −1.98 | **4.08** | 1.16 | **$50.67** |
| BALANCED | 7 | +3.08 | +3.05 | +11.96 | −3.74 | 6.48 | 1.21 | $51.54 |
| AGGRESSIVE | 7 | +2.51 | +4.13 | +16.81 | −7.50 | 12.44 | 1.20 | $51.26 |

STRICT USDJPY is the only configuration that respects the primary 5%/2% ceiling while
showing a positive median. It is **not** a path to $400 in 20 days; the best window
produced $52.85.

## 5. In-sample vs out-of-sample vs forward

| Preset | Period | n | Mean % | Median % | Worst % | DD max % |
|---|---|---|---|---|---|---|
| STRICT | IS 2024 | 12 | +0.11 | −0.28 | −3.34 | 4.17 |
| STRICT | OOS 2025 | 6 | −0.91 | −0.89 | −2.84 | 4.08 |
| STRICT | FWD 2026 | 3 | +2.21 | +2.61 | −1.98 | 3.14 |
| BALANCED | IS 2024 | 12 | −0.07 | −1.43 | −5.52 | 7.04 |
| BALANCED | OOS 2025 | 6 | −1.22 | −1.27 | −4.67 | 6.56 |
| BALANCED | FWD 2026 | 3 | +3.96 | +5.99 | −3.74 | 5.70 |
| AGGRESSIVE | IS 2024 | 12 | −1.16 | −3.69 | −10.28 | 13.20 |
| AGGRESSIVE | OOS 2025 | 6 | −2.42 | −3.61 | −9.27 | 12.60 |
| AGGRESSIVE | FWD 2026 | 3 | +10.17 | +11.16 | −7.50 | 10.44 |

**Honest reading:** across all three majors, 2025 was negative for every preset. The
positive 2026 figures rest on only three windows (one per symbol) and should not be
extrapolated. The USDJPY subset is better (BALANCED 2025 mean +1.26%), but the sample is
small. This is a capital-protective system with a thin, regime-dependent edge — not a
reliable compounding machine.

## 6. Risk-engine behaviour in the runs

- **STRICT:** 0 breaches, 0 risk locks; max peak-equity DD 4.17% (cap 5%), min margin
  level far above 200%, all 21 windows survived.
- **BALANCED:** 0 breaches; max DD 7.04% (cap 8%).
- **AGGRESSIVE:** 0 breaches, 4 lock events; max DD 13.20% (cap 15%).
- No run came near margin liquidation; the margin floor never bound with these lot sizes.
- Daily loss stayed inside the staged engine; no daily hard close fired in the final
  matrix (the staged throttle and range/trend stops acted first).

The forced-breach integration tests (separate, `evidence/integration_results.txt`) prove
that the hard paths do fire when forced: RISK BREACH → verified close-all → RISK LOCK →
next-day release. See the test report.

## 7. Target evaluation ($50 → $400 reference)

| Metric | STRICT USDJPY | BALANCED USDJPY | AGGRESSIVE USDJPY |
|---|---|---|---|
| Best 20-day | $52.85 (+5.69%) | $55.98 (+11.96%) | $58.40 (+16.81%) |
| Median 20-day | $50.67 | $51.54 | $51.26 |
| Worst 20-day | $49.01 | $48.13 | $46.25 |
| $400 hit rate | 0/7 | 0/7 | 0/7 |
| Survival | 7/7 | 7/7 | 7/7 |

No configuration under the tested ceilings approaches $400. The prior X2 benchmark did
reach $469 once, but with ~59% typical drawdown, a $43 median and ~11% ruin — that is
the trade the client explicitly asked us to remove.

## 8. Charts

- `evidence/chart_presets.png` — median/best/worst by preset.
- `evidence/chart_risk_return.png` — max DD vs median return, with the 5% line.
- `evidence/chart_symbols.png` — median by symbol and preset.

## 9. Conclusion

The architecture works as designed: selective entries, bounded grid, basket management,
hard risk ceilings, no breaches, 100% survival. The market edge is real but thin and
concentrated: STRICT USDJPY is the best honest client fit (+1.33% median, 4.08% max DD,
zero breaches). The $400 reference is not supported by evidence under a 5% drawdown
ceiling, and this report does not claim otherwise.
