# CHANGELOG — v3.00 (TARGET research)

Base: v2.10 (Work Package H). Adds an aggressive strategy-search layer while keeping all
hard safety controls. Defaults remain the safe 5% / 2% / 200% grid.

## Added
- **MOMENTUM engine** (`InpEngine=MOMENTUM`): Donchian breakout + EMA trend filter +
  ATR stop/trail; compounding risk sizing; hard caps. Evaluated and **rejected** on the
  research data (PF<1); selectable, off by default.
- **TARGET mode**: `InpTargetMode`, `InpTargetStart`, `InpTargetMoney`, `InpHorizonDays`.
  Records hit/no-hit, day reached, survival, final equity, max margin, losing streak in
  the summary CSV and `[TARGET]` log lines.
- **ADX regime gate** for the grid (`InpUseADXGate/ADXPeriod/ADXMax`): skips new baskets
  during strong trends.
- Research ceilings raised (still hard-enforced and acknowledgement-gated): DD up to 95%,
  daily up to 50%, risk-per-basket up to 100% — required to evaluate aggressive modes.
- Presets: `target_aggressive.set` (X2), `target_balanced.set`.

## Unchanged guarantees
- Hard close-all + lock on DD/daily/margin breach; verified empty; reset; persistence.
- 200% margin floor; max lot-per-order; max total lots; max concurrent positions.
- No unlimited martingale.
- Compile 0/0; unit tests 50/50; forced-breach path re-verified on the final binary.

## Evidence
- `Evidence/target_final_report.md`, `target_windows.png`, `target_x2_windows.png`,
  `target_all.csv`, `master_summary.csv`, `tester_evidence_v3.log`.
