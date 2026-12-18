# MT5 deployment artifacts

This folder holds the MetaTrader-side files produced during development, with the
terminal itself and its data stores excluded.

| Path | What it is |
|---|---|
| `Experts/` | Compiled experts placed in `MQL5\Experts` during testing — `RiskManagedGridEA.ex5`, `ConvexTrendEA.ex5`, `CM_ExportM1.ex5`, `CM_Tests.ex5`, `RMG_Tests.ex5`, `RMG_UIShot.ex5`. Source for these lives in `../ea/`, `../research/convex/` and `../tools/`. |
| `Scripts/` | Compiled helper scripts (`CM_DataAudit`, `CM_SpecProbe`, `RMG_MakeSymbol`, `RMG_OpenUI`, `RMG_Suitability`) plus their sources. |
| `Profiles/Templates/RMG_UI.tpl` | Chart template with the EA dashboard layout. |
| `Profiles/Tester/` | Saved Strategy Tester input profile and the EURUSD H1 backtest job. |
| `Files/` | Small CSV/TXT outputs written by the EAs during test runs (audit, suitability, UI status). The large `XAU_M1.csv` export is omitted by design. |
| `logs/`, `terminal-logs/` | Terminal journals, kept for traceability (text, small). |

To use these, install MetaTrader 5 from your broker, open **File → Open Data Folder**,
then merge `Experts/`, `Scripts/`, `Profiles/` and `Files/` into the corresponding
`MQL5\…` folders. Enable algorithmic trading before attaching an expert.
