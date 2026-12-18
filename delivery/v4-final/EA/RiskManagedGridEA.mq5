#property copyright "Hamza Nadeem"
#property link      ""
#property version   "4.00"
#property description "Adaptive Trend-Filtered Risk-Capped Basket Grid (ATFR-CBG) for MetaTrader 5"
#property description "Quality-gated directional grid with adaptive ATR spacing, basket management,"
#property description "staged drawdown/daily/margin protection, news/spread/session filters and risk lock."

#include <Trade\Trade.mqh>
#include "RMG_Math.mqh"

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
enum ENUM_RMG_DIRECTION { RMG_DIR_BOTH = 0, RMG_DIR_BUY = 1, RMG_DIR_SELL = 2 };
enum ENUM_RMG_STEP_MODE { RMG_STEP_FIXED = 0, RMG_STEP_ATR = 1 };
enum ENUM_RMG_LOT_MODE  { RMG_LOT_FIXED = 0, RMG_LOT_RISK_PERCENT = 1, RMG_LOT_CAPPED_STEP = 2,
                          RMG_LOT_EQUITY_STEP = 3, RMG_LOT_BASKET_RISK = 4 };
enum ENUM_RMG_ENTRY_MODE { RMG_ENTRY_IMMEDIATE = 0, RMG_ENTRY_NEW_BAR = 1 };
enum ENUM_RMG_ACCT_SCALE { RMG_SCALE_AUTO = 0, RMG_SCALE_STANDARD = 1, RMG_SCALE_CENT_100 = 2 };
enum ENUM_RMG_FEASIBILITY { RMG_FEAS_REFUSE = 0, RMG_FEAS_WARN = 1 };
enum ENUM_RMG_PRESET { RMG_PRESET_CONSERVATIVE = 0, RMG_PRESET_BALANCED = 1,
                       RMG_PRESET_AGGRESSIVE = 2, RMG_PRESET_GROWTH = 3, RMG_PRESET_CUSTOM = 4 };
enum ENUM_RMG_ENGINE { RMG_ENGINE_GRID = 0, RMG_ENGINE_MOMENTUM = 1 };
enum ENUM_RMG_TP_MODE   { RMG_TP_BASKET = 0, RMG_TP_PER_TRADE = 1 };
enum ENUM_RMG_SL_MODE   { RMG_SL_PER_TRADE = 0, RMG_SL_BASKET = 1, RMG_SL_NONE = 2 };
enum ENUM_RMG_LOCK_MODE { RMG_LOCK_AUTO_NEXT_DAY = 0, RMG_LOCK_MANUAL = 1, RMG_LOCK_NONE = 2 };
enum ENUM_RMG_RISK_STATE { RMG_NORMAL = 0, RMG_CAUTION = 1, RMG_WARNING = 2, RMG_BREACH = 3, RMG_EMERGENCY = 4, RMG_LOCKED = 5 };
enum ENUM_RMG_CORNER { RMG_CORNER_TOP_LEFT = 0, RMG_CORNER_TOP_RIGHT = 1, RMG_CORNER_BOTTOM_LEFT = 2, RMG_CORNER_BOTTOM_RIGHT = 3 };

//+------------------------------------------------------------------+
//| Defaults (overridable per test build)                            |
//+------------------------------------------------------------------+
#ifndef RMG_DEF_MAX_DD
#define RMG_DEF_MAX_DD 5.0
#endif
#ifndef RMG_DEF_DAILY_LOSS
#define RMG_DEF_DAILY_LOSS 2.0
#endif
#ifndef RMG_DEF_MIN_MARGIN
#define RMG_DEF_MIN_MARGIN 200.0
#endif
#ifndef RMG_DEF_MAX_SPREAD
#define RMG_DEF_MAX_SPREAD 30
#endif
#ifndef RMG_DEF_SESSION_START
#define RMG_DEF_SESSION_START 0
#endif
#ifndef RMG_DEF_SESSION_END
#define RMG_DEF_SESSION_END 24
#endif
#ifndef RMG_DEF_FIXED_LOT
#define RMG_DEF_FIXED_LOT 0.01
#endif
#ifndef RMG_DEF_SL_MODE
#define RMG_DEF_SL_MODE RMG_SL_PER_TRADE
#endif
#ifndef RMG_DEF_TP_MODE
#define RMG_DEF_TP_MODE RMG_TP_BASKET
#endif
#ifndef RMG_DEF_TP_POINTS
#define RMG_DEF_TP_POINTS 0
#endif
#ifndef RMG_DEF_BASKET_TP
#define RMG_DEF_BASKET_TP 300
#endif
#ifndef RMG_DEF_BASKET_SL
#define RMG_DEF_BASKET_SL 1200
#endif
#ifndef RMG_DEF_USE_BE
#define RMG_DEF_USE_BE false
#endif
#ifndef RMG_DEF_USE_TRAIL
#define RMG_DEF_USE_TRAIL false
#endif

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== 0. QUICK SETUP & ACCOUNT ==="
input ENUM_RMG_PRESET InpPreset = RMG_PRESET_BALANCED; // Preset label (values come from the .set file)
input ENUM_RMG_ACCT_SCALE InpAccountScale = RMG_SCALE_AUTO; // Account scale (AUTO/STANDARD/CENT_100)
input ENUM_RMG_FEASIBILITY InpFeasibilityMode = RMG_FEAS_REFUSE; // If settings exceed the cap: refuse / warn
input string InpReportTag         = "H";         // Report tag (journal / stats filename)
input bool   InpWriteJournal      = true;        // Write trade-journal CSV in tester

input group "=== 0A. ENGINE & TARGET MODE ==="
input ENUM_RMG_ENGINE InpEngine   = RMG_ENGINE_GRID; // Strategy engine (GRID / MOMENTUM)
input int    InpMomBreakoutN       = 20;         // Momentum breakout lookback (bars)
input int    InpMomEMA             = 50;         // Momentum trend EMA period
input int    InpMomATRPeriod       = 14;         // Momentum ATR period
input double InpMomATRStop         = 2.0;        // Initial stop = ATR x
input double InpMomATRTrail        = 3.0;        // Trailing stop = ATR x (0=off)
input double InpMomATRTP           = 0.0;        // Take profit = ATR x (0=trail only)
input int    InpMomMaxPyramid      = 1;          // Max units in one direction
input double InpMomRiskPct         = 10.0;       // Risk per unit (% of equity)
input double InpMomAddR            = 1.0;        // Pyramid after this R multiple
input bool   InpTargetMode         = false;      // Target-mode instrumentation
input double InpTargetStart        = 50.0;       // Target: starting balance
input double InpTargetMoney        = 400.0;      // Target: goal balance
input int    InpHorizonDays        = 20;         // Target: horizon (reference)
input bool   InpUseADXGate         = false;      // Grid regime gate: skip strong trends
input int    InpADXPeriod          = 14;         // ADX period for the gate
input double InpADXMax             = 30.0;       // Block new baskets when ADX above this
input bool   InpAutoDirection      = false;      // Trade only with the bias-EMA trend (directional grid)
input int    InpBiasMAPeriod       = 200;        // Bias EMA period (directional mode)
input int    InpBasketMaxBars      = 0;          // Early invalidation: close losing basket after N bars (0=off)
input double InpMinEquityPct       = 0.0;        // Absolute min equity as % of initial (0=off) -> kill+lock

input group "=== 1. GENERAL SETTINGS ==="
input bool   InpEnableTrading       = true;      // Enable trading
input int    InpMagic               = 731910;    // Magic number
input string InpTradeComment        = "RMG";     // Order comment / config name
input bool   InpVerboseLog          = false;     // Verbose logging (debug only)
input string InpSymbolWhitelist     = "";        // Allowed symbols CSV (empty=all)

input group "=== 2. SYMBOL & EXECUTION ==="
input int    InpMaxSpreadPoints     = RMG_DEF_MAX_SPREAD; // Maximum spread (points, 0=off)
input int    InpSlippagePoints      = 10;        // Slippage / deviation (points)
input bool   InpUseSessionFilter    = true;      // Use session filter
input int    InpSessionStartHour    = RMG_DEF_SESSION_START; // Session start (server hour)
input int    InpSessionEndHour      = RMG_DEF_SESSION_END;   // Session end (server hour)

input group "=== 3. GRID STRATEGY ==="
input ENUM_RMG_DIRECTION InpDirection = RMG_DIR_BOTH;   // Direction
input ENUM_RMG_STEP_MODE InpStepMode  = RMG_STEP_FIXED; // Grid step mode
input int    InpStepPoints          = 200;       // Fixed grid step (points)
input ENUM_TIMEFRAMES InpATRTimeframe = PERIOD_H1; // ATR timeframe
input int    InpATRPeriod           = 14;        // ATR period
input double InpATRMultiplier       = 1.5;       // ATR multiplier
input int    InpMaxLevelsPerSide    = 5;         // Maximum grid levels per side
input int    InpMaxPositionsPerSide = 0;         // Optional extra cap per side (0=off)
input bool   InpOneSideAtATime      = false;     // Only one direction at a time
input ENUM_RMG_ENTRY_MODE InpEntryMode = RMG_ENTRY_IMMEDIATE; // Initial entry mode
input int    InpEntryCooldownSec    = 30;        // Cooldown between initial entries (s)
input int    InpAddCooldownSec      = 5;         // Cooldown between grid adds (s)
input ENUM_RMG_LOT_MODE InpLotMode  = RMG_LOT_FIXED; // Lot mode
input double InpFixedLot            = RMG_DEF_FIXED_LOT; // Fixed lot size (lots)
input double InpRiskPercent         = 0.5;       // Risk per trade (% of balance)
input double InpLotMultiplier       = 1.5;       // Capped progression multiplier
input double InpMaxLotMultiplier    = 4.0;       // Maximum progression factor
input double InpMaxLotPerOrder      = 0.10;      // Maximum lot per order (lots)
input double InpMaxTotalLots        = 0.50;      // Maximum total lots (lots)
input bool   InpUseTrendFilter      = false;     // Block adds against strong trend
input int    InpTrendMAPeriod       = 200;       // Trend EMA period

input group "=== 4. PROFIT MANAGEMENT ==="
input ENUM_RMG_TP_MODE InpTpMode    = RMG_DEF_TP_MODE; // Take-profit mode
input int    InpBasketTPPoints      = RMG_DEF_BASKET_TP; // Basket TP from average entry (points)
input double InpBasketTPMoney       = 0.0;       // Basket TP in money (0=off)
input int    InpTPPointsPerTrade    = RMG_DEF_TP_POINTS; // Per-trade TP (points, 0=off)
input ENUM_RMG_SL_MODE InpSlMode    = RMG_DEF_SL_MODE; // Stop-loss mode
input int    InpSlPointsPerTrade    = 600;       // Per-trade SL (points)
input int    InpBasketSlPoints      = RMG_DEF_BASKET_SL; // Basket SL from average entry (points)
input bool   InpUseBreakEven        = RMG_DEF_USE_BE; // Use break-even
input int    InpBreakEvenTrigger    = 200;       // Break-even trigger (points)
input int    InpBreakEvenOffset     = 10;        // Break-even offset (points)
input bool   InpUseTrailing         = RMG_DEF_USE_TRAIL; // Use trailing stop
input int    InpTrailingStart       = 300;       // Trailing start (points)
input int    InpTrailingDistance    = 150;       // Trailing distance (points)
input int    InpTrailingStep        = 20;        // Minimum SL improvement (points)

input group "=== 5. RISK MANAGEMENT ==="
input double InpMaxDrawdownPct      = RMG_DEF_MAX_DD;    // Maximum drawdown from peak equity (%)
input double InpDailyLossPct        = RMG_DEF_DAILY_LOSS; // Maximum daily loss (%)
input double InpMinMarginLevelPct   = RMG_DEF_MIN_MARGIN; // Minimum margin level (%)
input bool   InpHardCloseOnBreach   = true;      // Hard close-all on breach
input double InpCautionSharePct     = 50.0;      // Caution at this % of a limit
input double InpWarningSharePct     = 80.0;      // Block new risk at this % of a limit
input double InpBlockSharePct       = 95.0;      // Risk-reducing only at this % of daily limit
input bool   InpDailyReduceWorst    = true;      // Close the worst basket at strong daily loss
input ENUM_RMG_LOCK_MODE InpRiskLockMode = RMG_LOCK_AUTO_NEXT_DAY; // Lock after breach
input bool   InpReanchorPeakOnClose = false;     // Re-anchor peak after close-all (weakens cap)

input group "=== 6. GROWTH ENGINE & ENTRY QUALITY ==="
input bool   InpUseEquityScaling    = false;     // Compound lot with equity (capped)
input double InpEquityScaleStepPct  = 25.0;      // Equity growth (%) per lot step
input double InpRiskPerBasketPct    = 0.0;       // Size basket to this worst-case risk % (0=off)
input double InpProfitLockTriggerPct= 20.0;      // Lock-in after equity grows this % from start
input double InpRiskShareAfterLockPct=50.0;      // Risk share kept after lock-in (%)
input bool   InpDDThrottle          = false;     // Scale risk down as drawdown grows
input double InpDDThrottleFloor     = 0.10;      // Min risk fraction at the DD cap
input int    InpLossCooldownSec     = 0;         // Cooldown after a losing exit (s, 0=off)
input bool   InpUsePullbackEntry    = false;     // Require pullback / mean-reversion confirm
input int    InpPullbackMAPeriod    = 20;        // Pullback EMA period
input bool   InpUseVolRegime        = false;     // Volatility-regime gate for new entries
input int    InpMinATRPoints        = 0;         // Min ATR (points, 0=off)
input int    InpMaxATRPoints        = 0;         // Max ATR (points, 0=off)
input bool   InpUseSpreadATRRatio   = false;     // Require spread <= ratio * ATR
input double InpMaxSpreadATRRatio   = 0.15;      // Max spread / ATR ratio
input bool   InpGrowthProfileAck    = false;     // ACK: acknowledge risk above signed checklist

input group "=== 7. DASHBOARD SETTINGS ==="
input bool   InpShowPanel           = true;      // Show dashboard
input ENUM_RMG_CORNER InpPanelCorner = RMG_CORNER_TOP_LEFT; // Dashboard corner

input group "=== 8. ADAPTIVE TREND FILTER (ATFR) ==="
input bool   InpUseQualityGate      = false;     // Require the combined entry quality score
input bool   InpUseTrendBias        = false;     // Require higher-timeframe EMA bias
input ENUM_TIMEFRAMES InpTrendTF    = PERIOD_H4; // Bias EMA timeframe
input int    InpTrendEMA            = 200;       // Trend bias EMA period
input bool   InpUseADXRegime        = false;     // Use ADX regime state
input ENUM_TIMEFRAMES InpRegimeTF   = PERIOD_H1; // ADX regime timeframe
input int    InpRegimeADXPeriod     = 14;        // ADX period (regime)
input double InpADXTrendMin         = 22.0;      // ADX at/above this = trending
input double InpADXRangeMax         = 20.0;      // ADX at/below this = ranging
input bool   InpRequireDIAlign      = true;      // Require +DI/-DI aligned with the side
input bool   InpRangeMeanReversion  = false;     // Allow controlled counter-trend in range
input bool   InpUseRSIPullback      = false;     // Require RSI pullback confirmation
input int    InpRSIPeriod           = 14;        // RSI period
input double InpRSIBuyMax           = 45.0;      // Long pullback: RSI at/below
input double InpRSISellMin          = 55.0;      // Short pullback: RSI at/above
input double InpQualityMinScore     = 60.0;      // Minimum entry quality score (0-100)
input double InpWeightTrend         = 30.0;      // Quality weight: trend alignment
input double InpWeightADX           = 20.0;      // Quality weight: regime
input double InpWeightRSI           = 20.0;      // Quality weight: pullback
input double InpWeightATR           = 15.0;      // Quality weight: volatility state
input double InpWeightSpread        = 15.0;      // Quality weight: spread
input bool   InpUseThesisInvalidation = false;   // Stop adds when the thesis is invalid
input bool   InpCloseOnInvalidation = false;     // Close the basket on a hard invalidation
input double InpMinBiasDistATR      = 0.0;       // Min |close - EMA| distance (x ATR, 0=off)
input int    InpBiasSlopeBars       = 0;         // EMA slope lookback (bars, 0=off)
input double InpMinBiasSlopeATR     = 0.0;       // Min EMA slope (x ATR, 0=off)
input double InpStepMinPoints       = 0.0;       // Adaptive step floor (points, 0=off)
input double InpStepMaxPoints       = 0.0;       // Adaptive step ceiling (points, 0=off)

input group "=== 9. NEWS / EVENT PROTECTION ==="
input bool   InpUseNewsFilter       = false;     // Block entries around high-impact news
input bool   InpNewsUseCalendar     = false;     // Use the built-in MT5 economic calendar
input string InpNewsCSV             = "";        // Optional CSV (Common\Files): date,currency,importance
input int    InpNewsMinImportance   = 3;         // Minimum importance (1 low, 2 medium, 3 high)
input int    InpNewsBlockBeforeMin  = 30;        // Block this many minutes before
input int    InpNewsBlockAfterMin   = 30;        // Block this many minutes after
input int    InpNewsLookaheadDays   = 7;         // Calendar look-ahead window (days)

input group "=== 10. BASKET MANAGEMENT ==="
input bool   InpUseBasketBE         = false;     // Move the whole basket to breakeven
input int    InpBasketBETrigger     = 150;       // Basket BE trigger (points from average)
input int    InpBasketBEOffset      = 5;         // Basket BE offset (points)
input bool   InpUseBasketTrail      = false;     // Trail the whole basket
input int    InpBasketTrailStart    = 300;       // Basket trail start (points)
input int    InpBasketTrailDist     = 120;       // Basket trail distance (points)
input bool   InpUseBasketPartial    = false;     // Take partial basket profit
input double InpBasketPartialAtR    = 1.0;       // Partial trigger as a multiple of basket SL
input double InpBasketPartialPct    = 50.0;      // Partial close volume (%)
input double InpMaxBasketLossPct    = 0.0;       // Stop adding when basket loss exceeds this % equity
input double InpStrongADX           = 0.0;       // ADX at/above this = strong trend runner (0=off)
input int    InpStrongTPPoints      = 700;       // Runner basket TP (points)
input int    InpStrongSLPoints      = 1000;      // Runner basket SL (points)
input double InpStrongDISpread      = 0.0;       // Min |+DI - -DI| for the runner (0=off)

input group "=== 11. CONTROLLED COMPOUNDING & PROFIT FLOOR ==="
input bool   InpUseControlledCompounding = false; // Gradual, bounded compounding
input double InpCompoundStepPct     = 5.0;       // Equity growth step (%) per risk bump
input double InpCompoundIncrement   = 0.10;      // Risk multiplier added per step
input double InpCompoundCeiling     = 1.50;      // Maximum compounding multiplier
input bool   InpUseProfitFloor      = false;     // Protect a share of gains at the equity high-water mark
input double InpProfitFloorTriggerPct = 10.0;    // Arm the floor after this peak gain (%)
input double InpProfitFloorKeepPct  = 40.0;      // Share of peak gains to keep (%)

input group "=== 12. RANGE REGIME (MEAN-REVERSION) ==="
input bool   InpEnableRangeMode     = false;     // Fade a quiet range when ADX is low
input int    InpRangeLookbackBars   = 36;        // Range lookback (regime-TF bars)
input double InpRangeEdgeFrac       = 0.25;      // Enter within this fraction of the range edge
input double InpRangeTPFrac         = 0.60;      // Target at this fraction across the range
input double InpRangeStopATR        = 1.20;      // Basket stop from average (x ATR)
input double InpRangeStepATR        = 0.50;      // Add spacing (x ATR)
input int    InpRangeMaxLevels      = 2;         // Maximum range-mode levels

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
CTrade   g_trade;
int      g_atrHandle   = INVALID_HANDLE;
int      g_emaHandle   = INVALID_HANDLE;
double   g_point       = 0.0;
int      g_digits      = 0;
double   g_tickSize    = 0.0;
double   g_tickValue   = 0.0;
double   g_volMin      = 0.0;
double   g_volMax      = 0.0;
double   g_volStep     = 0.0;
long     g_stopsLevel  = 0;
bool     g_netting     = false;
string   g_gvPrefix    = "";

