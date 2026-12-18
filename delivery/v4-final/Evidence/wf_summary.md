# WALK-FORWARD / OUT-OF-SAMPLE — range-mode variants

Design: IS = 2024-01 + 2024-07; OOS = 2025-01 + 2025-07 (same rules, untouched).
All runs use the STRICT 5%/2% risk configuration and the same engine; only the
range-fade geometry differs (H1 = shipped, H2 = conservative, H3 = wide).

| Variant | Symbol | IS mean % | OOS mean % | Change | IS DD max % | OOS DD max % |
|---|---|---|---|---|---|---|
| H1 | EURUSD | +0.31 | -1.10 | -1.41 | 3.37 | 3.72 |
| H1 | USDJPY | +4.70 | -0.03 | -4.73 | 3.56 | 4.08 |
| H2 | EURUSD | +0.16 | -1.08 | -1.25 | 3.37 | 3.52 |
| H2 | USDJPY | +5.07 | -0.75 | -5.82 | 3.48 | 4.12 |
| H3 | EURUSD | +0.55 | -0.49 | -1.04 | 3.37 | 3.11 |
| H3 | USDJPY | +4.94 | +0.81 | -4.12 | 4.00 | 3.64 |

## Reading

- A positive IS and a negative OOS mean = no walk-forward support.
- The shipped variant (H1) is the balanced choice from the earlier calibration;
  this table shows whether that choice survived the next-year windows.
- No parameter set is adopted from OOS. If nothing survives, the correct
  conclusion is that the edge is not persistent, not that another filter exists.
