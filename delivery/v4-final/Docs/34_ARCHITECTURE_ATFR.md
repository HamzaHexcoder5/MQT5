# 34 — ARCHITECTURE SPECIFICATION (ATFR-CBG v4.00)

Adaptive Trend-Filtered Risk-Capped Basket Grid for MetaTrader 5.
This document is the design record for the FINAL BUILD. It maps every requirement in
the client brief to a concrete, testable mechanism in the EA.

---

## 1. Design principles

1. **Risk first.** The hard risk engine is the highest authority. No strategy rule may
   create risk that the engine has forbidden.
2. **Quality before quantity.** A basket is opened only when a combined setup passes a
   hard quality threshold. More trades is not a goal.
3. **Directional grid, not averaging.** A basket has one directional thesis. Adds are
   allowed only while that thesis is valid.
4. **Bounded exposure.** Levels, lots, basket loss, margin and remaining risk budget are
   checked before every order, not after.
5. **Basket-level exits.** TP, stop, breakeven, trailing and partials act on the basket,
   not on isolated orders.
6. **No hidden resets.** Peak-equity drawdown never self-heals. Lock state persists.
7. **Determinism and testability.** All policy arithmetic is in a pure module
   (`RMG_Math.mqh`) with unit tests; the tester resets persisted state at start.

---

## 2. System decomposition

```
                        ┌──────────────────────────────┐
                        │        ON TICK               │
                        └──────────────┬───────────────┘
                                       │
          ┌────────────────────────────┼─────────────────────────────┐
          │                            │                             │
   ┌──────▼───────┐            ┌───────▼────────┐           ┌────────▼─────────┐
   │ FILTERS      │            │ RISK ENGINE    │           │ STRATEGY ENGINE  │
   │ spread       │            │ peak-equity DD │           │ entry quality    │
   │ session      │  hard gate │ daily loss     │  authority│ directional grid │
   │ news         │───────────▶│ margin floor   │◀──state───│ adaptive spacing │
   │ volatility   │            │ profit floor   │           │ per-add gating   │
   │ regime       │            │ min-equity kill│           │ basket manager   │
   └──────┬───────┘            │ close-all+lock │           └────────┬─────────┘
          │                    └───────┬────────┘                    │
          └────────────────────────────┼─────────────────────────────┘
                                       │
                              ┌────────▼─────────┐
                              │ EXECUTION LAYER  │
                              │ normalise volume │
                              │ stops-level fix  │
                              │ retry / verify   │
                              └────────┬─────────┘
                                       │
                              ┌────────▼─────────┐
                              │ PERSISTENCE      │
                              │ peak, day, lock, │
                              │ levels, partials │
                              └──────────────────┘
```

---

## 3. Entry pipeline

An initial basket requires **all** of the following, in order:

| # | Gate | Mechanism |
|---|---|---|
| 1 | Trading enabled | terminal / account / symbol trade permissions |
| 2 | Spread acceptable | `spread ≤ InpMaxSpreadPoints` and `spread ≤ InpMaxSpreadATRRatio × ATR` |
| 3 | Session open | server-hour window `[start, end)` with overnight wrap |
| 4 | News clear | no high-impact event inside `[t-before, t+after]` |
| 5 | Risk state allows new risk | not LOCKED/BREACH/EMERGENCY/WARNING and `dailyStage < 3` |
| 6 | One basket rule | `InpOneSideAtATime` or an existing basket blocks a second thesis |
| 7 | Cooldown | minimum seconds since the last entry |
| 8 | New-bar option | at most one attempt per bar when `InpEntryMode = NEW_BAR` |
| 9 | Direction | from `InpDirection`, or from the **higher-timeframe EMA bias** when directional mode is on |
| 10 | Volatility state | ATR inside `[InpMinATRPoints, InpMaxATRPoints]` |
| 11 | Regime | ADX regime must be trending (or explicitly allowed range) |
| 12 | Quality score | `score ≥ InpQualityMinScore` |
| 13 | Feasibility | configured basket worst case fits the cap (logged at init) |