double   g_peak        = 0.0;
double   g_dayBase     = 0.0;
int      g_dayKey      = 0;
bool     g_locked      = false;
bool     g_breachLatched = false;
ENUM_RMG_RISK_STATE g_state = RMG_NORMAL;

int      g_buyLevels   = 0;
int      g_sellLevels  = 0;
datetime g_lastEntry   = 0;
datetime g_lastAddBuy  = 0;
datetime g_lastAddSell = 0;
datetime g_lastDash    = 0;
datetime g_lastCloseAttempt = 0;
int      g_savedBuy    = -1;
int      g_savedSell   = -1;

string   g_resetButton    = "RMG_BTN_RESET";
string   g_closeButton    = "RMG_BTN_CLOSE";
string   g_collapseButton = "RMG_BTN_COLLAPSE";
string   g_panelPrefix    = "RMG_PNL_";

int      g_mMaxPositions = 0;
double   g_mMaxLots      = 0.0;
double   g_mMaxDD        = 0.0;
double   g_mMaxSpread    = 0.0;
int      g_mBreaches     = 0;
int      g_mBasketTP     = 0;
int      g_mBasketSL     = 0;
int      g_mOrders       = 0;
int      g_mFailed       = 0;

//--- Work Package H state
double   g_acctScale     = 1.0;      // 1 = standard, 100 = cent (display only)
bool     g_isCent        = false;
int      g_pullbackHandle= INVALID_HANDLE;

double   g_worstCasePct  = 0.0;      // configured basket worst case, % of equity
int      g_maxSafeLevels = 0;        // largest level count that fits the cap
double   g_minBalForCfg  = 0.0;      // min equity for the configured levels
double   g_minBalAtMinLot= 0.0;      // min equity for N levels at minimum lot
bool     g_feasible      = true;
bool     g_growthBanner  = false;    // caps above the approved 5%/2%

double   g_startEquity   = 0.0;
double   g_profitLockBase= 0.0;
double   g_effRiskPct    = 0.0;
int      g_lockEvents    = 0;
int      g_riskLocks     = 0;
bool     g_profitLocked  = false;

double   g_sumWin        = 0.0;
double   g_sumLossAbs    = 0.0;
int      g_cntWin        = 0;
int      g_cntLoss       = 0;
double   g_sumSpreadCost = 0.0;
long     g_timeInMarket  = 0;        // seconds with >=1 EA position
long     g_timeTotal     = 0;        // seconds covered by ticks
datetime g_lastTickTime  = 0;
double   g_worstBasket   = 0.0;      // most negative floating basket P/L seen
double   g_dailyWorstPct = 0.0;
int      g_levelFills[64];           // entries per grid level
int      g_basketId      = 0;
bool     g_basketOpenBuy = false;
bool     g_basketOpenSell= false;

//--- Momentum engine + target mode (v3.0)
ENUM_RMG_ENGINE g_engine = RMG_ENGINE_GRID;
int      g_momEMAHandle  = INVALID_HANDLE;
int      g_momATRHandle  = INVALID_HANDLE;
int      g_adxHandle     = INVALID_HANDLE;
int      g_biasHandle    = INVALID_HANDLE;
datetime g_buyStartTime  = 0;
datetime g_sellStartTime = 0;
bool     g_killed        = false;
int      g_momDir        = 0;
int      g_momUnits      = 0;
double   g_momExtreme    = 0.0;
double   g_momEntryPrice = 0.0;
double   g_momRiskDist   = 0.0;
datetime g_momEntryTime  = 0;
bool     g_targetOn      = false;
double   g_targetStartMoney = 0.0;
double   g_targetMoney   = 0.0;
datetime g_targetStartTime = 0;
bool     g_targetReached = false;
int      g_targetDay     = -1;
double   g_initBalance   = 0.0;
int      g_curLossStreak = 0;
int      g_maxLossStreak = 0;
double   g_maxMarginPct  = 0.0;
double   g_minMarginLevel = 0.0;
datetime g_cooldownUntil = 0;

//--- ATFR-CBG v4 state
int      g_rsiHandle     = INVALID_HANDLE;
double   g_qualityScore  = 0.0;
int      g_biasNow       = 0;
int      g_regimeNow     = 0;
bool     g_newsBlocked   = false;
bool     g_partialBuy    = false;
bool     g_partialSell   = false;
double   g_compBase      = 0.0;
bool     g_profitFloorArmed = false;
double   g_profitFloorValue = 0.0;
int      g_dailyStage    = 0;
int      g_qualityBlocks = 0;
int      g_newsBlocks    = 0;
int      g_invalidations = 0;
int      g_partialEvents = 0;

datetime g_newsTime[256];
string   g_newsCur[256];
int      g_newsImp[256];
int      g_newsCount     = 0;
datetime g_lastNewsLoad  = 0;

bool     g_rangeBasket   = false;
int      g_rangeSide     = 0;
double   g_rangeTPPrice  = 0.0;
double   g_rangeSLPoints = 0.0;
double   g_dynTP[2];
double   g_dynSL[2];
bool     g_symbolAllowed = true;

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
double Ask() { return SymbolInfoDouble(_Symbol, SYMBOL_ASK); }
double Bid() { return SymbolInfoDouble(_Symbol, SYMBOL_BID); }

string StateName(const ENUM_RMG_RISK_STATE s)
  {
   switch(s)
     {
      case RMG_NORMAL: return "NORMAL";
      case RMG_CAUTION: return "CAUTION";
      case RMG_WARNING: return "WARNING";
      case RMG_BREACH: return "BREACH";
      case RMG_EMERGENCY: return "EMERGENCY";
      case RMG_LOCKED: return "LOCKED";
     }
   return "UNKNOWN";
  }

string DirectionName()
  {
   if(InpDirection == RMG_DIR_BUY) return "BUY ONLY";
   if(InpDirection == RMG_DIR_SELL) return "SELL ONLY";
   return "BOTH";
  }
string TpName() { return (InpTpMode == RMG_TP_BASKET) ? "BASKET" : "PER TRADE"; }
string SlName()
  {
   if(InpSlMode == RMG_SL_BASKET) return "BASKET";
   if(InpSlMode == RMG_SL_NONE) return "NONE";
   return "PER TRADE";
  }
string TimeframeName()
  {
   string s = EnumToString(_Period);
   if(StringFind(s, "PERIOD_") == 0)
      return StringSubstr(s, 7);
   return s;
  }

#ifndef RMG_UI_SHOT
void ShotStatus(const string t) { }
#endif

void Log(const string text) { PrintFormat("[RMG] %s", text); }
void LogVerbose(const string text) { if(InpVerboseLog) PrintFormat("[RMG][v] %s", text); }

void LogSpreadBlock()
  {
   static datetime last = 0;
   if(TimeCurrent() - last < 60) return;
   last = TimeCurrent();
   Log(StringFormat("Entry blocked: spread %d > limit %d points.",
                    (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD), InpMaxSpreadPoints));
  }
void LogSessionBlock()
  {
   static datetime last = 0;
   if(TimeCurrent() - last < 60) return;
   last = TimeCurrent();
   Log(StringFormat("Entry blocked: outside session %02d:00-%02d:00 server time.",
                    InpSessionStartHour, InpSessionEndHour));
  }
void LogVolumeBlock()
  {
   static datetime last = 0;
   if(TimeCurrent() - last < 60) return;
   last = TimeCurrent();
   Log("Entry blocked: normalised volume is zero.");
  }

//+------------------------------------------------------------------+
//| Persistence                                                      |
//+------------------------------------------------------------------+
void Persist(const string key, const double value) { GlobalVariableSet(g_gvPrefix + key, value); }
double LoadDouble(const string key, const double fallback)
  {
   if(GlobalVariableCheck(g_gvPrefix + key))
      return GlobalVariableGet(g_gvPrefix + key);
   return fallback;
  }
void SavePeak() { Persist("PEAK", g_peak); }
void SaveDay() { Persist("DAYKEY", (double)g_dayKey); Persist("DAYBASE", g_dayBase); }
void SaveLock() { Persist("LOCK", g_locked ? 1.0 : 0.0); }
void SaveLevels()
  {
   if(g_buyLevels == g_savedBuy && g_sellLevels == g_savedSell) return;
   Persist("BL", (double)g_buyLevels);
   Persist("SL", (double)g_sellLevels);
   g_savedBuy = g_buyLevels;
   g_savedSell = g_sellLevels;
  }

//+------------------------------------------------------------------+
//| Position queries                                                 |
//+------------------------------------------------------------------+
bool IsOurPosition()
  {
   if(PositionGetString(POSITION_SYMBOL) != _Symbol) return false;
   if(PositionGetInteger(POSITION_MAGIC) != (long)InpMagic) return false;
   return true;
  }

int CountPositions(const int type)
  {
   int n = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;
      if(type >= 0 && (int)PositionGetInteger(POSITION_TYPE) != type) continue;
      n++;
     }
   return n;
  }
int CountAllPositions() { return CountPositions(-1); }

double TotalLots(const int type)
  {
   double lots = 0.0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;
      if(type >= 0 && (int)PositionGetInteger(POSITION_TYPE) != type) continue;
      lots += PositionGetDouble(POSITION_VOLUME);
     }
   return lots;
  }

double LastEntryPrice(const int type)
  {
   double result = 0.0;
   bool found = false;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;
      if((int)PositionGetInteger(POSITION_TYPE) != type) continue;
      double p = PositionGetDouble(POSITION_PRICE_OPEN);
      if(!found) { result = p; found = true; }
      else if(type == POSITION_TYPE_BUY) result = MathMin(result, p);
      else result = MathMax(result, p);
     }
   return result;
  }

bool BasketStats(const int type, double &avgPrice, double &totalVol, double &profit)
  {
   double prices[128], volumes[128];
   int n = 0;
   profit = 0.0;
   for(int i = PositionsTotal() - 1; i >= 0 && n < 128; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;
      if((int)PositionGetInteger(POSITION_TYPE) != type) continue;
      prices[n] = PositionGetDouble(POSITION_PRICE_OPEN);
      volumes[n] = PositionGetDouble(POSITION_VOLUME);
      profit += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
      n++;
     }
   totalVol = 0.0;
   avgPrice = 0.0;
   for(int i = 0; i < n; i++) totalVol += volumes[i];
   if(n > 0) avgPrice = RMG_BasketAverage(prices, volumes, n);
   return (n > 0);
  }

//+------------------------------------------------------------------+
//| Validation                                                       |
//+------------------------------------------------------------------+
bool SymbolAllowed()
  {
   if(StringLen(InpSymbolWhitelist) == 0) return true;
   string want = _Symbol;
   StringToUpper(want);
   string parts[];
   int n = StringSplit(InpSymbolWhitelist, ',', parts);
   for(int i = 0; i < n; i++)
     {
      string s = parts[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      StringToUpper(s);
      if(s == want) return true;
     }
   return false;
  }

bool ValidateSymbol()
  {
   g_point    = SymbolInfoDouble(_Symbol, SYMBOL_POINT);   g_digits   = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   g_tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   g_tickValue= SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   g_volMin   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   g_volMax   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   g_volStep  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   g_stopsLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);

   if(g_point <= 0.0 || g_digits < 0 || g_digits > 10) { Log("Symbol validation failed: point/digits."); return false; }
   if(g_tickSize <= 0.0 || g_tickValue <= 0.0) { Log("Symbol validation failed: tick size/value."); return false; }
   if(g_volMin <= 0.0 || g_volMax < g_volMin || g_volStep <= 0.0) { Log("Symbol validation failed: volume limits."); return false; }
   if(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) != SYMBOL_TRADE_MODE_FULL)
      Log("Warning: symbol trading mode is not full; trading may be rejected.");
   if(Bars(_Symbol, _Period) < 100) Log("Warning: fewer than 100 bars loaded.");
   g_netting = (AccountInfoInteger(ACCOUNT_MARGIN_MODE) == ACCOUNT_MARGIN_MODE_RETAIL_NETTING);
   return true;
  }

bool ValidateInputs()
  {
   if(InpMaxDrawdownPct <= 0.0 || InpMaxDrawdownPct > 95.0) { Log("Input error: drawdown range."); return false; }
   if(InpDailyLossPct <= 0.0 || InpDailyLossPct > 50.0) { Log("Input error: daily loss range."); return false; }
   if(InpMinMarginLevelPct < 100.0) { Log("Input error: margin level."); return false; }
   if(InpCautionSharePct <= 0.0 || InpCautionSharePct >= InpWarningSharePct || InpWarningSharePct >= 100.0)
     { Log("Input error: 0 < caution < warning < 100."); return false; }
   if(InpMaxLevelsPerSide < 1) { Log("Input error: levels."); return false; }
   if(InpStepMode == RMG_STEP_FIXED && InpStepPoints < 1) { Log("Input error: step."); return false; }
   if(InpFixedLot <= 0.0) { Log("Input error: lot."); return false; }
   if(InpMaxLotPerOrder <= 0.0 || InpMaxTotalLots <= 0.0 || InpMaxTotalLots < InpMaxLotPerOrder)
     { Log("Input error: lot caps."); return false; }
   if(InpBasketTPPoints < 0 || InpBasketTPMoney < 0.0 || InpTPPointsPerTrade < 0)
     { Log("Input error: targets."); return false; }
   if(InpEntryCooldownSec < 0 || InpAddCooldownSec < 0) { Log("Input error: cooldown."); return false; }
   if(InpMaxSpreadPoints < 0) { Log("Input error: spread."); return false; }
   if(InpSessionStartHour < 0 || InpSessionStartHour > 24 || InpSessionEndHour < 0 || InpSessionEndHour > 24)
     { Log("Input error: session hours."); return false; }
   if(InpRiskPerBasketPct < 0.0 || InpRiskPerBasketPct > 100.0)
     { Log("Input error: risk per basket must be 0..100%."); return false; }
   if(InpUseEquityScaling && InpEquityScaleStepPct <= 0.0)
     { Log("Input error: equity-scale step must be > 0."); return false; }
   if(InpProfitLockTriggerPct < 0.0) { Log("Input error: profit-lock trigger."); return false; }
   if(InpRiskShareAfterLockPct <= 0.0 || InpRiskShareAfterLockPct > 100.0)
     { Log("Input error: risk share after lock must be 0..100%."); return false; }
   if(InpPullbackMAPeriod < 2) { Log("Input error: pullback EMA period."); return false; }
   if(InpMaxSpreadATRRatio < 0.0) { Log("Input error: spread/ATR ratio."); return false; }
   if(InpBlockSharePct <= InpWarningSharePct || InpBlockSharePct > 100.0)
     { Log("Input error: block share must be > warning share and <= 100."); return false; }
   if(InpQualityMinScore < 0.0 || InpQualityMinScore > 100.0)
     { Log("Input error: quality threshold."); return false; }
   if(InpWeightTrend < 0.0 || InpWeightADX < 0.0 || InpWeightRSI < 0.0 || InpWeightATR < 0.0 || InpWeightSpread < 0.0)
     { Log("Input error: quality weights."); return false; }
   if(InpTrendEMA < 2 || InpRegimeADXPeriod < 2 || InpRSIPeriod < 2)
     { Log("Input error: indicator periods."); return false; }
   if(InpStepMinPoints > 0.0 && InpStepMaxPoints > 0.0 && InpStepMinPoints > InpStepMaxPoints)
     { Log("Input error: step bounds."); return false; }
   if(InpUseControlledCompounding &&
      (InpCompoundStepPct <= 0.0 || InpCompoundIncrement < 0.0 || InpCompoundCeiling < 1.0))
     { Log("Input error: compounding."); return false; }
   if(InpUseProfitFloor &&
      (InpProfitFloorTriggerPct <= 0.0 || InpProfitFloorKeepPct < 0.0 || InpProfitFloorKeepPct > 100.0))
     { Log("Input error: profit floor."); return false; }
   if(InpNewsBlockBeforeMin < 0 || InpNewsBlockAfterMin < 0)
     { Log("Input error: news window."); return false; }
   if(InpUseBasketPartial && (InpBasketPartialPct <= 0.0 || InpBasketPartialPct >= 100.0))
     { Log("Input error: partial percent."); return false; }
   if(InpMaxBasketLossPct < 0.0) { Log("Input error: basket loss."); return false; }
   if(InpEnableRangeMode &&
      (InpRangeLookbackBars < 5 || InpRangeEdgeFrac <= 0.0 || InpRangeEdgeFrac >= 0.5 ||
       InpRangeTPFrac <= 0.3 || InpRangeTPFrac >= 0.95 || InpRangeStopATR <= 0.0 ||
       InpRangeStepATR <= 0.0 || InpRangeMaxLevels < 1))
     { Log("Input error: range-mode settings."); return false; }
   if(InpStrongADX < 0.0 || InpStrongTPPoints < 0 || InpStrongSLPoints < 0)
     { Log("Input error: strong-trend targets."); return false; }
   return true;
  }

//+------------------------------------------------------------------+
//| Filters                                                          |
//+------------------------------------------------------------------+
bool SpreadOK()
  {
   if(InpMaxSpreadPoints <= 0) return true;
   return RMG_SpreadAllowed(SymbolInfoInteger(_Symbol, SYMBOL_SPREAD), InpMaxSpreadPoints);
  }
bool SessionOK()
  {
   if(!InpUseSessionFilter) return true;
   MqlDateTime p;
   TimeToStruct(TimeCurrent(), p);
   return RMG_InSession(p.hour, InpSessionStartHour, InpSessionEndHour);
  }
bool TerminalReady()
  {
   if(!InpEnableTrading) return false;
   if(!g_symbolAllowed) return false;
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) return false;
   if(!MQLInfoInteger(MQL_TRADE_ALLOWED)) return false;
   if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED)) return false;
   if(!AccountInfoInteger(ACCOUNT_TRADE_EXPERT)) return false;
   if(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) != SYMBOL_TRADE_MODE_FULL) return false;
   return true;
  }
bool CanCreateRisk()
  {
   return (!g_locked && g_dailyStage < 3 && g_state != RMG_WARNING && g_state != RMG_BREACH &&
           g_state != RMG_EMERGENCY && g_state != RMG_LOCKED);
  }

//+------------------------------------------------------------------+
//| ATFR-CBG filters and quality model                               |
//+------------------------------------------------------------------+
double ATRPointsNow()
  {
   double b[1];
   if(g_atrHandle != INVALID_HANDLE && CopyBuffer(g_atrHandle, 0, 1, 1, b) == 1 && g_point > 0.0)
      return b[0] / g_point;
   return 0.0;
  }

double RSIValueNow()
  {
   double b[1];
   if(g_rsiHandle != INVALID_HANDLE && CopyBuffer(g_rsiHandle, 0, 1, 1, b) == 1)
      return b[0];
   return 0.0;
  }

int RegimeNow()
  {
   double b[1];
   if(g_adxHandle == INVALID_HANDLE || CopyBuffer(g_adxHandle, 0, 1, 1, b) != 1)
      return 0;
   if(b[0] >= InpADXTrendMin) return 1;
   if(b[0] <= InpADXRangeMax) return 2;
   return 0;
  }

double ADXValueNow()
  {
   double b[1];
   if(g_adxHandle != INVALID_HANDLE && CopyBuffer(g_adxHandle, 0, 1, 1, b) == 1)
      return b[0];
   return 0.0;
  }

