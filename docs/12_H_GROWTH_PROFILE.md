# H5 — "Growth" profile (client sign-off required)

The Growth profile is the fourth preset. It raises the hard caps above the signed
checklist — **peak drawdown 12% (vs 5%)** and **daily loss 4% (vs 2%)** — and turns on
basket-risk sizing, equity-scaled lots and the profit lock-in. It is **not** presented
as safe. It exists so that, if Sandeep chooses, the EA can run at a higher but still
hard-capped risk level.

## How it is made safe-by-construction

| Control | Behaviour |
|---|---|
| Off by default | The three shipped presets still use 5% / 2% / 200%. Growth is a separate `.set`. |
| Acknowledgement | `InpGrowthProfileAck` must be `true`. If caps exceed 5%/2% and it is false, a **live** EA refuses to start (tester warns, so the profile can be measured). |
| Visible banner | While active the dashboard shows a red **GROWTH PROFILE** badge and the line "GROWTH PROFILE – RISK ABOVE SIGNED CHECKLIST". |
| Same risk engine | The 12% / 4% / 200% limits are enforced by the identical close-all + lock + verify path. No path bypasses the risk engine. |
| Same ceilings | `InpMaxLotPerOrder`, `InpMaxTotalLots` still apply; there is no unlimited martingale. |

## What the real runs show (EURUSD_RMG, hostile downtrend, 81-day full window)

| Account | Net % | Max DD % | PF | Trades | Breaches | Within its 12% cap? |
|---|---|---|---|---|---|---|
| $50 cent | -0.13 | 1.57 | 0.99 | 348 | 0 | yes |
| $200 | -8.83 | 10.82 | 0.82 | 65 | 5 | yes (breaches were daily-loss) |
| $1,000 | -0.66 | 7.52 | 0.99 | 348 | 0 | yes |
| $10,000 | -0.13 | 1.57 | 0.99 | 348 | 0 | yes |

20-day hostile window: $1,000 Growth −3.49% (DD 5.69%), $10,000 −0.70% (DD 1.14%),
$200 −4.32% (DD 10.30%, 4 breaches), $50 standard −7.44% (DD 10.95%).

## Honest conclusion

The Growth profile does exactly what it says on the box — it lets the EA use more of the
account (drawdowns rise to ~7–11% where feasible) — **but it does not create the
missing return**. In this downtrend it loses *more* than Balanced, not less. Raising the
drawdown ceiling is not, by itself, a path to 8×; it is a larger bet on the same thin,
regime-dependent edge. Any use of it is a change request that Sandeep must approve in
writing. It is not described anywhere as "safe".
