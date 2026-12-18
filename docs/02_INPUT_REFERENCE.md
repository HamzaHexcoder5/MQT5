# Input Reference (54 inputs)

Units: points = `SYMBOL_POINT` (EURUSD 5-digit: 200 points = 20 pips). Hours = broker server time.
Approval: **A** = checked in the signed checklist · **P** = blank, configurable, provisional.

## 1. General settings

| Input | Default | Unit | Appr. | Meaning |
|---|---|---|---|---|
| InpEnableTrading | true | — | A | master trading switch |
| InpMagic | 731910 | — | — | isolates this EA's positions |
| InpTradeComment | RMG | text | — | order comment / config name |
| InpVerboseLog | false | — | — | verbose diagnostics |
| InpSymbolWhitelist | "" | CSV | — | allowed symbols; empty = all (client presets use USDJPY) |

## 2. Symbol & execution

| Input | Default | Unit | Appr. | Meaning |
|---|---|---|---|---|
| InpMaxSpreadPoints | 30 | points, 0=off | A | reject entries above the spread limit |
| InpSlippagePoints | 10 | points | — | maximum deviation on market orders |
| InpUseSessionFilter | true | — | A | enable the trading window |
| InpSessionStartHour | 0 | server hour 0–24 | A | window start (wrap supported) |
| InpSessionEndHour | 24 | server hour 0–24 | A | window end; start=end means 24h |

## 3. Grid strategy

| Input | Default | Unit | Appr. | Meaning |
|---|---|---|---|---|
| InpDirection | BOTH | BOTH/BUY/SELL | P | allowed sides |
| InpStepMode | FIXED | FIXED/ATR | P | spacing model |
| InpStepPoints | 200 | points ≥1 | P | fixed spacing |
| InpATRTimeframe | H1 | timeframe | P | ATR source |
| InpATRPeriod | 14 | ≥2 | P | ATR period |
| InpATRMultiplier | 1.5 | >0 | P | ATR spacing factor |
| InpMaxLevelsPerSide | 5 | ≥1 | P | hard level cap |
| InpMaxPositionsPerSide | 0 | 0=off | P | optional extra cap |
| InpOneSideAtATime | false | — | P | one direction only |
| InpEntryMode | IMMEDIATE | IMMEDIATE/NEW_BAR | P | initial-entry cadence |
| InpEntryCooldownSec | 30 | seconds | P | pause between initial entries |
| InpAddCooldownSec | 5 | seconds | P | pause between adds |
| InpLotMode | FIXED | FIXED/RISK%/CAPPED | P | sizing model |
| InpFixedLot | 0.01 | lots | P | base size |
| InpRiskPercent | 0.5 | % balance | P | risk-mode size |
| InpLotMultiplier | 1.5 | ≥1 | P | capped progression factor |
| InpMaxLotMultiplier | 4.0 | ≥1 | P | progression cap |
| InpMaxLotPerOrder | 0.10 | lots | P | per-order cap (always on) |
| InpMaxTotalLots | 0.50 | lots | P | total exposure cap (always on) |
| InpUseTrendFilter | false | — | P | block adds against the EMA trend |
| InpTrendMAPeriod | 200 | ≥10 | P | EMA period |

## 4. Profit management

| Input | Default | Unit | Appr. | Meaning |
|---|---|---|---|---|
| InpTpMode | BASKET | BASKET/PER_TRADE | P | TP model |
| InpBasketTPPoints | 300 | points from avg entry | P | basket target |
| InpBasketTPMoney | 0.0 | account currency, 0=off | P | money target |
| InpTPPointsPerTrade | 0 | points, 0=off | P | per-trade TP |
| InpSlMode | PER_TRADE | PER_TRADE/BASKET/NONE | P | SL model |
| InpSlPointsPerTrade | 600 | points | P | per-trade SL |
| InpBasketSlPoints | 1200 | points from avg entry | P | basket SL |
| InpUseBreakEven | false | — | A (capability) | move SL to entry |
| InpBreakEvenTrigger | 200 | points | A (capability) | profit before BE |
| InpBreakEvenOffset | 10 | points | A (capability) | locked profit |
| InpUseTrailing | false | — | A (capability) | trailing stop |
| InpTrailingStart | 300 | points | A (capability) | profit before trailing |
| InpTrailingDistance | 150 | points | A (capability) | gap behind price |
| InpTrailingStep | 20 | points | A (capability) | minimum improvement |

## 5. Risk management

| Input | Default | Unit | Appr. | Meaning |
|---|---|---|---|---|
| InpMaxDrawdownPct | 5.0 | % of peak, (0,50] | A | hard drawdown cap |
| InpDailyLossPct | 2.0 | % of day equity, (0,20] | A | hard daily cap |
| InpMinMarginLevelPct | 200.0 | %, ≥100 | A | margin floor |
| InpHardCloseOnBreach | true | — | A | close-all on breach |
| InpCautionSharePct | 50 | % of limit | — | caution threshold |
| InpWarningSharePct | 80 | % of limit | — | block-new-risk threshold |
| InpRiskLockMode | AUTO_NEXT_DAY | AUTO/MANUAL/NONE | P | lock behaviour |
| InpReanchorPeakOnClose | false | — | P | true weakens the peak cap |

## 6. Dashboard settings

| Input | Default | Unit | Appr. | Meaning |
|---|---|---|---|---|
| InpShowPanel | true | — | — | show the dashboard |
| InpPanelCorner | TOP_LEFT | 4 corners | — | anchor corner |