### 3.1 Quality score

A weighted, explainable score in `[0,100]`:

```
score = 100 × (wT·trend + wA·adx + wR·rsi + wV·atr + wS·spread)
              / (wT + wA + wR + wV + wS)
```

Defaults: 30 / 20 / 20 / 15 / 15. Any component that is disabled counts as satisfied
(it does not penalise). The score is displayed on the dashboard and logged when it
blocks a trade. It is a **quality gate**, not a profit guarantee.

### 3.2 Trend bias

`bias = sign(close − EMA(InpTrendEMA) on InpTrendTF)`. When directional mode is on, a
basket may only open in the bias direction, and a zero bias blocks entry. This is the
single most important defence against averaging into a persistent trend.

### 3.3 Regime

ADX on `InpRegimeTF`:

- `ADX ≥ InpADXTrendMin` → **trending** (directional grid allowed)
- `ADX ≤ InpADXRangeMax` → **ranging** (blocked unless range mode is explicitly enabled)
- otherwise **mixed** (treated as not confirmed)

### 3.4 RSI pullback

In an uptrend, longs require `RSI ≤ InpRSIBuyMax` (default 45–50); in a downtrend,
shorts require `RSI ≥ InpRSISellMin` (default 50–55). This prevents entering at the
extreme of an extended move and improves the basket's average price.

### 3.5 Directional DI alignment

ADX measures trend *strength*, not direction. A high ADX in a downtrend must not pass a
long entry. When `InpRequireDIAlign` is on (default), a long requires `+DI > −DI` and a
short requires `−DI > +DI` on the regime timeframe. The same check invalidates a thesis
for adding. This was added after the first calibration showed the EA buying into falling
H1 trends while the slower H4 bias still pointed up.

### 3.6 Bias separation and slope

Two optional, off-by-default regime filters:

- **Separation**: `|close − EMA| ≥ InpMinBiasDistATR × ATR`. In a range, price hugs the
  EMA; requiring separation refuses those conditions.
- **Slope**: `slope(EMA, InpBiasSlopeBars) × side ≥ InpMinBiasSlopeATR × ATR`. A flat EMA
  is not a trend.

Both are pure functions (`RMG_BiasFilterOK`) and unit-tested.

### 3.7 Range regime mode (dual engine)

When `InpEnableRangeMode` is on and the ADX regime is **ranging** (`ADX ≤ InpADXRangeMax`),
the EA switches from the trend grid to a bounded mean-reversion mode:

- Measure the recent range on the regime timeframe (`InpRangeLookbackBars`).
- Require a sane width: `1.5 × ATR ≤ width ≤ 10 × ATR`.
- Long when price is within `InpRangeEdgeFrac` of the lower edge; short near the upper.
- Target `InpRangeTPFrac` across the range (default 60% → past the mid).
- Basket stop `InpRangeStopATR × ATR` from the average.
- Adds are capped at `InpRangeMaxLevels`, spaced `InpRangeStepATR × ATR` further into the
  edge, and still pass the risk budget and margin checks.
- The trend-mode bias/DI/quality gates are intentionally bypassed for a range entry,
  because fading a confirmed quiet range is a different thesis; the hard risk engine,
  spread/session/news filters and feasibility checks still apply.

When ADX is mixed or trending, the range branch is inactive and the directional grid is
used. This implements the brief's "Range: controlled mean-reversion Grid may be allowed;
Trend: directional/pullback Grid only".

### 3.8 Strong-trend runner

A confirmed strong trend needs more room than a normal basket. When `ADX ≥ InpStrongADX`
(default off; presets use 28–30), the basket opened by that thesis uses the **runner**
targets `InpStrongTPPoints / InpStrongSLPoints` instead of the standard basket TP/SL.
The targets are stored per side and persisted, so a restart keeps the same plan. This
lets a genuine trend pay for the many small, tightly-stopped baskets without loosening
the standard profile.

