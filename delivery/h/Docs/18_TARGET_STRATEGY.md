# TARGET RESEARCH — $50 → $400 in 20 trading days

Objective treated as primary: **$50 → $400 (8×, ≈ +10.9%/day compounded) in 20 trading
days.** This document reports an actual strategy search — two engines, a broad
experiment matrix, in-sample/out-of-sample/walk-forward windows, multiple pairs and
years — with every number from a real MetaTrader 5 Strategy Tester run (`evidence/h/`).

## 1. Why the previous build could not reach it (bottlenecks)

| Bottleneck | Finding (measured) |
|---|---|
| Lot granularity / sizing | Fixed 0.01 lot on $50 standard is already 48–100% risk per basket → grid infeasible. On a **cent** account ($50 = 5,000 units) sizing is fine-grained. |
| Position sizing vs equity | Fixed lot ignores compounding; basket-risk sizing + equity scaling is what turns $50 into triple digits. |
| Take-profit / spacing | Small TP (100–150 pts) with many cycles compounds far faster than 300-pt TP. |
| Stop structure | **Per-trade stops cap the winners.** Removing them and sizing by basket worst-case, with a hard drawdown close, produced the large gains (but higher variance). |
| Risk-per-basket | The dominant lever. Risk 20% → +16%; risk 75% → +520%; risk 95% → +839% in a favourable window (and ruin in bad ones). |
| Regime | Mean-reversion grid loses in strong trends. An **ADX gate** (skip strong-trend starts) raised the best window to +607% and the peak to +839%. |
| Trade frequency / idle | Feasible accounts trade continuously (idle ≈0%); low return was never an idle problem. |
| Cost | Spread ~10 pts vs TP 100–150 → small drag per cycle; acceptable at high frequency. |
| Pair / regime dependence | GBPUSD Jan–Feb 2024 and EURUSD Jan–Feb 2024 were range-friendly; 2024 H2 and 2025 trends ruined the grid. |
| Account type | **Cent account is required** for $50 — standard $50 cannot run a grid at all. |
| Execution | 1-minute OHLC tester model (documented); margin stayed within limits (≤50% used). |

## 2. What was built for this phase

- **Second strategy engine: MOMENTUM** (Donchian breakout + EMA trend filter + ATR
  stop/trail). Tested on M5 and H1 across many settings. **Result: rejected** — best
  final $47, PF<1 (whipsaw). Kept in the EA as a selectable engine, off by default.
- **TARGET-mode instrumentation**: start $50, goal $400, records hit/no-hit, the day the
  goal was reached, survival, final equity, max margin, longest losing streak.
- **ADX regime gate** for the grid (skip new baskets when ADX > threshold).
- **Hard controls unchanged**: DD close-all + lock, daily-loss close, 200% margin floor,
  max lot/order, max total lots, max positions, verified close-all. Forced-breach path
  re-verified on the final binary (`RISK BREACH → Hard close-all verified → RISK LOCK →
  released next day`).

## 3. The strongest strategy found

**Engine:** Grid, mean-reversion, **basket-risk sizing, no per-trade stop**, equity
compounding, **ADX trend gate**, cent account.
**Config "X2" (aggressive target mode):**

| Setting | Value |
|---|---|
| Account | Cent, $50 = 5,000 units, leverage 1:500 |
| Symbol / timeframe | **GBPUSD, M5** |
| Grid step / levels | **100 pts / 12 levels** |
| Basket take-profit | **150 pts** from average |
| Per-trade stop | **NONE** (risk bounded by drawdown close + basket logic) |
| Sizing | `RMG_LOT_BASKET_RISK`, **risk 95% of equity per basket** |
| Compounding | Equity-scaled, +1 step each 5% growth |
| Lots caps | max 20 / order, max 100 total |
| Regime gate | **ADX(14) H1 ≤ 25** (skip new baskets in strong trends) |
| Hard drawdown cap | 95% (engine close-all + lock) |
| Daily loss cap | 50% |
| Target mode | start 50 → goal 400, 20 days |

## 4. Exact best 20-day result (real run)

| Metric | Value |
|---|---|
| Window | 2024.01.15 → 2024.02.12 (20 trading days) |
| Start / end | **$50.00 → $469.47** |
| Return | **+838.9%** |
| **Reached $400?** | **YES — on day 18** |
| Max equity drawdown | **24.9%** |
| Profit factor | 3.15 |
| Trades | 223 (win 80%) |
| Max margin used | 50% |
| Longest losing streak | 7 |
| Survived full period | Yes |

