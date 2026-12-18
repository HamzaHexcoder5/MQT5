# 36 — OUT-OF-SAMPLE AND WALK-FORWARD REPORT

## 1. Design

The engine was calibrated on 2024 windows only. This report tests whether the calibrated
choices survive **unseen** data:

- **IS (in-sample):** 2024-01, 2024-07.
- **OOS (out-of-sample, untouched):** 2025-01, 2025-07.
- **Forward:** 2026-09 (in the main matrix; only three windows, one per symbol).
- **Walk-forward variants:** H1 (shipped range geometry), H2 (conservative range),
  H3 (wide range). Same STRICT risk configuration, same engine; only the range-fade
  geometry changes.
- 3 variants × 2 symbols × 4 windows = **24 real runs**.

## 2. Walk-forward result

| Variant | Symbol | IS mean % | OOS mean % | Change | IS DD max % | OOS DD max % |
|---|---|---|---|---|---|---|
| **H1 (shipped)** | EURUSD | +0.31 | **−1.10** | −1.41 | 3.37 | 3.72 |
| **H1 (shipped)** | USDJPY | +4.70 | **−0.03** | −4.73 | 3.56 | 4.08 |
| H2 | EURUSD | +0.16 | −1.08 | −1.25 | 3.37 | 3.52 |
| H2 | USDJPY | +5.07 | −0.75 | −5.82 | 3.48 | 4.12 |
| H3 | EURUSD | +0.55 | −0.49 | −1.04 | 3.37 | 3.11 |
| H3 | USDJPY | +4.94 | +0.81 | −4.12 | 4.00 | 3.64 |

**Verdict: walk-forward fails.** Every variant produced a strong IS mean and a much weaker
OOS mean. The shipped variant (H1) gave EURUSD −1.10% and USDJPY −0.03% out of sample. H3
was the least bad in OOS, but it was not the ex-ante choice; selecting it now because its
OOS looks better would be fitting to the test, which this project explicitly forbids.

## 3. Full-matrix period view (63 runs)

| Preset | Period | n | Mean % | Median % | Worst % | DD max % |
|---|---|---|---|---|---|---|
| STRICT | IS 2024 | 12 | +0.11 | −0.28 | −3.34 | 4.17 |
| STRICT | OOS 2025 | 6 | −0.91 | −0.89 | −2.84 | 4.08 |
| STRICT | FWD 2026 | 3 | +2.21 | +2.61 | −1.98 | 3.14 |
| BALANCED | IS 2024 | 12 | −0.07 | −1.43 | −5.52 | 7.04 |
| BALANCED | OOS 2025 | 6 | −1.22 | −1.27 | −4.67 | 6.56 |
| BALANCED | FWD 2026 | 3 | +3.96 | +5.99 | −3.74 | 5.70 |
| AGGRESSIVE | IS 2024 | 12 | −1.16 | −3.69 | −10.28 | 13.20 |
| AGGRESSIVE | OOS 2025 | 6 | −2.42 | −3.61 | −9.27 | 12.60 |
| AGGRESSIVE | FWD 2026 | 3 | +10.17 | +11.16 | −7.50 | 10.44 |

The 2025 out-of-sample period was negative for **all three presets across all three
symbols**. USDJPY was the best subset (BALANCED mean +1.26% in 2025) but the strict track
was flat there, and the walk-forward grid above confirms the instability. The positive
2026 numbers rest on three windows and cannot be treated as validation.

## 4. What this means

1. **Risk control is validated.** The engine survived every window, respected the caps
   (STRICT max DD 4.17%, BALANCED 7.04%, AGGRESSIVE 13.20%), and never breached margin.
2. **Growth is not validated.** The apparent 2024 edge did not persist into 2025. The
   correct conclusion is not "find another filter"; it is that this grid concept, at
   these risk levels and on these majors, has a thin and unstable edge.
3. **The $400 reference is not supported.** No OOS or walk-forward evidence comes close.
4. **The honest deliverable is a protected, selective system** with a small positive
   median in the full sample (driven mostly by USDJPY) and a clear disclosure that it must
   be forward-tested before any capital is committed.

## 5. Decision under the brief's rules

The brief says: do not select a system solely because it has the highest historical
profit, and validate out of sample. Applying that rule:

- The **STRICT USDJPY** configuration is retained as the **most defensible** client-fit
  because it honors the 5%/2% ceilings, has zero breaches, and is the only subset with a
  positive full-sample median (+1.33% / 20 days).
- It is **not** claimed to be a validated compounder. The WF table above is shipped with
  the product so the client sees the same evidence we do.
- No parameter set was re-tuned on OOS. The failure is reported, not hidden.

## 6. Files

- `evidence/wf_results.csv` — all 24 walk-forward runs.
- `evidence/wf_summary.md` — the table and reading.
- `evidence/final_summary.md` — the full 63-run period view.
- `evidence/logs/wf_sweep.log`, `final_sweep.log` — raw execution logs.
