# 52 — CONVEX ARCHITECTURES: FINAL RESEARCH REPORT

Date: 2026-12-07 · Instrument: XAUUSD · Start equity: $50 · Objective evaluated:
**P(equity ≥ $300 within 30 days AND peak DD ≤ 10% AND daily loss ≤ 2%)**, and the same
under a 5% DD cap.

---

## 0. Verdict first

**The $50 → $300–400 target is not achievable with any of the three architectures tested**
under the stated risk limits, on this data, at any risk level from 1% to 5% per trade.

- **0 of 306 independent 20/30-day windows** reached $150, $300 or $400.
- **0 of 15,000 Monte Carlo runs** (5000 per architecture) reached $300 under the 10% or
  5% DD / 2% daily constraints.
- Median 30-day final equity is **$47.4–$48.8** (a loss) for every architecture and every
  risk level; raising risk from 1% to 5% does **not** raise the median, it only widens DD.
- The best single 30-day window out of 102 per architecture was **$79.87** (session
  breakout, 2% risk, 10% DD). The worst was **$44.27**.
- This is not a tuning result. The trade distributions have no right tail large enough to
  compound $50 into $300 inside 30 days while honouring a 2% daily loss cap.

The presets are delivered as **reproducible research artifacts, not a live system**.

---

## 1. Data, costs and method

### 1.1 Data actually available

- **XAUUSD M1 bars, 2019-01-02 → 2026-12-04**, exported directly from the MetaQuotes-Demo
  terminal: **2,784,230 bars**, each with its historical **spread** (points). This is the
  same M1 series the MT5 tester uses.
- **Real ticks exist only for 2026-09 → 2026-12** on this server. Ticks for 2021–2025 are
  not served. The six-year study therefore uses **M1 OHLC with the historical variable
  spread**, not real ticks, and this is a disclosed limitation.
- The MT5 Strategy Tester itself **could not be used**: EonVPN's LocalSystem routing
  service holds TCP port 3000, which MT5's local tester agents require. Stopping the
  service needs administrator rights that this session does not have. The results below
  come from a **faithful Python re-implementation of the EA** on the exported M1 data.
  The MQL5 EA is the deliverable; it compiles 0/0 and passes 63/63 unit tests. A
  real-tick MT5 confirmation remains outstanding and is required before any deployment.

### 1.2 Account and cost model (cent contract)

The client target is a $50 account. A standard XAUUSD contract (100 oz) cannot express
1% risk at 0.01 lots. We therefore model a **cent/micro gold contract**:

| Item | Value |
|---|---|
| Start equity | $50.00 |
| Contract size | 1 oz per 1.00 lot |
| Value per point per lot | $0.01 (point = 0.01) |
| Min lot / step | 0.01 / 0.01 |
| Leverage | 1:500 |
| Commission | $0.07 per lot round turn |
| Slippage | 5 points per side ($0.05 per lot per side) |
| Swap | −$0.02/lot/night long, −$0.01 short |
| Spread | historical variable spread per bar, applied bid/ask |

A broker without such a cent gold contract cannot run this at $50; the EA reads the real
contract specification and will size accordingly or refuse.

### 1.3 Integrity rules

- Signals are computed on **closed bars**; entries execute at the **next bar open**. No
  lookahead.
- No martingale. Pyramids are added **only when the position is in profit** at 1R/2R, each
  add is 0.5× the base risk, and all stops move to breakeven after the first add.
- Fixed-fractional risk with ATR-based stops and volatility targeting (architecture B).
- Hard DD cap, 2% daily loss cap, 200% margin floor, spread/session filters enforced.
- Train window **2021–2023**, validation **2024**, forward **2025–2026**. No parameter was
  selected on 2024–2026. In fact the architectures were not tuned at all: the specified
  rules were implemented and measured.

### 1.4 Window construction

Because a hard breach permanently stops a continuous account, each **window is an
independent fresh $50 account with its own peak and lock**, which matches the client's
20–30 day challenge. Starts are every 15 trading days from 2021 to 2026:
**102 windows per architecture**, each run for 30 days; the 20-day result is the equity at
trading day 20 of the same path. 102 × 3 architectures = **306 windows**.

---

## 2. Architectures as implemented

