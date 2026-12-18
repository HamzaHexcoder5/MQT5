# 41 — INTEGRATION AND SOURCE ATTRIBUTION

This page is the audit trail: every component in the shipped EA, the external pattern it
was informed by, what was actually written into our source, and the licence position.

**No external source code is present in the product.** Every adopted pattern was
re-implemented from scratch in `src/RiskManagedGridEA.mq5` and `src/RMG_Math.mqh`.

| Component in v4.00 | External pattern / source | Licence of source | What we did |
|---|---|---|---|
| Quality-gated entry (bias + ADX + DI + RSI + ATR + spread) | BGC Grid EA (MQL5 CodeBase 70764) regime gate; XAUUSD trend-follow (GitHub) EMA200 + ADX | CodeBase: no reuse grant; GitHub: CC BY-NC | Re-implemented the **idea** of a hard trend/regime gate; added DI direction and a weighted score |
| Directional thesis + invalidation | Grid Scalper MA (MQL5 Market 133466) "Smart Grid" pause on adverse structure | Commercial, no source | Re-implemented as bias/DI invalidation with optional close |
| Bounded adaptive ATR spacing | GridMaster Pro (GitHub, MIT); GridPro Panel (CB 78206) ATR + per-level expansion | MIT / no grant | Re-implemented `ATR × multiplier` clamped to min/max |
| Per-add risk-budget check | MQL5 blog 780312 (worst-case basket arithmetic) | Article | Implemented our own `RMG_AddRiskMoney` + `RMG_RiskBudgetOK` |
| Basket hard stop (% of equity) | Basket Guard (CB 79773) | No grant | Implemented as points-from-average with a %-of-equity loss cap for adds |
| Basket TP (points/money) | GridPro Panel (CB 78206) | No grant | Kept our own implementation; added a dynamic per-side target slot |
| Breakeven / trailing / partial | Multi-TP Manager (CB 78821) | Author grants reuse | Re-implemented R-multiple partial, basket BE and basket trailing; **off** in presets because measured results worsened |
| Range-regime mean reversion | Range Master Grid (MQL5 Market 168528) ADX regime switch | Commercial, no source | Original bounded range-fade: Donchian width, edge entry, mid target, ATR stop |
| Strong-trend runner | BGC cycle model + GridPro trailing basket TP | No grant | Original ADX/DI-gated wider basket target; **off** in presets (damaged range windows) |
| Staged daily-loss engine | Equity Guard (CB 80491) | No grant | Original four-stage engine (reduce → strong → block → hard close) |
| Peak-equity DD + lock | Equity Guard (CB 80491), our prior build | No grant | Kept and strengthened; peak never auto-resets |
| Minimum-equity kill | Nyao Scalper (GitHub) | Open source | Original absolute-floor close + lock |
| News filter | Calendar News Filter (CB 78177) | No grant | Original calendar + CSV loader; pure, unit-tested window function |
| Spread/session filters | GridPro Panel (CB 78206) | No grant | Our own absolute + spread/ATR checks |
| Restart persistence | BGC StateManager (CB 70764); Equity Guard (CB 80491) | No grant | Original magic-scoped global-variable state + pure reconciliation |
| Symbol whitelist | market-selection principle (brief) | — | Original CSV whitelist, enforced before trading |
| Dashboard, journal, tester instrumentation | our prior build | own | Extended with the ATFR state block and new metrics |
| Unit-test harness | our prior build | own | Extended to 109 tests |

## Licence conclusion

- MIT sources (GridMaster Pro, Sentinel): ideas only in this build; no code copied. If any
  MIT code were later copied, the MIT notice would be retained.
- CC BY-NC / "educational" / no-grant sources: ideas only; no code copied. MQL5 CodeBase
  material is treated as all-rights-reserved per the MQL5 Terms of Use.
- Commercial MQL5 Market products: documented behaviour only; no source exists and none
  was reverse-engineered.
- Result: the delivered EA is original code owned by the client, free of third-party
  licence obligations.

## Integration map (old build → v4.00)

| Old component | Action in v4.00 |
|---|---|
| Grid engine (averaging, fixed/ATR step) | Kept; spacing bounded, adds gated |
| Entry (bar direction / fixed direction) | Replaced with quality-gated directional entry |
| Basket TP/SL | Kept; dynamic per-side targets added |
| Basket BE/trailing/partial | Implemented; disabled where tests showed harm |
| Risk engine (DD/daily/margin/close-all/lock) | Kept; daily engine staged; risk-lock counter added |
| Sizing (risk %, basket risk, caps) | Kept; per-add budget and margin projection added |
| Filters (spread/session) | Kept; spread/ATR, volatility band, news, symbol whitelist added |
| Dashboard | Extended with ADAPTIVE FILTERS and risk-used |
| Reporting CSVs | Extended with daily stage, min margin, quality/news blocks, invalidations, partials, risk locks |
