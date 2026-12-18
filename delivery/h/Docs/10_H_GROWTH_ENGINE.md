# H3 — Growth engine inside the caps

Everything here is additive and still capped by the risk engine and the lot ceilings.
The question this section answers honestly is: *which of these actually improved
risk-adjusted return out-of-sample, and which did not?*

## Sizing models (all hard-capped)

| Mode | Formula | Ceiling |
|---|---|---|
| `RMG_LOT_EQUITY_STEP` | lot = base × (1 + step%)^⌊(equity/start−1)·100/step%⌋ | `InpMaxLotPerOrder`, `InpMaxTotalLots` |
| `RMG_LOT_BASKET_RISK` | lot sized so the fully-filled worst case = `InpRiskPerBasketPct`% of equity | per-order / total-lot caps; floored by min lot |
| Profit lock-in | after equity rises `InpProfitLockTriggerPct`, raise the sizing baseline and multiply the risk share by `InpRiskShareAfterLockPct` | lock events counted |

There is no unlimited martingale: every level is floored to a valid volume and every
order is clipped to the per-order and total caps before the risk engine is consulted.

## Entry-quality filters — measured separately, IS and OOS

Each rule was run in isolation on $1,000, Balanced base (step 200, TP 300, 5 levels),
with the ATR feed active. IS = 2026.09.15–10.05; OOS = 2026.11.01–11.30 (both
downtrends). Every run used reset inputs (no carry-over).

| Variant | IS net % | IS PF | OOS net % | OOS PF | Trades IS/OOS | Verdict |
|---|---|---|---|---|---|---|
| Base (no filter) | −1.57 | 0.82 | −0.32 | 0.98 | 40 / 68 | reference |
| Pullback confirm | **+0.65** | 1.15 | **−2.01** | 0.73 | 26 / 30 | **reject — overfit** |
| Volatility regime | −1.57 | 0.82 | +0.88 | 1.07 | 40 / 69 | neutral IS; small OOS gain, one sample → leave off |
| Spread/ATR ratio | −1.27 | 0.85 | −0.65 | 0.96 | 41 / 70 | **reject — no benefit** |
| Combined | +0.65 | 1.15 | −2.30 | 0.69 | 26 / 29 | **reject — overfit** |

- The **pullback** rule looks best in-sample (+0.65% vs −1.57%) but is clearly worse
  out-of-sample (−2.01% vs −0.32%). That is textbook curve-fitting, so it is **not**
  enabled by default.
- The **spread/ATR** rule never binds on EURUSD (spread ~4–10 pts vs ATR ~120–196 pts,
  ratio ~0.03–0.08 « the 0.15 threshold), so it neither helps nor hurts; kept optional.
- The **volatility-regime** gate is neutral in-sample and mildly positive out-of-sample
  but within one-sample noise; left configurable but **off** by default.

**Conclusion:** no entry filter robustly improved risk-adjusted return out-of-sample, so
all three stay off in the shipped presets (H3 requires keeping only what improves OOS).

## Walk-forward TP / step / levels — in-sample vs out-of-sample

Six step/target/level combinations, $1,000 Balanced base, same windows:

| # | Step / TP / Levels | IS net % | IS DD % | IS PF | OOS net % | OOS DD % | OOS PF |
|---|---|---|---|---|---|---|---|
| 1 | 150 / 300 / 4 | −2.15 | 3.81 | 0.79 | −0.15 | 3.64 | 0.99 |
| 2 | 200 / 300 / 5 (default) | −1.57 | 3.17 | 0.82 | −0.32 | 3.42 | 0.98 |
| 3 | 300 / 250 / 3 | −1.17 | 1.87 | 0.83 | **+2.01** | 1.86 | 1.18 |
| 4 | 150 / 200 / 6 | −1.12 | 2.87 | 0.91 | −1.19 | 4.64 | 0.88 |
| 5 | 250 / 350 / 4 | **+0.90** | 1.00 | 1.12 | −0.77 | 2.39 | 0.94 |
| 6 | 200 / 400 / 5 | −1.84 | 2.99 | 0.76 | −0.95 | 3.68 | 0.93 |

- The **best in-sample** setting (#5, +0.90%) is **negative out-of-sample** (−0.77%).
- The **best out-of-sample** setting (#3, +2.01%) is **negative in-sample** (−1.17%).
- **No combination is positive in both.** The parameter surface is noise, not a stable
  optimum. Following the walk-forward rule, **every "optimised" setting is rejected** and
  the shipped default (#2) is kept.

## Net effect

The growth engine can deploy more of the budget (see H1's 10× natural experiment and the
Growth profile in H5), but the out-of-sample work shows there is **no tunable edge to
extract** from the entry filters or the TP/step/level grid on this data. That is why the
honest result inside the cap is small and stable rather than large and overfit.
