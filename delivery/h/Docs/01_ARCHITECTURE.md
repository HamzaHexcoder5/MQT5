# Architecture — Risk-Managed Grid EA v2.00

## Execution pipeline

```
OnTick
 1. EvaluateRisk()        peak DD, daily loss, margin, breach -> close-all -> lock
 2. UpdateMetrics()
 3. TerminalReady gate
 4. ReconcileLevels()     counters <-> live positions
 5. ManageBasket()        basket TP / basket SL
 6. ManageProtection()    break-even / trailing
 7. TryGridAdds()
 8. TryInitialEntry()
 9. UpdateDashboard()
```

No order path bypasses `CanCreateRisk()`. The risk engine is the single writer of risk state.

## Risk state machine

NORMAL → CAUTION (50% of a limit) → WARNING (80%, no new risk) → BREACH → EMERGENCY (verified close-all) → LOCKED.

- Peak drawdown is measured from a **strict** peak (never lowered by default).
- Daily loss is measured from equity at the start of the broker server day; persisted across restarts.
- Margin: pre-trade projection plus continuous `ACCOUNT_MARGIN_LEVEL`.
- Breach actions are logged with equity, peak and position count.
- If a close is not verified, the locked state retries every 5 seconds.

## Grid engine

- Spacing fixed points or ATR (previous completed bar, no look-ahead).
- One add per side per tick when price has moved a full step from the last fill.
- Caps: levels per side, optional positions per side, lot per order, total lots, margin headroom.
- Lot modes: fixed, risk %, capped progression (factor cap). No unbounded martingale.
- Counters reconcile to live positions in hedging mode; volume-derived counters in netting mode.

## Position management

- Weighted average entry, floating P/L per side.
- Basket TP/SL in points from average entry; optional money target.
- Per-trade TP/SL with broker stop-level compliance.
- Break-even and trailing with minimum-improvement checks.

## Persistence and recovery

`RMG_<magic>_PEAK/DAYKEY/DAYBASE/LOCK/BL/SL` in terminal globals. Init reconciles with broker state; a same-day restart keeps the original daily baseline. Tester runs start from a clean state.

## Dashboard

Chart-size aware layout engine (`CHART_WIDTH_IN_PIXELS` / `CHART_HEIGHT_IN_PIXELS`):
- **full** (400x418) when the chart is ≥ 430x440 px
- **compact** (360x190) for smaller charts
- **mini** (300x120) when the chart is under 340x240 px
- corner selectable, manual collapse/expand, no object may leave the panel
- `CHARTEVENT_CHART_CHANGE` triggers a throttled rebuild
- destructive buttons use a two-click confirmation with an on-panel message

All displayed values read live account/EA state; nothing is decorative.

## Files

`src/RiskManagedGridEA.mq5` (product), `src/RMG_Math.mqh` (pure math), `tests/RMG_Tests.mq5` (41 assertions), `tools/RMG_UIShot.mq5` (QA capture build), `presets/*.set`.