---

## 4. Directional thesis and invalidation

Each basket carries a thesis: LONG or SHORT.

- Adds are allowed only while `bias == thesis` (when invalidation is enabled).
- If the bias flips against the basket:
  - **stop adding** immediately (always), and
  - optionally **close the basket** (`InpCloseOnInvalidation`).
- A completed grid that is still losing is protected by the basket stop, the basket
  loss cap for adds, the daily engine and the hard DD engine.

This directly removes the failure mode of the old robot: continuing to average into a
trend that has already invalidated the original idea.

---

## 5. Adaptive spacing (bounded)

```
ATR_points   = ATR(InpATRPeriod, InpATRTimeframe) / point
raw_step     = ATR_points × InpATRMultiplier
step         = clamp(raw_step, InpStepMinPoints, InpStepMaxPoints)
```

- Spacing expands in high volatility and contracts in low volatility.
- The floor prevents dangerously tight levels that accumulate exposure quickly.
- The ceiling prevents a grid so wide that it never completes.
- Recalculated every tick; a new level opens only when price has moved at least `step`
  from the last entry (best price for the side).

---

## 6. Per-add gating and risk budget

A new grid level is opened only if **all** hold:

1. Thesis valid.
2. Regime acceptable.
3. Daily stage `< 2` (strong throttle blocks adds).
4. Spread and news windows clear.
5. Basket floating loss ≤ `InpMaxBasketLossPct × equity` (when enabled).
6. Levels < `InpMaxLevelsPerSide` and positions < optional cap.
7. Total lots + next lot ≤ `InpMaxTotalLots`.
8. Projected margin level ≥ 200% × 1.10 and margin need ≤ 50% of free margin.
9. **Remaining risk budget**:

```
allowed   = equity × maxDD% / 100 × throttleFactor
worstNow  = Σ_side currentLots × (slPoints + levels×stepPoints)
worstAdd  = nextLot × (slPoints + (levels+1)×stepPoints)
require   worstNow + worstAdd ≤ allowed
```

If any check fails, **no order is sent**. This is the concrete implementation of "if the
order would exceed the risk budget, do not open it".

---

## 7. Basket management

Per side, the EA maintains:

- **Volume-weighted average entry** (`Σ price×vol / Σ vol`).
- **Basket TP** from the average, in points and/or money.
- **Basket hard stop** from the average (points) — the virtual stop is evaluated each
  tick; individual orders may also carry broker-side stops for gap protection.
- **Basket breakeven** — when profit ≥ trigger, all positions receive a stop at
  `average ± offset`.
- **Basket trailing** — after `InpBasketTrailStart`, the stop follows price at
  `InpBasketTrailDist`.
- **R-multiple partial** — at `InpBasketPartialAtR × basketSL` a percentage of the
  basket is closed; the "already paid" flag is persisted so a restart does not repeat it.
- **Time invalidation** (optional) — a losing basket older than N bars is closed.

Partial and BE are disabled in the STRICT preset if testing shows they reduce OOS
behaviour; they are enabled only when validated.

---

## 8. Hard risk engine

### 8.1 State machine

```
NORMAL ──(50% of a limit)──▶ CAUTION ──(80%)──▶ WARNING ──(100%)──▶ BREACH
  ▲                              │                 │                  │
  └──────── release ─────────────┴─────────────────┘                  ▼
                                                              close-all + LOCK
```

- **BREACH** (DD ≥ cap, daily ≥ cap, or margin ≤ floor): verified close-all, then
  **RISK LOCK**.
- **LOCKED**: every tick re-verifies that no EA position remains; nothing new opens.
- **Release**: automatic at the next server day (`AUTO_NEXT_DAY`) or manual, only after
  re-anchoring the daily baseline. The peak-equity high-water mark is **never reset**
  automatically.

### 8.2 Drawdown throttle

```
ddFactor = clamp(1 − currentDD / maxDD, InpDDThrottleFloor, 1)
```

