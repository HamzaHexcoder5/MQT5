# 38 — USER GUIDE (ATFR-CBG v4.00)

## 1. What this EA is

The Risk-Managed Grid EA v4.00 is an **Adaptive Trend-Filtered Risk-Capped Basket Grid**
for MetaTrader 5. It keeps the client's grid idea — baskets that recover and pay when
price returns — but:

- only opens a basket when trend, regime, momentum, volatility, spread, session and news
  conditions agree;
- never averages into an invalidated trend;
- caps the grid at a few levels and checks the remaining risk budget before every add;
- manages the basket (average, TP, stop, optional breakeven/partial);
- enforces hard account protection: 5% peak-equity drawdown, 2% daily loss, 200% margin,
  close-all and lock;
- refuses to trade symbols that are not on its whitelist.

It is not a martingale and not an unlimited grid.

## 2. Requirements

- MetaTrader 5 (build 3800 or newer recommended).
- A **hedging** account (netting works in a reduced form; test it).
- A **cent/micro contract** where the minimum lot is about 1/100 of a standard lot, or a
  larger balance. On a standard account with $50, 0.01 lot is too large and the EA will
  refuse by design (see the `[FEAS]` log).
- Leverage 1:500 or higher is typical for a $50 cent account.
- History for the symbol (the EA needs H1 and H4 warm-up for EMA200/ADX).
- Algo trading enabled globally and for the EA.

## 3. Installation

