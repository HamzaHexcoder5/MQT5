# CHANGELOG — v2.10 (Work Package H)

Base: v2.00 (Work Packages A–G). This release closes the performance gap as far as
is honestly possible inside the signed 5% / 2% / 200% limits, and proves the limit
with real Strategy Tester runs.

## Added

### H2 — Small-account support
- `InpAccountScale` (AUTO / STANDARD / CENT_100): auto-detects cent currency (…C,
  e.g. USC/EUC) and normalises dashboard money into real units. Risk maths always
  run in account currency, so percentages are unaffected by the scale.
- Feasibility engine at init: computes the fully-filled basket worst-case, the
  maximum safe number of levels at the minimum lot, the minimum balance for the
  configured levels, and the maximum step for the minimum lot. Logged as `[FEAS]`.
- `InpFeasibilityMode` (REFUSE / WARN): on a live account the EA refuses to start
  when the configured grid cannot fit the drawdown cap, with a plain fix message
  (cent account, fewer levels, higher balance). In the tester it warns and continues
  so the infeasibility can be measured rather than hidden.
- Dashboard: new FEASIBILITY section ("Max safe levels", basket worst-case %, the
  balance required for the configured levels) and an `INFEAS` status badge.
- Tool `RMG_Suitability.mq5`: ranks symbols for a small account by how many grid
  levels fit inside the cap at the minimum lot, penalised by spread/ATR; writes a
  CSV and recommends the best three.

### H3 — Growth engine inside the caps
- `RMG_LOT_EQUITY_STEP`: compounding lot that steps up as equity grows, hard-capped
  by max-lot-per-order / max total lots.
- `RMG_LOT_BASKET_RISK` + `InpRiskPerBasketPct`: sizes each basket so the worst-case
  (all levels filled, stop reached) is a fixed percentage of equity.
- Profit lock-in: after equity rises `InpProfitLockTriggerPct`, the sizing baseline
  is raised and the risk share is multiplied by `InpRiskShareAfterLockPct`; counted
  as `lockEvents`.
- Entry-quality filters (each toggleable, measured separately): pullback/mean-reversion
  confirmation, volatility-regime gate, spread-to-ATR ratio gate.

### H5 — Growth profile (client sign-off required)
- Fourth preset `presets/growth.set` with higher hard caps (12% DD, 4% daily).
- `InpGrowthProfileAck` must be true or a live EA refuses to start when caps exceed
  5%/2%. A red `GROWTH PROFILE` banner and badge stay visible while active. The same
  risk engine enforces the caps; close-all and lock are unchanged.

### Metrics / evidence
- `[RMG][STATS2]` log block: average win/loss, spread cost, idle share, worst basket,
  lock events, level-fill histogram, account scale.
- Per-run summary CSV and trade-journal CSV (common files), used to build the
  return/drawdown frontier.

## Unchanged guarantees
- Default presets still enforce 5% peak DD, 2% daily loss, 200% margin, spread and
  session filters, verified hard close-all, lock + manual reset, persistence.
- No unlimited martingale: every lot path is floored and capped.
- 41 original unit tests kept; 9 added (50 total) — all pass.
- Compile: 0 errors, 0 warnings.