Applied to every new lot. Near the cap, new risk tends to zero; at the cap, the engine
closes.

### 8.3 Staged daily engine

| Stage | Trigger (default 2% cap) | Action |
|---|---|---|
| 0 | < 1.0% | normal |
| 1 | ≥ 1.0% (50%) | risk × 0.70 |
| 2 | ≥ 1.6% (80%) | risk × 0.30, **no adds**, close the worst basket |
| 3 | ≥ 1.9% (95%) | **no new risk at all**; risk-reducing only |
| 4 | ≥ 2.0% | **hard close-all + lock until next server day** |

### 8.4 Margin floor

- New order must project a margin level ≥ 200% × 1.10.
- Margin need ≤ 50% of free margin.
- Open positions at margin level ≤ 200% trigger a breach.

### 8.5 Profit floor (gain protection)

```
if peak ≥ start × (1 + trigger%):
    floor = start + (peak − start) × keep%
if equity ≤ floor: close-all + lock (profit lock)
```

This prevents a strong profitable run from returning to the starting balance. Off by
default; enabled only when it improves OOS results.

### 8.6 Absolute min-equity kill

If equity ≤ `InpMinEquityPct` of the initial balance: close-all + lock. This is a final
backstop independent of percentage drawdown.

---

## 9. Filters

- **Spread**: absolute points and spread/ATR ratio; checked before every entry and add.
- **Session**: server-hour window with overnight wrap.
- **News**: high-impact events from the MT5 economic calendar and/or a CSV fallback
  (`Common\Files`, format `date,currency,importance`); before/after windows; always off
  in the tester unless a CSV is supplied (calendar is model-independent here).
- **Volatility**: min/max ATR points.

All filters are **entry gates only**; they never block protective closes.

---

## 10. Cent-account design and feasibility

The EA computes, at init and logs as `[FEAS]`:

- worst-case basket money for the configured grid,
- worst-case % of equity,
- maximum safe levels at the minimum lot,
- minimum balance for the configured levels,
- maximum step at the minimum lot.

On a **live** account, `FEASIBILITY = REFUSE` stops the EA with a plain fix message if
the settings imply more risk than the cap. In the tester it warns and continues so the
infeasibility is measured, not hidden.

Reference arithmetic ($50 standard, 0.01 lot, $1/point/lot): a 5% budget is $2.50, so
zero levels are safe at min lot. On a cent-style contract (1/100 standard), the same
grid fits. This is not a tuning problem; it is contract granularity. The deliverable
therefore states the broker requirement explicitly: **a cent/micro contract where the
minimum lot represents ~1/100 of a standard lot**, or a larger balance.

Backtests use a $5,000 unit balance as the **cent-equivalent** of $50 (scale = 100):
percentages are invariant, and money is divided by 100 for display. This is stated in
every report.

---

## 11. Controlled compounding

```
gainPct = (equity/start − 1) × 100
factor  = clamp(1 + floor(gainPct/stepPct) × increment, 1, ceiling)
```

Defaults: step 8%, increment 0.10, ceiling 1.30 (STRICT). Growth comes from a slow,
bounded risk ramp — never from a jump in exposure because the balance rose.

---

## 12. Persistence and restart recovery

Global variables (magic-scoped):

| Key | Meaning |
|---|---|
| PEAK | peak equity high-water mark |
| DAYKEY / DAYBASE | server day key and day-start equity |
| LOCK | risk lock latched |
| BL / SL | buy/sell level counters |
| PB / PS | basket partial already taken (buy/sell) |

On init: restore, reconcile level counters against actual positions (hedging and
netting), re-arm levels from volume if needed, verify the lock, and log the recovered
state. The tester clears these at start for deterministic runs; live/restart keeps them.

If the terminal restarts with an open basket, the EA re-attaches by symbol+magic,
recomputes the basket average from live positions and continues protection. Nothing is
forgotten.

---

## 13. Execution robustness