void SetEntryTargets(const int type)
  {
   int idx = (type == POSITION_TYPE_BUY ? 0 : 1);
   double adx = ADXValueNow();
   double diSpread = 0.0;
   if(g_adxHandle != INVALID_HANDLE)
     {
      double dp[1], dm[1];
      if(CopyBuffer(g_adxHandle, 1, 1, 1, dp) == 1 && CopyBuffer(g_adxHandle, 2, 1, 1, dm) == 1)
         diSpread = MathAbs(dp[0] - dm[0]);
     }
   bool strong = (InpStrongADX > 0.0 && adx >= InpStrongADX &&
                  (InpStrongDISpread <= 0.0 || diSpread >= InpStrongDISpread));
   g_dynTP[idx] = strong ? (double)InpStrongTPPoints : 0.0;
   g_dynSL[idx] = strong ? (double)InpStrongSLPoints : 0.0;
   Persist(idx == 0 ? "DTPB" : "DTPS", g_dynTP[idx]);
   Persist(idx == 0 ? "DSLB" : "DSLS", g_dynSL[idx]);
  }

int DailyStageNow()
  {
   double loss = RMG_LossPct(g_dayBase, AccountInfoDouble(ACCOUNT_EQUITY));
   return RMG_DailyStage(loss, InpDailyLossPct, InpCautionSharePct, InpWarningSharePct, InpBlockSharePct);
  }

double RiskThrottleFactor()
  {
   double f = 1.0;
   if(InpDDThrottle && InpMaxDrawdownPct > 0.0)
     {
      double dd = RMG_DrawdownPct(g_peak, AccountInfoDouble(ACCOUNT_EQUITY));
      f = RMG_Clamp(1.0 - dd / InpMaxDrawdownPct, InpDDThrottleFloor, 1.0);
     }
   int st = DailyStageNow();
   if(st >= 3) f = 0.0;
   else if(st == 2) f *= 0.30;
   else if(st == 1) f *= 0.70;
   return RMG_Clamp(f, 0.0, 1.0);
  }

void AddNewsEvent(const datetime t, const string cur, const int imp)
  {
   if(t <= 0 || g_newsCount >= 256) return;
   g_newsTime[g_newsCount]  = t;
   g_newsCur[g_newsCount]   = cur;
   g_newsImp[g_newsCount]   = imp;
   g_newsCount++;
  }

void LoadNewsCSV()
  {
   if(StringLen(InpNewsCSV) == 0) return;
   int h = FileOpen(InpNewsCSV, FILE_READ | FILE_CSV | FILE_ANSI | FILE_COMMON, ',');
   if(h == INVALID_HANDLE) { Log(StringFormat("[NEWS] CSV not found: %s", InpNewsCSV)); return; }
   while(!FileIsEnding(h) && g_newsCount < 256)
     {
      string d = FileReadString(h);
      if(StringLen(d) < 8) continue;
      if(StringGetCharacter(d, 0) == '#') { FileReadString(h); FileReadString(h); continue; }
      string cur = FileReadString(h);
      string imp = FileReadString(h);
      datetime t = StringToTime(d);
      int im = (int)StringToInteger(imp);
      if(t > 0 && im >= InpNewsMinImportance) AddNewsEvent(t, cur, im);
     }
   FileClose(h);
  }

void LoadNews()
  {
   g_newsCount = 0;
   if(InpUseNewsFilter && InpNewsUseCalendar)
     {
      string baseCur = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_BASE);
      string profCur = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_PROFIT);
      string curs[4];
      int nc = 0;
      if(StringLen(baseCur) > 0) { curs[nc] = baseCur; nc++; }
      if(StringLen(profCur) > 0 && profCur != baseCur) { curs[nc] = profCur; nc++; }
      datetime from = TimeCurrent() - 86400 * 2;
      datetime to   = TimeCurrent() + 86400 * InpNewsLookaheadDays;
      for(int c = 0; c < nc; c++)
        {
         MqlCalendarValue vals[];
         int n = CalendarValueHistory(vals, from, to, NULL, curs[c]);
         if(n <= 0) continue;
         int limit = (int)MathMin(n, 500);
         for(int i = 0; i < limit && g_newsCount < 256; i++)
           {
            MqlCalendarEvent ev;
            if(!CalendarEventById(vals[i].event_id, ev)) continue;
            if((int)ev.importance < InpNewsMinImportance) continue;
            AddNewsEvent(vals[i].time, curs[c], (int)ev.importance);
           }
        }
     }
   if(InpUseNewsFilter) LoadNewsCSV();
   g_lastNewsLoad = TimeCurrent();
   if(InpUseNewsFilter)
      Log(StringFormat("[NEWS] loaded %d events (calendar=%s csv=%s)",
                       g_newsCount, InpNewsUseCalendar ? "on" : "off",
                       StringLen(InpNewsCSV) > 0 ? InpNewsCSV : "off"));
  }

bool NewsBlocks()
  {
   if(!InpUseNewsFilter) return false;
   datetime now = TimeCurrent();
   for(int i = 0; i < g_newsCount; i++)
     {
      if(g_newsImp[i] < InpNewsMinImportance) continue;
      if(RMG_NewsWindow(now, g_newsTime[i], InpNewsBlockBeforeMin * 60, InpNewsBlockAfterMin * 60))
         return true;
     }
   return false;
  }

bool ThesisValid(const int side)
  {
   if(!InpUseThesisInvalidation) return true;
   int bias = TrendBiasDir();
   if(bias != 0 && bias != side) return false;
   if(InpUseADXRegime && InpRequireDIAlign && g_adxHandle != INVALID_HANDLE)
     {
      double dp[1], dm[1];
      if(CopyBuffer(g_adxHandle, 1, 1, 1, dp) == 1 && CopyBuffer(g_adxHandle, 2, 1, 1, dm) == 1)
         if(!RMG_DIAlignOK(dp[0], dm[0], side)) return false;
     }
   return true;
  }

bool ThesisHardInvalid(const int side)
  {
   if(!InpUseThesisInvalidation) return false;
   int bias = TrendBiasDir();
   return (bias != 0 && bias != side);
  }

bool EntryQualityGate(const int want, double &score)
  {
   score = 0.0;
   if(!InpUseQualityGate && !InpUseTrendBias && !InpUseADXRegime && !InpUseRSIPullback)
     { score = 100.0; return true; }

   int bias = TrendBiasDir();
   g_biasNow = bias;
   bool trendOk = (bias == want);
   if(InpUseTrendBias && !trendOk) { score = 0.0; return false; }

   if(InpUseTrendBias && (InpMinBiasDistATR > 0.0 || (InpBiasSlopeBars > 0 && InpMinBiasSlopeATR > 0.0)))
     {
      double emaBuf[1];
      if(CopyBuffer(g_biasHandle, 0, 1, 1, emaBuf) == 1)
        {
         double atrPrice = ATRPointsNow() * g_point;
         double slope = 0.0;
         if(InpBiasSlopeBars > 0)
           {
            double bs[];
            if(CopyBuffer(g_biasHandle, 0, 1, InpBiasSlopeBars + 1, bs) == InpBiasSlopeBars + 1)
               slope = bs[0] - bs[InpBiasSlopeBars];
           }
         if(!RMG_BiasFilterOK(iClose(_Symbol, _Period, 1), emaBuf[0], atrPrice, want,
                              InpMinBiasDistATR, slope, InpMinBiasSlopeATR))
           { score = 0.0; return false; }
        }
     }

   int regime = RegimeNow();
   g_regimeNow = regime;
   bool diOk = true;
   if(InpUseADXRegime && InpRequireDIAlign && g_adxHandle != INVALID_HANDLE)
     {
      double dp[1], dm[1];
      if(CopyBuffer(g_adxHandle, 1, 1, 1, dp) == 1 && CopyBuffer(g_adxHandle, 2, 1, 1, dm) == 1)
         diOk = RMG_DIAlignOK(dp[0], dm[0], want);
     }
   bool adxOk = true;
   if(InpUseADXRegime)
     {
      adxOk = (regime == 1);
      if(!adxOk && InpRangeMeanReversion && regime == 2) adxOk = true;
      adxOk = adxOk && diOk;
     }

   double rsi = RSIValueNow();
   bool rsiOk = true;
   if(InpUseRSIPullback && rsi > 0.0)
      rsiOk = RMG_RSIPullbackOK(rsi, want, InpRSIBuyMax, InpRSISellMin);

   double atrPts = ATRPointsNow();
   bool atrOk = true;
   if(atrPts > 0.0)
     {
      if(InpMinATRPoints > 0 && atrPts < (double)InpMinATRPoints) atrOk = false;
      if(InpMaxATRPoints > 0 && atrPts > (double)InpMaxATRPoints) atrOk = false;
     }

   bool spreadOk = SpreadOK();

   score = RMG_QualityScore(trendOk, InpWeightTrend, adxOk, InpWeightADX, rsiOk, InpWeightRSI,
                            atrOk, InpWeightATR, spreadOk, InpWeightSpread);
   if(InpUseADXRegime && !adxOk) return false;
   if(InpUseQualityGate && score < InpQualityMinScore) return false;
   return true;
  }

double SideFloatingProfit(const int type)
  {
   double total = 0.0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;
      if(type >= 0 && (int)PositionGetInteger(POSITION_TYPE) != type) continue;
      total += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
     }
   return total;
  }

bool ReduceWorstBasket()
  {
   double pb = (CountPositions(POSITION_TYPE_BUY) > 0 ? SideFloatingProfit(POSITION_TYPE_BUY) : 0.0);
   double ps = (CountPositions(POSITION_TYPE_SELL) > 0 ? SideFloatingProfit(POSITION_TYPE_SELL) : 0.0);
   if(pb >= 0.0 && ps >= 0.0) return false;
   int type = (pb <= ps) ? POSITION_TYPE_BUY : POSITION_TYPE_SELL;
   Log(StringFormat("[DAILY] risk-reducing close: %s basket %.2f",
                    type == POSITION_TYPE_BUY ? "BUY" : "SELL",
                    type == POSITION_TYPE_BUY ? pb : ps));
   return CloseSide(type, "daily risk reduce");
  }

void ApplyDailyRiskActions()
  {
   if(g_locked) return;
   g_dailyStage = DailyStageNow();
   if(g_dailyStage < 2 || g_dailyStage >= 4 || !InpDailyReduceWorst) return;
   static datetime lastReduce = 0;
   if(TimeCurrent() - lastReduce < 300) return;
   lastReduce = TimeCurrent();
   ReduceWorstBasket();
  }

void UpdateNewsDaily()
  {
   if(!InpUseNewsFilter) return;
   static int lastDay = 0;
   int today = RMG_DayKey(TimeCurrent());
   if(today != lastDay) { lastDay = today; LoadNews(); }
  }

int RangeSignal(double &tpPrice, double &slPoints)
  {
   if(!InpEnableRangeMode || g_adxHandle == INVALID_HANDLE) return 0;
   int hiIdx = iHighest(_Symbol, InpRegimeTF, MODE_HIGH, InpRangeLookbackBars, 1);
   int loIdx = iLowest(_Symbol, InpRegimeTF, MODE_LOW, InpRangeLookbackBars, 1);
   if(hiIdx < 0 || loIdx < 0) return 0;
   double hi = iHigh(_Symbol, InpRegimeTF, hiIdx);
   double lo = iLow(_Symbol, InpRegimeTF, loIdx);
   double c  = iClose(_Symbol, InpRegimeTF, 1);
   double w  = hi - lo;
   double atrPts = ATRPointsNow();
   double atr = atrPts * g_point;
   if(w <= 0.0 || atr <= 0.0 || c <= 0.0) return 0;
   if(w < 1.5 * atr || w > 10.0 * atr) return 0;
   double edge = InpRangeEdgeFrac * w;
   if(c <= lo + edge)
     {
      tpPrice = lo + InpRangeTPFrac * w;
      slPoints = InpRangeStopATR * atrPts;
      return 1;
     }
   if(c >= hi - edge)
     {
      tpPrice = hi - InpRangeTPFrac * w;
      slPoints = InpRangeStopATR * atrPts;
      return -1;
     }
   return 0;
  }

//+------------------------------------------------------------------+
//| Risk engine                                                      |
//+------------------------------------------------------------------+
void LockRisk(const string reason)
  {
   if(InpRiskLockMode == RMG_LOCK_NONE) return;
   if(!g_locked) { g_riskLocks++; Log("RISK LOCK engaged: " + reason); }
   g_locked = true;
   SaveLock();
  }
void UnlockRisk(const string reason)
  {
   if(!g_locked) return;
   g_locked = false;
   g_breachLatched = false;
   SaveLock();
   g_state = RMG_NORMAL;
   Log("RISK LOCK released: " + reason);
  }
void SaveBaseline(const double equity) { g_dayBase = equity; SaveDay(); }

void EvaluateRisk()
  {
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   if(equity > g_peak) { g_peak = equity; SavePeak(); }

   if(InpMinEquityPct > 0.0 && !g_killed && g_initBalance > 0.0 &&
      equity <= g_initBalance * InpMinEquityPct / 100.0)
     {
      g_killed = true;
      Log(StringFormat("ABSOLUTE MIN-EQUITY KILL: equity %.2f <= %.2f%% of start; closing all + lock.",
                       equity, InpMinEquityPct));
      CloseAllPositions("min equity kill", 5);
      LockRisk("min equity floor");
      g_state = RMG_LOCKED;
      return;
     }

   int today = RMG_DayKey(TimeCurrent());
   if(today != g_dayKey)
     {
      g_dayKey = today;
      SaveBaseline(equity);
      if(g_locked && InpRiskLockMode == RMG_LOCK_AUTO_NEXT_DAY)
         UnlockRisk("new server day");
      Log("New server trading day baseline: " + DoubleToString(equity, 2));
     }

   double dd = RMG_DrawdownPct(g_peak, equity);
   double loss = RMG_LossPct(g_dayBase, equity);
   int openPositions = CountAllPositions();
   double marginLevel = 0.0;
   if(openPositions > 0) marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

   g_dailyStage = RMG_DailyStage(loss, InpDailyLossPct, InpCautionSharePct, InpWarningSharePct, InpBlockSharePct);

   if(InpUseProfitFloor && !g_locked)
     {
      g_profitFloorValue = RMG_ProfitFloor(g_initBalance, g_peak, InpProfitFloorTriggerPct, InpProfitFloorKeepPct);
      g_profitFloorArmed = (g_profitFloorValue > 0.0);
      if(g_profitFloorArmed && equity <= g_profitFloorValue)
        {
         Log(StringFormat("[PROFIT LOCK] equity %.2f <= floor %.2f (peak %.2f): close-all + lock.",
                          equity, g_profitFloorValue, g_peak));
         CloseAllPositions("profit floor", 5);
         LockRisk("profit floor");
         g_state = g_locked ? RMG_LOCKED : RMG_EMERGENCY;
         return;
        }
     }

   bool ddBreach = (dd >= InpMaxDrawdownPct);
   bool dayBreach = (loss >= InpDailyLossPct);
   bool marginBreach = RMG_MarginBreached(marginLevel, InpMinMarginLevelPct, openPositions);

   if(g_locked)
     {
      g_state = RMG_LOCKED;
      if(InpHardCloseOnBreach && openPositions > 0 && TimeCurrent() - g_lastCloseAttempt >= 5)
        {
         g_lastCloseAttempt = TimeCurrent();
         bool closed = CloseAllPositions("locked retry", 2);
         Log(closed ? "Locked retry close verified: no EA positions." : "Locked retry INCOMPLETE: will retry.");
        }
      return;
     }

   if(ddBreach || dayBreach || marginBreach)
     {
      string reason = "";
      if(ddBreach) reason += StringFormat("drawdown %.2f%% >= %.2f%%; ", dd, InpMaxDrawdownPct);
      if(dayBreach) reason += StringFormat("daily loss %.2f%% >= %.2f%%; ", loss, InpDailyLossPct);
      if(marginBreach) reason += StringFormat("margin %.1f%% <= %.1f%%; ", marginLevel, InpMinMarginLevelPct);

      g_state = RMG_BREACH;
      if(!g_breachLatched)
        {
         Log(StringFormat("RISK BREACH: %s equity=%.2f peak=%.2f positions=%d",
                          reason, equity, g_peak, openPositions));
         g_breachLatched = true;
         g_mBreaches++;
        }

      if(InpHardCloseOnBreach && openPositions > 0)
        {
         g_state = RMG_EMERGENCY;
         g_lastCloseAttempt = TimeCurrent();
         bool closed = CloseAllPositions("risk breach", 5);
         Log(closed ? "Hard close-all verified: no EA positions remain."
                    : "Hard close-all INCOMPLETE: positions may remain.");
         if(closed && InpReanchorPeakOnClose)
           {
            g_peak = AccountInfoDouble(ACCOUNT_EQUITY);
            SavePeak();
            Log("Peak equity re-anchored: " + DoubleToString(g_peak, 2));
           }
        }
      LockRisk(reason);
      g_state = g_locked ? RMG_LOCKED : RMG_BREACH;
      return;
     }

   g_breachLatched = false;

   int stateCode = RMG_RiskStateCode(dd, loss, marginLevel, openPositions, InpMaxDrawdownPct,
                                     InpDailyLossPct, InpMinMarginLevelPct,
                                     InpCautionSharePct, InpWarningSharePct);
   ENUM_RMG_RISK_STATE newState = (stateCode >= 2) ? RMG_WARNING
                                  : ((stateCode == 1) ? RMG_CAUTION : RMG_NORMAL);

   if(newState != g_state)
     {
      Log(StringFormat("Risk state %s -> %s (DD %.2f%%, daily %.2f%%, margin %.1f%%)",
                       StateName(g_state), StateName(newState), dd, loss, marginLevel));
      g_state = newState;
     }
  }

//+------------------------------------------------------------------+
//| Closing                                                          |
//+------------------------------------------------------------------+
bool CloseTicket(const ulong ticket, const string reason)
  {
   if(!PositionSelectByTicket(ticket)) return true;
   bool ok = g_trade.PositionClose(ticket, (ulong)InpSlippagePoints);
   uint rc = g_trade.ResultRetcode();
   if(!ok || (rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_PLACED))
      Log(StringFormat("Close failed ticket=%s reason=%s retcode=%u",
                       IntegerToString((long)ticket), reason, rc));
   return (ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED));
  }

bool CloseSide(const int type, const string reason)
  {
   for(int attempt = 0; attempt < 3; attempt++)
     {
      if(CountPositions(type) == 0) return true;
      ulong tickets[128];
      int n = 0;
      for(int i = PositionsTotal() - 1; i >= 0 && n < 128; i--)
        {
         ulong t = PositionGetTicket(i);
         if(t == 0) continue;
         if(!PositionSelectByTicket(t)) continue;
         if(!IsOurPosition()) continue;
         if((int)PositionGetInteger(POSITION_TYPE) != type) continue;
         tickets[n] = t; n++;
        }
      for(int i = 0; i < n; i++) CloseTicket(tickets[i], reason);
      Sleep(150);
     }
   bool done = (CountPositions(type) == 0);
   if(done)
     {
      if(type == POSITION_TYPE_BUY) { g_basketOpenBuy = false; g_partialBuy = false; }
      else { g_basketOpenSell = false; g_partialSell = false; }
      int didx = (type == POSITION_TYPE_BUY ? 0 : 1);
      g_dynTP[didx] = 0.0;
      g_dynSL[didx] = 0.0;
      Persist(didx == 0 ? "DTPB" : "DTPS", 0.0);
      Persist(didx == 0 ? "DSLB" : "DSLS", 0.0);
      if(g_rangeBasket && ((type == POSITION_TYPE_BUY && g_rangeSide > 0) ||
                           (type == POSITION_TYPE_SELL && g_rangeSide < 0)))
        {
         g_rangeBasket = false;
         g_rangeSide = 0;
         g_rangeTPPrice = 0.0;
         g_rangeSLPoints = 0.0;
        }
     }
   return done;
  }

