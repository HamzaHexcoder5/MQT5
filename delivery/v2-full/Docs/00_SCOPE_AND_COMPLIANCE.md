# Scope and Compliance — signed checklist

Primary authority: `Project_Checklist_RiskManaged_Grid_EA.pdf`
Signed by: **Sandeep**, 09-11-2026.

## Client's goal (verbatim intent)

The previous grid made about $800 from $50 in 20 days with a very bad drawdown. A lower result (about $400) is acceptable if drawdown and risk are properly controlled. The system must never be an unlimited martingale.

## Checked items — implemented

| # | Item | Status |
|---|---|---|
| cb01 | Grid EA for MT5 | Delivered (source + binary) |
| cb02 | Aggressive growth with controlled drawdown | Presets + hard risk engine |
| cb03 | $800/$50/20-day reference | Treated as reference only, never promised |
| cb04 | Lower profit acceptable for safety | Documented trade-off |
| cb05 | No unlimited martingale; risk capped | Levels, lot-per-order and total-lot caps |
| cb06–cb09 | Symbol / broker / contract / account inputs | All runtime inputs, not invented |
| cb18 | Trailing stop and break-even optional | Implemented, configurable, default off |
| cb19 | All inputs editable in MT5 | 54 grouped inputs |
| cb20 | Max drawdown 5% | Hard cap, close-all + lock |
| cb21 | Max daily loss 2% | Hard cap on broker server day |
| cb24 | Minimum margin 200% | Pre-trade and continuous guard |
| cb25 | Spread filter | Configured limit, logged rejections |
| cb26 | Session filter | Server-hour window with midnight wrap |
| cb29 | Hard close-all on breach | Per-ticket retries + verification |
| cb30 | $50→$400 not guaranteed | Stated everywhere |
| cb31 | Lower return for lower drawdown | Stated |
| cb32 | Backtest ≥ 20 days | real MT5 Strategy Tester: 11 months EURUSD H1, 1-minute OHLC |
| cb34 | Conservative / balanced / aggressive presets | Three .set files, key-verified 54/54 |
| cb35–cb39 | Source, binary, guide, report + screenshots, 7-day support | Delivered |

## Unchecked items — kept configurable, not presented as approved

cb10 direction · cb11 fixed vs ATR step · cb12 max levels · cb13 lot mode · cb14 lot caps · cb15 initial entry rule · cb16 TP mode · cb17 SL mode · cb22 positions per side 4 · cb23 total lots 0.20 · cb27 manual risk lock · cb28 trend blocking · cb33 20-day demo.

All are MT5 inputs with clearly documented provisional defaults. None is labelled as client-approved. The 20-day demo is **not performed and not claimed**.

## Deliverables

- `RiskManagedGridEA.mq5` source, `RiskManagedGridEA.ex5` compiled
- `presets/conservative|balanced|aggressive.set`
- User guide, architecture, input reference
- Backtest report with equity/drawdown evidence
- Real MT5 screenshot of the running dashboard
- Demo video (MP4)
- 7-day bug-fix support plan