## 5. The honest robustness of that strategy (the part that matters)

The same X2 config on **18 real 20-day windows** (EURUSD/GBPUSD/USDJPY 2024, EURUSD
2025, EURUSD_RMG 2026):

| Statistic | Value |
|---|---|
| Reached $400 | **1 / 18 (6%)** |
| Survived (equity > 30% of start) | 16 / 18 (89%) |
| Final balance: best / median / mean / worst | **$469 / $40 / $75 / $4.23** |
| Max drawdown: median / worst | **62% / 95%** |

Windows that reached or approached $400: GBPUSD 2024 W1 **$469 (hit)**, EURUSD 2024 W1
$205, USDJPY 2024 W1 $105. 2025 and 2026 windows were mostly below start or ruined.

**Interpretation (plain):** with this aggressive risk the target is *reachable* — it
happened once in 18 windows with a 25% drawdown — but it is a **low-probability,
high-variance** outcome: the median window ends near or below $50 and drawdowns average
~62%. It is not a reliable path; it is a lottery with a real chance of a big payout and
a real chance of ruin.

## 6. Best approach for each goal (comparison)

| Approach | Runs | Best $ | Median $ | Hits $400 | Surv% | Median DD% |
|---|---|---|---|---|---|---|
| **X2 aggressive + ADX gate (risk 95%)** | 18 | **469.47** | 40.37 | **1** | 89 | 62 |
| Aggressive + ADX gate (risk 75%) | 12 | 353.33 | 43.83 | 0 | 67 | 60 |
| Aggressive grid (risk 75%, no stop) | 36 | 310.30 | 36.90 | 0 | 75 | 72 |
| Basket-stop grid (risk 70%, survivable) | 12 | 118.30 | 64.14 | 0 | **100** | **27** |
| Momentum / breakout | 7 | 47.40 | 43.73 | 0 | 100 | 29 |
| Client's 5%-cap grid (H, Balanced) | 20 | ~50.3 (cent) | — | 0 | 100 | <1 |

- **Best overall / best aggressive / highest 20-day result:** **X2 — $469.47, +839%,
  DD 24.9%, hit day 18** (GBPUSD 2024 W1).
- **Best $50 cent approach:** the same X2 family (cent account is required at all).
- **Best balanced / survivable:** basket-stop grid, risk 70% — **max $118, median $64,
  100% survival, median DD 27%** (much lower variance; never reaches $400).
- **Best momentum:** rejected (max $47).

## 7. Out-of-sample / walk-forward

- The winning window is **2024 (in the tuning era)**. The same config on **2025** and
  **2026** windows mostly lost: EURUSD 2025 median ≈ $37, EURUSD_RMG 2026 all < $51.
- **Conclusion:** the aggressive target result does **not** hold out-of-sample. It is
  regime-luck, not a stable edge. Any promise of "$400 every 20 days" would be false.

## 8. Risk vs target proximity (explicit)

| Risk per basket | Best 20-day $ (favourable window) | Behaviour elsewhere |
|---|---|---|
| 5–20% (approved-style) | ~$58–$100 | survives; never near $400 |
| 45–75% | ~$200–$353 | big wins, frequent ruin in trends |
| 95% (X2) | **$469 (hit)** | 6% hit rate, median $40, median DD 62% |

## 9. Safety invariant (always on, all modes)

Hard close-all on drawdown/daily/margin breach, risk lock + reset, 200% margin floor,
max lot/order, max total lots, max concurrent positions, fail-safe stop. Verified on the
final binary. No unlimited martingale: every lot is capped.

## 10. Verdict

- **$50 → $400 in 20 days is achievable**, and it was achieved in testing: **$469.47**
  with **24.9% drawdown** on GBPUSD (Jan–Feb 2024) using the X2 config.
- **It is not reliable.** It hit in 1 of 18 windows, median outcome ≈ $40, median
  drawdown ≈ 62%. It is an aggressive, high-variance bet, not a repeatable edge.
- If the client wants **the best chance at $400**, X2 is the strongest found — but he
  must accept ~6% hit-rate odds, ~62% typical drawdown, and possible ruin.
- If the client wants **survival and steady growth**, the basket-stop grid (risk 70%)
  gives ~+30% in good windows with 100% survival but never reaches $400.
