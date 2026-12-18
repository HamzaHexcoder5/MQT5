# H2 — Small-account support (the $50 problem)

## The arithmetic of a $50 standard account

EURUSD, 0.01 lot (= 1,000 units), 5-digit point, tick value $1 per point per 1.0 lot.
For a one-sided grid of N levels at step `s`, protective stop `sl`, the fully-filled
worst case (price runs `(N-1)·s` to fill every level, then `sl` more to the stop) is

    worst$ = Σ_k  lot_k · ( (N-1)s + sl − k·s ) · valuePerPointPerLot

At the 0.01 minimum lot on a $50 balance the 5% budget is **$2.50**. These are the exact
figures the EA computes at init (and logs as `[FEAS]`):

| Preset | Step | SL | Levels | Worst case $ | Worst % of $50 | Worst % of $200 | Worst % of $1,000 | Max safe levels @ $50 | @ $200 | @ $1,000 | Min balance for N levels |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Conservative | 300 | 500 | 3 | $24.00 | **48.0%** | 12.0% | 2.4% | **0** | 1 | 4 | $480 |
| Balanced | 200 | 600 | 5 | $50.00 | **100.0%** | 25.0% | 5.0% | **0** | 1 | 5 | $1,000 |
| Aggressive | 150 | 800 | 6 | $70.50 | **141.0%** | 35.2% | 7.0% | **0** | 1 | 4 | $1,410 |
| Growth | 150 | 800 | 6 | $70.50 | **141.0%** | 35.2% | 7.0% | **0** | 1 | 4 | $1,410 |

Maximum step distance at the minimum lot that still fits 5% is **0 points on $50 and
$200** (no positive step fits), **200 points for 5 levels on $1,000**, and 4,700 points
for 5 levels on $10,000. So on a $50 standard account **0 levels are safe** at the
minimum lot. This is not a tuning problem; it is 0.01 lot being too large for $50.

On a **cent account**, the same $50 is 5,000 cents and the same 0.01 lot is ~1/100th the
relative size. The identical grid then has a worst case of **0.48%–1.41%** and supports
**11–14 safe levels**. This is the honest route to making a $50 grid tradeable.

Confirmatory real runs (EURUSD_RMG, hostile downtrend):

| Account | Config | Trades | Max DD % | Breaches | Idle % | Note |
|---|---|---|---|---|---|---|
| $50 standard | Balanced | 3 | 5.08 | **62** | **96.9%** | cannot hold risk; breaches then locks |
| $50 standard | Conservative | 2 | 4.12 | 2 | — | breaches on first basket |
| $200 standard | Conservative | 20 | 5.07 | **52** | 81.1% | still infeasible (12% worst) |
| $50 cent | Balanced | 206 | 0.65 | 0 | 0.0% | feasible, trades normally |
| $1,000 | Balanced | 206 | 3.20 | 0 | 0.0% | feasible at the edge (5.0% worst) |

Real `[FEAS]` warning captured from the $50 Balanced run:

```
[RMG] [FEAS] worst-case basket=100.00% of equity (cap 5.00%);
      max-safe levels at min lot=0; max step at min lot=0pts;
      min balance for 5 levels=1000.00
[RMG] [FEAS][WARN] settings breach the 5.00% cap on this account (worst case 48.00%).
      Fix: cent account, larger balance (>=480.00), fewer levels (<=0), ...
```

## Cent / micro account handling

- `InpAccountScale`: `AUTO` detects a cent currency (`USC`, `EUC`, …) from
  `ACCOUNT_CURRENCY`; `CENT_100` can be forced. Risk maths always run in account
  currency, so the *percentages* are correct on any scale; only dashboard money is
  divided by 100 to show "real" dollars.
- The frontier table models a real cent account by using a 100× balance on the same
  symbol (a $50 cent account behaves, in percentage terms, exactly like a 5,000-unit
  account with the same 0.01 contract). This is stated wherever cent is reported.

## The feasibility engine

At init the EA computes and logs (`[FEAS]`), and shows on the dashboard:
- worst-case basket as % of equity for the configured settings,
- **max safe levels** at the minimum lot inside the cap,
- **minimum balance** required for the configured number of levels,
- **maximum step** at the minimum lot.

`InpFeasibilityMode = REFUSE` (default): on a **live** account, if the settings exceed
the cap the EA returns `INIT_PARAMETERS_INCORRECT` with a plain fix message and will
not trade. In the **tester** it warns and continues, so the infeasibility is *measured*
rather than hidden (that is why the $50 tables above exist). `WARN` keeps it running
with the red `INFEAS` badge and the warning.

## Symbol suitability scanner (`tools/RMG_Suitability.mq5`)

The scanner reads each symbol's tick value, minimum lot, spread and H1 ATR, then ranks
how many grid levels fit a $50 budget inside 5% at the minimum lot (penalised by
spread/ATR). It writes `Suitability.csv` and prints the top three.

Measured on the research terminal (all five symbols the offline feed provides):

| Symbol | tick value | spread pts | ATR H1 pts | worst case % on $50 | max safe levels @ $50 std | max safe levels @ $50 cent |
|---|---|---|---|---|---|---|
| EURUSD | 1.000 | 4 | 152 | 100.0 | **0** | 13 |
| GBPUSD | 1.000 | 4 | 173 | 100.0 | **0** | 13 |
| USDCHF | 1.173 | 2 | 137 | 117.3 | **0** | 12 |
| USDJPY | 0.622 | 6 | 196 | 62.2 | **0** | **17** |
| EURUSD_RMG | 1.000 | 10 | 124 | 100.0 | **0** | 13 |

The scanner's central result is the same as the arithmetic: **no standard-contract FX
pair fits even one level inside 5% on a $50 standard balance at 0.01 lot.** The
recommendation it produces is therefore a *cent* account (or a higher balance). On a
cent balance the scan ranks USDJPY first (17 safe levels, lowest worst-case 62%), then
EURUSD / GBPUSD / EURUSD_RMG (13 levels) and USDCHF (12). Raw output:
`Suitability.csv`.

## What the client must decide for a $50 start

1. Use a **cent account** (recommended) — makes the $50 grid feasible at 11–14 levels.
2. Or a **higher balance** — at least $480 (3 levels) / $1,000 (5 levels) on a standard
   account.
3. Or **fewer levels / wider balance** — but on $50 standard even 1 level does not fit,
   so this alone is impossible.
