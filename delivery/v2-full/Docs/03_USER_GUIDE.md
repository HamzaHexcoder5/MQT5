# User Guide — Risk-Managed Grid EA v2.00

## 1. What it is

A MetaTrader 5 grid EA whose first priority is drawdown control. It opens a first position, adds levels at a fixed or ATR distance, manages the basket, and stops all new risk — and closes everything — when the approved limits are reached.

It is not a guaranteed-profit system and not a martingale.

## 2. Installation

1. MetaTrader 5 → **File → Open Data Folder**.
2. Copy `RiskManagedGridEA.mq5` and `RMG_Math.mqh` to `MQL5\Experts`.
3. Copy the three `.set` files to `MQL5\Presets`.
4. Compile with MetaEditor (F7) or use the supplied `.ex5`.
5. Enable **Tools → Options → Experts → Allow algorithmic trading** and the **Algo Trading** button.
6. Drag the EA onto the chart; Common tab: allow algo trading; Inputs tab: **Load** a preset.
7. Confirm the dashboard appears and the Experts log shows the `Init ...` lines.

## 3. Dashboard

- Header: product name, symbol, timeframe, version, colour-coded state chip (NORMAL / CAUTION / WARNING / BREACH / EMERGENCY / LOCKED). State is written as text as well as colour.
- Account: balance, equity, peak equity, floating P/L.
- Risk: peak drawdown vs cap with a progress bar and remaining allowance; daily loss vs cap with a bar and remaining allowance; margin level vs minimum.
- Exposure: buy/sell counts, total lots vs cap, grid levels per side vs maximum.
- Execution: spread vs limit, session OPEN/CLOSED, trading Allowed/Blocked/Locked, grid step, direction, TP/SL model.
- Footer: version, config name, provisional-settings warning.

Layout adapts to chart size (full / compact / mini). The corner is selectable. The "-"/"+" button collapses or expands the panel.

Buttons:
- **Reset risk lock** — asks for a second click, then clears the lock and re-anchors peak equity and the daily baseline (explicit acknowledgement).
- **Close EA positions** — asks for a second click, then closes only positions opened by this EA (magic 731910) and verifies the result.

## 4. Risk behaviour

- 50% of a limit → CAUTION (trading continues).
- 80% → WARNING (no new entries or adds; management continues).
- 100% → breach: close all, verify, lock. If a close cannot be confirmed it retries every five seconds.
- After a drawdown breach the strict peak keeps the EA locked until equity recovers or you press Reset. This is the literal meaning of "drawdown from peak".
- Daily loss resets at the broker server day; the baseline is persisted across restarts.

## 5. Presets

| Preset | Character |
|---|---|
| conservative | 3 levels, 300-point step, one side, trend filter, break-even, 07–20 window, max 0.03 lots |
| balanced | 5 levels, 200-point step, both sides, max 0.50 lots |
| aggressive | 6 levels, 150-point step, capped progression, trailing, max 0.50 lots |

All three keep 5% drawdown, 2% daily loss, 200% margin and hard close-all active. Aggressive never disables the risk engine.

If the Strategy Tester ignores a preset, delete `MQL5\Profiles\Tester\RiskManagedGridEA.set` (MT5 rewrites it with its own last-used values), or load presets through the Inputs dialog.

## 6. Logs

`MQL5\Logs\YYYYMMDD.log` and the Experts tab. Key markers: `Init ...`, `Recovered ...`, `RISK BREACH ...`, `Hard close-all verified`, `RISK LOCK ...`, `Order opened ...`, `Order FAILED ...`, `Basket TP/SL ...`, `Entry blocked: spread/session`.

## 7. Backtesting

Attach to the agreed symbol/timeframe, run the Strategy Tester for at least 20 days with a realistic spread and leverage, then read the report. The EA logs a `[RMG][STATS]` block at the end of every tester run with official tester statistics.

## 8. Troubleshooting

| Symptom | Check |
|---|---|
| No trades | algo trading, session, spread limit, risk state, cooldowns, existing side |
| Order blocked: lot cap | `MaxTotalLots` or `MaxLotPerOrder` reached |
| Margin guard message | free margin or projected margin level too low |
| Panel missing | reload EA; `ShowPanel` input |
| EA refuses to start | read the validation message in the Experts log |

## 9. Limitations

- Limits are evaluated per tick; a gap can cross a level before evaluation.
- After a drawdown breach the EA stays locked until reset or recovery (strict peak).
- Netting accounts are handled by counters but were not exercised; the delivered test account is hedging.
- No news filter, remote kill switch, or multi-symbol portfolio logic.
- Performance is market-dependent; see the backtest report. No result is promised.

## 10. Support

Seven calendar days for defects in the delivered scope. Send steps, symbol/timeframe, `.set` and the log excerpt.