| | A — Session breakout | B — Momentum pullback | C — Hybrid |
|---|---|---|---|
| Entry | Asian/early range 02:00–09:00; M5 close beyond range ±0.15 ATR during 09:00–18:00 | H1 trend (close > EMA200, EMA50 > EMA200); pullback close below/at EMA20 then close back through it | A + ratchet + daily profit lock |
| Stop | min(0.6×H1 ATR, ½ range width), min 30 pts | 1.0×H1 ATR, min 30 pts | as A |
| Adds | at +1R/+2R, only in profit, 0.5× size, stops to BE | same | same |
| Exit | 50% at 2R, remainder trailed 2×H1 ATR | same | same |
| Risk | fixed % of equity, ATR volatility target | fixed % + ATR volatility target | fixed % × equity ratchet |
| Special | one trade/direction/day, max 2/day | one setup, 3/day max | risk ×0.8/$75, ×0.65/$100, ×0.5/$150, ×0.4/$200; stop for day after +2% |
| Hard engine | DD cap, 2% daily, 200% margin, close-all + lock | same | same |

The equity ratchet and daily profit lock are the C overlay exactly as requested.

---

## 3. Results (102 independent windows per architecture)

### 3.1 Primary: 2% risk, 10% DD cap, 2% daily

| Arch | Median 30d | P($150) | P($300) | P($400) | Median DD | 95th DD | Ruin | Trades/day |
|---|---|---|---|---|---|---|---|---|
| **A — Session breakout** | **$48.08** | 0.00% | 0.00% | 0.00% | 7.27% | 10.37% | 0.00% | 0.41 |
| **B — Momentum pullback** | **$47.49** | 0.00% | 0.00% | 0.00% | 7.62% | 10.75% | 0.00% | 0.33 |
| **C — Hybrid (A)** | **$47.43** | 0.00% | 0.00% | 0.00% | 7.39% | 10.31% | 0.00% | 0.33 |

Best / worst 30-day windows: A **$79.87 / $44.27**, B **$70.96 / $44.44**,
C **$68.50 / $44.44**. P($150) is zero: even the best window is 1.6×, not 3×.

### 3.2 The 5% DD track (2% risk, 5% cap)

| Arch | Median 30d | P($150) | P($300) | Median DD | 95th DD | Best window |
|---|---|---|---|---|---|---|
| A | $48.80 | 0.00% | 0.00% | 3.35% | 5.83% | $62.73 |
| B | $48.72 | 0.00% | 0.00% | 3.18% | 5.66% | $65.26 |
| C | $48.41 | 0.00% | 0.00% | 3.35% | 5.58% | $62.80 |

Tightening the cap reduced drawdown (as designed) and reduced returns; it did not create
an edge.

### 3.3 Risk sensitivity (10% DD cap, 30-day median)

| Risk/trade | A | B | C |
|---|---|---|---|
| 1% | $48.45 | $47.87 | $47.67 |
| 2% | $48.08 | $47.49 | $47.43 |
| 3% | $47.48 | $47.43 | $47.29 |
| 5% | $47.47 | $47.18 | $46.49 |

Raising risk from 1% to 5% **lowers** the median and raises DD (95th DD 10.2% → 11.6% for
A). There is no risk/return trade-off to exploit.

### 3.4 By start year (A / B / C median 30-day)

| Year | A | B | C |
|---|---|---|---|
| 2021 | $48.30 | $46.51 | $46.43 |
| 2022 | $48.69 | $46.89 | $49.48 |
| 2023 | $47.45 | $47.49 | $47.98 |
| 2024 | $47.79 | $46.96 | $46.38 |
| 2025 | $48.68 | $48.91 | $47.75 |
| 2026 | $49.85 | $50.44 | $47.37 |

No year is positive. Training (2021–2023), validation (2024) and forward (2025–2026) all
fail in the same way.

Full tables: `report/tables.md`; raw windows: `out/WIN_*.csv`.

---

## 4. Monte Carlo (trade resampling, 5000 runs each)

Resampling of the actual window trade returns, with a Poisson arrival rate matching each
architecture's observed trades/day, 30-day horizons, compounding from $50.

| Arch | Risk | Median | P($150) | P($300) | P($400) | P($300 & DD≤10 & daily≤2) | P($300 & DD≤5 & daily≤2) | P95 DD | Ruin |
|---|---|---|---|---|---|---|---|---|---|
| A | 2% | $50.04 | 0.00% | 0.00% | 0.00% | **0.000%** | **0.000%** | 12.39% | 0.00% |
| B | 2% | $49.19 | 0.00% | 0.00% | 0.00% | **0.000%** | **0.000%** | 13.10% | 0.00% |
| C | 2% | $48.82 | 0.00% | 0.00% | 0.00% | **0.000%** | **0.000%** | 13.06% | 0.00% |

