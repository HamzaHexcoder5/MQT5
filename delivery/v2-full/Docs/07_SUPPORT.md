# 7-Day Bug-Fix Support

Effective for seven calendar days after handover.

## Covered

- EA fails to load or initialise on the documented platform build.
- A documented input does not behave as described.
- Risk-engine defects: wrong drawdown/daily/margin calculation, close-all not confirmed, lock behaving differently from this guide.
- Order-handling defects: duplicate orders, wrong volume normalisation, stops rejected because of the EA.
- Documentation that contradicts the delivered code.

## Not covered

- New features or scope changes; parameter tuning for profit; raising the approved risk limits.
- Broker/VPS/network issues, terminal upgrades, manual intervention.
- Market losses, spread widening, gaps, slippage.
- The 20-day demo (not part of the signed scope) and any profit expectation.

## How to report

Send: steps to reproduce, symbol/timeframe, the `.set` used, and the log excerpt from `MQL5\Logs\YYYYMMDD.log` (or the tester Journal).

## Response targets (best effort)

| Severity | Definition | First response |
|---|---|---|
| Critical | risk control fails, close-all fails, uncontrolled exposure | 8 business hours |
| High | cannot trade as documented, wrong volume/stops | 24 business hours |
| Medium | logging, panel, documentation mismatch | 48 business hours |
| Low | cosmetic | within the support window |

Fixes are delivered as updated source and binary. The client re-tests on their side.

## Boundary

This window fixes defects in what was delivered. It does not promise performance and does not convert a provisional default into an approved requirement without written confirmation.
