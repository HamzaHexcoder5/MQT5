# H4 — Return vs Drawdown frontier

Every value is from a real MetaTrader 5 Strategy Tester run listed in
`evidence/h/master_summary.csv`. Charts: `evidence/h/frontier_scatter.png`,
`frontier_bars.png`, `return_tiers.png`. Raw tables: `frontier_20d.csv`,
`frontier_full.csv`, `return_tiers.csv`.

## Environment and windows

- EURUSD_RMG custom series (real Yahoo 5-minute → M1), M5, 1-minute OHLC, leverage 1:500.
- **20-day window:** 2026.09.15 → 2026.10.05 (EURUSD **−2.87%**).
- **Full window:** 2026.09.14 → 2026.12.04, 81 days (EURUSD **−6.53%**).
- Account sizes: $50 standard, $50 cent (5,000 units), $200, $1,000, $10,000.
- Presets: Conservative, Balanced, Aggressive, Growth* (above-checklist, ack on).
- Every run was executed with the tester's persisted input set reset, so each row uses
  exactly its intended inputs (no carry-over between runs).

The whole window is a downtrend — hostile to a symmetric grid. Numbers are a pessimistic
snapshot presented as measured, not a forecast.

## 20-day window (the client's target horizon)

| Account | Preset | Net % | MaxDD % | PF | Trades | Breaches | Feasible | MaxSafeLvls | WorstCase% |
|---|---|---|---|---|---|---|---|---|---|
| $50 std | Conservative | -4.12 | 4.12 | 0.00 | 2 | 2 | no | 0 | 48.0 |
| $50 std | Balanced | -0.32 | 5.08 | 0.92 | 3 | 16 | no | 0 | 100.0 |
| $50 std | Aggressive | -1.72 | 5.45 | 0.84 | 4 | 16 | no | 0 | 315.0 |
| $50 std | Growth* | -7.44 | 10.95 | 0.60 | 6 | 1 | no | 0 | 141.0 |
| $50 cent | Conservative | -0.40 | 0.58 | 0.50 | 22 | 0 | yes | 11 | 0.48 |
| $50 cent | Balanced | -0.31 | 0.63 | 0.82 | 40 | 0 | yes | 13 | 1.0 |
| $50 cent | Aggressive | -4.17 | 4.31 | 0.40 | 63 | 2 | yes | 14 | 3.15 |
| $50 cent | Growth* | -0.70 | 1.14 | 0.74 | 73 | 0 | yes | 23 | 1.41 |
| $200 | Conservative | -2.23 | 5.07 | 0.77 | 20 | 6 | no | 1 | 12.0 |
| $200 | Balanced | -1.09 | 4.29 | 0.96 | 29 | 4 | no | 1 | 25.0 |
| $200 | Aggressive | -2.21 | 4.68 | 0.84 | 21 | 3 | no | 1 | 78.75 |
| $200 | Growth* | -4.32 | 10.30 | 0.89 | 61 | 4 | no | 2 | 35.25 |
| $1,000 | Conservative | -2.01 | 2.91 | 0.50 | 22 | 0 | yes | 4 | 2.4 |
| $1,000 | Balanced | -1.57 | 3.17 | 0.82 | 40 | 0 | yes | 5 | 5.0 |
| $1,000 | Aggressive | -5.07 | 5.26 | 0.60 | 51 | 6 | no | 4 | 15.75 |
| $1,000 | Growth* | -3.49 | 5.69 | 0.74 | 73 | 0 | yes | 8 | 7.05 |
| $10,000 | Conservative | -0.20 | 0.29 | 0.50 | 22 | 0 | yes | 17 | 0.24 |
| $10,000 | Balanced | -0.16 | 0.32 | 0.82 | 40 | 0 | yes | 20 | 0.5 |
| $10,000 | Aggressive | -2.14 | 2.97 | 0.48 | 73 | 0 | yes | 21 | 1.57 |
| $10,000 | Growth* | -0.70 | 1.14 | 0.74 | 73 | 0 | yes | 35 | 1.41 |

**No preset produced a positive 20-day return in this window.** The least-bad feasible
results are near flat (Balanced $10,000 −0.16%, $50-cent −0.31%, $1,000 −1.57%). Where
the settings do not fit the cap the EA breaches repeatedly ($50 std Balanced: 16 breaches
in 20 days; $200: 3–6).

## Full available period (81 days)