bool CloseAllPositions(const string reason, const int attempts)
  {
   for(int attempt = 0; attempt < attempts; attempt++)
     {
      if(CountAllPositions() == 0) return true;
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         ulong t = PositionGetTicket(i);
         if(t == 0) continue;
         if(!PositionSelectByTicket(t)) continue;
         if(!IsOurPosition()) continue;
         CloseTicket(t, reason);
        }
      Sleep(200);
     }
   return (CountAllPositions() == 0);
  }

//+------------------------------------------------------------------+
//| Grid helpers                                                     |
//+------------------------------------------------------------------+
double CurrentStepPoints()
  {
   if(InpStepMode == RMG_STEP_FIXED)
     {
      double fixedPts = (double)InpStepPoints;
      if(InpStepMinPoints > 0.0 && fixedPts < InpStepMinPoints) fixedPts = InpStepMinPoints;
      if(InpStepMaxPoints > 0.0 && fixedPts > InpStepMaxPoints) fixedPts = InpStepMaxPoints;
      return fixedPts;
     }
   double buf[1];
   if(g_atrHandle != INVALID_HANDLE && CopyBuffer(g_atrHandle, 0, 1, 1, buf) == 1)
     {
      double atrPts = buf[0] / g_point;
      double p = RMG_AdaptiveStep(atrPts, InpATRMultiplier, InpStepMinPoints, InpStepMaxPoints);
      if(p >= 10.0) return p;
     }
   return (double)InpStepPoints;
  }

bool TrendAllowsAdd(const int type)
  {
   if(!InpUseTrendFilter) return true;
   if(g_emaHandle == INVALID_HANDLE) return true;
   double buf[1];
   if(CopyBuffer(g_emaHandle, 0, 1, 1, buf) != 1) return true;
   double ma = buf[0];
   double price = (type == POSITION_TYPE_BUY) ? Bid() : Ask();
   if(type == POSITION_TYPE_BUY) return (price >= ma);
   return (price <= ma);
  }

double ValuePerPointPerLot()
  {
   if(g_tickSize <= 0.0) return 0.0;
   return g_tickValue * (g_point / g_tickSize);
  }

double ComputeLot(const int levelIndex)
  {
   double lots = InpFixedLot;
   if(InpLotMode == RMG_LOT_CAPPED_STEP)
      lots = RMG_CappedLot(InpFixedLot, levelIndex, InpLotMultiplier, InpMaxLotMultiplier);
   else if(InpLotMode == RMG_LOT_RISK_PERCENT)
     {
      double stopPoints = (InpSlMode == RMG_SL_PER_TRADE && InpSlPointsPerTrade > 0)
                          ? (double)InpSlPointsPerTrade : CurrentStepPoints();
      lots = RMG_LotForRisk(AccountInfoDouble(ACCOUNT_BALANCE), EffectiveRiskPct(InpRiskPercent), stopPoints,
                            ValuePerPointPerLot(), g_volMin, g_volMax, g_volStep);
      if(lots <= 0.0) { Log("Risk-based lot produced zero volume."); return 0.0; }
     }
   else if(InpLotMode == RMG_LOT_BASKET_RISK)
     {
      double stepPts = CurrentStepPoints();
      double slPts = (InpSlMode == RMG_SL_PER_TRADE) ? (double)InpSlPointsPerTrade
                     : ((InpSlMode == RMG_SL_BASKET) ? (double)InpBasketSlPoints : 0.0);
      double wp = RMG_WorstPointsPerLot(CurrentLevelsCap(), (int)MathMax(1.0, stepPts), (int)slPts);
      double riskPct = (InpRiskPerBasketPct > 0.0 ? InpRiskPerBasketPct : InpRiskPercent);
      lots = RMG_LotForBasketRisk(AccountInfoDouble(ACCOUNT_BALANCE), EffectiveRiskPct(riskPct),
                                  wp, ValuePerPointPerLot(), g_volMin, g_volMax, g_volStep);
      if(lots <= 0.0) { Log("Basket-risk lot produced zero volume; using base lot."); lots = InpFixedLot; }
     }
   if(InpUseEquityScaling)
      lots = RMG_EquityScaledLot(MathMax(lots, g_volMin), AccountInfoDouble(ACCOUNT_BALANCE),
                                 g_profitLockBase > 0.0 ? g_profitLockBase : g_startEquity,
                                 InpEquityScaleStepPct, InpMaxLotPerOrder, g_volMin, g_volStep);
   double thr = RiskThrottleFactor();
   if(thr <= 0.0) return 0.0;
   lots *= thr;
   if(InpUseControlledCompounding)
     {
      double base = (g_compBase > 0.0 ? g_compBase : g_startEquity);
      lots *= RMG_CompoundFactor(AccountInfoDouble(ACCOUNT_BALANCE), base,
                                 InpCompoundStepPct, InpCompoundIncrement, InpCompoundCeiling);
     }
   lots = MathMin(lots, InpMaxLotPerOrder);
   return RMG_FloorVolume(lots, g_volMin, g_volMax, g_volStep);
  }

int CurrentLevelsCap()
  {
   int cap = InpMaxLevelsPerSide;
   if(InpMaxPositionsPerSide > 0) cap = (int)MathMin(cap, InpMaxPositionsPerSide);
   return (cap < 1 ? 1 : cap);
  }

double EffectiveRiskPct()
  {
   if(InpRiskPerBasketPct > 0.0) return EffectiveRiskPct(InpRiskPerBasketPct);
   return EffectiveRiskPct(InpRiskPercent);
  }

double EffectiveRiskPct(const double base)
  {
   double factor = 1.0;
   if(g_profitLocked && InpRiskShareAfterLockPct > 0.0 && InpRiskShareAfterLockPct < 100.0)
      factor *= InpRiskShareAfterLockPct / 100.0;
   return base * factor;
  }

//+------------------------------------------------------------------+
//| Work Package H : account scaling, feasibility, growth            |
//+------------------------------------------------------------------+
void DetectAccountScale()
  {
   if(InpAccountScale == RMG_SCALE_CENT_100)      { g_acctScale = 100.0; g_isCent = true;  return; }
   if(InpAccountScale == RMG_SCALE_STANDARD)      { g_acctScale = 1.0;   g_isCent = false; return; }
   string cur = AccountInfoString(ACCOUNT_CURRENCY);
   bool cent = (StringLen(cur) == 3 && StringSubstr(cur, 2, 1) == "C");
   g_acctScale = (cent ? 100.0 : 1.0);
   g_isCent = cent;
  }

double DispMoney(const double v) { return RMG_DisplayMoney(v, g_acctScale); }

void ComputeFeasibility()
  {
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double vpp = ValuePerPointPerLot();
   if(vpp <= 0.0 || balance <= 0.0) { g_feasible = true; return; }

   int capLevels = CurrentLevelsCap();
   int stepPts = (int)MathMax(1.0, CurrentStepPoints());
   int slPts = (InpSlMode == RMG_SL_PER_TRADE) ? InpSlPointsPerTrade
               : ((InpSlMode == RMG_SL_BASKET) ? InpBasketSlPoints : 0);

   double lots[64];
   int n = (int)MathMin(capLevels, 64);
   for(int i = 0; i < n; i++)
     {
      double l = ComputeLot(i + 1);
      lots[i] = (l > 0.0 ? l : MathMax(InpFixedLot, g_volMin));
     }
   double wc = RMG_BasketWorstMoney(vpp, lots, n, stepPts, slPts);
   g_worstCasePct = (balance > 0.0 ? wc / balance * 100.0 : 0.0);

   double minLotRef = MathMax(g_volMin, g_volStep);
   if(minLotRef <= 1e-9) minLotRef = MathMax(0.01, InpFixedLot);

   g_maxSafeLevels  = RMG_MaxSafeLevels(vpp, minLotRef, stepPts, slPts, balance, InpMaxDrawdownPct, 64);
   g_minBalAtMinLot = RMG_MinBalanceForLevels(vpp, minLotRef, stepPts, slPts, n, InpMaxDrawdownPct);
   g_minBalForCfg   = (InpMaxDrawdownPct > 0.0 ? wc * 100.0 / InpMaxDrawdownPct : 0.0);

   double maxStep = -1.0;
   double capMoney = balance * InpMaxDrawdownPct / 100.0;
   double tri = (n > 1 ? (double)(n - 1) * (double)n / 2.0 : 1.0);
   if(tri > 0.0)
     {
      double raw = (capMoney / (vpp * minLotRef) - (double)n * slPts) / tri;
      maxStep = (raw > 0.0 ? raw : 0.0);
     }

   g_feasible = (g_worstCasePct <= InpMaxDrawdownPct + 1e-9);
   Log(StringFormat("[FEAS] account=%s scale=%.0f cent=%s balance=%.2f (%.2f real) step=%dpts levels=%d sl=%dpts vpp=%.6f minLot=%.4f",
                    AccountInfoString(ACCOUNT_CURRENCY), g_acctScale, g_isCent ? "yes" : "no",
                    balance, DispMoney(balance), stepPts, n, slPts, vpp, minLotRef));
   Log(StringFormat("[FEAS] worst-case basket=%.2f%% of equity (cap %.2f%%); max-safe levels at min lot=%d; max step at min lot=%dpts; min balance for %d levels=%.2f (%.2f real)",
                    g_worstCasePct, InpMaxDrawdownPct, g_maxSafeLevels, (int)MathMax(0.0, maxStep), n,
                    g_minBalForCfg, DispMoney(g_minBalForCfg)));
   if(!g_feasible)
      Log(StringFormat("[FEAS][WARN] settings breach the %.2f%% cap on this account (worst case %.2f%%). Fix: cent account, larger balance (>=%.2f), fewer levels (<=%d), or wider step is NOT safe here - reduce exposure.",
                       InpMaxDrawdownPct, g_worstCasePct, g_minBalForCfg, MathMax(0, g_maxSafeLevels)));
  }

void UpdateProfitLock()
  {
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if(g_profitLockBase <= 0.0) g_profitLockBase = g_startEquity;
   if(InpProfitLockTriggerPct <= 0.0) return;
   if(g_profitLockBase <= 0.0) return;
   if(eq >= g_profitLockBase * (1.0 + InpProfitLockTriggerPct / 100.0))
     {
      if(!g_profitLocked)
        {
         g_profitLocked = true;
         g_lockEvents++;
         Log(StringFormat("[GROWTH] Profit lock-in at equity %.2f; risk share -> %.0f%%",
                          DispMoney(eq), InpRiskShareAfterLockPct));
        }
      g_profitLockBase = eq;   // raise the sizing baseline to protect gains
      g_startEquity = eq;
     }
  }

bool EntryQualityOK(const int want)
  {
   if(!InpUseVolRegime && !InpUseSpreadATRRatio && !InpUsePullbackEntry) return true;
   double atrPts = 0.0;
   if(g_atrHandle != INVALID_HANDLE)
     {
      double b[1];
      if(CopyBuffer(g_atrHandle, 0, 1, 1, b) == 1) atrPts = b[0] / g_point;
     }
   if(InpUseVolRegime)
     {
      if(InpMinATRPoints > 0 && atrPts < (double)InpMinATRPoints) return false;
      if(InpMaxATRPoints > 0 && atrPts > (double)InpMaxATRPoints) return false;
     }
   if(InpUseSpreadATRRatio && atrPts > 0.0)
     {
      double spr = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
      if(spr > InpMaxSpreadATRRatio * atrPts) return false;
     }
   if(InpUsePullbackEntry && g_pullbackHandle != INVALID_HANDLE)
     {
      double m[1];
      if(CopyBuffer(g_pullbackHandle, 0, 1, 1, m) == 1)
        {
         double ma = m[0];
         double c  = iClose(_Symbol, _Period, 1);
         double lo = iLow(_Symbol, _Period, 1);
         double hi = iHigh(_Symbol, _Period, 1);
         if(want == 1 && !(c > ma && lo < ma)) return false;
         if(want == -1 && !(c < ma && hi > ma)) return false;
        }
     }
   return true;
  }

bool RegimeAllowsGrid()
  {
   if(!InpUseADXGate) return true;
   double b[1];
   if(g_adxHandle != INVALID_HANDLE && CopyBuffer(g_adxHandle, 0, 1, 1, b) == 1)
      return (b[0] <= InpADXMax);
   return true;
  }

int TrendBiasDir()
  {
   if(g_biasHandle == INVALID_HANDLE) return 0;
   double ma[1];
   if(CopyBuffer(g_biasHandle, 0, 1, 1, ma) != 1) return 0;
   double c = iClose(_Symbol, _Period, 1);
   if(c > ma[0]) return 1;
   if(c < ma[0]) return -1;
   return 0;
  }

bool MarginAllows(const ENUM_ORDER_TYPE orderType, const double lots, const double price)
  {
   double need = 0.0;
   if(!OrderCalcMargin(orderType, _Symbol, lots, price, need)) return false;
   if(need <= 0.0) return true;
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double freeM = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double usedM = MathMax(0.0, equity - freeM);
   if(need > freeM * 0.50) { Log("Margin guard: need > 50% of free margin."); return false; }
   double projected = equity / (usedM + need) * 100.0;
   if(projected < InpMinMarginLevelPct * 1.10)
     { Log(StringFormat("Margin guard: projected level %.1f%% too low.", projected)); return false; }
   return true;
  }

//+------------------------------------------------------------------+
//| Orders                                                           |
//+------------------------------------------------------------------+
bool OpenMarketOrder(const int type, const double requestedLots, const string reason, const int levelIndex)
  {
   if(!CanCreateRisk()) { LogVerbose("Blocked by risk state: " + reason); return false; }
   double lots = requestedLots;
   double remaining = InpMaxTotalLots - TotalLots(-1);
   if(remaining <= 0.0) { LogVerbose("Blocked: total lot cap."); return false; }
   if(lots > remaining) lots = RMG_FloorVolume(remaining, g_volMin, g_volMax, g_volStep);
   lots = MathMin(lots, InpMaxLotPerOrder);
   lots = RMG_FloorVolume(lots, g_volMin, g_volMax, g_volStep);
   if(lots <= 0.0) { LogVolumeBlock(); return false; }

   bool isBuy = (type == POSITION_TYPE_BUY);
   double price = isBuy ? Ask() : Bid();
   if(price <= 0.0) return false;
   if(!MarginAllows(isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, lots, price)) return false;

   double sl = 0.0, tp = 0.0;
   double minDist = (double)g_stopsLevel * g_point;
   if(InpSlMode == RMG_SL_PER_TRADE && InpSlPointsPerTrade > 0)
     {
      sl = isBuy ? price - InpSlPointsPerTrade * g_point : price + InpSlPointsPerTrade * g_point;
      if(!RMG_StopDistanceValid(price, sl, g_stopsLevel, g_point, isBuy))
         sl = isBuy ? price - (minDist + 5.0 * g_point) : price + (minDist + 5.0 * g_point);
      sl = RMG_NormalizePrice(sl, g_digits);
     }
   if(InpTpMode == RMG_TP_PER_TRADE && InpTPPointsPerTrade > 0)
     {
      tp = isBuy ? price + InpTPPointsPerTrade * g_point : price - InpTPPointsPerTrade * g_point;
      if(!RMG_DistanceValid(price, tp, g_stopsLevel, g_point))
         tp = isBuy ? price + (minDist + 5.0 * g_point) : price - (minDist + 5.0 * g_point);
      tp = RMG_NormalizePrice(tp, g_digits);
     }

   bool ok = isBuy ? g_trade.Buy(lots, _Symbol, 0.0, sl, tp, InpTradeComment)
                   : g_trade.Sell(lots, _Symbol, 0.0, sl, tp, InpTradeComment);
   uint rc = g_trade.ResultRetcode();
   if(!ok || (rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_PLACED && rc != TRADE_RETCODE_DONE_PARTIAL))
     {
      Log(StringFormat("Order FAILED %s %.2f (%s) retcode=%u %s",
                       isBuy ? "BUY" : "SELL", lots, reason, rc, g_trade.ResultComment()));
      g_mFailed++;
      return false;
     }

   if(isBuy) { g_buyLevels++; g_lastAddBuy = TimeCurrent(); }
   else { g_sellLevels++; g_lastAddSell = TimeCurrent(); }
   g_lastEntry = TimeCurrent();
   g_mOrders++;
   double spr = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   g_sumSpreadCost += spr * lots * ValuePerPointPerLot();
   if(levelIndex >= 1 && levelIndex <= 64) g_levelFills[levelIndex - 1]++;
   if(isBuy && !g_basketOpenBuy)  { g_basketOpenBuy = true;  g_basketId++; g_buyStartTime = TimeCurrent(); }
   if(!isBuy && !g_basketOpenSell) { g_basketOpenSell = true; g_basketId++; g_sellStartTime = TimeCurrent(); }
   JournalRow("ENTRY", isBuy ? 1 : -1, levelIndex, lots, g_trade.ResultPrice(), 0.0);
   SaveLevels();
   Log(StringFormat("Order opened %s %.2f level=%d (%s) price~%s sl=%s tp=%s",
                    isBuy ? "BUY" : "SELL", lots, levelIndex, reason,
                    DoubleToString(g_trade.ResultPrice(), g_digits),
                    DoubleToString(sl, g_digits), DoubleToString(tp, g_digits)));
   return true;
  }

//+------------------------------------------------------------------+
//| Entries                                                          |
//+------------------------------------------------------------------+
int BarDirectionSignal()
  {
   double o = iOpen(_Symbol, _Period, 1);
   double c = iClose(_Symbol, _Period, 1);
   if(c > o) return 1;
   if(c < o) return -1;
   return 0;
  }

void TryInitialEntry()
  {
   if(!TerminalReady()) return;
   if(!SpreadOK()) { LogSpreadBlock(); return; }
   if(!SessionOK()) { LogSessionBlock(); return; }
   if(NewsBlocks()) { g_newsBlocks++; LogVerbose("Initial entry blocked by news window."); return; }
   if(!CanCreateRisk()) return;
   if(InpOneSideAtATime && CountAllPositions() > 0) return;
   if(TimeCurrent() - g_lastEntry < InpEntryCooldownSec) return;

   if(InpEntryMode == RMG_ENTRY_NEW_BAR)
     {
      static datetime lastBar = 0;
      datetime bar = iTime(_Symbol, _Period, 0);
      if(bar == lastBar) return;
      lastBar = bar;
     }

   if(InpEnableRangeMode && InpUseADXRegime && RegimeNow() == 2)
     {
      double tpP = 0.0, slP = 0.0;
      int rdir = RangeSignal(tpP, slP);
      if(rdir == 0) return;
      double rlots = ComputeLot(1);
      if(rlots > 0.0 && OpenMarketOrder(rdir > 0 ? POSITION_TYPE_BUY : POSITION_TYPE_SELL,
                                        rlots, "range entry", 1))
        {
         g_rangeBasket = true;
         g_rangeSide = rdir;
         g_rangeTPPrice = tpP;
         g_rangeSLPoints = slP;
        }
      return;
     }

   int buys = CountPositions(POSITION_TYPE_BUY);
   int sells = CountPositions(POSITION_TYPE_SELL);
   int wanted = 0;
   if(InpDirection == RMG_DIR_BUY) wanted = 1;
   else if(InpDirection == RMG_DIR_SELL) wanted = -1;
   else wanted = BarDirectionSignal();

   if(InpAutoDirection || InpUseTrendBias)
     {
      wanted = TrendBiasDir();
      if(wanted == 0) return;
     }

   if(wanted == 0) return;

   if(!EntryQualityOK(wanted))
     {
      LogVerbose("Initial entry blocked by entry-quality filter.");
      return;
     }
   double qscore = 100.0;
   if(!EntryQualityGate(wanted, qscore))
     {
      g_qualityBlocks++;
      LogVerbose(StringFormat("Initial entry blocked by quality gate (score %.0f < %.0f).",
                              qscore, InpQualityMinScore));
      return;
     }
   g_qualityScore = qscore;
   if(!RegimeAllowsGrid())
     {
      LogVerbose("Initial entry blocked by regime gate (strong trend).");
      return;
     }
   if(InpLossCooldownSec > 0 && TimeCurrent() < g_cooldownUntil)
     {
      LogVerbose("Initial entry blocked by post-loss cooldown.");
      return;
     }

   if(wanted == 1 && buys == 0)
     {
      double lots = ComputeLot(1);
      if(lots > 0.0)
        {
         SetEntryTargets(POSITION_TYPE_BUY);
         OpenMarketOrder(POSITION_TYPE_BUY, lots, "initial entry", 1);
        }
     }
   else if(wanted == -1 && sells == 0)
     {
      double lots = ComputeLot(1);
      if(lots > 0.0)
        {
         SetEntryTargets(POSITION_TYPE_SELL);
         OpenMarketOrder(POSITION_TYPE_SELL, lots, "initial entry", 1);
        }
     }
  }

