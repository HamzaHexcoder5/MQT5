# Final summary for Sandeep — research, integration, best system

## What we did
You asked for a GRID-style robot with strong growth but properly controlled risk, with
**5% drawdown / 2% daily** as the priority and **$50 → $400 in 20 days** as a reference.
To be sure we weren't missing a better approach, we **researched real, existing MT5
projects** (open-source and commercial), checked their licenses, and **integrated the
strongest license-safe ideas into our EA**:
- **Directional grid** (only trades with the higher-timeframe trend) — from proven
  trend-follow/ATR-grid architectures.
- **ADX regime awareness**, **ATR spacing**.
- **Min-equity kill-switch** (absolute safety floor) — from an open-source equity guard.
Every hard control is enforced by the engine (drawdown close-all + lock, daily-loss close,
200% margin floor, spread/session filters, lot/position/basket caps, emergency flatten).

## What the testing shows (real, multi-window)
| Allowed drawdown | Best 20-day | Typical (median) | Survival |
|---|---|---|---|
| 5% | $51.41 | $50.24 | 100% |
| 10% | $63.38 | $50.76 | 100% |
| **15%** | **$68.68** | **$54.92** | **100%** |
| 20% | $70.25 | $55.57 | 100% |

The **directional** version tested at 5% gave the same ≈$50 — so adding trend logic does
**not** raise the strict-risk result; the ceiling is structural (a ≤5%-risk grid cannot
compound to 8× in 20 days). Reaching **$400 needs X2-level risk** ($469 in testing, but
median $43, ~59% drawdown, ~11% chance of ruin) — not safe, not repeatable.

## Best Client-Fit system = "Balanced" (15% drawdown, 45% basket risk)
- 100% survival in every test, median drawdown ~12%, best window ~$69, typical ~$55.
- It strictly **dominates the old Balanced** (higher typical result, lower drawdown) and is
  far safer than X2.
- Honest limit: it does **not** reach $400 — that is the deliberate trade-off you asked
  for (risk first).

## The three choices for you
- **Strict (5% / 2%):** ~$50 (flat), ~3% drawdown, extremely safe. Choose this if the
  5%/2% limits are non-negotiable.
- **Balanced (15% / 6%) — RECOMMENDED:** ~$55 typical, up to ~$69, ~12% drawdown, never
  blew up.
- **X2 Maximum Growth (95%):** the only path to $400, but ~59% typical drawdown and ~11%
  ruin risk — written sign-off only, not safe.

## What must be true to accept
- A **cent account** (a $50 standard account cannot run a grid at all).
- Realistic expectation: this is a **small, steady, safe** grid under strict risk, not a
  fast 8× machine. $400 is a reference that requires extreme risk.

Every number is from a real Strategy Tester run; the full frontier, research report and
OOS/walk-forward results are included. No future profit is guaranteed.