1. In MT5: **File → Open Data Folder**.
2. Copy `RiskManagedGridEA.mq5` and `RMG_Math.mqh` to `MQL5\Experts\`.
3. Copy the `.set` files to `MQL5\Presets\`.
4. Open the `.mq5` in MetaEditor and press **F7** (or use the supplied `.ex5`).
5. Restart the terminal or refresh the Navigator.
6. Drag the EA onto a **USDJPY** chart (H1 or M5 is fine; the EA reads H1/H4 internally).
7. In the EA dialog: **Inputs → Load** and choose:
   - `STRICT_ATFR.set` (default, recommended),
   - `BALANCED_ATFR.set` (optional, 8% DD),
   - `AGGRESSIVE_CONTROLLED_ATFR.set` (opt-in only).
8. Enable **Algo Trading**. Confirm the dashboard appears and the Experts log shows
   `Init ... risk DD<=5.00% daily<=2.00% margin>=200%`.

The `.set` files whitelist **USDJPY**. If you attach the EA to EURUSD or GBPUSD, it will
log `[SYMBOL] ... not in whitelist ... trading disabled` and stay flat. This is
intentional: those pairs did not pass validation. Use the `_ALLMAJORS` presets only for
research, never for live capital without a forward test.

## 4. The dashboard

Full panel (top-left by default):

- **ACCOUNT**: balance, equity, peak equity, floating P/L.
- **RISK**: peak drawdown vs the cap, daily loss vs the cap, margin level vs the floor,
  with two progress bars.
- **OPEN EXPOSURE**: positions, open lots vs cap, grid levels.
- **EXECUTION**: spread vs limit, session state, trading allowed, current grid step,
  direction/TP/SL mode.
- **ADAPTIVE FILTERS**: trend bias (UP/DOWN/flat), ADX regime (trend/range/mixed),
  quality score vs threshold, news state (clear/BLOCK/off), thesis (LONG/SHORT/none),
  risk used vs the throttled cap.
- **FEASIBILITY**: max safe levels, worst-case basket %, minimum balance for the
  configured levels.

Colours: green = normal, amber = caution, orange = warning, red = breach/emergency,
purple = locked. A small chart automatically uses the compact panel; a very small chart
uses the mini panel.

Buttons:
- **Reset risk lock**: two clicks. It clears the lock and re-anchors peak equity and the
  daily baseline. Use only after you understand why the lock fired and have fixed the
  cause.
- **Close EA positions**: two clicks. It closes only this EA's positions and verifies the
  result.

## 5. How entries are decided

A basket is opened only when **all** of these pass:

1. Trading enabled, symbol whitelisted, spread acceptable (points and spread/ATR).
2. Session window open (default 07:00–18:00 server time).
3. No high-impact news inside the window (when the news filter is on).
4. Risk state allows new risk and the daily stage is below the hard block.
5. One-basket rule / cooldown.
6. Direction from the higher-timeframe EMA bias (H1 EMA200 in the presets).
7. ADX regime is trending, and **+DI/−DI point the same way** as the trade.
8. RSI is in the pullback zone (≤45 for longs, ≥55 for shorts).
9. ATR is inside the allowed volatility band.
10. The combined quality score is at least the threshold (60 in the presets).

If ADX is low (range), a separate **range-fade** branch can buy near the lower edge and
sell near the upper edge, with its own target at 60% across the range and a 1.2×ATR
basket stop. If ADX is mixed, the EA waits.

## 6. How a basket is managed

- Volume-weighted average entry.
- Basket TP 400 points from the average (STRICT/BALANCED/AGGRESSIVE base).
- Basket hard stop 500 points from the average.
- Up to 3 levels, spaced ATR×2.0 (80–600 points).
- Adds require: valid thesis, regime OK, daily stage < 2, basket loss ≤ 2% equity, budget
  and margin OK, and price at least one step beyond the last entry.
- If the bias flips hard against the basket, adds stop; `CloseOnInvalidation` can close
  the basket.
- Optional breakeven, trailing and partial profit are implemented but **off** in the
  presets because they reduced measured OOS results.

## 7. The risk engine

- **Peak-equity drawdown** is measured from the all-time equity high-water mark. It is
  never reset automatically. At 50% of the cap → caution; 80% → warning (no new risk);
  100% → **hard close-all + lock**.
- **Daily loss** is measured from the server-day starting equity. Stages: 50% → risk×0.7;
  80% → risk×0.3, no adds, close worst basket; 95% → no new risk; 100% → hard close +
  lock until the next server day.
- **Margin:** a new order must project ≥ 200%×1.10; open positions at ≤200% are a breach.
- **Minimum equity:** at 40% of the initial balance the EA closes all and locks
  (`InpMinEquityPct`).
- **Profit floor** (off by default): once peak gain passes the trigger, a floor protects a
  share of the gains; falling through it closes and locks.
- **Lock release:** automatic at the next server day (default) or manual via the button.

## 8. News filter

Two sources:

- **MT5 economic calendar** (`InpNewsUseCalendar=true`): currencies are taken from the
  symbol (USD and JPY for USDJPY), importance high, before/after windows. This is the
  recommended live setting.
- **CSV fallback** (`InpNewsCSV`): a file in `Common\Files` with lines
  `YYYY.MM.DD HH:MM,USD,3`. Useful for the tester or a custom calendar.

In the Strategy Tester the calendar is not a reliable source; without a CSV, the filter
logs `loaded 0 events` and does not block. This is stated openly in the reports.

## 9. Feasibility and the $50 cent account

At init the EA logs a `[FEAS]` line:

```
[FEAS] account=... balance=... (real ...) step=... levels=... sl=...
[FEAS] worst-case basket=...% of equity (cap 5.00%); max-safe levels ...; min balance ...
```

If the configured grid cannot fit inside the cap:

- **live + REFUSE (default):** the EA refuses to start with a plain message. Fix: use a
  cent contract, reduce levels, widen the step, or increase the balance.
- **tester:** it warns and continues so you can see the measured infeasibility.

A $50 **standard** account cannot hold a 0.01-lot grid inside 5%; this is arithmetic, not
a setting. The validated model is a cent/micro contract (1/100 standard), or a larger
balance.

## 10. Backtesting

- Use "1 minute OHLC" for speed, or real ticks for the final check.
- Deposit 5000 with display scale 100 to model $50 on a cent account; read money /100.
- Load the preset, set `InpShowPanel=false`, run.
- The EA writes `RMG_H_TRADES_<tag>.csv` and `RMG_H_SUM_<tag>.csv` to `Common\Files`.
- Check: `breaches=0`, `dd_pct` under the cap, `min_margin_level` above 200,
  `risk_locks` (should be 0 in normal operation).

## 11. Troubleshooting

| Symptom | Likely cause | Action |
|---|---|---|
| `[SYMBOL] not in whitelist` | preset is USDJPY-only | attach to USDJPY or use `_ALLMAJORS` for research |
| No trades for days | ADX/DI/RSI/quality gates, session, spread or news | normal; the EA is selective |
| `[FEAS][REFUSE]` on start | settings exceed the cap on this account | cent contract, fewer levels, larger balance |
| Lots zero in the log | broker min lot > computed size | reduce levels or use a cent contract |
| EA locked (purple) | risk breach or profit floor | inspect the log; fix the cause; Reset with two clicks |
| Tester agent authorization error | local port 3000 busy (VPN/dev server) | free the port; restart the terminal |
| News never blocks in tester | calendar unavailable in tester | supply a CSV or accept entries unfiltered |

## 12. Support and limits

- Seven calendar days for defects in this scope.
- No profitability is promised. The measured results and their limitations are in the
  backtest and selection reports; read them before going live.
- Always forward-test on the client's own broker, symbol suffix and cent contract before
  risking capital.