| Account | Preset | Net % | MaxDD % | PF | Trades | Breaches | Feasible | MaxSafeLvls |
|---|---|---|---|---|---|---|---|---|
| $50 std | Conservative | -4.12 | 4.12 | 0.00 | 2 | 2 | no | 0 |
| $50 std | Balanced | -0.32 | 5.08 | 0.92 | 3 | 62 | no | 0 |
| $50 std | Aggressive | -1.72 | 5.45 | 0.84 | 4 | 62 | no | 0 |
| $50 std | Growth* | -7.44 | 10.95 | 0.60 | 6 | 1 | no | 0 |
| $50 cent | Conservative | -0.69 | 1.17 | 0.79 | 106 | 0 | yes | 11 |
| **$50 cent** | **Balanced** | **+0.16** | 0.65 | 1.02 | 206 | 0 | yes | 13 |
| $50 cent | Aggressive | -4.17 | 4.31 | 0.40 | 63 | 2 | yes | 14 |
| $50 cent | Growth* | -0.13 | 1.57 | 0.99 | 348 | 0 | yes | 23 |
| $200 | Conservative | -2.23 | 5.07 | 0.77 | 20 | 52 | no | 1 |
| $200 | Balanced | -1.09 | 4.29 | 0.96 | 29 | 4 | no | 1 |
| $200 | Aggressive | -2.21 | 4.68 | 0.84 | 21 | 3 | no | 1 |
| $200 | Growth* | -8.83 | 10.82 | 0.82 | 65 | 5 | no | 2 |
| $1,000 | Conservative | -2.86 | 4.28 | 0.78 | 82 | 0 | yes | 4 |
| **$1,000** | **Balanced** | **+0.78** | 3.20 | 1.02 | 206 | 0 | yes | 5 |
| $1,000 | Aggressive | -5.07 | 5.26 | 0.60 | 51 | 52 | no | 4 |
| $1,000 | Growth* | -0.66 | 7.52 | 0.99 | 348 | 0 | yes | 8 |
| $10,000 | Conservative | -0.34 | 0.59 | 0.79 | 106 | 0 | yes | 17 |
| **$10,000** | **Balanced** | **+0.08** | 0.33 | 1.02 | 206 | 0 | yes | 20 |
| $10,000 | Aggressive | -0.40 | 3.20 | 0.97 | 347 | 0 | yes | 21 |
| $10,000 | Growth* | -0.13 | 1.57 | 0.99 | 348 | 0 | yes | 35 |

**The only positive, feasible, in-cap results are Balanced on a cent / $1,000 / $10,000
account: +0.16% / +0.78% / +0.08% over 81 days.** Same trades, different balance (H1);
the percentage scales with how much of the risk budget is used.

## Fair "any 20-day window" distribution (best feasible config)

From the real equity journal of the Balanced run over the full 81 days, every forward
20-day return:

| Account | Best 20d | Median 20d | Worst 20d | 81-day total |
|---|---|---|---|---|
| $1,000 | **+3.63%** | +0.74% | −1.77% | +0.78% |
| $50 cent | +0.71% | +0.15% | −0.36% | +0.16% |
| $10,000 | +0.36% | +0.07% | −0.18% | +0.08% |

Even the **best** 20-day window of the **best** feasible configuration is **+3.63%**
(on $1,000). The target is **+700%** (8×) — about **190× away**. The gap is not a matter
of choosing a better window.

## Return tiers — what drawdown limit would each multiple need?

A risk ladder holds the strategy fixed and raises the approved drawdown limit (allowing
more size), then measures. Run on the 20-day hostile window
(`evidence/h/return_tiers.csv`, chart `return_tiers.png`):

| Approved DD cap | risk/basket | $10,000 net (20d) | $10,000 max DD | $50-cent net (20d) | $50-cent max DD | Breaches |
|---|---|---|---|---|---|---|
| **5%** | 2% | **−0.70%** | 1.14% | −0.70% | 1.14% | 0 |
| 10% | 4% | −1.75% | 2.85% | −1.40% | 2.28% | 0 |
| 15% | 6% | −2.79% | 4.55% | −2.79% | 4.55% | 0 |
| 20% | 8% | −3.92% | 6.27% | −3.49% | 5.69% | 0 |
| 30% | 12% | −6.00% | 9.50% | −5.61% | 9.12% | 0 |
| 50% | 20% | −10.21% | 15.83% | −10.00% | 15.56% | 0 |

**Raising the drawdown limit made the result worse, in proportion.** Return and
drawdown move together and both are negative. No cap in {5% … 50%} produced a positive
20-day result, let alone 2×.

### Required drawdown for each tier (first-order scaling, from the best feasible run)

The best feasible 20-day result is **+3.63%** at ~3.2% drawdown. Because profit and
drawdown scale with bet size, reaching a tier by scaling the bet would require:

| Tier | 20-day return needed | Bet multiplier | Implied drawdown | Fits 5% cap? | Client decision |
|---|---|---|---|---|---|
| 2× | +100% | ~28× | ~**90%** | No | Not approvable (ruin-level) |
| 4× | +300% | ~83× | ~**265%** | No | Not approvable |
| 8× | +700% | ~193× | ~**615%** | No | Not approvable |

**Plain-language risk statement:** each tier needs a position size whose *normal*
drawdown exceeds the entire account. These are not "higher risk" settings; they lose the
account in an ordinary adverse move. None fits the approved 5% cap; all would require a
new, written client approval — and even then the measured data shows they do not deliver
the multiple, because the edge is too thin and flips negative in a trend.

**The only setting that stays inside 5% and stays positive is Balanced on a feasible
account: ≈ +0.16% to +0.78% over 81 days (up to ~+3.6% in the best 20-day window) —
nowhere near any tier.**
