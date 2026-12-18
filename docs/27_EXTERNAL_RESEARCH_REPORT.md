# EXTERNAL RESEARCH REPORT — grid & risk architectures

Phase: RESEARCH → DISCOVER → VERIFY → COMPARE → ADOPT → INTEGRATE. Sources were read
from their public repositories/product pages (December 2026). Performance claims were
**not** trusted; only architecture and license were used. No external source code was
copied — the licenses below do not all permit commercial reuse, so the useful patterns
were re-implemented originally and the inspiration is documented here.

## 1. Projects discovered & verified

### A. GridMaster Pro — `sajidmahamud835/grid-master-pro-mt5-ea`
- **License:** MIT (reuse/redistribution/commercial permitted with attribution).
- **Architecture:** bi-directional ATR-adaptive grid; grid spacing = ATR × multiplier;
  dynamic lot (risk % of balance); drawdown circuit breaker (pause + close all on equity
  DD); broker-aware min-stop enforcement; trailing stop; magic-number isolation.
- **Strengths:** ATR spacing, circuit breaker, broker-aware stops.
- **Weaknesses:** symmetric grid (trend-vulnerable), no daily-loss engine shown, no
  regime gate, no $50/cent feasibility.
- **Client-fit:** GRID 5 · Growth 4 · Risk 3 · DD 3 · $50 2.

### B. XAUUSD Trend-Follow — `maker-tung/xauusd-trend-follow`
- **License:** **CC BY-NC 4.0 — NON-COMMERCIAL**. Source is public but *cannot* be copied
  into a commercial product; used as **architecture reference only.**
- **Architecture:** long-only trend follow; **hard EMA(200) trend gate** (price must be
  above EMA200); **ADX(14) ≥ 20** momentum filter; MACD/Stoch/EMA entry triggers; ATR
  stop/target; risk-% sizing; **daily-loss + max-DD circuit breakers**; **time-based
  exit** (MaxBarsInTrade); single position.
- **Strengths:** trend gate + ADX + time exit + circuit breakers. 
- **Weaknesses:** no grid, XAU-only, non-commercial.
- **Client-fit:** GRID 1 · Regime 5 · Risk 4 · $50 2.

### C. Finance-broski/mql5-expert-advisors (MA_Cross_ATR_EA)
- **License:** none specified (default all-rights-reserved) — reference only.
- **Architecture:** EMA cross, **ATR stop**, **risk-% position sizing**, R:R take-profit,
  **daily-loss guard**, magic isolation, **broker-robust tick value** reconstruction.
- **Strengths:** clean risk-sizing engineering; honest (publishes its PF≈0.96).
- **Weaknesses:** cross strategy has no edge; not a grid.
- **Client-fit:** GRID 1 · Risk 4 · $50 2.

### D. Range Master Grid — MQL5 Market product 168528
- **License:** commercial/closed (no source). **Idea only.**
- **Architecture:** **ADX-driven regime switch** — switches behaviour between grid and
  trend by ADX regime. Concept adopted (regime awareness).

### E. Nyao Scalper — `elrizwiraswara/nyao_scalper_mt5`
- **License:** open source (repo). Verified feature: **Minimum-Equity protection** —
  closes everything and removes the EA if equity falls below a floor.
- **Adopted idea:** absolute **min-equity kill-switch** (independent of % DD).

### F. MT5-Automation-Labs / Equity-Guardian (dbgucci1017)
- **License:** open (repos). **Architecture:** drawdown guards, ATR stop/tp, trade
  limits; Equity-Guardian is a **non-invasive risk-overlay** that monitors all positions
  and can flatten.
- **Adopted idea:** reinforcing the always-on risk overlay (we integrate it directly in
  the engine).

## 2. Client-fit score matrix (1–5, higher better)

| Candidate | Grid-like | Growth | Risk mgmt | DD ctrl | Regime | $50 cent | MT5 | Source | Client fit |
|---|---|---|---|---|---|---|---|---|---|
| GridMaster Pro | 5 | 4 | 3 | 3 | 2 | 2 | 5 | MIT | **3.7** |
| XAUUSD trend-follow | 1 | 3 | 4 | 4 | 5 | 2 | 5 | CC BY-NC | 3.0 |
| Finance-broski | 1 | 2 | 4 | 3 | 2 | 2 | 5 | none | 2.7 |
| Range Master Grid | 5 | 4 | 4 | 4 | 5 | 2 | 5 | closed | 4.0* (idea only) |
| Nyao (equity kill) | 2 | 3 | 4 | 4 | 2 | 3 | 5 | open | 3.0 |
| Our existing EA | 5 | 4 | **5** | **5** | 3 | **5** | 5 | own | **—** |

*Range Master scores high conceptually but is closed/commercial, so only its ADX
regime idea was used.

## 3. What we reuse / adapt / reject (license-safe)

- **Kept (our own, stronger than any external):** central risk engine (5%/2%/200%),
  hard close-all + lock, drawdown throttle, basket stop, cooldown, tester instrumentation,
  cent/feasibility, presets, reporting.
- **Adapted (ideas, original code):**
  - **Hard EMA(200) trend gate → directional grid** (from B; re-implemented): the grid now
    trades only in the direction of the higher-timeframe trend.
  - **ADX regime awareness** (from B/D): existing ADX gate retained as option.
  - **ATR-adaptive spacing** (from A): existing ATR step mode validated.
  - **Time-based early invalidation** (from B): losing basket closed after N bars.
  - **Absolute min-equity kill-switch** (from E): close-all + lock on an absolute floor.
- **Not used:** XAUUSD/one-symbol packaging, marketing performance claims, any non-MIT
  source code.

## 4. Selected integrated architecture
`Directional, regime-aware, ATR-capable grid` = client's GRID growth concept **restricted
to the trend direction**, with our proven hard risk overlay (DD/daily/margin close-all +
lock, throttle, basket stop, time invalidation, min-equity kill, spread/session filters,
lot/position caps).

## 5. Expected benefit
- **Removes trend destruction** (the #1 cause of grid drawdown) by not averaging against
  the higher-timeframe trend.
- **Limits stuck baskets** via time invalidation.
- **Caps tail risk** via an absolute min-equity kill independent of % DD.
- Keeps the attractive compounding of a grid when the trend persists.

## 6. Integration map (old → new)
| Component | Action |
|---|---|
| Grid engine | **KEEP**, add directional bias (EMA200) |
| Entry engine | **MODIFY** (auto-direction + existing quality filters) |
| Basket manager | **MODIFY** (time invalidation; TP/SL kept) |
| Risk engine (DD/daily/margin/close-all/lock) | **KEEP + STRENGTHEN** (min-equity kill) |
| Position sizing (basket-risk, throttle, cooldown) | **KEEP** |
| Regime handling | **ADD** (directional bias; ADX option) |
| Tester instrumentation / reporting | **KEEP** |
| Presets | **REBUILD** (Strict / Best Practical / Controlled Aggressive) |

## 7. Verification result
See `INTEGRATION_REPORT.md` and `28_FINAL_SYSTEM_REPORT.md` for the measured comparison
of the integrated directional system vs the old symmetric grid and X2, across 7 real
20-day windows, OOS and walk-forward.
