# FINAL REPORT — Risk-Adjusted Target Strategy ($50 → $400 / 20 days)

Stage 2 of the research. X2 proved the growth exists; this stage rebuilds the strategy
around the client's **real** priority — *capital protection first, return second* — and
maps the return/drawdown frontier. All figures are from real MetaTrader 5 Strategy
Tester runs, deterministic (inputs reset every run). Evidence in `Evidence/`
(`final_profiles.md`, `pareto.png`, `master_summary.csv`, `target_all.csv`).

## 1. X2 baseline (performance ceiling, not the solution)
$50 → **$469.47** in 20 days (GBPUSD Jan–Feb 2024), $400 hit day 18, **DD 24.9%**.
Across 19 windows: **2 hits**, median **$43**, median DD **59%**, worst DD 95%, survival
89%. High ruin risk — **not acceptable as the final risk profile.**

## 2. Problems with X2
- Risk per basket 95% + no per-trade stop → a single adverse basket can take most of the
  account; median drawdown ~59%.
- Ruin (equity <30%) in ~11% of windows; results highly regime-dependent.
- It optimises the single best historical outcome, not consistency.

## 3. New mechanisms added in this stage
- **Drawdown-aware risk throttling**: effective risk = base × max(floor, 1 − DD/cap). As
  drawdown approaches the cap, position size shrinks automatically → prevents blow-up,
  keeps drawdown near the chosen cap rather than the 95% extreme.
- **Basket stop** (loss cut at the basket level) — caps a losing basket.
- **ADX regime gate** (≤25) — no new baskets in strong trends.
- **Post-loss cooldown** (available).
- Hard engine controls unchanged: DD close-all + lock, daily-loss close, 200% margin
  floor, max lot/order, max total lots, max positions, verified close-all.

## 4. Optimization method
Risk-first search. Drawdown cap ∈ {5, 10, 15, 20, 30, 40}%; basket-risk sizing scaled to
the cap; throttle + basket stop + ADX gate. Each candidate run on **10 real 20-day
windows** (EURUSD 2024/2025, GBPUSD 2024, USDJPY 2024). Scorecard: final $, hit$400,
max DD, daily behaviour, survival, PF, win%, streaks, margin.

## 5. Return ↔ Drawdown frontier (all real runs, by realized DD band)

| Realized DD band | Runs | Median $ | 90th pct $ | Best $ | Median PF | Survival |
|---|---|---|---|---|---|---|
| 0–5% | 13 | $50.24 | $51.36 | **$51.76** | 1.02 | 100% |
| 5–7.5% | 3 | $57.90 | $60.68 | $61.38 | 1.60 | 100% |
| 7.5–10% | 18 | $57.50 | $83.00 | **$87.73** | 1.21 | 100% |
| 10–15% | 16 | $53.49 | $80.68 | $92.30 | 1.19 | 100% |
| 15–20% | 9 | $53.47 | $110.11 | **$118.30** | 1.24 | 100% |
| 20%+ | 95 | $47.40 | $157.84 | **$469.47** | 0.96 | 84% |

**Reading:** under ≤20% drawdown the realistic best is **≈$52–$118** and the median is
**≈$50 (flat)**. The $400 results only appear in the 20%+ band, where the median is still
**$47** and 16% of runs ruin. There is **no setting that reliably approaches $400 while
holding drawdown near 5–20%.**

## 6–8. The three controlled profiles (100% survival in testing)

Each profile = grid, cent, M5, step 100, TP 150, 12 levels, basket stop, ADX gate,
drawdown throttle, equity scaling 3%, max 10/order, 40 total.

| | **Conservative** | **Balanced** | **Aggressive** |
|---|---|---|---|
| DD cap / daily | 5% / 2% | 20% / 8% | 40% / 16% |
| Basket risk | 15% | 60% | 80% |
| Basket stop (pts) | 200 | 800 | 1600 |
| Median final $ | $50.28 | $50.73 | **$57.22** |
| Best final $ | $51.76 | $70.25 | $79.96 |
| Worst final $ | $48.03 | $41.77 | $35.82 |
| Median DD | 2.5% | 16.1% | 25.1% |
| Worst DD | 4.0% | 20.4% | 38.8% |
| Survival | **100%** | **100%** | **100%** |
| Median PF | 1.03 | 1.06 | 1.18 |
| Hit $400 | 0 | 0 | 0 |