bool RiskBudgetAllows(const int type, const double nextLot, const double stepPts, const double slPts)
  {
   double vpp = ValuePerPointPerLot();
   if(vpp <= 0.0) return false;
   double add = RMG_AddRiskMoney(TotalLots(type), CountPositions(type), nextLot,
                                 (int)stepPts, (int)slPts, vpp);
   int other = (type == POSITION_TYPE_BUY ? POSITION_TYPE_SELL : POSITION_TYPE_BUY);
   double otherRisk = RMG_AddRiskMoney(TotalLots(other), CountPositions(other), 0.0,
                                       (int)stepPts, (int)slPts, vpp);
   return RMG_RiskBudgetOK(0.0, add + otherRisk, AccountInfoDouble(ACCOUNT_EQUITY),
                           InpMaxDrawdownPct, RiskThrottleFactor());
  }

void TryGridAdds()
  {
   if(!TerminalReady()) return;
   if(!SpreadOK()) { LogSpreadBlock(); return; }
   if(!SessionOK()) { LogSessionBlock(); return; }
   if(NewsBlocks()) { g_newsBlocks++; LogVerbose("Grid add blocked by news window."); return; }
   if(g_dailyStage >= 2) { LogVerbose("Grid add blocked by daily-loss throttle."); return; }
   if(!CanCreateRisk()) return;

   double stepPts = CurrentStepPoints();
   double stepPrice = stepPts * g_point;
   if(stepPrice <= 0.0) return;

   int cap = CurrentLevelsCap();
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double slPts = (InpSlMode == RMG_SL_BASKET) ? (double)InpBasketSlPoints
                  : ((InpSlMode == RMG_SL_PER_TRADE && InpSlPointsPerTrade > 0)
                     ? (double)InpSlPointsPerTrade : stepPts);

   if(g_rangeBasket)
     {
      int rtype = (g_rangeSide > 0 ? POSITION_TYPE_BUY : POSITION_TYPE_SELL);
      int cnt = CountPositions(rtype);
      if(cnt > 0 && cnt < InpRangeMaxLevels)
        {
         double atrPts = ATRPointsNow();
         double addStep = InpRangeStepATR * atrPts * g_point;
         bool cdOk = (rtype == POSITION_TYPE_BUY)
                     ? (TimeCurrent() - g_lastAddBuy >= InpAddCooldownSec)
                     : (TimeCurrent() - g_lastAddSell >= InpAddCooldownSec);
         double last = LastEntryPrice(rtype);
         bool adverse = (rtype == POSITION_TYPE_BUY) ? ((last - Ask()) >= addStep)
                                                     : ((Bid() - last) >= addStep);
         if(addStep > 0.0 && cdOk && last > 0.0 && adverse)
           {
            double rlots = ComputeLot(cnt + 1);
            if(rlots > 0.0 && RiskBudgetAllows(rtype, rlots, addStep / g_point, g_rangeSLPoints))
               OpenMarketOrder(rtype, rlots, "range add", cnt + 1);
           }
        }
      return;
     }

   int buys = CountPositions(POSITION_TYPE_BUY);
   if(buys > 0 && buys < cap && TimeCurrent() - g_lastAddBuy >= InpAddCooldownSec)
     {
      bool hardBad1 = ThesisHardInvalid(1);
      if(hardBad1 && InpCloseOnInvalidation)
        {
         g_invalidations++;
         Log("[ATFR] Thesis invalidation: closing BUY basket.");
         CloseSide(POSITION_TYPE_BUY, "thesis invalid");
        }
      else if(ThesisValid(1))
        {
         bool lossOk = true;
         if(InpMaxBasketLossPct > 0.0)
            lossOk = (SideFloatingProfit(POSITION_TYPE_BUY) > -equity * InpMaxBasketLossPct / 100.0);
         double last = LastEntryPrice(POSITION_TYPE_BUY);
         if(lossOk && last > 0.0 && (last - Ask()) >= stepPrice && TrendAllowsAdd(POSITION_TYPE_BUY))
           {
            double lots = ComputeLot(g_buyLevels + 1);
            if(lots > 0.0)
              {
               if(RiskBudgetAllows(POSITION_TYPE_BUY, lots, stepPts, slPts))
                  OpenMarketOrder(POSITION_TYPE_BUY, lots, "grid add", g_buyLevels + 1);
               else
                  LogVerbose("Grid add blocked: risk budget.");
              }
           }
        }
     }

   int sells = CountPositions(POSITION_TYPE_SELL);
   if(sells > 0 && sells < cap && TimeCurrent() - g_lastAddSell >= InpAddCooldownSec)
     {
      bool hardBad2 = ThesisHardInvalid(-1);
      if(hardBad2 && InpCloseOnInvalidation)
        {
         g_invalidations++;
         Log("[ATFR] Thesis invalidation: closing SELL basket.");
         CloseSide(POSITION_TYPE_SELL, "thesis invalid");
        }
      else if(ThesisValid(-1))
        {
         bool lossOk = true;
         if(InpMaxBasketLossPct > 0.0)
            lossOk = (SideFloatingProfit(POSITION_TYPE_SELL) > -equity * InpMaxBasketLossPct / 100.0);
         double last = LastEntryPrice(POSITION_TYPE_SELL);
         if(lossOk && last > 0.0 && (Bid() - last) >= stepPrice && TrendAllowsAdd(POSITION_TYPE_SELL))
           {
            double lots = ComputeLot(g_sellLevels + 1);
            if(lots > 0.0)
              {
               if(RiskBudgetAllows(POSITION_TYPE_SELL, lots, stepPts, slPts))
                  OpenMarketOrder(POSITION_TYPE_SELL, lots, "grid add", g_sellLevels + 1);
               else
                  LogVerbose("Grid add blocked: risk budget.");
              }
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Basket / protection                                              |
//+------------------------------------------------------------------+
bool ApplySideSL(const int type, const double slTarget)
  {
   bool any = false;
   bool isBuy = (type == POSITION_TYPE_BUY);
   double refPrice = isBuy ? Bid() : Ask();
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;
      if((int)PositionGetInteger(POSITION_TYPE) != type) continue;
      double sl = PositionGetDouble(POSITION_SL);
      double tp = PositionGetDouble(POSITION_TP);
      bool improves = (sl == 0.0) || (isBuy ? (slTarget > sl + 1e-9) : (slTarget < sl - 1e-9));
      if(!improves) continue;
      if(!RMG_StopDistanceValid(refPrice, slTarget, g_stopsLevel, g_point, isBuy)) continue;
      if(g_trade.PositionModify(t, RMG_NormalizePrice(slTarget, g_digits), tp)) any = true;
     }
   return any;
  }

bool ClosePartialSide(const int type, double volToClose, const string reason)
  {
   if(volToClose <= 0.0) return false;
   bool any = false;
   for(int i = PositionsTotal() - 1; i >= 0 && volToClose > 1e-9; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;
      if((int)PositionGetInteger(POSITION_TYPE) != type) continue;
      double v = PositionGetDouble(POSITION_VOLUME);
      double c = RMG_FloorVolume(MathMin(volToClose, v), g_volMin, g_volMax, g_volStep);
      if(c <= 0.0) continue;
      if(c >= v - 1e-9)
        {
         if(g_trade.PositionClose(t, (ulong)InpSlippagePoints)) { volToClose -= v; any = true; }
        }
      else if(g_trade.PositionClosePartial(t, c, (ulong)InpSlippagePoints)) { volToClose -= c; any = true; }
     }
   if(any) Log("Basket partial close: " + reason);
   return any;
  }

void ManageBasket()
  {
   for(int side = 0; side < 2; side++)
     {
      int type = (side == 0) ? POSITION_TYPE_BUY : POSITION_TYPE_SELL;
      if(CountPositions(type) == 0) continue;
      double avg, vol, profit;
      if(!BasketStats(type, avg, vol, profit)) continue;
      if(profit < g_worstBasket) g_worstBasket = profit;
      if(InpBasketMaxBars > 0 && profit < 0.0)
        {
         datetime st = (type == POSITION_TYPE_BUY ? g_buyStartTime : g_sellStartTime);
         if(st > 0 && iBarShift(_Symbol, _Period, st) >= InpBasketMaxBars)
           {
            Log("Basket early-invalidation (time) " + (type == POSITION_TYPE_BUY ? "BUY" : "SELL"));
            CloseSide(type, "time invalid");
            continue;
           }
        }
      double current = (type == POSITION_TYPE_BUY) ? Bid() : Ask();
      double points = RMG_ProfitPoints(type == POSITION_TYPE_BUY, avg, current, g_point);
      bool isBuy = (type == POSITION_TYPE_BUY);

      if(g_rangeBasket && ((g_rangeSide > 0 && isBuy) || (g_rangeSide < 0 && !isBuy)))
        {
         bool tpHit = isBuy ? (current >= g_rangeTPPrice) : (current <= g_rangeTPPrice);
         if(tpHit)
           {
            Log("Range TP " + (isBuy ? "BUY" : "SELL"));
            g_mBasketTP++;
            CloseSide(type, "range TP");
            continue;
           }
         if(g_rangeSLPoints > 0.0 && points <= -g_rangeSLPoints)
           {
            Log("Range SL " + (isBuy ? "BUY" : "SELL"));
            g_mBasketSL++;
            CloseSide(type, "range SL");
           }
         continue;
        }

      if(InpUseBasketPartial && InpBasketSlPoints > 0)
        {
         bool done = isBuy ? g_partialBuy : g_partialSell;
         double trigger = InpBasketPartialAtR * (double)InpBasketSlPoints;
         if(!done && trigger > 0.0 && points >= trigger)
           {
            double cv = RMG_PartialVolume(vol, InpBasketPartialPct, g_volMin, g_volStep);
            if(cv > 0.0 && ClosePartialSide(type, cv, "basket partial"))
              {
               if(isBuy) { g_partialBuy = true; Persist("PB", 1.0); }
               else { g_partialSell = true; Persist("PS", 1.0); }
               g_partialEvents++;
              }
           }
        }

      double beTarget = 0.0;
      if(InpUseBasketBE && InpBasketBETrigger > 0 && points >= (double)InpBasketBETrigger)
         beTarget = isBuy ? avg + InpBasketBEOffset * g_point : avg - InpBasketBEOffset * g_point;

      if(InpUseBasketTrail && InpBasketTrailStart > 0 && points >= (double)InpBasketTrailStart)
        {
         double trailTarget = isBuy ? current - InpBasketTrailDist * g_point
                                    : current + InpBasketTrailDist * g_point;
         if(beTarget == 0.0) beTarget = trailTarget;
         else beTarget = isBuy ? MathMax(beTarget, trailTarget) : MathMin(beTarget, trailTarget);
        }
      if(beTarget > 0.0) ApplySideSL(type, beTarget);

      if(InpTpMode == RMG_TP_BASKET)
        {
         int didx = (type == POSITION_TYPE_BUY ? 0 : 1);
         double tpPts = (g_dynTP[didx] > 0.0 ? g_dynTP[didx] : (double)InpBasketTPPoints);
         double slPts = (g_dynSL[didx] > 0.0 ? g_dynSL[didx] : (double)InpBasketSlPoints);
         bool hitPts = (tpPts > 0.0 && points >= tpPts);
         bool hitMoney = (InpBasketTPMoney > 0.0 && profit >= InpBasketTPMoney);
         if(hitPts || hitMoney)
           {
            Log(StringFormat("Basket TP %s: %.0f pts profit %.2f",
                             type == POSITION_TYPE_BUY ? "BUY" : "SELL", points, profit));
            g_mBasketTP++;
            CloseSide(type, "basket TP");
            continue;
           }
         if(InpSlMode == RMG_SL_BASKET && slPts > 0.0 && points <= -slPts)
           {
            Log(StringFormat("Basket SL %s: %.0f pts profit %.2f",
                             type == POSITION_TYPE_BUY ? "BUY" : "SELL", points, profit));
            g_mBasketSL++;
            CloseSide(type, "basket SL");
           }
        }
     }
  }

void ManageProtection()
  {
   if(!InpUseBreakEven && !InpUseTrailing) return;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;

      bool isBuy = ((int)PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
      double entry = PositionGetDouble(POSITION_PRICE_OPEN);
      double sl = PositionGetDouble(POSITION_SL);
      double tp = PositionGetDouble(POSITION_TP);
      double price = isBuy ? Bid() : Ask();
      double points = RMG_ProfitPoints(isBuy, entry, price, g_point);
      double newSL = 0.0;

      if(InpUseBreakEven && points >= InpBreakEvenTrigger)
        {
         double be = isBuy ? entry + InpBreakEvenOffset * g_point : entry - InpBreakEvenOffset * g_point;
         be = RMG_NormalizePrice(be, g_digits);
         bool improves = (sl == 0.0) || (isBuy ? be > sl : be < sl);
         if(improves && RMG_StopDistanceValid(price, be, g_stopsLevel, g_point, isBuy)) newSL = be;
        }
      if(InpUseTrailing && points >= InpTrailingStart)
        {
         double trail = isBuy ? price - InpTrailingDistance * g_point : price + InpTrailingDistance * g_point;
         trail = RMG_NormalizePrice(trail, g_digits);
         bool improves = (sl == 0.0) ||
                         (isBuy ? (trail > sl + InpTrailingStep * g_point)
                                : (trail < sl - InpTrailingStep * g_point));
         if(improves && RMG_StopDistanceValid(price, trail, g_stopsLevel, g_point, isBuy)) newSL = trail;
        }

      if(newSL > 0.0)
        {
         if(!g_trade.PositionModify(t, newSL, tp))
            Log(StringFormat("Modify failed ticket=%s retcode=%u",
                             IntegerToString((long)t), g_trade.ResultRetcode()));
         else
           {
            static datetime lastMove = 0;
            if(TimeCurrent() - lastMove >= 30)
              {
               lastMove = TimeCurrent();
               Log(StringFormat("Protective SL moved ticket=%s to %s",
                                IntegerToString((long)t), DoubleToString(newSL, g_digits)));
              }
            LogVerbose(StringFormat("SL moved ticket=%s to %s",
                                    IntegerToString((long)t), DoubleToString(newSL, g_digits)));
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Dashboard                                                        |
//+------------------------------------------------------------------+
int      g_px = 8, g_py = 8, g_pw = 400, g_ph = 418;
bool     g_compact = false;
bool     g_mini = false;
bool     g_manualCompact = false;
int      g_barX = 0, g_bar1Y = 0, g_bar2Y = 0, g_barW = 0;
int      g_chipX = 0, g_chipY = 0, g_chipW = 84, g_chipH = 20;
int      g_btn1X = 0, g_btn2X = 0, g_btnY = 0, g_btnW1 = 176, g_btnW2 = 184, g_btnH = 26;
int      g_msgY = 0;
int      g_lastChartW = 0, g_lastChartH = 0;
datetime g_confirmCloseUntil = 0, g_confirmResetUntil = 0;
string   g_msgText = "";
color    g_msgColor = clrWhite;
datetime g_msgUntil = 0;
datetime g_lastRebuild = 0;

void DeletePanelObjects()
  {
   for(int i = ObjectsTotal(0) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i);
      if(StringFind(n, g_panelPrefix) == 0 ||
         n == g_resetButton || n == g_closeButton || n == g_collapseButton)
         ObjectDelete(0, n);
     }
  }

string Money(const double v)
  {
   if(MathAbs(v) >= 1000000.0) return StringFormat("%.2fM", v / 1000000.0);
   return StringFormat("%.2f", v);
  }
string SignedMoney(const double v) { return StringFormat("%+.2f", v); }

void UI_Label(const string id, const int x, const int y, const int size, const color clr, const string text)
  {
   string n = g_panelPrefix + id;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetString(0, n, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, size);
   ObjectSetString(0, n, OBJPROP_TEXT, (text == "" ? " " : text));
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
  }

void UI_Text(const string id, const string text, const color clr)
  {
   string n = g_panelPrefix + id;
   if(ObjectFind(0, n) < 0) return;
   ObjectSetString(0, n, OBJPROP_TEXT, (text == "" ? " " : text));
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
  }

void UI_ButtonText(const string name, const string text)
  {
   if(ObjectFind(0, name) >= 0) ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

void UI_Rect(const string id, const int x, const int y, const int w, const int h, const color fill, const color border)
  {
   string n = g_panelPrefix + id;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_BACK, false);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, fill);
   ObjectSetInteger(0, n, OBJPROP_COLOR, border);
  }

void UI_Button(const string name, const int x, const int y, const int w, const int h, const color bg, const string text)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_COLOR, clrWhite);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

color StateColor()
  {
   if(g_state == RMG_CAUTION) return C'245,158,11';
   if(g_state == RMG_WARNING) return C'249,115,22';
   if(g_state == RMG_BREACH) return C'239,68,68';
   if(g_state == RMG_EMERGENCY) return C'239,68,68';
   if(g_state == RMG_LOCKED) return C'168,85,247';
   return C'34,197,94';
  }

void ComputeLayout()
  {
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   if(cw <= 0) cw = 800;
   if(ch <= 0) ch = 600;

   g_mini = (cw < 340 || ch < 240);
   g_compact = (!g_mini && (cw < 430 || ch < 440 || g_manualCompact));
#ifdef RMG_FORCE_FULL
   g_mini = false;
   g_compact = false;
#endif

   g_pw = (g_mini ? 300 : (g_compact ? 360 : 400));
   g_ph = (g_mini ? 120 : (g_compact ? 190 : 520));

   int x = 8, y = 8;
   if(InpPanelCorner == RMG_CORNER_TOP_RIGHT || InpPanelCorner == RMG_CORNER_BOTTOM_RIGHT)
      x = cw - g_pw - 8;
   if(InpPanelCorner == RMG_CORNER_BOTTOM_LEFT || InpPanelCorner == RMG_CORNER_BOTTOM_RIGHT)
      y = ch - g_ph - 8;
   if(x < 4) x = 4;
   if(y < 4) y = 4;
   g_px = x; g_py = y;

   if(g_mini)
     {
      g_chipX = g_px + 224; g_chipY = g_py + 6; g_chipW = 68; g_chipH = 16;
      g_barX = g_px + 10; g_barW = 280;
      g_bar1Y = g_py + 50; g_bar2Y = g_py + 70;
      g_btn1X = g_px + 10; g_btn2X = g_px + 152;
      g_btnY = g_py + 92; g_btnW1 = 134; g_btnW2 = 138; g_btnH = 22;
      g_msgY = g_py + 78;
     }
   else if(g_compact)
     {
      g_chipX = g_px + 236; g_chipY = g_py + 7; g_chipW = 84; g_chipH = 18;
      g_barX = g_px + 12; g_barW = 336;
      g_bar1Y = g_py + 82; g_bar2Y = g_py + 100;
      g_btn1X = g_px + 12; g_btn2X = g_px + 186;
      g_btnY = g_py + 158; g_btnW1 = 166; g_btnW2 = 162; g_btnH = 24;
      g_msgY = g_py + 142;
     }
   else
     {
      g_chipX = g_px + 302; g_chipY = g_py + 8; g_chipW = 84; g_chipH = 20;
      g_barX = g_px + 14; g_barW = 372;
      g_bar1Y = g_py + 136; g_bar2Y = g_py + 176;
      g_btn1X = g_px + 14; g_btn2X = g_px + 202;
      g_btnY = g_py + 484; g_btnW1 = 176; g_btnW2 = 184; g_btnH = 26;
      g_msgY = g_py + 466;
     }
  }

void CreateDashboard()
  {
   if(!InpShowPanel) return;
   UI_Rect("BG", g_px, g_py, g_pw, g_ph, C'9,15,26', C'30,45,66');

   if(g_mini)
     {
      UI_Rect("HDR", g_px, g_py, g_pw, 30, C'14,25,42', C'14,25,42');
      UI_Rect("ACC", g_px, g_py, g_pw, 3, C'34,211,238', C'34,211,238');
      UI_Label("TITLE", g_px + 10, g_py + 5, 8, clrWhite, "RISK-MANAGED GRID");
      UI_Rect("CHIP", g_chipX, g_chipY, g_chipW, g_chipH, C'34,197,94', C'34,197,94');
      UI_Label("CHIPTXT", g_chipX + 5, g_chipY + 2, 6, clrWhite, "NORMAL");
      UI_Rect("DIV1", g_px, g_py + 30, g_pw, 1, C'30,45,66', C'30,45,66');

      UI_Label("L_DD", g_px + 10, g_py + 36, 7, C'130,148,171', "DD");
      UI_Label("V_DD", g_px + 44, g_py + 36, 7, clrWhite, "");
      UI_Label("L_DAY", g_px + 10, g_py + 56, 7, C'130,148,171', "Day");
      UI_Label("V_DAY", g_px + 44, g_py + 56, 7, clrWhite, "");
      UI_Label("L_MAR", g_px + 10, g_py + 78, 7, C'130,148,171', "Margin");
      UI_Label("V_MAR", g_px + 60, g_py + 78, 7, clrWhite, "");
      UI_Label("L_POS", g_px + 168, g_py + 78, 7, C'130,148,171', "Pos");
      UI_Label("V_POS", g_px + 196, g_py + 78, 7, clrWhite, "");

      UI_Rect("BAR1BG", g_barX, g_bar1Y, g_barW, 4, C'30,41,59', C'30,41,59');
      UI_Rect("BAR1FILL", g_barX, g_bar1Y, 2, 4, C'34,197,94', C'34,197,94');
      UI_Rect("BAR2BG", g_barX, g_bar2Y, g_barW, 4, C'30,41,59', C'30,41,59');
      UI_Rect("BAR2FILL", g_barX, g_bar2Y, 2, 4, C'34,197,94', C'34,197,94');
     }
   else if(g_compact)
     {
      UI_Rect("HDR", g_px, g_py, g_pw, 34, C'14,25,42', C'14,25,42');
      UI_Rect("ACC", g_px, g_py, g_pw, 3, C'34,211,238', C'34,211,238');
      UI_Label("TITLE", g_px + 12, g_py + 7, 9, clrWhite, "RISK-MANAGED GRID");
      UI_Label("SUB", g_px + 12, g_py + 20, 7, C'130,148,171',
               StringSubstr(_Symbol, 0, 12) + "  " + TimeframeName() + "  v2.10");
      UI_Rect("CHIP", g_chipX, g_chipY, g_chipW, g_chipH, C'34,197,94', C'34,197,94');
      UI_Label("CHIPTXT", g_chipX + 7, g_chipY + 3, 7, clrWhite, "NORMAL");
      UI_Rect("DIV1", g_px, g_py + 34, g_pw, 1, C'30,45,66', C'30,45,66');

      UI_Label("L_EQ", g_px + 12, g_py + 40, 7, C'130,148,171', "Equity");
      UI_Label("V_EQ", g_px + 78, g_py + 40, 8, clrWhite, "");
      UI_Label("L_BAL", g_px + 12, g_py + 56, 7, C'130,148,171', "Balance");
      UI_Label("V_BAL", g_px + 78, g_py + 56, 8, clrWhite, "");
      UI_Label("L_DD", g_px + 12, g_py + 70, 7, C'130,148,171', "Drawdown");
      UI_Label("V_DD", g_px + 130, g_py + 70, 8, clrWhite, "");
      UI_Label("L_DAY", g_px + 12, g_py + 88, 7, C'130,148,171', "Daily loss");
      UI_Label("V_DAY", g_px + 130, g_py + 88, 8, clrWhite, "");
      UI_Label("L_MAR", g_px + 12, g_py + 110, 7, C'130,148,171', "Margin");
      UI_Label("V_MAR", g_px + 78, g_py + 110, 8, clrWhite, "");
      UI_Label("L_POS", g_px + 210, g_py + 110, 7, C'130,148,171', "Pos");
      UI_Label("V_POS", g_px + 244, g_py + 110, 8, clrWhite, "");
      UI_Label("L_SPR", g_px + 12, g_py + 126, 7, C'130,148,171', "Spread");
      UI_Label("V_SPR", g_px + 76, g_py + 126, 8, clrWhite, "");
      UI_Label("L_SES", g_px + 186, g_py + 126, 7, C'130,148,171', "Session");
      UI_Label("V_SES", g_px + 244, g_py + 126, 8, clrWhite, "");

      UI_Rect("BAR1BG", g_barX, g_bar1Y, g_barW, 4, C'30,41,59', C'30,41,59');
      UI_Rect("BAR1FILL", g_barX, g_bar1Y, 2, 4, C'34,197,94', C'34,197,94');
      UI_Rect("BAR2BG", g_barX, g_bar2Y, g_barW, 4, C'30,41,59', C'30,41,59');
      UI_Rect("BAR2FILL", g_barX, g_bar2Y, 2, 4, C'34,197,94', C'34,197,94');

      UI_Label("MSG", g_px + 12, g_msgY, 7, C'90,108,132', "");
     }
   else
     {
      UI_Rect("HDR", g_px, g_py, g_pw, 36, C'14,25,42', C'14,25,42');
      UI_Rect("ACC", g_px, g_py, g_pw, 3, C'34,211,238', C'34,211,238');
      UI_Label("TITLE", g_px + 14, g_py + 7, 9, clrWhite, "RISK-MANAGED GRID");
      UI_Label("SUB", g_px + 14, g_py + 21, 7, C'130,148,171',
               StringSubstr(_Symbol, 0, 12) + "  " + TimeframeName() + "  v2.10");
      UI_Rect("CHIP", g_chipX, g_chipY, g_chipW, g_chipH, C'34,197,94', C'34,197,94');
      UI_Label("CHIPTXT", g_chipX + 8, g_chipY + 4, 7, clrWhite, "NORMAL");
      UI_Rect("DIV1", g_px, g_py + 36, g_pw, 1, C'30,45,66', C'30,45,66');

      UI_Label("S_ACC", g_px + 14, g_py + 46, 7, C'90,108,132', "ACCOUNT");
      UI_Label("L_BAL", g_px + 14, g_py + 62, 7, C'130,148,171', "Balance");
      UI_Label("V_BAL", g_px + 104, g_py + 62, 8, clrWhite, "");
      UI_Label("L_EQ", g_px + 206, g_py + 62, 7, C'130,148,171', "Equity");
      UI_Label("V_EQ", g_px + 296, g_py + 62, 8, clrWhite, "");
      UI_Label("L_PEAK", g_px + 14, g_py + 82, 7, C'130,148,171', "Peak equity");
      UI_Label("V_PEAK", g_px + 104, g_py + 82, 8, clrWhite, "");
      UI_Label("L_FLOAT", g_px + 206, g_py + 82, 7, C'130,148,171', "Floating P/L");
      UI_Label("V_FLOAT", g_px + 296, g_py + 82, 8, clrWhite, "");

      UI_Rect("DIV2", g_px + 14, g_py + 100, g_pw - 28, 1, C'24,36,54', C'24,36,54');
      UI_Label("S_RISK", g_px + 14, g_py + 106, 7, C'90,108,132', "RISK");
      UI_Label("L_DD", g_px + 14, g_py + 120, 7, C'130,148,171', "Peak drawdown");
      UI_Label("V_DD", g_px + 206, g_py + 120, 8, clrWhite, "");
      UI_Label("R_DD", g_px + 14, g_py + 144, 7, C'90,108,132', "");
      UI_Label("L_DAY", g_px + 14, g_py + 160, 7, C'130,148,171', "Daily loss");
      UI_Label("V_DAY", g_px + 206, g_py + 160, 8, clrWhite, "");
      UI_Label("R_DAY", g_px + 14, g_py + 184, 7, C'90,108,132', "");
      UI_Label("L_MAR", g_px + 14, g_py + 200, 7, C'130,148,171', "Margin level");
      UI_Label("V_MAR", g_px + 206, g_py + 200, 8, clrWhite, "");
      UI_Label("X_MAR", g_px + 300, g_py + 200, 7, C'90,108,132', "");

      UI_Rect("BAR1BG", g_barX, g_bar1Y, g_barW, 5, C'30,41,59', C'30,41,59');
      UI_Rect("BAR1FILL", g_barX, g_bar1Y, 2, 5, C'34,197,94', C'34,197,94');
      UI_Rect("BAR2BG", g_barX, g_bar2Y, g_barW, 5, C'30,41,59', C'30,41,59');
      UI_Rect("BAR2FILL", g_barX, g_bar2Y, 2, 5, C'34,197,94', C'34,197,94');

      UI_Rect("DIV3", g_px + 14, g_py + 218, g_pw - 28, 1, C'24,36,54', C'24,36,54');
      UI_Label("S_EXPO", g_px + 14, g_py + 224, 7, C'90,108,132', "OPEN EXPOSURE");
      UI_Label("L_POS", g_px + 14, g_py + 240, 7, C'130,148,171', "Positions");
      UI_Label("V_POS", g_px + 104, g_py + 240, 8, clrWhite, "");
      UI_Label("L_LOTS", g_px + 220, g_py + 240, 7, C'130,148,171', "Open lots");
      UI_Label("V_LOTS", g_px + 306, g_py + 240, 8, clrWhite, "");
      UI_Label("L_GRID", g_px + 14, g_py + 258, 7, C'130,148,171', "Grid levels");
      UI_Label("V_GRID", g_px + 104, g_py + 258, 8, clrWhite, "");

      UI_Rect("DIV4", g_px + 14, g_py + 276, g_pw - 28, 1, C'24,36,54', C'24,36,54');
      UI_Label("S_EXEC", g_px + 14, g_py + 282, 7, C'90,108,132', "EXECUTION");
      UI_Label("L_SPR", g_px + 14, g_py + 298, 7, C'130,148,171', "Spread");
      UI_Label("V_SPR", g_px + 104, g_py + 298, 8, clrWhite, "");
      UI_Label("L_SES", g_px + 206, g_py + 298, 7, C'130,148,171', "Session");
      UI_Label("V_SES", g_px + 296, g_py + 298, 8, clrWhite, "");
      UI_Label("L_TRD", g_px + 14, g_py + 316, 7, C'130,148,171', "Trading");
      UI_Label("V_TRD", g_px + 104, g_py + 316, 8, clrWhite, "");
      UI_Label("L_STP", g_px + 206, g_py + 316, 7, C'130,148,171', "Grid step");
      UI_Label("V_STP", g_px + 296, g_py + 316, 8, clrWhite, "");
      UI_Label("L_MOD", g_px + 14, g_py + 334, 7, C'130,148,171', "Mode");
      UI_Label("V_MOD", g_px + 104, g_py + 334, 8, clrWhite, "");

      UI_Rect("DIV5", g_px + 14, g_py + 414, g_pw - 28, 1, C'24,36,54', C'24,36,54');
      UI_Label("S_FEAS", g_px + 14, g_py + 420, 7, C'90,108,132', "FEASIBILITY");
      UI_Label("FEAS1", g_px + 14, g_py + 434, 7, clrWhite, "");
      UI_Label("FEAS2", g_px + 14, g_py + 448, 7, C'130,148,171', "");
      UI_Label("MSG", g_px + 14, g_msgY, 7, C'90,108,132', "");

      UI_Rect("DIV6", g_px + 14, g_py + 350, g_pw - 28, 1, C'24,36,54', C'24,36,54');
      UI_Label("S_STRAT", g_px + 14, g_py + 356, 7, C'90,108,132', "ADAPTIVE FILTERS");
      UI_Label("L_BIAS", g_px + 14, g_py + 370, 7, C'130,148,171', "Trend bias");
      UI_Label("V_BIAS", g_px + 104, g_py + 370, 8, clrWhite, "");
      UI_Label("L_REG", g_px + 206, g_py + 370, 7, C'130,148,171', "Regime");
      UI_Label("V_REG", g_px + 296, g_py + 370, 8, clrWhite, "");
      UI_Label("L_Q", g_px + 14, g_py + 388, 7, C'130,148,171', "Quality");
      UI_Label("V_Q", g_px + 104, g_py + 388, 8, clrWhite, "");
      UI_Label("L_NEWS", g_px + 206, g_py + 388, 7, C'130,148,171', "News");
      UI_Label("V_NEWS", g_px + 296, g_py + 388, 8, clrWhite, "");
      UI_Label("L_TH", g_px + 14, g_py + 406, 7, C'130,148,171', "Thesis");
      UI_Label("V_TH", g_px + 104, g_py + 406, 8, clrWhite, "");
      UI_Label("L_BUD", g_px + 206, g_py + 406, 7, C'130,148,171', "Risk used");
      UI_Label("V_BUD", g_px + 296, g_py + 406, 8, clrWhite, "");
     }

   UI_Button(g_resetButton, g_btn1X, g_btnY, g_btnW1, g_btnH, C'37,99,235', "Reset risk lock");
   UI_Button(g_closeButton, g_btn2X, g_btnY, g_btnW2, g_btnH, C'185,28,28', "Close EA positions");

   if(g_mini) return;

   if(ObjectFind(0, g_collapseButton) < 0)
     {
      ObjectCreate(0, g_collapseButton, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, g_collapseButton, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, g_collapseButton, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, g_collapseButton, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, g_collapseButton, OBJPROP_COLOR, clrWhite);
     }
   ObjectSetInteger(0, g_collapseButton, OBJPROP_BGCOLOR, C'30,45,66');
   ObjectSetString(0, g_collapseButton, OBJPROP_TEXT, (g_compact ? "+" : "-"));
   if(g_compact)
     {
      ObjectSetInteger(0, g_collapseButton, OBJPROP_XDISTANCE, g_px + 330);
      ObjectSetInteger(0, g_collapseButton, OBJPROP_YDISTANCE, g_py + 7);
      ObjectSetInteger(0, g_collapseButton, OBJPROP_XSIZE, 22);
      ObjectSetInteger(0, g_collapseButton, OBJPROP_YSIZE, 18);
     }
   else
     {
      ObjectSetInteger(0, g_collapseButton, OBJPROP_XDISTANCE, g_px + 272);
      ObjectSetInteger(0, g_collapseButton, OBJPROP_YDISTANCE, g_py + 8);
      ObjectSetInteger(0, g_collapseButton, OBJPROP_XSIZE, 22);
      ObjectSetInteger(0, g_collapseButton, OBJPROP_YSIZE, 20);
     }
  }

void BarSet(const int index, const double ratio, const color clr)
  {
   double r = MathMin(1.0, MathMax(0.0, ratio));
   int y = (index == 1 ? g_bar1Y : g_bar2Y);
   int h = (g_compact || g_mini) ? 4 : 5;
   int w = 2 + (int)MathRound(r * (double)(g_barW - 2));
   UI_Rect("BAR" + IntegerToString(index) + "BG", g_barX, y, g_barW, h, C'30,41,59', C'30,41,59');
   UI_Rect("BAR" + IntegerToString(index) + "FILL", g_barX, y, w, h, clr, clr);
  }

void UpdateDashboard()
  {
   if(!InpShowPanel) return;

   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   if(cw != g_lastChartW || ch != g_lastChartH)
     {
      if(TimeCurrent() != g_lastRebuild)
        {
         g_lastRebuild = TimeCurrent();
         g_lastChartW = cw;
         g_lastChartH = ch;
         ComputeLayout();
         DeletePanelObjects();
         CreateDashboard();
         Log(StringFormat("UI layout %dx%d %s", cw, ch,
                          g_mini ? "mini" : (g_compact ? "compact" : "full")));
        }
     }

   if(TimeCurrent() == g_lastDash) return;
   g_lastDash = TimeCurrent();

   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double floating = equity - balance;
   double dd = RMG_DrawdownPct(g_peak, equity);
   double loss = RMG_LossPct(g_dayBase, equity);
   int buys = CountPositions(POSITION_TYPE_BUY);
   int sells = CountPositions(POSITION_TYPE_SELL);
   double margin = (CountAllPositions() > 0) ? AccountInfoDouble(ACCOUNT_MARGIN_LEVEL) : 0.0;
   double spread = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double ddRatio = dd / InpMaxDrawdownPct;
   double dlRatio = loss / InpDailyLossPct;

   color riskColor = (ddRatio >= 0.8 || dlRatio >= 0.8) ? C'239,68,68'
                     : ((ddRatio >= 0.5 || dlRatio >= 0.5) ? C'245,158,11' : C'34,197,94');

   color pill = g_growthBanner ? C'239,68,68' : StateColor();
   UI_Rect("CHIP", g_chipX, g_chipY, g_chipW, g_chipH, pill, pill);
   string chipTxt = g_growthBanner ? "GROWTH" : (g_locked ? "LOCKED" : StateName(g_state));
   if(!g_feasible && !g_growthBanner) chipTxt = "INFEAS";
   UI_Text("CHIPTXT", chipTxt, clrWhite);

   UI_Text("V_BAL", Money(balance), clrWhite);
   UI_Text("V_EQ", Money(equity), clrWhite);
   UI_Text("V_PEAK", Money(g_peak), clrWhite);
   UI_Text("V_FLOAT", SignedMoney(floating), (floating >= 0.0 ? C'34,197,94' : C'239,68,68'));

   UI_Text("V_DD", StringFormat("%.2f%% / %.2f%%", dd, InpMaxDrawdownPct),
           (ddRatio >= 0.8 ? C'239,68,68' : (ddRatio >= 0.5 ? C'245,158,11' : clrWhite)));
   UI_Text("R_DD", StringFormat("Remaining allowance %.2f%%", MathMax(0.0, InpMaxDrawdownPct - dd)), C'90,108,132');
   UI_Text("V_DAY", StringFormat("%.2f%% / %.2f%%", loss, InpDailyLossPct),
           (dlRatio >= 0.8 ? C'239,68,68' : (dlRatio >= 0.5 ? C'245,158,11' : clrWhite)));
   UI_Text("R_DAY", StringFormat("Remaining allowance %.2f%%", MathMax(0.0, InpDailyLossPct - loss)), C'90,108,132');

   UI_Text("V_MAR", (margin > 0.0 ? StringFormat("%.0f%%", margin) : "n/a"),
           (margin > 0.0 && margin <= InpMinMarginLevelPct * 1.25 ? C'245,158,11' : clrWhite));
   UI_Text("X_MAR", StringFormat("min %.0f%%", InpMinMarginLevelPct), C'90,108,132');

   if(g_mini)
      UI_Text("V_POS", StringFormat("%dB · %dS", buys, sells), clrWhite);
   else
      UI_Text("V_POS", StringFormat("%d buy · %d sell", buys, sells), clrWhite);
   UI_Text("V_LOTS", StringFormat("%.2f / %.2f", TotalLots(-1), InpMaxTotalLots), clrWhite);
   UI_Text("V_GRID", StringFormat("B %d/%d · S %d/%d", g_buyLevels, InpMaxLevelsPerSide,
                                  g_sellLevels, InpMaxLevelsPerSide), clrWhite);

   UI_Text("V_SPR", StringFormat("%.0f / %d pts", spread, InpMaxSpreadPoints), clrWhite);
   UI_Text("V_SES", (SessionOK() ? "OPEN" : "CLOSED"), (SessionOK() ? C'34,197,94' : C'239,68,68'));
   UI_Text("V_TRD", (g_locked ? "Locked" : (TerminalReady() ? "Allowed" : "Blocked")),
           (g_locked ? C'168,85,247' : (TerminalReady() ? C'34,197,94' : C'239,68,68')));
   UI_Text("V_STP", StringFormat("%.0f pts", CurrentStepPoints()), clrWhite);
   UI_Text("V_MOD", DirectionName() + " · TP " + TpName() + " · SL " + SlName(), clrWhite);

   g_biasNow = TrendBiasDir();
   g_regimeNow = RegimeNow();
   g_newsBlocked = NewsBlocks();
   double vppNow = ValuePerPointPerLot();
   double slPtsNow = (InpSlMode == RMG_SL_BASKET) ? (double)InpBasketSlPoints
                     : ((InpSlMode == RMG_SL_PER_TRADE) ? (double)InpSlPointsPerTrade : (double)InpStepPoints);
   double usedPct = (equity > 0.0 && vppNow > 0.0)
                    ? TotalLots(-1) * MathMax(1.0, slPtsNow) * vppNow / equity * 100.0 : 0.0;
   double capNow = InpMaxDrawdownPct * RiskThrottleFactor();
   UI_Text("V_BIAS", (g_biasNow > 0 ? "UP" : (g_biasNow < 0 ? "DOWN" : "flat")),
           (g_biasNow == 0 ? C'130,148,171' : clrWhite));
   UI_Text("V_REG", (g_regimeNow == 1 ? "trend" : (g_regimeNow == 2 ? "range" : "mixed")), clrWhite);
   UI_Text("V_Q", StringFormat("%.0f / %.0f", g_qualityScore, InpQualityMinScore),
           (g_qualityScore >= InpQualityMinScore ? C'34,197,94' : C'245,158,11'));
   UI_Text("V_NEWS", (!InpUseNewsFilter ? "off" : (g_newsBlocked ? "BLOCK" : "clear")),
           (!InpUseNewsFilter ? C'130,148,171' : (g_newsBlocked ? C'239,68,68' : C'34,197,94')));
   string th = "none";
   if(CountPositions(POSITION_TYPE_BUY) > 0) th = "LONG";
   if(CountPositions(POSITION_TYPE_SELL) > 0) th = (th == "none" ? "SHORT" : "L+S");
   UI_Text("V_TH", th, clrWhite);
   UI_Text("V_BUD", StringFormat("%.1f%% / %.1f%%", usedPct, MathMax(0.0, capNow)),
           (capNow > 0.0 && usedPct > capNow ? C'239,68,68' : clrWhite));

   BarSet(1, ddRatio, riskColor);
   BarSet(2, dlRatio, riskColor);

   if(!g_compact && !g_mini)
     {
      UI_Text("S_FEAS", (g_growthBanner ? "GROWTH PROFILE - RISK ABOVE SIGNED CHECKLIST" : "FEASIBILITY"),
              (g_growthBanner ? C'239,68,68' : C'90,108,132'));
      UI_Text("FEAS1", StringFormat("Max safe levels %d - basket worst-case %.2f%%",
                                    g_maxSafeLevels, g_worstCasePct),
              (g_feasible ? C'34,197,94' : C'239,68,68'));
      UI_Text("FEAS2", StringFormat("%s - %d lvls need balance %.2f",
                                    g_isCent ? "CENT" : "STANDARD", CurrentLevelsCap(),
                                    DispMoney(g_minBalForCfg)),
              (g_feasible ? C'130,148,171' : C'245,158,11'));
     }

   if(g_confirmResetUntil > TimeCurrent())
      UI_ButtonText(g_resetButton, "Confirm reset?");
   else
      UI_ButtonText(g_resetButton, ((g_compact || g_mini) ? "Reset" : "Reset risk lock"));
   if(g_confirmCloseUntil > TimeCurrent())
      UI_ButtonText(g_closeButton, "Confirm close?");
   else
      UI_ButtonText(g_closeButton, ((g_compact || g_mini) ? "Close EA" : "Close EA positions"));

   string msg = "";
   color msgClr = C'90,108,132';
   if(g_msgUntil > TimeCurrent()) { msg = g_msgText; msgClr = g_msgColor; }
   else if(g_compact)
     {
      msg = StringFormat("max %d lvls - worst %.2f%%", g_maxSafeLevels, g_worstCasePct);
      if(g_growthBanner) { msg = "GROWTH profile active"; msgClr = C'239,68,68'; }
      else if(!g_feasible) msgClr = C'239,68,68';
     }
   else if(g_mini) msg = "";
   UI_Text("MSG", (msg == "" ? " " : msg), msgClr);

   ChartRedraw(0);
  }

void Msg(const string text, const color clr, const int seconds = 10)
  {
   g_msgText = text;
   g_msgColor = clr;
   g_msgUntil = TimeCurrent() + seconds;
  }

void ForceDashboard()
  {
   g_lastDash = 0;
   UpdateDashboard();
  }

//+------------------------------------------------------------------+
//| Recovery                                                         |
//+------------------------------------------------------------------+
void ReconcileLevels()
  {
   int buys = CountPositions(POSITION_TYPE_BUY);
   int sells = CountPositions(POSITION_TYPE_SELL);
   double baseLot = MathMax(g_volMin, InpFixedLot);
   g_buyLevels = RMG_ReconciledLevels(g_netting, buys, g_buyLevels, TotalLots(POSITION_TYPE_BUY), baseLot);
   g_sellLevels = RMG_ReconciledLevels(g_netting, sells, g_sellLevels, TotalLots(POSITION_TYPE_SELL), baseLot);
   SaveLevels();
  }

//+------------------------------------------------------------------+
//| Work Package H : journal + per-run summary                       |
//+------------------------------------------------------------------+
int g_journal = INVALID_HANDLE;

void JournalRow(const string ev, const int side, const int level, const double lots,
                const double price, const double profit)
  {
   if(g_journal == INVALID_HANDLE) return;
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double dd = RMG_DrawdownPct(g_peak, eq);
   FileWrite(g_journal, ev, TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS),
             (side == 1 ? "BUY" : (side == -1 ? "SELL" : "-")), IntegerToString(level),
             DoubleToString(lots, 2), DoubleToString(price, g_digits),
             IntegerToString((int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD)),
             DoubleToString(profit, 2), DoubleToString(eq, 2),
             DoubleToString(dd, 2), IntegerToString(g_basketId));
  }

void OpenJournal()
  {
   if(!InpWriteJournal || !MQLInfoInteger(MQL_TESTER)) return;
   g_journal = FileOpen(StringFormat("RMG_H_TRADES_%s.csv", InpReportTag),
                        FILE_WRITE | FILE_CSV | FILE_ANSI | FILE_COMMON, ',');
   if(g_journal == INVALID_HANDLE) { Log(StringFormat("Journal open failed err=%d", GetLastError())); return; }
   FileWrite(g_journal, "event", "time", "side", "level", "lots", "price", "spread_pts",
             "profit", "equity", "dd_pct", "basket_id");
  }

void CloseJournal()
  {
   if(g_journal != INVALID_HANDLE) { FileClose(g_journal); g_journal = INVALID_HANDLE; }
  }

void WriteSummary()
  {
   if(!InpWriteJournal || !MQLInfoInteger(MQL_TESTER)) return;
   int f = FileOpen(StringFormat("RMG_H_SUM_%s.csv", InpReportTag),
                    FILE_WRITE | FILE_CSV | FILE_ANSI | FILE_COMMON, ',');
   if(f == INVALID_HANDLE) return;
   double dep  = TesterStatistics(STAT_INITIAL_DEPOSIT);
   double prof = TesterStatistics(STAT_PROFIT);
   double pf   = TesterStatistics(STAT_PROFIT_FACTOR);
   double edd  = TesterStatistics(STAT_EQUITYDD_PERCENT);
   int trades  = (int)TesterStatistics(STAT_TRADES);
   double idlePct = (g_timeTotal > 0 ? 100.0 * (double)(g_timeTotal - g_timeInMarket) / (double)g_timeTotal : 0.0);
   double avgWin  = (g_cntWin  > 0 ? g_sumWin / g_cntWin : 0.0);
   double avgLoss = (g_cntLoss > 0 ? g_sumLossAbs / g_cntLoss : 0.0);
   double winRate = (g_cntWin + g_cntLoss > 0 ? 100.0 * g_cntWin / (g_cntWin + g_cntLoss) : 0.0);
   FileWrite(f, "tag", "symbol", "scale", "deposit", "net_money", "net_pct", "dd_pct", "trades",
             "wins", "losses", "win_rate", "avg_win", "avg_loss", "pf", "spread_cost",
             "idle_pct", "max_lots", "max_pos", "breaches", "lock_events", "worst_basket",
             "max_safe_levels", "worst_case_cfg_pct", "growth", "feasible",
             "engine", "final_equity", "target_reached", "target_day", "survived",
             "max_margin_pct", "max_loss_streak", "daily_stage", "min_margin_level",
             "quality_blocks", "news_blocks", "invalidations", "partial_events",
             "profit_floor", "min_equity", "risk_locks");
   double eqf = AccountInfoDouble(ACCOUNT_EQUITY);
   FileWrite(f, InpReportTag, _Symbol, DoubleToString(g_acctScale, 0),
             DoubleToString(dep, 2), DoubleToString(prof, 2),
             DoubleToString(dep > 0 ? prof / dep * 100.0 : 0.0, 2), DoubleToString(edd, 2),
             IntegerToString(trades), IntegerToString(g_cntWin), IntegerToString(g_cntLoss),
             DoubleToString(winRate, 1), DoubleToString(avgWin, 2), DoubleToString(avgLoss, 2),
             DoubleToString(pf, 2), DoubleToString(g_sumSpreadCost, 2), DoubleToString(idlePct, 1),
             DoubleToString(g_mMaxLots, 2), IntegerToString(g_mMaxPositions),
             IntegerToString(g_mBreaches), IntegerToString(g_lockEvents),
             DoubleToString(g_worstBasket, 2), IntegerToString(g_maxSafeLevels),
             DoubleToString(g_worstCasePct, 2), (g_growthBanner ? "yes" : "no"),
             (g_feasible ? "yes" : "no"),
             (g_engine == RMG_ENGINE_MOMENTUM ? "MOMENTUM" : "GRID"),
             DoubleToString(eqf, 2), (g_targetReached ? "yes" : "no"), IntegerToString(g_targetDay),
             (eqf > g_initBalance * 0.3 ? "yes" : "no"),
             DoubleToString(g_maxMarginPct, 1), IntegerToString(g_maxLossStreak),
             IntegerToString(g_dailyStage), DoubleToString(g_minMarginLevel, 1),
             IntegerToString(g_qualityBlocks), IntegerToString(g_newsBlocks),
             IntegerToString(g_invalidations), IntegerToString(g_partialEvents),
             (g_profitFloorArmed ? "yes" : "no"),
             DoubleToString(TesterStatistics(STAT_EQUITYMIN), 2),
             IntegerToString(g_riskLocks));
   FileClose(f);
  }

//+------------------------------------------------------------------+
//| Tester statistics                                                |
//+------------------------------------------------------------------+
void UpdateMetrics()
  {
   int p = CountAllPositions();
   if(p > g_mMaxPositions) g_mMaxPositions = p;
   double l = TotalLots(-1);
   if(l > g_mMaxLots) g_mMaxLots = l;
   double d = RMG_DrawdownPct(g_peak, AccountInfoDouble(ACCOUNT_EQUITY));
   if(d > g_mMaxDD) g_mMaxDD = d;
   double s = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(s > g_mMaxSpread) g_mMaxSpread = s;
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if(eq > 0.0)
     {
      double pct = AccountInfoDouble(ACCOUNT_MARGIN) / eq * 100.0;
      if(pct > g_maxMarginPct) g_maxMarginPct = pct;
     }
   if(p > 0)
     {
      double ml = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
      if(ml > 0.0 && (g_minMarginLevel <= 0.0 || ml < g_minMarginLevel)) g_minMarginLevel = ml;
     }
  }

void PrintTesterStats()
  {
   if(!MQLInfoInteger(MQL_TESTER)) return;
   PrintFormat("[RMG][STATS] deposit=%.2f profit=%.2f grossProfit=%.2f grossLoss=%.2f",
               TesterStatistics(STAT_INITIAL_DEPOSIT), TesterStatistics(STAT_PROFIT),
               TesterStatistics(STAT_GROSS_PROFIT), TesterStatistics(STAT_GROSS_LOSS));
   PrintFormat("[RMG][STATS] maxTradeProfit=%.2f maxTradeLoss=%.2f balanceDD=%.2f balanceDDPct=%.2f",
               TesterStatistics(STAT_MAX_PROFITTRADE), TesterStatistics(STAT_MAX_LOSSTRADE),
               TesterStatistics(STAT_BALANCE_DD), TesterStatistics(STAT_BALANCEDD_PERCENT));
   PrintFormat("[RMG][STATS] equityDD=%.2f equityDDPct=%.2f payoff=%.2f profitFactor=%.2f",
               TesterStatistics(STAT_EQUITY_DD), TesterStatistics(STAT_EQUITYDD_PERCENT),
               TesterStatistics(STAT_EXPECTED_PAYOFF), TesterStatistics(STAT_PROFIT_FACTOR));
   PrintFormat("[RMG][STATS] recovery=%.2f sharpe=%.2f trades=%.0f wins=%.0f losses=%.0f longs=%.0f shorts=%.0f",
               TesterStatistics(STAT_RECOVERY_FACTOR), TesterStatistics(STAT_SHARPE_RATIO),
               TesterStatistics(STAT_TRADES), TesterStatistics(STAT_PROFIT_TRADES),
               TesterStatistics(STAT_LOSS_TRADES), TesterStatistics(STAT_LONG_TRADES),
               TesterStatistics(STAT_SHORT_TRADES));
   PrintFormat("[RMG][STATS] maxPositions=%d maxLots=%.2f ownMaxDD=%.2f maxSpread=%.0f breaches=%d basketTP=%d basketSL=%d orders=%d failed=%d riskLocks=%d",
               g_mMaxPositions, g_mMaxLots, g_mMaxDD, g_mMaxSpread,
               g_mBreaches, g_mBasketTP, g_mBasketSL, g_mOrders, g_mFailed, g_riskLocks);
   double idle = (g_timeTotal > 0 ? 100.0 * (double)(g_timeTotal - g_timeInMarket) / (double)g_timeTotal : 0.0);
   double avgW = (g_cntWin  > 0 ? g_sumWin / g_cntWin : 0.0);
   double avgL = (g_cntLoss > 0 ? g_sumLossAbs / g_cntLoss : 0.0);
   PrintFormat("[RMG][STATS2] avgWin=%.2f avgLoss=%.2f spreadCost=%.2f idlePct=%.1f worstBasket=%.2f lockEvents=%d scale=%.0f maxSafeLevels=%d worstCaseCfg=%.2f growth=%s",
               avgW, avgL, g_sumSpreadCost, idle, g_worstBasket, g_lockEvents, g_acctScale,
               g_maxSafeLevels, g_worstCasePct, g_growthBanner ? "yes" : "no");
   PrintFormat("[RMG][STATS2] timeTotalSec=%d timeInMarketSec=%d", (int)g_timeTotal, (int)g_timeInMarket);
   string hist = "";
   for(int i = 0; i < 8; i++) if(g_levelFills[i] > 0) hist += StringFormat("L%d:%d ", i + 1, g_levelFills[i]);
   PrintFormat("[RMG][STATS2] levelFills=%s", hist);
  }

//+------------------------------------------------------------------+
//| Momentum engine (v3.0) — breakout / trend, compounding, capped   |
//+------------------------------------------------------------------+
double MomATR()
  {
   double b[1];
   if(g_momATRHandle != INVALID_HANDLE && CopyBuffer(g_momATRHandle, 0, 1, 1, b) == 1)
      return b[0];
   return 0.0;
  }

int BreakoutSignal()
  {
   if(g_momEMAHandle == INVALID_HANDLE) return 0;
   int hiIdx = iHighest(_Symbol, _Period, MODE_HIGH, InpMomBreakoutN, 2);
   int loIdx = iLowest(_Symbol, _Period, MODE_LOW, InpMomBreakoutN, 2);
   if(hiIdx < 0 || loIdx < 0) return 0;
   double hi = iHigh(_Symbol, _Period, hiIdx);
   double lo = iLow(_Symbol, _Period, loIdx);
   double c  = iClose(_Symbol, _Period, 1);
   double ma[1];
   double ema = 0.0;
   if(CopyBuffer(g_momEMAHandle, 0, 1, 1, ma) == 1) ema = ma[0];
   bool up = (ema == 0.0 || c > ema);
   bool dn = (ema == 0.0 || c < ema);
   if(c > hi && up) return 1;
   if(c < lo && dn) return -1;
   return 0;
  }

void ResetMomentum()
  {
   g_momDir = 0; g_momUnits = 0; g_momExtreme = 0.0;
   g_momEntryPrice = 0.0; g_momRiskDist = 0.0;
  }

bool OpenMomentum(const int sig)
  {
   double atr = MomATR();
   if(atr <= 0.0) return false;
   double dist = atr * InpMomATRStop;
   if(dist <= 0.0) return false;
   double vpp = ValuePerPointPerLot();
   if(vpp <= 0.0) return false;
   double price = (sig > 0 ? Ask() : Bid());
   if(price <= 0.0) return false;
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double stopPts = dist / g_point;
   double lots = RMG_LotForRisk(equity, InpMomRiskPct, stopPts, vpp, g_volMin, g_volMax, g_volStep);
   double minLot = MathMax(g_volMin, g_volStep);
   if(minLot <= 1e-9) minLot = 0.01;
   if(lots <= 0.0) lots = minLot;
   double remaining = InpMaxTotalLots - TotalLots(-1);
   if(remaining < minLot) return false;
   lots = MathMin(lots, MathMin(InpMaxLotPerOrder, remaining));
   lots = RMG_FloorVolume(lots, g_volMin, g_volMax, g_volStep);
   if(lots <= 0.0) return false;

   double sl = (sig > 0 ? price - dist : price + dist);
   sl = RMG_NormalizePrice(sl, g_digits);
   double tp = 0.0;
   if(InpMomATRTP > 0.0)
      tp = RMG_NormalizePrice(sig > 0 ? price + atr * InpMomATRTP : price - atr * InpMomATRTP, g_digits);

   if(!MarginAllows(sig > 0 ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, lots, price)) return false;

   bool ok = (sig > 0) ? g_trade.Buy(lots, _Symbol, 0.0, sl, tp, InpTradeComment)
                       : g_trade.Sell(lots, _Symbol, 0.0, sl, tp, InpTradeComment);
   uint rc = g_trade.ResultRetcode();
   if(!ok || (rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_PLACED && rc != TRADE_RETCODE_DONE_PARTIAL))
     {
      g_mFailed++;
      Log(StringFormat("[MOM] order FAILED %s retcode=%u", sig > 0 ? "BUY" : "SELL", rc));
      return false;
     }
   g_mOrders++;
   if(g_momUnits == 0)
     {
      g_momDir = sig; g_momEntryPrice = g_trade.ResultPrice();
      g_momRiskDist = dist; g_momExtreme = g_momEntryPrice;
      g_momEntryTime = TimeCurrent();
     }
   g_momUnits++;
   g_sumSpreadCost += (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) * lots * vpp;
   JournalRow("ENTRY", sig, g_momUnits, lots, g_trade.ResultPrice(), 0.0);
   Log(StringFormat("[MOM] %s %.2f lot stop=%.0fpts atr=%.0fpts units=%d",
                    sig > 0 ? "BUY" : "SELL", lots, stopPts, atr / g_point, g_momUnits));
   return true;
  }

void ManageMomentumTrail()
  {
   double atr = MomATR();
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(!PositionSelectByTicket(t)) continue;
      if(!IsOurPosition()) continue;
      bool isBuy = ((int)PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
      double price = isBuy ? Bid() : Ask();
      if(isBuy)  { if(g_momExtreme <= 0.0 || price > g_momExtreme) g_momExtreme = price; }
      else       { if(g_momExtreme <= 0.0 || price < g_momExtreme) g_momExtreme = price; }
      if(InpMomATRTrail > 0.0 && atr > 0.0)
        {
         double sl = PositionGetDouble(POSITION_SL);
         double tp = PositionGetDouble(POSITION_TP);
         double newSL = isBuy ? g_momExtreme - atr * InpMomATRTrail : g_momExtreme + atr * InpMomATRTrail;
         newSL = RMG_NormalizePrice(newSL, g_digits);
         bool improves = (sl == 0.0) || (isBuy ? (newSL > sl + 2.0 * g_point) : (newSL < sl - 2.0 * g_point));
         if(improves && RMG_StopDistanceValid(price, newSL, g_stopsLevel, g_point, isBuy))
            g_trade.PositionModify(t, newSL, tp);
        }
     }
  }

void MomentumLogic()
  {
   if(!TerminalReady()) return;
   if(CountAllPositions() == 0) ResetMomentum();
   ManageMomentumTrail();
   if(!SessionOK()) return;
   if(!SpreadOK()) return;
   if(!CanCreateRisk()) return;

   if(g_momUnits == 0)
     {
      int sig = BreakoutSignal();
      if(sig != 0) OpenMomentum(sig);
     }
   else if(InpMomMaxPyramid > 1 && g_momUnits < InpMomMaxPyramid)
     {
      double price = (g_momDir > 0 ? Bid() : Ask());
      double progress = (g_momDir > 0 ? price - g_momEntryPrice : g_momEntryPrice - price);
      if(progress >= InpMomAddR * g_momRiskDist && BreakoutSignal() == g_momDir)
         OpenMomentum(g_momDir);
     }
  }

void UpdateTargetState()
  {
   if(!g_targetOn || g_targetReached) return;
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double targetUnits = g_targetMoney * g_acctScale;
   if(eq >= targetUnits)
     {
      g_targetReached = true;
      g_targetDay = (int)((TimeCurrent() - g_targetStartTime) / 86400) + 1;
      Log(StringFormat("[TARGET] goal %.2f (real) reached: equity %.2f (real) on day %d",
                       g_targetMoney, DispMoney(eq), g_targetDay));
     }
  }

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_gvPrefix = StringFormat("RMG_%d_", InpMagic);
   SymbolSelect(_Symbol, true);
#ifdef RMG_UI_SHOT
   ShotStatus("init-start");
#endif

   if(MQLInfoInteger(MQL_TESTER))
     {
      GlobalVariableDel(g_gvPrefix + "PEAK");
      GlobalVariableDel(g_gvPrefix + "DAYKEY");
      GlobalVariableDel(g_gvPrefix + "DAYBASE");
      GlobalVariableDel(g_gvPrefix + "LOCK");
      GlobalVariableDel(g_gvPrefix + "BL");
      GlobalVariableDel(g_gvPrefix + "SL");
      Log("Tester run: persisted risk state cleared.");
     }

   if(!ValidateInputs()) { ShotStatus("inputs-fail"); return INIT_PARAMETERS_INCORRECT; }
   if(!ValidateSymbol()) { ShotStatus("symbol-fail"); return INIT_FAILED; }
   g_symbolAllowed = SymbolAllowed();
   if(!g_symbolAllowed)
      Log(StringFormat("[SYMBOL] %s not in whitelist '%s': trading disabled.", _Symbol, InpSymbolWhitelist));
#ifdef RMG_UI_SHOT
   ShotStatus("validated");
#endif

   DetectAccountScale();
   g_growthBanner = (InpMaxDrawdownPct > 5.0 + 1e-9 || InpDailyLossPct > 2.0 + 1e-9);
   if(g_growthBanner)
     {
      if(!InpGrowthProfileAck)
        {
         Log("[GROWTH][REFUSE] DD/daily caps exceed the signed checklist (5%/2%) but acknowledgement is OFF.");
         if(InpFeasibilityMode == RMG_FEAS_REFUSE && !MQLInfoInteger(MQL_TESTER))
            return INIT_PARAMETERS_INCORRECT;
        }
      else
         Log("[GROWTH][ACK] Growth profile acknowledged: risk limits above the signed checklist.");
     }

   g_trade.SetExpertMagicNumber((ulong)InpMagic);
   g_trade.SetDeviationInPoints((ulong)InpSlippagePoints);
   g_trade.SetTypeFillingBySymbol(_Symbol);
   g_trade.SetAsyncMode(false);

   bool needATR = (InpStepMode == RMG_STEP_ATR || InpUseVolRegime || InpUseSpreadATRRatio ||
                   InpUseQualityGate || InpUseADXRegime || InpUseTrendBias);
   if(needATR)
     {
      g_atrHandle = iATR(_Symbol, InpATRTimeframe, InpATRPeriod);
      if(g_atrHandle == INVALID_HANDLE) { Log("ATR handle failed."); return INIT_FAILED; }
     }
   if(InpUseTrendFilter)
     {
      g_emaHandle = iMA(_Symbol, InpATRTimeframe, InpTrendMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
      if(g_emaHandle == INVALID_HANDLE) { Log("EMA handle failed."); return INIT_FAILED; }
     }
   if(InpUsePullbackEntry)
     {
      g_pullbackHandle = iMA(_Symbol, InpATRTimeframe, InpPullbackMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
      if(g_pullbackHandle == INVALID_HANDLE) { Log("Pullback EMA handle failed."); return INIT_FAILED; }
     }

   g_engine = InpEngine;
   if(g_engine == RMG_ENGINE_MOMENTUM)
     {
      g_momEMAHandle = iMA(_Symbol, _Period, InpMomEMA, 0, MODE_EMA, PRICE_CLOSE);
      g_momATRHandle = iATR(_Symbol, _Period, InpMomATRPeriod);
      if(g_momEMAHandle == INVALID_HANDLE || g_momATRHandle == INVALID_HANDLE)
        { Log("Momentum handles failed."); return INIT_FAILED; }
     }
   if(InpUseADXGate || InpUseADXRegime || InpUseQualityGate)
     {
      g_adxHandle = iADX(_Symbol, InpRegimeTF, InpRegimeADXPeriod);
      if(g_adxHandle == INVALID_HANDLE) { Log("ADX handle failed."); return INIT_FAILED; }
     }
   if(InpAutoDirection || InpUseTrendBias || InpUseQualityGate || InpUseThesisInvalidation)
     {
      int biasPeriod = (InpUseTrendBias || InpUseQualityGate || InpUseThesisInvalidation)
                       ? InpTrendEMA : InpBiasMAPeriod;
      g_biasHandle = iMA(_Symbol, InpTrendTF, biasPeriod, 0, MODE_EMA, PRICE_CLOSE);
      if(g_biasHandle == INVALID_HANDLE) { Log("Bias EMA handle failed."); return INIT_FAILED; }
     }
   if(InpUseRSIPullback || InpUseQualityGate)
     {
      g_rsiHandle = iRSI(_Symbol, InpTrendTF, InpRSIPeriod, PRICE_CLOSE);
      if(g_rsiHandle == INVALID_HANDLE) { Log("RSI handle failed."); return INIT_FAILED; }
     }

   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   g_startEquity = (equity > 0.0 ? equity : balance);
   g_profitLockBase = g_startEquity;
   g_compBase = g_startEquity;
   g_initBalance = balance;
   g_targetOn = InpTargetMode;
   g_targetMoney = InpTargetMoney;
   g_targetStartMoney = InpTargetStart;
   g_targetStartTime = TimeCurrent();
   if(g_targetOn)
      Log(StringFormat("[TARGET] start=%.2f goal=%.2f horizon=%dd engine=%s",
                       InpTargetStart, InpTargetMoney, InpHorizonDays,
                       (g_engine == RMG_ENGINE_MOMENTUM ? "MOMENTUM" : "GRID")));
   g_peak = LoadDouble("PEAK", MathMax(balance, equity));
   if(g_peak < equity) g_peak = equity;
   SavePeak();
   LoadNews();

   ComputeFeasibility();
   if(!g_feasible && InpFeasibilityMode == RMG_FEAS_REFUSE && !MQLInfoInteger(MQL_TESTER))
     {
      Log(StringFormat("[FEAS][REFUSE] Settings exceed the %.2f%% cap on this account. Refusing to start live trading. Fix: cent account, fewer levels (<=%d), or balance >= %.2f.",
                       InpMaxDrawdownPct, MathMax(0, g_maxSafeLevels), g_minBalForCfg));
      return INIT_PARAMETERS_INCORRECT;
     }
   OpenJournal();

   int today = RMG_DayKey(TimeCurrent());
   int storedDay = (int)LoadDouble("DAYKEY", 0);
   g_dayKey = today;
   if(storedDay == today) g_dayBase = LoadDouble("DAYBASE", equity);
   else { g_dayBase = equity; SaveDay(); }
   if(g_dayBase <= 0.0) g_dayBase = equity;

   g_locked = (LoadDouble("LOCK", 0.0) >= 0.5);
   if(g_locked && InpRiskLockMode == RMG_LOCK_AUTO_NEXT_DAY && storedDay != today) g_locked = false;
   if(InpRiskLockMode == RMG_LOCK_NONE) g_locked = false;
   if(g_locked) g_state = RMG_LOCKED;

   g_buyLevels = (int)LoadDouble("BL", 0.0);
   g_sellLevels = (int)LoadDouble("SL", 0.0);
   g_partialBuy = (LoadDouble("PB", 0.0) >= 0.5);
   g_partialSell = (LoadDouble("PS", 0.0) >= 0.5);
   g_dynTP[0] = LoadDouble("DTPB", 0.0);
   g_dynSL[0] = LoadDouble("DSLB", 0.0);
   g_dynTP[1] = LoadDouble("DTPS", 0.0);
   g_dynSL[1] = LoadDouble("DSLS", 0.0);
   ReconcileLevels();
   SaveLock();

   ComputeLayout();
   g_lastChartW = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   g_lastChartH = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   DeletePanelObjects();
   CreateDashboard();
#ifdef RMG_UI_SHOT
   ShotStatus("dashboard");
#endif

   Log(StringFormat("Init symbol=%s digits=%d point=%.10f vol[min=%.2f step=%.2f max=%.2f] stops=%d",
                    _Symbol, g_digits, g_point, g_volMin, g_volStep, g_volMax, (int)g_stopsLevel));
   Log(StringFormat("Init account=%s balance=%.2f equity=%.2f leverage=1:%d mode=%s tester=%s",
                    IntegerToString((long)AccountInfoInteger(ACCOUNT_LOGIN)), balance, equity,
                    (int)AccountInfoInteger(ACCOUNT_LEVERAGE),
                    g_netting ? "NETTING" : "HEDGING",
                    MQLInfoInteger(MQL_TESTER) ? "yes" : "no"));
   Log(StringFormat("Init risk: DD<=%.2f%% daily<=%.2f%% margin>=%.0f%% lock=%s hardClose=%s",
                    InpMaxDrawdownPct, InpDailyLossPct, InpMinMarginLevelPct,
                    EnumToString(InpRiskLockMode), InpHardCloseOnBreach ? "yes" : "no"));
   Log(StringFormat("Init grid: dir=%s step=%s %.0fpts levels=%d lot=%s %.2f caps=%.2f/%.2f",
                    EnumToString(InpDirection), EnumToString(InpStepMode), CurrentStepPoints(),
                    InpMaxLevelsPerSide, EnumToString(InpLotMode), InpFixedLot,
                    InpMaxLotPerOrder, InpMaxTotalLots));
   Log(StringFormat("Recovered: buyLevels=%d sellLevels=%d positions=%d locked=%s",
                    g_buyLevels, g_sellLevels, CountAllPositions(), g_locked ? "yes" : "no"));

   UpdateDashboard();

#ifdef RMG_UI_SHOT
   EventSetTimer(4);
#endif
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
#ifdef RMG_UI_SHOT
   EventKillTimer();
#endif
   PrintTesterStats();
   WriteSummary();
   CloseJournal();
   DeletePanelObjects();
   if(g_atrHandle != INVALID_HANDLE) IndicatorRelease(g_atrHandle);
   if(g_emaHandle != INVALID_HANDLE) IndicatorRelease(g_emaHandle);
   if(g_pullbackHandle != INVALID_HANDLE) IndicatorRelease(g_pullbackHandle);
   if(g_rsiHandle != INVALID_HANDLE) IndicatorRelease(g_rsiHandle);
   if(g_momEMAHandle != INVALID_HANDLE) IndicatorRelease(g_momEMAHandle);
   if(g_momATRHandle != INVALID_HANDLE) IndicatorRelease(g_momATRHandle);
   if(g_adxHandle != INVALID_HANDLE) IndicatorRelease(g_adxHandle);
   if(g_biasHandle != INVALID_HANDLE) IndicatorRelease(g_biasHandle);
   if(g_targetOn)
     {
      double eqFinal = AccountInfoDouble(ACCOUNT_EQUITY);
      Log(StringFormat("[TARGET] final=%.2f reached=%s day=%d survived=%s",
                       eqFinal, g_targetReached ? "yes" : "no", g_targetDay,
                       (eqFinal > g_initBalance * 0.3 ? "yes" : "no")));
     }
   GlobalVariablesFlush();
   Log(StringFormat("Deinit reason=%d", reason));
  }

//+------------------------------------------------------------------+
//| Tick                                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
#ifdef RMG_UI_SHOT
   static int shotTicks = 0;
   shotTicks++;
   if(shotTicks == 250) SaveUiShot();
#endif
   UpdateNewsDaily();
   EvaluateRisk();
   ApplyDailyRiskActions();
   UpdateMetrics();

   datetime nowT = TimeCurrent();
   if(g_lastTickTime > 0)
     {
      long dt = (long)(nowT - g_lastTickTime);
      if(dt > 0 && dt <= 300)
        {
         g_timeTotal += dt;
         if(CountAllPositions() > 0) g_timeInMarket += dt;
        }
     }
   g_lastTickTime = nowT;
   UpdateProfitLock();
   UpdateTargetState();

   if(!TerminalReady()) { UpdateDashboard(); return; }

   if(g_engine == RMG_ENGINE_MOMENTUM)
     {
      MomentumLogic();
      UpdateDashboard();
      return;
     }

   ReconcileLevels();
   ManageBasket();
   ManageProtection();
   TryGridAdds();
   TryInitialEntry();
   UpdateDashboard();
  }

//+------------------------------------------------------------------+
//| Chart events                                                     |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE)
     {
      ForceDashboard();
      return;
     }
   if(id != CHARTEVENT_OBJECT_CLICK) return;

   if(sparam == g_collapseButton)
     {
      ObjectSetInteger(0, g_collapseButton, OBJPROP_STATE, false);
      g_manualCompact = !g_manualCompact;
      ForceDashboard();
      return;
     }
   if(sparam == g_resetButton)
     {
      ObjectSetInteger(0, g_resetButton, OBJPROP_STATE, false);
      if(g_confirmResetUntil > TimeCurrent())
        {
         g_confirmResetUntil = 0;
         UnlockRisk("manual reset");
         double eq = AccountInfoDouble(ACCOUNT_EQUITY);
         g_peak = eq; SavePeak();
         g_dayBase = eq; SaveBaseline(g_dayBase);
         Log("Manual reset: lock cleared, peak and baseline re-anchored.");
         Msg("Lock reset. Peak and daily baseline re-anchored.", C'34,197,94');
        }
      else
        {
         g_confirmResetUntil = TimeCurrent() + 6;
         Msg("Click Reset again to confirm. It re-anchors peak equity and the daily baseline.", C'245,158,11');
        }
      ForceDashboard();
      return;
     }
   if(sparam == g_closeButton)
     {
      ObjectSetInteger(0, g_closeButton, OBJPROP_STATE, false);
      if(g_confirmCloseUntil > TimeCurrent())
        {
         g_confirmCloseUntil = 0;
         bool ok = CloseAllPositions("manual close-all", 5);
         Log(ok ? "Manual close-all complete." : "Manual close-all incomplete.");
         Msg(ok ? "EA positions closed and verified." : "Close incomplete - check the log.",
             (ok ? C'34,197,94' : C'239,68,68'));
        }
      else
        {
         g_confirmCloseUntil = TimeCurrent() + 6;
         Msg("Click Close again to close ONLY this EA's positions.", C'245,158,11');
        }
      ForceDashboard();
      return;
     }
  }

//+------------------------------------------------------------------+
//| Trades                                                           |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
  {
   if(trans.type == TRADE_TRANSACTION_DEAL_ADD)
     {
      if(HistoryDealSelect(trans.deal))
        {
         string sym = HistoryDealGetString(trans.deal, DEAL_SYMBOL);
         long mg = (long)HistoryDealGetInteger(trans.deal, DEAL_MAGIC);
         if(sym == _Symbol && mg == (long)InpMagic)
           {
            long entry = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
            if(entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_OUT_BY)
              {
               double pl = HistoryDealGetDouble(trans.deal, DEAL_PROFIT)
                           + HistoryDealGetDouble(trans.deal, DEAL_SWAP)
                           + HistoryDealGetDouble(trans.deal, DEAL_COMMISSION);
               if(pl >= 0.0) { g_sumWin += pl; g_cntWin++; g_curLossStreak = 0; }
               else
                 {
                  g_sumLossAbs += (-pl); g_cntLoss++;
                  g_curLossStreak++;
                  if(g_curLossStreak > g_maxLossStreak) g_maxLossStreak = g_curLossStreak;
                 }
               if(InpLossCooldownSec > 0 && pl < 0.0)
                  g_cooldownUntil = TimeCurrent() + InpLossCooldownSec;
               long dtype = HistoryDealGetInteger(trans.deal, DEAL_TYPE);
               int side = (dtype == DEAL_TYPE_SELL) ? 1 : -1;
               JournalRow("EXIT", side, 0, HistoryDealGetDouble(trans.deal, DEAL_VOLUME),
                          HistoryDealGetDouble(trans.deal, DEAL_PRICE), pl);
              }
           }
        }
      LogVerbose(StringFormat("Deal added: deal=%s order=%s symbol=%s",
                              IntegerToString((long)trans.deal),
                              IntegerToString((long)trans.order), trans.symbol));
     }
  }

//+------------------------------------------------------------------+
//| UI screenshot hook (QA builds only)                              |
//+------------------------------------------------------------------+
#ifdef RMG_UI_SHOT
void ShotStatus(const string t)
  {
   int f = FileOpen("ui_status.txt", FILE_READ | FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(f != INVALID_HANDLE) { FileSeek(f, 0, SEEK_END); FileWrite(f, t); FileClose(f); }
  }
void SaveUiShot()
  {
   bool ok = ChartScreenShot(0, "ui_shot.png", 1200, 700, ALIGN_RIGHT);
   ShotStatus(ok ? "shot-ok" : "shot-fail");
  }
#endif
//+------------------------------------------------------------------+
