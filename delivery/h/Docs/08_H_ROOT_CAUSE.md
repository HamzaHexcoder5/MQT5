# H1 — Root-cause analysis of the low return

All numbers are from real MetaTrader 5 Strategy Tester runs recorded in `evidence/h/`.
No figure is estimated unless explicitly labelled *derived*.

## Test environment

| Item | Value |
|---|---|
| Terminal | MetaTrader 5 build 6369 |
| Expert | RiskManagedGridEA v2.10 |
| Symbol | EURUSD_RMG (custom series built from real Yahoo 5-minute bars, expanded to M1) |
| Period / model | M5, "1 minute OHLC" |
| Leverage | 1:500 |
| Research window | 2026.09.14 → 2026.12.04 (81 calendar days) |
| 20-day window | 2026.09.15 → 2026.10.05 |
| Market regime | **EURUSD fell 6.53%** (open 1.15969 → close 1.08401): a strong downtrend |

The window is a persistent downtrend — hostile to a symmetric grid that averages into a
falling market. Results are therefore a *pessimistic* sample, not a cherry-picked one.

## Previous build baseline (v2.00, real tester, Jan–Dec 2026, EURUSD H1, $10,000)

| Metric | Value |
|---|---|
| Net | +316.81 (**+3.17%** in 11 months) |
| Profit factor | 1.17 |
| Trades | 978 (669 W / 309 L, 68.4% win) |
| Avg win / avg loss | 3.24 / 6.00 (payoff 0.54) |
| Max equity DD | 0.38% |
| Max lots / max positions | 0.06 / 6 |
| Breaches | 0 |

## The decisive natural experiment (v2.10, identical trades, different balances)

Balanced configuration, identical trade sequence, only the balance changes. The return
in percentage scales inversely with balance — proof that lot sizing, not the signal, was
the binding constraint:

| Account | Worst-case basket % of equity | Net % (81 days) | Max DD % | Trades |
|---|---|---|---|---|
| $1,000 | 5.00% (at the cap) | **+0.78%** | 3.20% | 206 |
| $5,000 (cent = $50) | 1.00% | +0.16% | 0.65% | 206 |
| $10,000 | 0.50% | +0.08% | 0.33% | 206 |
| $50 standard | 100% (impossible) | −0.32% | 5.08% | 3 (idle 96.9%, 62 breaches) |

$1,000 → $10,000 is a 10× balance and +0.78% → +0.08% is ~10× lower. The grid used a
tenth of its risk budget on the $10,000 account.

## Top three factors limiting the return

### 1. Fixed lot on a large balance (dominant)
A five-level Balanced basket at 0.01 lot has a worst case of **$50**. On $10,000 that is
**0.50% of equity** against a **5%** budget — about one tenth of the allowed risk was
used. Return scales with risk deployed, so the previous result was structurally ~10× too
small. The identical trades that make **+0.78%** on $1,000 make **+0.08%** on $10,000.

### 2. Thin edge that the spread eats
Reference run: win rate **65.3%**, **average win $3.27**, **average loss $6.00**
(payoff 0.545). Net expectancy ≈ **+$0.05 per trade**. Estimated spread drag is
**$20.6 over 206 trades ≈ $0.10 per round trip** — about **2× the net edge** (the gross
edge before spread is ~$0.15/trade; spread takes ~65% of it). Profit factor sits at
**1.02** — a paper-thin edge that any cost or regime shift erases.

### 3. The edge is regime-dependent and flips negative in a trend
The identical Balanced configuration on the **20-day** steep-drop window returns
**−1.57%** (PF 0.82) versus **+0.78%** over the calmer parts of the 81-day window
(PF 1.02). A grid without a stable regime gate simply averages into a downtrend; the
growth and aggressive profiles lose more, not less, when they scale into it
(Growth −0.66% vs Balanced +0.78% on $1,000 over 81 days).

### Idle share (the "was the grid sitting still?" check)
On every **feasible** account the idle share is **0.0%** — the grid holds a position
almost continuously, so idleness was *not* the cause of low return. On the **$50
standard** account the idle share is **96.9%** with only 3 trades and 62 breach events:
there it is effectively stopped out, not idle by choice, because 0.01 lot is too large
to hold a position inside a 5% cap.

## What this rules in and out

- The signal is not the problem: it wins ~65% and is net positive over 81 days on a
  feasible account.
- Fixed lot sizing was the problem for the *previous* result: it left ~90% of the risk
  budget unused.
- But using the budget does not create 8× in 20 days: at the full 5% budget ($1,000) the
  honest 81-day result is **+0.78%**, and in the sharp 20-day down-move it is
  **−1.57%**. The edge is real but tiny and regime-sensitive; leverage cannot turn a
  +$0.05-per-trade net edge into +10.9% per day without destroying the drawdown cap.
