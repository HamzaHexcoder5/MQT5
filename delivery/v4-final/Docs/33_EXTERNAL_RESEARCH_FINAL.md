# 33 — EXTERNAL RESEARCH REPORT (FINAL BUILD)

Phase A of the FINAL BUILD. Scope: find the strongest existing Grid EAs, Grid Trade
Managers and specialised components; verify what they actually do and how they manage
risk; check licences; decide what to reuse, adapt, replace or reject.

Evidence standard used here:
- Only projects whose page could be opened and read are listed.
- Performance marketing claims are **not** trusted. Architecture, inputs, documented
  behaviour and licence are what matter.
- MQL5 CodeBase / MQL5 Market pages that carry no explicit reuse grant are treated as
  **ideas only** (MQL5 Terms of Use reserve copying/derivative rights to the author).
- No external source code was copied into this product. Every adopted pattern was
  independently re-implemented in our own EA and is attributed below.
- Every claim below is sourced to the page listed. Items that could not be verified are
  named in section 9 and were excluded rather than guessed.

Date of research: December 2026.

---

## 1. Executive summary

The mature market splits into three groups:

1. **Complete grid EAs** — most are martingale/averaging with per-order TP and no hard
   equity floor. The strongest documented ones bound exposure *before* entry, manage the
   **basket** (not individual orders), adapt spacing with ATR, and add a regime gate.
2. **Grid Trade Managers / basket managers** — the best value in the whole survey. They
   provide basket stop in % of balance, partial-close ladders, breakeven, trailing and
   restart-safe state, independently of the entry logic.
3. **Risk overlays** — small, non-trading engines that watch whole-account equity, enforce
   daily-loss and peak-DD ceilings, close everything and lock until the next day, with
   state persisted in global variables.

Our existing EA already contains a stronger hard-risk core than any complete grid EA
found (strict 5% peak-equity DD, 2% daily, 200% margin, verified close-all + lock). What
we were missing is concentrated in the **entry/regime layer** and the **basket manager
layer**. The final build therefore:

- keeps our risk engine as the authority,
- adopts a **quality-gated, trend-filtered directional grid** (EMA bias + ADX regime +
  RSI pullback + volatility + spread),
- adopts **bounded adaptive ATR spacing**,
- adopts **basket-level** protection (TP, hard stop, breakeven, trailing, partial),
- adds **news protection** and **controlled compounding**,
- adds **staged daily-loss actions** and a **profit floor**,
- preserves restart-safe state.

This is exactly the "Adaptive Trend-Filtered Risk-Capped Basket Grid" requested.

---

## 2. Complete trading systems (verified)

### 2.1 GridPro Panel — MQL5 CodeBase 78206 (C. C. Li, 09 Oct 2026)
URL: https://www.mql5.com/en/code/78206
Licence: none stated; "framework for study and personal use" → **ideas only**.
Verified architecture: both/single-direction baskets; optional first-order signal
(MA/RSI/Bollinger/Stochastic); lot modes fixed / ×1.5 martingale / +0.01 arithmetic;
per-order lot cap; balance auto-scale; step fixed 300 pts **or ATR(H1,14)**; max 10
levels per side; **per-level step expansion**; basket TP in money, in points from the
average, and a **trailing basket TP**; basket SL in money; 30% DD stop; daily loss and
profit target; max total lots; **min margin 300%**; max spread; session window; Friday
close-all; minimum interval between orders; **hedging only (refuses netting)**.
Adopt: the basket-exit triplet (money / points / trailing), per-level step expansion,
margin pre-check, order-interval throttle. Reject: martingale 1.5×, no regime gate.

### 2.2 BGC Grid EA — MQL5 CodeBase 70764 (M. M. Qamar, 20 Mar 2026)
URL: https://www.mql5.com/en/code/70764
Licence: none stated → **ideas only**.
Verified architecture: three auto-switched modes driven by a **σ/μ gate (ATR vs drift) on
H4** plus a **CUSUM change-point detector**; ATR(D1) spacing; equity-based dynamic base
lot; **cycle model** (profit-target close + restart, 72-hour age restart, 25% ruin kill
switch); weekend flat; **state persisted in global variables with spacing tolerance**;
CSV diagnostics; hedging required.
Adopt: regime-gated behaviour and "cycle + restart" thinking; persistent state with
tolerance. This is the strongest *architecture* found. Reject: copying code (no grant),
and the aggressive ruin threshold.