Invalid combinations fail initialisation with a specific log message. Symbol point/digits, tick size/value, volume min/step/max and stop level are read at runtime; nothing assumes 4/5 digits or 0.01 lots.

## 7. Adaptive trend filter (ATFR)

| Input | Default | Unit | Meaning |
|---|---|---|---|
| InpUseQualityGate | false | — | require the combined quality score |
| InpUseTrendBias | false | — | trade only with the EMA bias |
| InpTrendTF | H4 | timeframe | bias EMA timeframe |
| InpTrendEMA | 200 | ≥2 | bias EMA period |
| InpUseADXRegime | false | — | require a trending ADX regime |
| InpRegimeTF | H1 | timeframe | ADX timeframe |
| InpRegimeADXPeriod | 14 | ≥2 | ADX period |
| InpADXTrendMin | 22.0 | ADX | at/above = trending |
| InpADXRangeMax | 20.0 | ADX | at/below = ranging |
| InpRangeMeanReversion | false | — | allow range-mode entries |
| InpUseRSIPullback | false | — | require RSI pullback confirmation |
| InpRSIPeriod | 14 | ≥2 | RSI period |
| InpRSIBuyMax | 45.0 | RSI | long entry at/below |
| InpRSISellMin | 55.0 | RSI | short entry at/above |
| InpQualityMinScore | 60.0 | 0–100 | minimum quality score |
| InpWeightTrend / ADX / RSI / ATR / Spread | 30/20/20/15/15 | weight | score components |
| InpUseThesisInvalidation | false | — | stop adds when the bias flips |
| InpCloseOnInvalidation | false | — | close the basket on a hard flip |
| InpStepMinPoints | 0 | points, 0=off | adaptive step floor |
| InpStepMaxPoints | 0 | points, 0=off | adaptive step ceiling |

## 8. News / event protection

| Input | Default | Unit | Meaning |
|---|---|---|---|
| InpUseNewsFilter | false | — | enable the news gate |
| InpNewsUseCalendar | false | — | use the MT5 economic calendar |
| InpNewsCSV | "" | filename | CSV in Common\Files: `date,currency,importance` |
| InpNewsMinImportance | 3 | 1/2/3 | minimum event importance |
| InpNewsBlockBeforeMin | 30 | minutes | block before the event |
| InpNewsBlockAfterMin | 30 | minutes | block after the event |
| InpNewsLookaheadDays | 7 | days | calendar look-ahead |

## 9. Basket management

| Input | Default | Unit | Meaning |
|---|---|---|---|
| InpUseBasketBE | false | — | move the whole basket to breakeven |
| InpBasketBETrigger | 150 | points | BE trigger from basket average |
| InpBasketBEOffset | 5 | points | BE offset |
| InpUseBasketTrail | false | — | trail the whole basket |
| InpBasketTrailStart | 300 | points | trail start |
| InpBasketTrailDist | 120 | points | trail distance |
| InpUseBasketPartial | false | — | take partial basket profit |
| InpBasketPartialAtR | 1.0 | × basket SL | partial trigger |
| InpBasketPartialPct | 50.0 | % | volume to close |
| InpMaxBasketLossPct | 0.0 | %, 0=off | stop adds beyond this basket loss |

## 10. Risk-engine staging

| Input | Default | Unit | Meaning |
|---|---|---|---|
| InpBlockSharePct | 95.0 | % of daily cap | risk-reducing only at this level |
| InpDailyReduceWorst | true | — | close the worst basket at strong loss |

## 11. Controlled compounding & profit floor

| Input | Default | Unit | Meaning |
|---|---|---|---|
| InpUseControlledCompounding | false | — | bounded equity ramp |
| InpCompoundStepPct | 5.0 | % equity growth | step per risk bump |
| InpCompoundIncrement | 0.10 | multiplier | risk added per step |
| InpCompoundCeiling | 1.50 | multiplier | maximum ramp |
| InpUseProfitFloor | false | — | protect a share of gains |
| InpProfitFloorTriggerPct | 10.0 | % peak gain | arm the floor |
| InpProfitFloorKeepPct | 40.0 | % of gains | amount kept |

## 12. Strong-trend runner

| Input | Default | Unit | Meaning |
|---|---|---|---|
| InpStrongADX | 0.0 | ADX, 0=off | use runner targets at/above this ADX |
| InpStrongTPPoints | 700 | points | runner basket TP |
| InpStrongSLPoints | 1000 | points | runner basket SL |
| InpStrongDISpread | 0.0 | DI points, 0=off | min |+DI − −DI| for the runner |

Off in the shipped presets: testing showed it helped strong GBPUSD trends but damaged
range windows. Available for regime-specific research.

## 13. Range regime

| Input | Default | Unit | Meaning |
|---|---|---|---|
| InpEnableRangeMode | false | — | fade a quiet range when ADX is low |
| InpRangeLookbackBars | 36 | bars | range lookback |
| InpRangeEdgeFrac | 0.25 | fraction | enter within this fraction of the edge |
| InpRangeTPFrac | 0.60 | fraction | target across the range |
| InpRangeStopATR | 1.20 | ×ATR | basket stop from average |
| InpRangeStepATR | 0.50 | ×ATR | add spacing |
| InpRangeMaxLevels | 2 | levels | maximum range levels |

## 14. Dashboard

The full panel shows account, risk bars, exposure, execution, **ADAPTIVE FILTERS**
(bias, regime, quality, news, thesis, risk used) and feasibility lines. The compact
panel keeps the essential risk figures for small charts.