The Monte Carlo median is ~$49–50 because resampling removes the serial dependence and
the cost drag is small; even so, the probability of the target is exactly zero in 15,000
simulated 30-day paths. The right tail needed for 6× simply does not exist in the trade
returns.

---

## 5. Risk–return frontier

![Frontier](frontier.png)

For each architecture the frontier is **flat and below $50** across DD limits 5/6/8/10:
allowing more drawdown does not buy median return. The 5% cap lines sit at ~$48.8 and the
10% cap at ~$48.1. This is the signature of a strategy with no edge, not of a risk budget
that is too tight.

---

## 6. Presets (research artifacts — do not deploy)

`convex/presets/`:

| Preset | Architecture | Risk/trade | DD cap | Daily | Notes |
|---|---|---|---|---|---|
| `A_CONSERVATIVE.set` | A | 1.0% | 5% | 2% | least drawdown, median $48.45 |
| `A_BALANCED.set` | A | 2.0% | 10% | 2% | median $48.08, best $79.87 |
| `A_AGGRESSIVE.set` | A | 3.0% | 10% | 2% | median $47.48, wider tail |

B and C presets can be produced from the same inputs (`InpArch=1` / `InpArch=2` with the
ratchet and daily lock) but are strictly worse and are not shipped as client presets.

**These presets have not passed validation.** They are included only because the brief
asked for the best configuration in each risk class; the honest finding is that none is
suitable for live capital.

---

## 7. What is actually achievable — plain statement

- **At 5% peak DD:** median 30-day outcome **$48.80** (a −2.4% loss), best observed
  **$62.73**, P($150) = 0%. This is before any live slippage or broker differences.
- **At 10% peak DD:** median **$48.08**, best **$79.87**, P($150) = P($300) = 0%.
- **$150 in 30 days (3×) is not supported.** **$300 (6×) and $400 (8×) are not remotely
  supported.**
- The best 30-day result across all 306 windows is **$79.87** — a 1.6× return that occurs
  once; it is not repeatable and is still half of the smallest client milestone.
- Increasing risk does not help: from 1% to 5% per trade the median falls and the 95th DD
  rises. The daily 2% and DD 10% limits truncate exactly the sequences that would be needed
  to compound.
- Arithmetic: 6× in 30 days is +6.2% per day compounded. At a 2% daily loss cap and ≤10%
  DD, a strategy can risk roughly 1–3% per trade; 6× then requires ~90R of net gains in
  30 days. The observed trade distribution's best 30-day window delivered ~24R. The
  required tail is not present.
- The grid family was exhausted at the same wall; this convex family does not break it.
  The conclusion is about the **edge and the risk ceiling**, not about one more parameter.

**Do not promise the client $300–400 in 20–30 days. The data does not support it, and no
honest configuration in this study comes close.**

---

## 8. Engineering deliverables

- Source: `convex/ConvexTrendEA.mq5` (event-driven, three architectures, shared risk
  engine) and `convex/CM_Math.mqh` (pure math).
- Compile: **0 errors, 0 warnings** (MetaEditor build 6369).
- Unit tests: `convex/tests/CM_Tests.mq5` — **63/63 pass**, covering drawdown, daily loss,
  daily profit lock, margin floor/projection, risk-state breach decision, ratchet parsing,
  volatility targeting, lot sizing, R multiples, partial volume, pyramid gating, news
  window and session logic.
- Presets: `convex/presets/A_*.set`.
- Harness: `convex/research/cvx.py` (continuous M1), `cvx_win.py` (independent windows),
  `report_cvx.py` (tables/MC/frontier). Data CSV is 155 MB and is generated by
  `tools/CM_ExportM1.mq5`; it is not shipped to keep the package small.
- Outstanding: a real-tick MT5 tester run. The port conflict (EonVPN service on 3000)
  prevented it; the EA and presets are ready to run once port 3000 is free.

---

## 9. What would be needed to change this verdict

1. **A different edge**, not different parameters: event/news-driven gold, cross-asset
   carry, options, or a genuine microstructure signal. Intraday session breakout and
   H1 pullback have no measurable edge here after costs.
2. **Real tick data for 2021–2026** from a broker that serves it, plus an MT5 tester run
   with the agent port free, to replace the M1/cent-contract approximation.
3. **A written change of the client's risk budget** if a 6× target is non-negotiable. Even
   then, the X2-style path (≈59% DD, ~11% ruin) is the only historically observed route to
   $400, and it is exactly what the brief asked us to eliminate.

No amount of further tuning of these three architectures is supported by the evidence.