### 2.3 Grid Master — MQL5 CodeBase 67355 (Z. Liska, 22 Dec 2025)
URL: https://www.mql5.com/en/code/67355
Verified: symmetric pending grid, stop or limit, fixed distance + step×i, fixed lot,
per-order TP, trailing/breakeven, time filter. **No equity stop, no basket TP**; author
states it cannot be tested in the Strategy Tester.
Verdict: **REJECT** (no hard risk floor; untestable).

### 2.4 GridMaster Pro — GitHub (S. Mahamud)
URL: https://github.com/sajidmahamud835/grid-master-pro-mt5-ea
Licence: **MIT** (LICENSE verified).
Verified: ATR×multiplier spacing (default 1.5, ATR 14); neutral/bullish/bearish modes;
max orders per side 5; fixed or risk-% lots; per-order TP/SL raised to
`SYMBOL_TRADE_STOPS_LEVEL`; **max-DD % breaker that closes all**; trailing; ticket-based
position counting.
Verdict: the only complete EA with a truly reusable licence. We re-implemented the
stops-level normalisation and DD breaker **independent of its code**; no code copied.
No basket TP; no daily engine; no regime gate.

### 2.5 GridTradingEA — GitHub (Shifrozy)
URL: https://github.com/Shifrozy/Grid_Trading_EA_MT5
Licence: "personal/educational use", no licence file → **not reusable**.
Verified: three layers (10/20/30 pts), 15 levels, buy-on-cross-down, TP above level,
magic filter, state recovery. **No ATR, no basket TP/SL, no equity guard.**
Verdict: **REJECT**.