- Volume floored to broker min/step and capped by per-order and total-lot limits.
- Stops normalised to `SYMBOL_TRADE_STOPS_LEVEL`; invalid distances are widened safely.
- Order result checked against `DONE / PLACED / DONE_PARTIAL`; failed orders are counted
  and never increment the level counter.
- Close-all uses multiple attempts and verifies zero remaining positions.
- Filling mode selected per symbol.
- Locked state re-closes anything that appears while locked (broker-side slips included).

---

## 14. Duplicate-basket prevention

- A side can hold only one basket at a time (positions of that side are the basket).
- Initial entry is skipped while that side already has positions.
- `InpOneSideAtATime` prevents two opposing baskets.
- Entry and add cooldowns prevent tick-churn.
- The level counter is reconciled from live positions after restart, so a recovered
  basket cannot be double-counted.

---

## 15. Testing strategy

- **Unit tests** (`tests/RMG_Tests.mq5`): every pure function, including the new
  quality score, adaptive step bounds, daily stages, news window, risk budget, compound
  factor, profit floor and partial volume. Must be 100% pass.
- **Integration tests**: forced DD breach → verified close-all → lock → next-day
  release; daily-loss staging; max levels; spread/session/news blocks; margin stress;
  duplicate prevention; rejected-order handling.
- **Backtests**: 3 symbols × multiple 20-day windows × 2024/2025/2026, three presets.
- **OOS / walk-forward**: 2024 in-sample, 2025 out-of-sample, 2026 forward; no
  parameter set is adopted unless it survives both.
- **Determinism**: tester state is cleared each run; inputs are reset each run.

---

## 16. Requirement → implementation map

| Brief requirement | Implementation |
|---|---|
| EMA200 trend direction | `InpUseTrendBias`, `InpTrendEMA` on `InpTrendTF` |
| ADX regime filter | `InpUseADXRegime`, `InpADXTrendMin/RangeMax` |
| RSI/pullback confirmation | `InpUseRSIPullback`, `InpRSIBuyMax/SellMin` |
| ATR-aware spacing | `InpStepMode=ATR`, bounds `InpStepMin/MaxPoints` |
| Spread filter | `InpMaxSpreadPoints`, `InpUseSpreadATRRatio` |
| Session filter | `InpUseSessionFilter`, hours |
| News filter | `InpUseNewsFilter`, calendar + CSV |
| Controlled basket entry | quality gate + all hard gates |
| Limited grid levels | `InpMaxLevelsPerSide`, per-add gating |
| Basket TP | `InpTpMode=BASKET`, points/money |
| Basket hard stop | `InpSlMode=BASKET`, points |
| Breakeven / profit lock | basket BE, trailing, profit floor |
| Trend invalidation | `InpUseThesisInvalidation`, `InpCloseOnInvalidation` |
| Drawdown-aware sizing | `InpDDThrottle`, `InpDDThrottleFloor` |
| Daily-loss protection | staged daily engine |
| Margin protection | 200% floor + projection |
| Controlled compounding | `InpUseControlledCompounding` |
| Emergency flattening | breach close-all, dashboard button, min-equity kill |
| 5% DD / 2% daily / 200% margin | hard engine ceilings |
| $50 cent suitability | feasibility engine + cent model + presets |
| Three presets | STRICT / BALANCED / AGGRESSIVE CONTROLLED |
| Zero hidden resets | peak never auto-reset; lock persistent |

---

## 17. Preset philosophy

- **STRICT** — 5% DD / 2% daily / 200% margin; the client's non-negotiable track.
- **BALANCED** — the smallest relaxation that produces a material, repeatable gain in
  the measured frontier; still far inside X2-level risk.
- **AGGRESSIVE CONTROLLED** — the highest growth configuration that remains materially
  safer than X2 (bounded levels, basket stops, hard engine intact).

X2 is a **benchmark only** and is never the default.

Exact preset values and measured results are in the final backtest and selection
reports (35–40).
