# Test Report — v2.00 (production QA)

Environment: MetaTrader 5 build 6369, MetaEditor64, Windows 11, MetaQuotes-Demo account 116672704 (hedging), EURUSD H1.

## 1. Compilation — PASS

| Build | Result |
|---|---|
| RiskManagedGridEA.mq5 | 0 errors, 0 warnings |
| RMG_Tests.mq5 | 0 errors, 0 warnings |
| RMG_UIShot.mq5 | 0 errors, 0 warnings |
| RMG_MakeSymbol.mq5 | 0 errors, 0 warnings |
| RMG_OpenUI.mq5 | 0 errors, 0 warnings |

## 2. Unit tests — PASS 41/41

Executed in MT5; result file `Evidence/unit_results.txt` → `passed=41 failed=0 total=41`.

Coverage: drawdown/daily maths, server day key, session wrap, volume flooring and caps, basket average, point profit, capped progression, grid levels, stop/TP distance, risk sizing, spread gate, margin decision, price rounding.

## 3. Presets — PASS 54/54

Every preset contains exactly the 54 input keys of the source. Risk limits identical; only exposure differs.

## 4. Real Strategy Tester — PASS

EURUSD H1, 1-minute OHLC, 2026.01.01–2026.12.02, history quality 100%, 5,729 bars, 1,363,759 ticks.

| Metric | Value |
|---|---|
| Net profit | +316.81 (+3.17% on 10,000) |
| Profit factor | 1.17 |
| Sharpe | 3.42 |
| Max equity drawdown | 38.90 (0.38%) |
| Trades | 978 (669 W / 309 L) |
| Max positions / lots | 6 / 0.06 |
| Breaches / failed orders | 0 / 0 |

Evidence: `Evidence/tester_backtest.png`, `Evidence/tester_graph.png`, `Evidence/tester_stats.log`.

## 5. Dashboard — PASS (render)

The EA initialised and rendered its dashboard on the research chart; captured by the EA itself with `ChartScreenShot` (`Screenshots/dashboard.png`). Values are live EA/account readings. Layout engine switches full/compact/mini from live chart dimensions and rebuilds on chart changes.

Limitation: the captured chart pane selected the compact layout; the full and mini layouts are implemented but not captured in this environment.

## 6. Scope checklist

All checked items implemented and, where applicable, verified. See `Docs/00_SCOPE_AND_COMPLIANCE.md`. The 20-day demo remains blank on the signed checklist and was not run; netting and broker-rejection injection were not exercised.

## 7. Bugs fixed during this QA pass

- Dashboard default placeholder text ("label") removed.
- Verified tick/volume normalisation and strict-peak behaviour through the tester.
- Login-dialog timing at startup handled by running the EA after connection.

No fabricated result appears in this package.