## 9. BEST PRACTICAL CLIENT STRATEGY — **Balanced (cap 20%, risk 60%)**
Why it is better than X2 for this client:
- **100% survival** vs 89%, **median DD 16%** vs 59%, **worst DD 20%** vs 95%.
- **Positive median** ($50.73) and PF 1.06 — does not bleed as X2 does (median $43).
- Best window +40% ($70); robust across all 10 windows (no ruin).
- It does **not** reach $400 — that is the honest trade-off. It is the strongest
  *controlled* growth found; X2 is the only $400 path and is not safe.

## 10. 20-day results (Balanced, all windows)
Median $50.73 · best $70.25 · worst $41.77 · 100% survival · DD 16.1% median / 20.4%
worst. (Full per-window table in `Evidence/final_profiles.md`.)

## 11–13. Multi-window / Out-of-sample / Walk-forward
- 10 windows per profile span **2024 (tune-era) and 2025 (out-of-sample)** + GBPUSD/USDJPY.
- Balanced stayed 100% survival and ~flat-to-positive in **both** 2024 and 2025.
- X2's $400 hit was **in-sample-era (2024)**; on 2025/2026 it mostly did not hit and
  frequently drew down heavily — it **fails walk-forward**.

## 14–16. Drawdown / daily-loss / margin
- Balanced: max DD 20.4%, daily loss bounded by the 8% daily close (client can tighten to
  2% for a slower profile), margin usage low (<50%; 200% floor enforced).
- Conservative: DD ≤4%, daily ≤2%.

## 17. Exact MT5 parameters (Balanced = Best Practical)
```
InpEngine=GRID  InpAccountScale=CENT_100  InpStepPoints=100  InpMaxLevelsPerSide=12
InpBasketTPPoints=150  InpLotMode=BASKET_RISK  InpRiskPerBasketPct=60
InpSlMode=BASKET  InpBasketSlPoints=800  InpUseEquityScaling=true  InpEquityScaleStepPct=3
InpMaxDrawdownPct=20  InpDailyLossPct=8  InpMinMarginLevelPct=200
InpUseADXGate=true  InpADXPeriod=14  InpADXMax=25  InpDDThrottle=true  InpDDThrottleFloor=0.10
InpMaxLotPerOrder=10  InpMaxTotalLots=40  InpMaxSpreadPoints=40  InpUseSessionFilter=false
```
Presets shipped: `conservative_controlled.set`, `balanced_controlled.set`,
`aggressive_controlled.set`, `maximum_growth_X2.set`.

## 18. Recommended presets
- **Conservative** — capital protection, ≤5% DD.
- **Balanced (recommended)** — 100% survival, median DD ~16%, modest positive growth.
- **Aggressive** — 100% survival, median DD ~25%, higher upside (~$80 best).
- **Maximum growth (X2)** — only config that reached $400; **extreme risk, not the
  default**, written sign-off required.

## 19. Safety mechanisms (all profiles)
Peak-equity DD close-all + lock; daily-loss close; 200% margin floor; spread filter;
session filter; max positions; max total lots; max basket size (basket stop); emergency
close-all; risk lock; re-entry cooldown; drawdown throttle (anti-runaway-grid). All
enforced by the trading engine; forced-breach path verified on the final binary.

## 20. Final recommendation
- If the client prioritises **risk and consistency** (as stated): ship **Balanced** —
  100% survival, ~16% median DD, modest positive growth; accept that it does **not**
  reach $400.
- If he wants the **best chance at $400**, offer **Maximum growth (X2)** as an explicit,
  signed, high-risk option — with measured odds (2/19 hits, median $43, ~11% ruin).
- **Do not** present X2 as safe or as the default.