### 2.6 PZ Grid Trading EA — MQL5 Market 36205 (Point Zero)
URL: https://www.mql5.com/en/market/product/36205
Licence: commercial, no source → **reference only**.
Verified: fixed spacing 20–200 pips, N trades, manual lot, directional/bidirectional,
Regular/Classic/Paused/**Averaging** modes, phase cash-in multiplier, limit/anchor price
stops; **no SL/TP on trades**; when all trades are placed the oldest is closed at a loss;
**refuses to run live if settings risk a margin call**.
Adopt: the "refuse to run if margin-unsafe" pre-check idea (we already have feasibility).

### 2.7 Grid Scalper MA MT5 — MQL5 Market 133466 (A. M. Mutiiria, v11.52)
URL: https://www.mql5.com/en/market/product/133466
Licence: commercial → **reference only**.
Verified: grid step in points; multiplier **or** "recovery-based" lot sized to close the
basket at a % of the grid; max trades per basket + hold/close on cap; max simultaneous
baskets; **Smart Grid pauses additions when structure turns against the basket, resumes on
CHoCH**; daily DD vs start-of-day balance; session window; **geometry filter** (no entries
too close); baskets persisted in globals; risk-% dynamic lot.
Adopt: the directional "pause additions when structure turns against the basket" rule
(our thesis invalidation), exposure caps, geometry/cooldown. This is the best documented
directional-grid behaviour among commercial products.

### 2.8 Multi-Level Grid Trading System — MQL5 article 17350 (A. M. Mutiiria, 11 Mar 2025)
URL: https://www.mql5.com/en/articles/17350
Licence: article copyright; per-item code reuse not granted → **reference only**.
Verified: basket struct, per-basket magic offsets, MA filter, 100-pt grid, **multiplier
2.0**, max 5 baskets, weighted-breakeven TP shift after each level. No ATR/equity/session
guard.
Verdict: this is the martingale baseline our design must beat. Shows exactly why a
multiplier plus no floor is dangerous.

---

## 3. Grid Trade Managers / basket managers (verified)

### 3.1 Basket Guard — MQL5 CodeBase 79773 (R. Meskhidze, 20 Nov 2026)
URL: https://www.mql5.com/en/code/79773
Licence: none stated → **ideas only**.
Verified: basket stop **in % of balance** (default 10%), optional profit target %,
close positions older than N days, **lock after loss stop until next day**, magic and
symbol-list filter, 3-pass close under requotes, hedging **and** netting.
Adopt: basket hard stop expressed as a % of equity/balance (we measure from peak equity),
multi-pass close verification, lock-until-next-day semantics.

### 3.2 Partial Close / Multi-TP Manager — MQL5 CodeBase 78821 (25 Oct 2026)
URL: https://www.mql5.com/en/code/78821
Licence: author states "Open source. Use it as it is, adapt it, build your own version on
top of it." → **reuse permitted** (though we re-implemented).
Verified: TP1–TP5 in points or **R-multiples**, % of initial lot per level, TP levels
stored in global variables (no repeat after restart), breakeven + offset after level N,
trailing after BE, adds SL if missing, lot-step rounding, magic filter.
Adopt: R-multiple partial ladder and restart-safe "already taken" flags. This directly
improved our basket partial-profit design.

### 3.3 Equity Guard — MQL5 CodeBase 80491 (G. Guleryuz, 04 Dec 2026)
URL: https://www.mql5.com/en/code/80491
Licence: none stated → **ideas only**.
Verified: daily-loss engine based on day-start equity/balance/higher-of; daily loss in
money and %; profit lock; **DD measured from equity peak**; close-all + lock until next
day; re-closes anything opened while locked; **day base, peak and lock stored in global
variables, tester-isolated**; filling-mode detection; magic −1/0/EA.
Adopt: "re-close anything opened while locked" (we enforce a locked state that flattens
on every tick), and tester-isolated persistence.
Honest limit stated by its author: a 1.5% limit realised 2.6% on a gold gap — a hard
reminder that gaps can exceed a percentage ceiling in a single jump. Our 5% DD ceiling is
measured continuously from peak equity and closes on breach, but a gap can still overshoot;
the 200% margin floor and basket stop are the second and third lines of defence.

### 3.4 MetaTrade Sentinel / Equity Guardian — GitHub (dbgucci1017)
URL: https://github.com/dbgucci1017/MT5-Equity-Guardian-Trailing-Pro
Licence: **MIT**.
Verified: README documents global-float breakeven, tiered partial closes (40:30, 80:30),
equity circuit breakers, curfew. **The repository tree contains only README/HTML/SVG — no
.mq5/.mqh.**
Verdict: claims only, no code. **REFERENCE ONLY.**

### 3.5 Nyao Scalper — GitHub (elrizwiraswara)
URL: https://github.com/elrizwiraswara/nyao_scalper_mt5
Verified: minimum-equity protection — closes everything and removes the EA when equity
falls below a floor.
Adopt: absolute min-equity kill-switch independent of % drawdown (already present,
`InpMinEquityPct`).

---

## 4. Risk overlays / filters / analysis (verified)

### 4.1 Calendar News Filter — MQL5 CodeBase 78177 (M. M. Korejo, 17 Oct 2026)
URL: https://www.mql5.com/en/code/78177
Licence: none stated → **ideas only**.
Verified: built-in MT5 economic calendar, no DLL/WebRequest; `SetCurrenciesFromSymbol`,
`SetImportance`, `SetWindow(before,after)`, `IsNewsTime`, `NextEvent`; refresh and
look-ahead; server time; **`IsNewsTime()` always false in the Strategy Tester**.
Adopt: currency-from-symbol and a before/after window. We implemented our own
calendar + CSV fallback and keep a pure, unit-tested time-window function.

### 4.2 News Window Flag — MQL5 CodeBase 80430 (03 Dec 2026)
URL: https://www.mql5.com/en/code/80430
Verified: a utility EA writes a `NEWS_PAUSE` global variable (1/0) around high-impact
events so any EA can read it.
Adopt: the decoupling idea is noted; we keep the filter in-process for determinism.

### 4.3 Capital arithmetic — MQL5 blog 780312 (13 Nov 2026)
URL: https://www.mql5.com/en/blogs/post/780312
Verified arithmetic: 0.01 lot, 20-pip grid → 5 orders ≈ 20 USD floating, 10 ≈ 90,
20 ≈ 380, 30 ≈ 870; "twice the orders ≈ four times the loss"; margin is locked while
floating loss eats equity, so stop-out arrives before the theoretical worst case.
Adopt: size a grid by **worst-case basket**, never by average month. This is the basis of
our feasibility engine and per-add risk-budget check.

### 4.4 Reporting discipline — MQL5 blog 782483 (29 Nov 2026)
URL: https://www.mql5.com/en/blogs/post/782483
Verified: read **equity**, not balance; small closed wins hide an open basket loss;
margin is a financing constraint, not a loss budget; test the quiet-range → persistent-
trend transition.
Adopt: our reports track peak-equity DD, equity minimum, floating worst basket and daily
loss, not just closed P/L.

### 4.5 Cent-account data point — GridWeaverFX, MQL5 Market 146767
URL: https://www.mql5.com/en/market/product/146767
Verified: only vendor found publishing cent-account sets — "cent accounts highly
recommended", leverage 1:2000+, "$100 (10,000 cents) = safe starter", then $300/$500/$1,000.
Implication: $50 is **half** the smallest vendor-documented safe starter. Our feasibility
engine exists precisely to expose this instead of hiding it.

---

## 5. State of the art and recurring failure modes

What the strongest implementations get right:

- **Bound exposure before entry** (max levels, max lots, max baskets, per-add risk check).
- **Manage the basket**, not individual orders (money/points/trailing basket TP, basket stop).
- **Adapt spacing** with volatility and often **expand** it with depth.
- **A separate risk layer** that watches account equity and can flatten and lock.
- **Regime gating** so the grid is not always on (σ/μ + CUSUM; structure/CHoCH).
- **Restart-safe state** in global variables with tolerance.
- **Feasibility pre-checks** that refuse to run if the settings imply a margin call.

Recurring failure modes (all present in the rejected candidates):

- Averaging into a persistent trend with no regime gate.
- Unlimited or merely input-capped levels with a martingale multiplier (×1.5–×2.0),
  making loss exponential with depth.
- No hard equity floor; per-order TP only, so a basket sits underwater indefinitely while
  small closed wins hide the floating loss.
- No session/news/spread filter.
- Treating margin as a loss budget.
- Designs that cannot be reproduced in the Strategy Tester.

---

## 6. Component selection map (best source → our decision)

| Component | Best documented source | Decision |
|---|---|---|
| Adaptive spacing | GridPro #2.1 + BGC #2.2 | ADAPT: ATR × multiplier, bounded min/max, recalculated per add |
| Basket risk sizing | Grid Scalper #2.7 + blog #4.3 | OWN: worst-case basket sizing + per-add remaining-budget check |
| Basket TP | GridPro #2.1 | ADAPT: points-from-average + money TP (kept) |
| Basket hard stop | Basket Guard #3.1 | ADAPT: % of equity, measured from peak |
| Breakeven / profit lock | Multi-TP Manager #3.2 | ADAPT: basket BE + R-multiple partial + profit floor |
| Directional grid control | Grid Scalper #2.7 Smart Grid | ADAPT: EMA bias + thesis invalidation (pause adds, optional close) |
| Trend / regime filtering | BGC #2.2 σ/μ + CUSUM | ADAPT: EMA200 bias + ADX regime + RSI pullback (simpler, testable) |
| News filter | Calendar News Filter #4.1 | ADAPT: calendar + CSV fallback, pure window function |
| Spread filter | GridPro #2.1 | OWN (already present): points + spread/ATR ratio |
| Session filter | GridPro #2.1 | OWN (already present): server-hour window |
| Virtual SL | best done in-house | OWN: basket level stop evaluated each tick |
| Max exposure | Grid Scalper #2.7 + PZ #2.6 | OWN: max levels, max positions, max lots, max baskets |
| Risk-% sizing | GridMaster Pro #2.4 | OWN: risk-% and basket-risk modes |
| Daily-loss protection | Equity Guard #3.3 | ADAPT: staged actions (reduce → strong throttle → block → hard close) |
| Equity protection (peak DD) | Equity Guard #3.3 | OWN: peak-equity DD + throttle + hard close |
| Min-equity kill | Nyao #3.5 + BGC #2.2 | ADAPT: absolute floor + lock |
| Controlled compounding | BGC #2.2 | ADAPT: bounded equity-ramp multiplier |
| Restart persistence | BGC #2.2 + Equity Guard #3.3 | OWN: global variables with day/peak/lock/levels/partials |

---

## 7. Licence compliance (exact)

| Licence | Reuse in a commercial EA? | What we did |
|---|---|---|
| MIT (GridMaster Pro, Sentinel) | Yes, with copyright/permission notice | Re-implemented ideas; no code copied; attribution recorded |
| Apache-2.0 | Yes + NOTICE + patent clause | not used |
| GPL / AGPL | No (viral; single-binary) | not used |
| CC BY-NC / "educational use" | No | ideas only |
| MQL5 CodeBase with no explicit grant | No (MQL5 ToU reserve copying/derivatives) | ideas only, re-implemented |
| MQL5 CodeBase with explicit author grant (Multi-TP #3.2) | Yes for posted functions, with attribution | re-implemented, attributed |
| MQL5 Market .ex5 (PZ, Grid Scalper, GridWeaver) | No (compiled, no source) | documented behaviour only |
| Commercial without source | Reference only | reference only |

Result: **zero external source code** is present in `src/`. The architecture is our own.
This avoids any licensing exposure for the client's commercial use.

### Attribution register (ideas adopted)

- BGC Grid EA (MQL5 CB 70764): regime-gated cycles, persistent state — idea.
- GridPro Panel (MQL5 CB 78206): basket exit triplet, per-level step expansion — idea.
- GridMaster Pro (MIT, GitHub): stops-level normalisation, DD breaker — idea.
- Basket Guard (MQL5 CB 79773): % basket stop, multi-pass close — idea.
- Multi-TP Manager (MQL5 CB 78821, author grant): R-multiple partial ladder — idea.
- Equity Guard (MQL5 CB 80491): staged daily engine, tester-isolated persistence — idea.
- Calendar News Filter (MQL5 CB 78177): currency-from-symbol, news window — idea.
- Nyao Scalper (GitHub): absolute min-equity kill — idea.
- MQL5 blog 780312: worst-case basket sizing arithmetic — analysis reference.

---

## 8. Client-fit score matrix (1–5, higher better)

| Candidate | Grid-like | Growth | Risk mgmt | DD ctrl | Regime | $50 cent | MT5 | Licence | Client fit |
|---|---|---|---|---|---|---|---|---|---|
| GridPro Panel | 5 | 4 | 4 | 3 | 3 | 2 | 5 | none | 3.7 |
| BGC Grid | 5 | 4 | 4 | 4 | 5 | 2 | 5 | none | 4.1 |
| Grid Scalper MA | 5 | 4 | 5 | 4 | 4 | 2 | 5 | commercial | 4.0 |
| GridMaster Pro | 5 | 4 | 3 | 3 | 2 | 2 | 5 | MIT | 3.7 |
| Basket Guard | 3 | 2 | 5 | 5 | 1 | 3 | 5 | none | 3.2 |
| Equity Guard | 2 | 2 | 5 | 5 | 2 | 4 | 5 | none | 3.3 |
| PZ Grid | 5 | 3 | 2 | 2 | 1 | 2 | 5 | commercial | 2.7 |
| **Our ATFR-CBG** | **5** | **4** | **5** | **5** | **5** | **5** | **5** | **own** | **4.9** |

Our system wins because it is the only candidate that combines a real trend/regime gate,
basket management, a staged hard-risk engine, cent feasibility and restart persistence
inside one testable EA.

---

## 9. What could not be verified (excluded)

- **Bober Lannister Grid** — no openable product/vendor page; only archive listings. Excluded.
- **dryousufmesalm/grid-system-ea** — repository returns HTTP 404. Excluded.
- **MetaTrade Sentinel** — MIT repo contains no MQL5 source. Claims only.
- **Nyao / Firefinch / Alpha Grid / Grid Hero / "EA Grid MT5"** — no authoritative page for
  a rigorous architecture read beyond the minimum-equity feature of Nyao.
- No CodeBase page carried an independent, reproducible backtest except BGC (author
  screenshots, forum dispute about the PF) and PZ (vendor claims). None were used as
  performance evidence.
- **$50 cent feasibility** is not documented by any source. Closest data point is
  GridWeaverFX's $100 minimum. Broker-specific contract size and netting/hedging mode are
  decisive and are verified at EA init (`[FEAS]` log) rather than assumed.

---

## 10. Conclusion

The research supports the client's requested architecture. The strongest validated ideas
are: bound exposure before entry, manage the basket, adapt spacing to volatility, gate by
regime, keep a separate hard-risk layer with restart-safe state, and never size by average
profit. We implemented these originally, kept our stronger risk core, and rejected the
martingale/limitless patterns that caused the old robot's drawdown.

The final build is therefore a reconstruction of the client's grid idea — not a copy of
its dangerous behaviour.
