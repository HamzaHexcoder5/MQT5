# Backtest Report — MetaTrader 5 Strategy Tester

## Run configuration (real terminal)

| Item | Value |
|---|---|
| Terminal | MetaTrader 5 build 6369 |
| Expert | RiskManagedGridEA.ex5 v2.00 |
| Symbol / period | EURUSD H1 |
| Modelling | 1 minute OHLC |
| History quality | 100% |
| Period | 2026.01.01 → 2026.12.02 (11 months) |
| Bars / ticks | 5,729 H1 bars · 1,363,759 ticks |
| Initial deposit | 10,000 USD |
| Leverage | 1:100 (terminal defaults at run time) |
| Execution | Zero latency, ideal execution |
| Spread | Real tester spread (max observed 250 points) |

Evidence: `Evidence/tester_backtest.png` (report), `Evidence/tester_graph.png` (equity curve), `Evidence/tester_stats.log` (EA `[RMG][STATS]` block from the tester journal).

## Measured result

| Metric | Value |
|---|---|
| Total net profit | **+316.81 USD (+3.17%)** |
| Gross profit / loss | 2,169.48 / −1,852.67 |
| Profit factor | **1.17** |
| Expected payoff | 0.32 |
| Recovery factor | 8.14 |
| Sharpe ratio | 3.42 |
| Balance drawdown maximal | 40.45 (0.39%) |
| Equity drawdown maximal | 38.90 (0.38%) |
| Trades | 978 (669 wins / 309 losses) |
| Long / short | 473 / 505 |
| Max simultaneous positions | 6 |
| Max total lots | 0.06 |
| Basket take-profits | 334 |
| Risk breaches | **0** |
| Failed orders | 0 |

The equity curve rises steadily; drawdown stays far below the 5% cap for the whole period.

## Interpretation

- This is a **real MT5 Strategy Tester** run on broker history, not a simulation.
- Return is modest (+3.17% in 11 months at 0.01 lots on 10,000). It is not the $800-from-$50 story and is not presented as one. The product's value is controlled risk, not aggressive return.
- Max equity drawdown of 0.38% is well inside the approved 5% cap. No breach fired, so the forced-breach path was not exercised in this run; it exists in code and is unit-tested at the decision level.
- Past results on one symbol and one year are not a forecast.

## Limitations

- 1-minute OHLC modelling, not real ticks.
- One symbol, one broker feed, one year.
- Tester deposit 10,000 / leverage 1:100 (terminal defaults); the client's account will differ.
- The 20-day demo remains blank on the signed checklist and was not run.
