#property copyright "Hamza Nadeem"
#property version   "1.00"
#property description "Convex Trend EA - session breakout / momentum pullback / hybrid"
#property description "Fixed fractional risk, ATR volatility targeting, pyramid only on winners,"
#property description "hard DD/daily/margin engine, daily profit lock, equity ratchet."

#include <Trade\Trade.mqh>
#include "CM_Math.mqh"

enum ENUM_CV_ARCH { CV_BREAKOUT = 0, CV_MOMENTUM = 1, CV_HYBRID = 2 };
enum ENUM_CV_BASE { CV_BASE_BREAKOUT = 0, CV_BASE_MOMENTUM = 1 };
enum ENUM_CV_LOCK { CV_LOCK_AUTO = 0, CV_LOCK_MANUAL = 1, CV_LOCK_NONE = 2 };

input group "=== 0. GENERAL ==="
input ENUM_CV_ARCH  InpArch            = CV_BREAKOUT;
input ENUM_CV_BASE  InpHybridBase      = CV_BASE_BREAKOUT;
input int           InpMagic           = 880011;
input string        InpComment         = "CVX";
input bool          InpEnableTrading   = true;
input bool          InpVerbose         = false;
input string        InpReportTag       = "A1";
input bool          InpWriteJournal    = true;
input bool          InpManualReset     = false;

input group "=== 1. RISK ENGINE ==="
input double InpRiskPct             = 1.0;
input double InpMaxRiskPct          = 3.0;
input double InpMaxDD               = 10.0;
input double InpDailyLossPct        = 2.0;
input double InpMinMarginPct        = 200.0;
input bool   InpHardClose           = true;
input ENUM_CV_LOCK InpLockMode      = CV_LOCK_AUTO;
input double InpMinEquityPct        = 40.0;
input double InpDailyProfitLockPct  = 0.0;
input bool   InpDailyLockCloseAll   = false;
input string InpRatchetMap          = "";

input group "=== 2. SIZING & STOPS ==="
input int    InpATRPeriod           = 14;
input double InpVolTargetATR        = 0.0;
input double InpBreakStopATR        = 0.6;
input double InpMomStopATR          = 1.0;
input double InpTrailATR            = 2.0;
input double InpPartialAtR          = 2.0;
input double InpPartialPct          = 50.0;
input int    InpMaxAdds             = 2;
input double InpAddFrac             = 0.5;
input double InpAddAtR              = 1.0;
input double InpMaxLots             = 5.0;
input int    InpMaxPositions        = 6;

input group "=== 3. FILTERS ==="
input int    InpMaxSpreadPoints     = 80;
input bool   InpUseSession          = true;
input int    InpSessionStartHour    = 9;
input int    InpSessionEndHour      = 20;
input bool   InpUseNews             = false;
input string InpNewsCSV             = "";
input int    InpNewsMinImportance   = 3;
input int    InpNewsBeforeMin       = 30;
input int    InpNewsAfterMin        = 30;

input group "=== 4. BREAKOUT ENGINE ==="
input int    InpRangeStartHour      = 2;
input int    InpRangeEndHour        = 9;
input int    InpBreakoutEndHour     = 18;
input double InpRangeBufferATR      = 0.15;
input double InpRangeMinATR         = 0.5;
input double InpRangeMaxATR         = 2.5;
input int    InpBreakMaxTradesDay   = 2;

input group "=== 5. MOMENTUM ENGINE ==="
input int    InpEmaFast             = 50;
input int    InpEmaSlow             = 200;
input int    InpEmaPull             = 20;
input int    InpMomCooldownBars     = 1;
input int    InpMomMaxTradesDay     = 3;

input group "=== 6. EXECUTION & COST MODEL ==="
input int    InpSlippagePoints      = 5;
input double InpCommissionPerLot    = 7.0;
input double InpSwapLongPerLot      = -2.0;
input double InpSwapShortPerLot     = -1.0;
input bool   InpShowPanel           = false;

CTrade g_trade;
double g_point, g_tickSize, g_tickValue, g_vpp;
double g_volMin, g_volMax, g_volStep;
long   g_stopsLevel;
bool   g_netting;
string g_gvPrefix;

int g_atrHandle = INVALID_HANDLE;
int g_emaFast = INVALID_HANDLE, g_emaSlow = INVALID_HANDLE, g_emaPull = INVALID_HANDLE;

double g_peak = 0.0, g_dayBase = 0.0;
int    g_dayKey = 0;
bool   g_locked = false;
bool   g_dayLocked = false;
int    g_riskLocks = 0;
int    g_lockEvents = 0;
double g_startEquity = 0.0;

double g_ratchetM[], g_ratchetF[];
int    g_ratchetN = 0;

struct CVPos
  {
   ulong  ticket;
   int    dir;
   double entry;
   double riskDist;
   double baseLot;
   int    adds;
   bool   partial;
   double extreme;
   datetime opened;
  };
CVPos g_pos[64];
int   g_npos = 0;

bool   g_rangeDone = false;
double g_rangeHigh = 0.0, g_rangeLow = 0.0, g_rangeWidth = 0.0;
int    g_tradesToday = 0;
bool   g_boughtToday = false, g_soldToday = false;
datetime g_lastMomBar = 0;
datetime g_cooldownUntil = 0;

int g_journal = INVALID_HANDLE, g_daily = INVALID_HANDLE;
double g_cumCost = 0.0;
int g_dayTrades = 0;
double g_dayLots = 0.0;

datetime g_newsTime[256];
int g_newsCount = 0;
datetime g_lastNewsLoad = 0;

double Ask() { return SymbolInfoDouble(_Symbol, SYMBOL_ASK); }
double Bid() { return SymbolInfoDouble(_Symbol, SYMBOL_BID); }
void Log(const string s) { PrintFormat("[CVX] %s", s); }
void LogV(const string s) { if(InpVerbose) PrintFormat("[CVX][v] %s", s); }

void Persist(const string k, const double v) { GlobalVariableSet(g_gvPrefix + k, v); }
double LoadD(const string k, const double dflt)
  {
   if(GlobalVariableCheck(g_gvPrefix + k)) return GlobalVariableGet(g_gvPrefix + k);
   return dflt;
  }

bool Validate()
  {
   if(InpRiskPct <= 0.0 || InpRiskPct > 20.0) { Log("risk range"); return false; }
   if(InpMaxRiskPct < InpRiskPct) { Log("max risk < risk"); return false; }
   if(InpMaxDD <= 0.0 || InpMaxDD > 90.0) { Log("dd range"); return false; }
   if(InpDailyLossPct <= 0.0 || InpDailyLossPct > 50.0) { Log("daily range"); return false; }
   if(InpMinMarginPct < 100.0) { Log("margin range"); return false; }
   if(InpSessionStartHour < 0 || InpSessionStartHour > 23 || InpSessionEndHour < 0 || InpSessionEndHour > 24)
     { Log("session hours"); return false; }
   if(InpRangeStartHour < 0 || InpRangeEndHour <= InpRangeStartHour || InpBreakoutEndHour <= InpRangeEndHour)
     { Log("breakout hours"); return false; }
   if(InpATRPeriod < 2 || InpEmaFast < 2 || InpEmaSlow <= InpEmaFast || InpEmaPull < 2)
     { Log("indicator periods"); return false; }
   if(InpMaxAdds < 0 || InpMaxAdds > 5 || InpAddFrac <= 0.0 || InpAddFrac > 1.0)
     { Log("add settings"); return false; }
   if(InpPartialAtR < 0.0 || InpPartialPct <= 0.0 || InpPartialPct >= 100.0)
     { Log("partial settings"); return false; }
   if(InpTrailATR < 0.0 || InpBreakStopATR <= 0.0 || InpMomStopATR <= 0.0)
     { Log("stop settings"); return false; }
   if(InpCommissionPerLot < 0.0 || InpSlippagePoints < 0) { Log("cost settings"); return false; }
   return true;
  }

bool ValidateSymbol()
  {
   g_point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   g_tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   g_tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   g_volMin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   g_volMax = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   g_volStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   g_stopsLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   if(g_point <= 0.0 || g_tickSize <= 0.0 || g_tickValue <= 0.0) return false;
   if(g_volMin <= 0.0 || g_volStep <= 0.0 || g_volMax < g_volMin) return false;
   g_vpp = g_tickValue * (g_point / g_tickSize);
   g_netting = (AccountInfoInteger(ACCOUNT_MARGIN_MODE) == ACCOUNT_MARGIN_MODE_RETAIL_NETTING);
   return (g_vpp > 0.0);
  }

double ATRPoints()
  {
   double b[1];
   if(g_atrHandle != INVALID_HANDLE && CopyBuffer(g_atrHandle, 0, 1, 1, b) == 1)
      return b[0] / g_point;
   return 0.0;
  }
double ATRPrice() { return ATRPoints() * g_point; }

double EMAValue(const int handle)
  {
   double b[1];
   if(handle != INVALID_HANDLE && CopyBuffer(handle, 0, 1, 1, b) == 1) return b[0];
   return 0.0;
  }

int EffectiveBaseArch()
  {
   if(InpArch == CV_MOMENTUM) return 1;
   if(InpArch == CV_HYBRID) return (int)InpHybridBase;
   return 0;
  }

bool NewsBlocks()
  {
   if(!InpUseNews || g_newsCount == 0) return false;
   datetime now = TimeCurrent();
   for(int i = 0; i < g_newsCount; i++)
      if(CM_NewsWindow(now, g_newsTime[i], InpNewsBeforeMin * 60, InpNewsAfterMin * 60)) return true;
   return false;
  }

void LoadNews()
  {
   g_newsCount = 0;
   if(StringLen(InpNewsCSV) == 0) return;
   int h = FileOpen(InpNewsCSV, FILE_READ | FILE_CSV | FILE_ANSI | FILE_COMMON, ',');
   if(h == INVALID_HANDLE) return;
   while(!FileIsEnding(h) && g_newsCount < 256)
     {
      string d = FileReadString(h);
      if(StringLen(d) < 8) continue;
      if(StringGetCharacter(d, 0) == '#') { FileReadString(h); FileReadString(h); continue; }
      string cur = FileReadString(h);
      string imp = FileReadString(h);
      datetime t = StringToTime(d);
      int im = (int)StringToInteger(imp);
      if(t > 0 && im >= InpNewsMinImportance) g_newsTime[g_newsCount++] = t;
     }
   FileClose(h);
  }

bool TerminalReady()
  {
   if(!InpEnableTrading) return false;
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) return false;
   if(!MQLInfoInteger(MQL_TRADE_ALLOWED)) return false;
   if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED)) return false;
   if(!AccountInfoInteger(ACCOUNT_TRADE_EXPERT)) return false;
   if(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) != SYMBOL_TRADE_MODE_FULL) return false;
   return true;
  }

bool SessionOK()
  {
   if(!InpUseSession) return true;
   MqlDateTime p;
   TimeToStruct(TimeCurrent(), p);
   return CM_InSession(p.hour, InpSessionStartHour, InpSessionEndHour);
  }

bool SpreadOK()
  {
   if(InpMaxSpreadPoints <= 0) return true;
   return (SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) <= InpMaxSpreadPoints);
  }

double RatchetMult()
  {
   return CM_RatchetMult(AccountInfoDouble(ACCOUNT_EQUITY), g_ratchetM, g_ratchetF, g_ratchetN);
  }

double VolFactor()
  {
   if(InpVolTargetATR <= 0.0) return 1.0;
   return CM_VolFactor(ATRPoints(), InpVolTargetATR, 0.5, 1.5);
  }

double RiskPctEffective()
  {
   double r = InpRiskPct * VolFactor() * RatchetMult();
   return CM_Clamp(r, 0.05, InpMaxRiskPct);
  }

double TotalLots()
  {
   double l = 0.0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0 || !PositionSelectByTicket(t)) continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if((long)PositionGetInteger(POSITION_MAGIC) != (long)InpMagic) continue;
      l += PositionGetDouble(POSITION_VOLUME);
     }
   return l;
  }

int CountPositions()
  {
   int n = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0 || !PositionSelectByTicket(t)) continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if((long)PositionGetInteger(POSITION_MAGIC) != (long)InpMagic) continue;
      n++;
     }
   return n;
  }

bool MarginAllows(const bool isBuy, const double lots, const double price)
  {
   double need = 0.0;
   if(!OrderCalcMargin(isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, _Symbol, lots, price, need))
      return false;
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double freeM = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double usedM = MathMax(0.0, eq - freeM);
   if(need > freeM * 0.60) return false;
   return CM_MarginOK(eq, usedM, need, InpMinMarginPct * 1.10);
  }

double ComputeLots(const double stopPts, const double frac, const bool add)
  {
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double lots = CM_RiskLots(eq, RiskPctEffective() * (add ? frac : 1.0), stopPts, g_vpp,
                             g_volMin, g_volMax, g_volStep);
   if(add) lots = CM_FloorVolume(lots, g_volMin, g_volMax, g_volStep);
   double remaining = InpMaxLots - TotalLots();
   if(remaining <= 0.0) return 0.0;
   lots = MathMin(lots, remaining);
   return CM_FloorVolume(lots, g_volMin, g_volMax, g_volStep);
  }

int FindPos(const ulong ticket)
  {
   for(int i = 0; i < g_npos; i++) if(g_pos[i].ticket == ticket) return i;
   return -1;
  }

void AddPos(const ulong ticket, const int dir, const double entry, const double riskDist,
            const double baseLot, const int adds, const bool partial)
  {
   if(g_npos >= 64) return;
   g_pos[g_npos].ticket = ticket;
   g_pos[g_npos].dir = dir;
   g_pos[g_npos].entry = entry;
   g_pos[g_npos].riskDist = riskDist;
   g_pos[g_npos].baseLot = baseLot;
   g_pos[g_npos].adds = adds;
   g_pos[g_npos].partial = partial;
   g_pos[g_npos].extreme = entry;
   g_pos[g_npos].opened = TimeCurrent();
   g_npos++;
  }

void RemovePos(const ulong ticket)
  {
   int idx = FindPos(ticket);
   if(idx < 0) return;
   for(int i = idx; i < g_npos - 1; i++) g_pos[i] = g_pos[i + 1];
   g_npos--;
  }

string BuildComment(const double riskDist, const double baseLot, const int adds, const bool partial)
  {
   return StringFormat("CVX|r=%d|b=%.2f|i=%d|p=%d", (int)MathRound(riskDist / g_point), baseLot, adds, partial ? 1 : 0);
  }

bool OpenMarket(const int dir, const double lots, const double stopPrice, const string reason,
                const double riskDist, const int adds, const bool partial)
  {
   if(lots <= 0.0) return false;
   bool isBuy = (dir > 0);
   double price = isBuy ? Ask() : Bid();
   if(price <= 0.0) return false;
   if(!MarginAllows(isBuy, lots, price)) { LogV("margin block"); return false; }
   double sl = stopPrice;
   double minD = (double)g_stopsLevel * g_point;
   if(minD > 0.0)
     {
      if(isBuy && price - sl < minD) sl = price - minD - g_point;
      if(!isBuy && sl - price < minD) sl = price + minD + g_point;
     }
   sl = NormalizeDouble(sl, (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS));
   string cm = BuildComment(riskDist, lots, adds, partial);
   bool ok = isBuy ? g_trade.Buy(lots, _Symbol, 0.0, sl, 0.0, cm)
                   : g_trade.Sell(lots, _Symbol, 0.0, sl, 0.0, cm);
   uint rc = g_trade.ResultRetcode();
   if(!ok || (rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_PLACED && rc != TRADE_RETCODE_DONE_PARTIAL))
     {
      Log(StringFormat("order failed %s %.2f rc=%u %s", isBuy ? "BUY" : "SELL", lots, rc, g_trade.ResultComment()));
      return false;
     }
   ulong ticket = 0;
   ulong deal = g_trade.ResultDeal();
   if(deal > 0 && HistoryDealSelect(deal))
      ticket = (ulong)HistoryDealGetInteger(deal, DEAL_POSITION_ID);
   if(ticket == 0)
     {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         ulong t = PositionGetTicket(i);
         if(t == 0 || !PositionSelectByTicket(t)) continue;
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            (long)PositionGetInteger(POSITION_MAGIC) == (long)InpMagic) { ticket = t; break; }
        }
     }
   if(ticket > 0) AddPos(ticket, dir, g_trade.ResultPrice(), riskDist, lots, adds, partial);
   Log(StringFormat("open %s %.2f @ %s sl=%s %s", isBuy ? "BUY" : "SELL", lots,
                    DoubleToString(g_trade.ResultPrice(), 2), DoubleToString(sl, 2), reason));
   return true;
  }

void MoveAllToBE(const int dir, const double bePrice)
  {
   for(int i = g_npos - 1; i >= 0; i--)
     {
      if(g_pos[i].dir != dir) continue;
      if(!PositionSelectByTicket(g_pos[i].ticket)) continue;
      double sl = PositionGetDouble(POSITION_SL);
      double tp = PositionGetDouble(POSITION_TP);
      bool improves = (sl == 0.0) || (dir > 0 ? bePrice > sl : bePrice < sl);
      if(!improves) continue;
      double ref = dir > 0 ? Bid() : Ask();
      double minD = (double)g_stopsLevel * g_point;
      if(MathAbs(ref - bePrice) < minD + g_point) continue;
      if(!g_trade.PositionModify(g_pos[i].ticket, NormalizeDouble(bePrice, 2), tp))
         LogV(StringFormat("BE modify failed %s", IntegerToString((long)g_pos[i].ticket)));
     }
  }

bool ClosePos(const ulong ticket, const string why)
  {
   if(!PositionSelectByTicket(ticket)) return true;
   bool ok = g_trade.PositionClose(ticket, (ulong)InpSlippagePoints);
   if(!ok) Log(StringFormat("close failed %s %s", IntegerToString((long)ticket), why));
   return ok;
  }

bool CloseAll(const string why, const int attempts)
  {
   for(int a = 0; a < attempts; a++)
     {
      if(CountPositions() == 0) return true;
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         ulong t = PositionGetTicket(i);
         if(t == 0 || !PositionSelectByTicket(t)) continue;
         if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
         if((long)PositionGetInteger(POSITION_MAGIC) != (long)InpMagic) continue;
         ClosePos(t, why);
        }
      Sleep(150);
     }
   return (CountPositions() == 0);
  }

void SaveState()
  {
   Persist("PEAK", g_peak);
   Persist("DAYKEY", (double)g_dayKey);
   Persist("DAYBASE", g_dayBase);
   Persist("LOCK", g_locked ? 1.0 : 0.0);
  }

void Lock(const string why)
  {
   if(InpLockMode == CV_LOCK_NONE) return;
   if(!g_locked) { g_riskLocks++; Log("RISK LOCK: " + why); }
   g_locked = true;
   SaveState();
  }

void Unlock(const string why)
  {
   if(!g_locked) return;
   g_locked = false;
   SaveState();
   Log("RISK LOCK released: " + why);
  }

void DayRollover(const double eq)
  {
   int today = CM_DayKey(TimeCurrent());
   if(today == g_dayKey) return;
   if(g_daily != INVALID_HANDLE && g_dayKey != 0)
     {
      double dd = CM_DrawdownPct(g_peak, eq);
      double loss = CM_LossPct(g_dayBase, eq);
      FileWrite(g_daily, IntegerToString(g_dayKey), DoubleToString(eq, 2),
                DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2), DoubleToString(g_peak, 2),
                DoubleToString(dd, 4), DoubleToString(loss, 4),
                DoubleToString(CM_GainPct(g_dayBase, eq), 4),
                (g_locked ? "1" : "0"), (g_dayLocked ? "1" : "0"),
                IntegerToString(g_dayTrades), DoubleToString(g_dayLots, 2), DoubleToString(g_cumCost, 2));
      FileFlush(g_daily);
     }
   g_dayKey = today;
   g_dayBase = eq;
   g_dayLocked = false;
   g_rangeDone = false;
   g_boughtToday = false;
   g_soldToday = false;
   g_tradesToday = 0;
   g_dayTrades = 0;
   g_dayLots = 0.0;
   SaveState();
   if(g_locked && InpLockMode == CV_LOCK_AUTO) Unlock("new server day");
   LoadNews();
  }

void EvaluateRisk()
  {
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if(eq > g_peak) { g_peak = eq; Persist("PEAK", g_peak); }
   DayRollover(eq);
   eq = AccountInfoDouble(ACCOUNT_EQUITY);

   if(InpMinEquityPct > 0.0 && g_startEquity > 0.0 && eq <= g_startEquity * InpMinEquityPct / 100.0)
     {
      Log("MIN EQUITY KILL");
      CloseAll("min equity", 4);
      Lock("min equity");
      return;
     }

   if(g_locked)
     {
      static datetime lastRetry = 0;
      if(InpHardClose && CountPositions() > 0 && TimeCurrent() - lastRetry >= 5)
        {
         lastRetry = TimeCurrent();
         CloseAll("locked retry", 2);
        }
      return;
     }

   double dd = CM_DrawdownPct(g_peak, eq);
   double loss = CM_LossPct(g_dayBase, eq);
   int pos = CountPositions();
   double ml = (pos > 0 ? AccountInfoDouble(ACCOUNT_MARGIN_LEVEL) : 0.0);
   int st = CM_RiskStateCode(dd, loss, ml, pos, InpMaxDD, InpDailyLossPct, InpMinMarginPct);
   if(st == 3)
     {
      Log(StringFormat("BREACH dd=%.2f daily=%.2f margin=%.0f", dd, loss, ml));
      CloseAll("risk breach", 4);
      Lock(StringFormat("dd=%.2f daily=%.2f margin=%.0f", dd, loss, ml));
      return;
     }

   if(CM_DailyLock(g_dayBase, eq, InpDailyProfitLockPct) && !g_dayLocked)
     {
      g_dayLocked = true;
      Log(StringFormat("DAILY PROFIT LOCK at +%.2f%%", CM_GainPct(g_dayBase, eq)));
      if(InpDailyLockCloseAll) CloseAll("daily profit lock", 3);
     }
  }

bool CanOpen()
  {
   if(!TerminalReady()) return false;
   if(g_locked || g_dayLocked) return false;
   if(!SessionOK() || !SpreadOK()) return false;
   if(NewsBlocks()) return false;
   if(CountPositions() >= InpMaxPositions) return false;
   if(TimeCurrent() < g_cooldownUntil) return false;
   return true;
  }

void ManagePositions()
  {
   double atr = ATRPrice();
   for(int i = g_npos - 1; i >= 0; i--)
     {
      ulong t = g_pos[i].ticket;
      if(!PositionSelectByTicket(t))
        {
         RemovePos(t);
         continue;
        }
      bool isBuy = (g_pos[i].dir > 0);
      double price = isBuy ? Bid() : Ask();
      if(isBuy) { if(price > g_pos[i].extreme) g_pos[i].extreme = price; }
      else { if(price < g_pos[i].extreme || g_pos[i].extreme <= 0.0) g_pos[i].extreme = price; }
      double r = CM_RMultiple(isBuy, g_pos[i].entry, price, g_pos[i].riskDist);

      if(!g_pos[i].partial && InpPartialAtR > 0.0 && r >= InpPartialAtR)
        {
         double v = PositionGetDouble(POSITION_VOLUME);
         double cv = CM_PartialVolume(v, InpPartialPct, g_volMin, g_volStep);
         if(cv > 0.0 && g_trade.PositionClosePartial(t, cv, (ulong)InpSlippagePoints))
           {
            g_pos[i].partial = true;
            Log(StringFormat("partial %.2f @ %.1fR", cv, r));
           }
        }

      if(InpTrailATR > 0.0 && atr > 0.0 && r >= 1.0)
        {
         double sl = PositionGetDouble(POSITION_SL);
         double tp = PositionGetDouble(POSITION_TP);
         double target = CM_TrailStop(isBuy, g_pos[i].extreme, atr, InpTrailATR);
         if(target > 0.0)
           {
            bool improves = (sl == 0.0) || (isBuy ? target > sl + g_point : target < sl - g_point);
            double minD = (double)g_stopsLevel * g_point;
            if(improves && MathAbs(price - target) > minD + g_point)
               g_trade.PositionModify(t, NormalizeDouble(target, 2), tp);
           }
        }
     }
  }

void TryPyramid()
  {
   if(g_npos < 1) return;
   int idx = -1, maxAdds = -1;
   for(int i = 0; i < g_npos; i++)
      if(g_pos[i].adds > maxAdds) { maxAdds = g_pos[i].adds; idx = i; }
   if(idx < 0 || maxAdds >= InpMaxAdds) return;
   int dir = g_pos[idx].dir;
   double entry0 = g_pos[idx].entry;
   for(int i = 0; i < g_npos; i++)
      if(g_pos[i].dir == dir && g_pos[i].adds == 0) { entry0 = g_pos[i].entry; break; }
   bool isBuy = (dir > 0);
   double price = isBuy ? Bid() : Ask();
   if(!CM_PyramidOK(isBuy, entry0, price, g_pos[idx].riskDist, maxAdds, InpMaxAdds)) return;
   if(!CanOpen()) return;
   double stopPrice = isBuy ? price - g_pos[idx].riskDist : price + g_pos[idx].riskDist;
   double lots = ComputeLots(g_pos[idx].riskDist / g_point, InpAddFrac, true);
   if(lots <= 0.0) return;
   if(OpenMarket(dir, lots, stopPrice, "pyramid add", g_pos[idx].riskDist, maxAdds + 1, false))
      MoveAllToBE(dir, entry0);
  }

void ComputeRange()
  {
   if(g_rangeDone) return;
   MqlDateTime p;
   TimeToStruct(TimeCurrent(), p);
   if(p.hour < InpRangeEndHour) return;
   datetime day0 = StringToTime(StringFormat("%04d.%02d.%02d 00:00", p.year, p.mon, p.day));
   datetime from = day0 + InpRangeStartHour * 3600;
   datetime to = day0 + InpRangeEndHour * 3600;
   MqlRates r[];
   int n = CopyRates(_Symbol, PERIOD_M15, from, to, r);
   if(n <= 0) { g_rangeDone = true; return; }
   double hi = -1e18, lo = 1e18;
   for(int i = 0; i < n; i++)
     {
      if(r[i].high > hi) hi = r[i].high;
      if(r[i].low < lo) lo = r[i].low;
     }
   g_rangeHigh = hi;
   g_rangeLow = lo;
   g_rangeWidth = hi - lo;
   g_rangeDone = true;
   LogV(StringFormat("range %.2f-%.2f width=%.2f", lo, hi, g_rangeWidth));
  }

void HandleBreakout()
  {
   if(g_dayLocked) return;
   ComputeRange();
   if(!g_rangeDone || g_rangeWidth <= 0.0) return;
   MqlDateTime p;
   TimeToStruct(TimeCurrent(), p);
   if(p.hour < InpRangeEndHour || p.hour >= InpBreakoutEndHour) return;
   if(g_tradesToday >= InpBreakMaxTradesDay) return;

   static datetime lastBar = 0;
   datetime bar = iTime(_Symbol, PERIOD_M5, 0);
   if(bar == lastBar) { TryPyramid(); return; }
   lastBar = bar;

   double atrPts = ATRPoints();
   if(atrPts <= 0.0) return;
   if(!CM_RangeWidthOK(g_rangeWidth, atrPts, InpRangeMinATR, InpRangeMaxATR, g_point)) return;

   double close1 = iClose(_Symbol, PERIOD_M5, 1);
   double buffer = InpRangeBufferATR * atrPts * g_point;
   if(close1 <= 0.0) return;

   int dir = 0;
   if(!g_boughtToday && CM_Breakout(true, close1, g_rangeHigh, buffer)) dir = 1;
   else if(!g_soldToday && CM_Breakout(false, close1, g_rangeLow, buffer)) dir = -1;
   if(dir == 0) { TryPyramid(); return; }
   if(!CanOpen()) return;

   double stopPts = InpBreakStopATR * atrPts;
   double rangeStop = (g_rangeWidth * 0.5) / g_point;
   if(rangeStop > 0.0 && rangeStop < stopPts) stopPts = rangeStop;
   if(stopPts < 30.0) stopPts = 30.0;
   double price = dir > 0 ? Ask() : Bid();
   double stop = dir > 0 ? price - stopPts * g_point : price + stopPts * g_point;
   double lots = ComputeLots(stopPts, 1.0, false);
   if(OpenMarket(dir, lots, stop, "breakout", stopPts * g_point, 0, false))
     {
      g_tradesToday++;
      if(dir > 0) g_boughtToday = true; else g_soldToday = true;
     }
  }

bool MomentumSignal(int &dir)
  {
   dir = 0;
   double c1 = iClose(_Symbol, PERIOD_H1, 1);
   double c2 = iClose(_Symbol, PERIOD_H1, 2);
   double l1 = iLow(_Symbol, PERIOD_H1, 1);
   double h1 = iHigh(_Symbol, PERIOD_H1, 1);
   double ef = EMAValue(g_emaFast);
   double es = EMAValue(g_emaSlow);
   double ep = EMAValue(g_emaPull);
   if(c1 <= 0.0 || ef <= 0.0 || es <= 0.0 || ep <= 0.0) return false;
   if(c1 > es && ef > es && c1 > ep && c2 <= ep) { dir = 1; return true; }
   if(c1 < es && ef < es && c1 < ep && c2 >= ep) { dir = -1; return true; }
   return false;
  }

void HandleMomentum()
  {
   if(g_dayLocked) return;
   datetime bar = iTime(_Symbol, PERIOD_H1, 0);
   if(bar == g_lastMomBar) { TryPyramid(); return; }
   g_lastMomBar = bar;
   if(g_tradesToday >= InpMomMaxTradesDay) return;

   int dir = 0;
   if(!MomentumSignal(dir)) { TryPyramid(); return; }
   if(CountPositions() > 0) { TryPyramid(); return; }
   if(!CanOpen()) return;

   double atrPts = ATRPoints();
   if(atrPts <= 0.0) return;
   double stopPts = InpMomStopATR * atrPts;
   if(stopPts < 30.0) stopPts = 30.0;
   double price = dir > 0 ? Ask() : Bid();
   double stop = dir > 0 ? price - stopPts * g_point : price + stopPts * g_point;
   double lots = ComputeLots(stopPts, 1.0, false);
   if(OpenMarket(dir, lots, stop, "momentum pullback", stopPts * g_point, 0, false))
      g_tradesToday++;
  }

void WriteTrade(const ulong deal)
  {
   if(g_journal == INVALID_HANDLE) return;
   if(!HistoryDealSelect(deal)) return;
   long entry = HistoryDealGetInteger(deal, DEAL_ENTRY);
   if(entry != DEAL_ENTRY_OUT && entry != DEAL_ENTRY_OUT_BY) return;
   ulong posId = (ulong)HistoryDealGetInteger(deal, DEAL_POSITION_ID);
   double gross = HistoryDealGetDouble(deal, DEAL_PROFIT) + HistoryDealGetDouble(deal, DEAL_SWAP) +
                  HistoryDealGetDouble(deal, DEAL_COMMISSION);
   double vol = HistoryDealGetDouble(deal, DEAL_VOLUME);
   double price = HistoryDealGetDouble(deal, DEAL_PRICE);
   int dir = (HistoryDealGetInteger(deal, DEAL_TYPE) == DEAL_TYPE_SELL) ? 1 : -1;
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double commission = InpCommissionPerLot * vol;
   double slip = 2.0 * (double)InpSlippagePoints * g_vpp * vol;
   int idx = FindPos(posId);
   double swapModel = 0.0;
   int nights = 1;
   if(idx >= 0 && g_pos[idx].opened > 0)
     {
      nights = (int)MathMax(1.0, MathCeil((double)(TimeCurrent() - g_pos[idx].opened) / 86400.0));
     }
   swapModel = nights * vol * (dir > 0 ? InpSwapLongPerLot : InpSwapShortPerLot);
   double cost = commission + slip + MathMax(0.0, -swapModel);
   g_cumCost += cost;
   double net = gross - commission - slip - MathMax(0.0, -swapModel);
   FileWrite(g_journal, TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS), IntegerToString((long)posId),
             IntegerToString(dir), DoubleToString(vol, 2), DoubleToString(price, 2),
             DoubleToString(gross, 2), DoubleToString(commission, 2), DoubleToString(slip, 2),
             DoubleToString(swapModel, 2), DoubleToString(net, 2), DoubleToString(eq, 2),
             IntegerToString(g_dayKey));
   FileFlush(g_journal);
   g_dayTrades++;
   g_dayLots += vol;
  }

void RecoverPositions()
  {
   g_npos = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0 || !PositionSelectByTicket(t)) continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if((long)PositionGetInteger(POSITION_MAGIC) != (long)InpMagic) continue;
      string cm = PositionGetString(POSITION_COMMENT);
      double rd = 0.0, bl = PositionGetDouble(POSITION_VOLUME);
      int adds = 0;
      bool part = false;
      string parts[];
      int n = StringSplit(cm, '|', parts);
      for(int k = 0; k < n; k++)
        {
         string s = parts[k];
         if(StringFind(s, "r=") == 0) rd = StringToDouble(StringSubstr(s, 2)) * g_point;
         if(StringFind(s, "b=") == 0) bl = StringToDouble(StringSubstr(s, 2));
         if(StringFind(s, "i=") == 0) adds = (int)StringToInteger(StringSubstr(s, 2));
         if(StringFind(s, "p=") == 0) part = (StringSubstr(s, 2) == "1");
        }
      if(rd <= 0.0)
        {
         double sl = PositionGetDouble(POSITION_SL);
         double op = PositionGetDouble(POSITION_PRICE_OPEN);
         rd = (sl > 0.0 ? MathAbs(op - sl) : ATRPrice());
        }
      int dir = ((int)PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
      AddPos(t, dir, PositionGetDouble(POSITION_PRICE_OPEN), rd, bl, adds, part);
     }
  }

int OnInit()
  {
   g_gvPrefix = StringFormat("CVX_%d_", InpMagic);
   if(!Validate()) return INIT_PARAMETERS_INCORRECT;
   if(!ValidateSymbol()) { Log("symbol validation failed"); return INIT_FAILED; }

   g_trade.SetExpertMagicNumber((ulong)InpMagic);
   g_trade.SetDeviationInPoints((ulong)InpSlippagePoints);
   g_trade.SetTypeFillingBySymbol(_Symbol);
   g_trade.SetAsyncMode(false);

   g_atrHandle = iATR(_Symbol, PERIOD_H1, InpATRPeriod);
   if(g_atrHandle == INVALID_HANDLE) return INIT_FAILED;
   if(EffectiveBaseArch() == 1)
     {
      g_emaFast = iMA(_Symbol, PERIOD_H1, InpEmaFast, 0, MODE_EMA, PRICE_CLOSE);
      g_emaSlow = iMA(_Symbol, PERIOD_H1, InpEmaSlow, 0, MODE_EMA, PRICE_CLOSE);
      g_emaPull = iMA(_Symbol, PERIOD_H1, InpEmaPull, 0, MODE_EMA, PRICE_CLOSE);
      if(g_emaFast == INVALID_HANDLE || g_emaSlow == INVALID_HANDLE || g_emaPull == INVALID_HANDLE)
         return INIT_FAILED;
     }

   if(InpManualReset)
     {
      GlobalVariableDel(g_gvPrefix + "PEAK");
      GlobalVariableDel(g_gvPrefix + "LOCK");
      GlobalVariableDel(g_gvPrefix + "DAYBASE");
      GlobalVariableDel(g_gvPrefix + "DAYKEY");
      Log("MANUAL RESET requested: clearing lock and re-anchoring peak");
     }
   if(MQLInfoInteger(MQL_TESTER))
     {
      GlobalVariableDel(g_gvPrefix + "PEAK");
      GlobalVariableDel(g_gvPrefix + "DAYKEY");
      GlobalVariableDel(g_gvPrefix + "DAYBASE");
      GlobalVariableDel(g_gvPrefix + "LOCK");
     }

   g_ratchetN = CM_ParseRatchet(InpRatchetMap, g_ratchetM, g_ratchetF);
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);
   g_startEquity = (eq > 0.0 ? eq : bal);
   g_peak = LoadD("PEAK", g_startEquity);
   if(g_peak < eq) g_peak = eq;
   g_dayKey = CM_DayKey(TimeCurrent());
   g_dayBase = LoadD("DAYBASE", eq);
   g_locked = (LoadD("LOCK", 0.0) >= 0.5);
   SaveState();
   LoadNews();
   RecoverPositions();

   if(InpWriteJournal && MQLInfoInteger(MQL_TESTER))
     {
      g_journal = FileOpen(StringFormat("CM_TRADES_%s.csv", InpReportTag),
                           FILE_WRITE | FILE_CSV | FILE_ANSI | FILE_COMMON, ',');
      if(g_journal != INVALID_HANDLE)
         FileWrite(g_journal, "time", "pos", "dir", "lots", "price", "gross", "commission",
                   "slippage", "swap_model", "net", "equity", "daykey");
      g_daily = FileOpen(StringFormat("CM_DAILY_%s.csv", InpReportTag),
                         FILE_WRITE | FILE_CSV | FILE_ANSI | FILE_COMMON, ',');
      if(g_daily != INVALID_HANDLE)
         FileWrite(g_daily, "date", "equity", "balance", "peak", "dd_pct", "daily_loss_pct",
                   "daily_gain_pct", "locked", "day_locked", "trades", "lots", "cum_cost");
     }

   Log(StringFormat("init arch=%d base=%d symbol=%s point=%.4f vpp=%.4f minlot=%.3f dd=%.1f daily=%.1f margin=%.0f risk=%.2f ratchet=%d",
                    (int)InpArch, EffectiveBaseArch(), _Symbol, g_point, g_vpp, g_volMin,
                    InpMaxDD, InpDailyLossPct, InpMinMarginPct, InpRiskPct, g_ratchetN));
   Log(StringFormat("account balance=%.2f equity=%.2f leverage=1:%d mode=%s tester=%s",
                    bal, eq, (int)AccountInfoInteger(ACCOUNT_LEVERAGE), g_netting ? "NETTING" : "HEDGING",
                    MQLInfoInteger(MQL_TESTER) ? "yes" : "no"));
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   if(g_daily != INVALID_HANDLE && g_dayKey != 0)
     {
      double eq = AccountInfoDouble(ACCOUNT_EQUITY);
      FileWrite(g_daily, IntegerToString(g_dayKey), DoubleToString(eq, 2),
                DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2), DoubleToString(g_peak, 2),
                DoubleToString(CM_DrawdownPct(g_peak, eq), 4), DoubleToString(CM_LossPct(g_dayBase, eq), 4),
                DoubleToString(CM_GainPct(g_dayBase, eq), 4),
                (g_locked ? "1" : "0"), (g_dayLocked ? "1" : "0"),
                IntegerToString(g_dayTrades), DoubleToString(g_dayLots, 2), DoubleToString(g_cumCost, 2));
     }
   if(g_journal != INVALID_HANDLE) FileClose(g_journal);
   if(g_daily != INVALID_HANDLE) FileClose(g_daily);
   if(g_atrHandle != INVALID_HANDLE) IndicatorRelease(g_atrHandle);
   if(g_emaFast != INVALID_HANDLE) IndicatorRelease(g_emaFast);
   if(g_emaSlow != INVALID_HANDLE) IndicatorRelease(g_emaSlow);
   if(g_emaPull != INVALID_HANDLE) IndicatorRelease(g_emaPull);
   Log(StringFormat("deinit reason=%d locks=%d cumCost=%.2f", reason, g_riskLocks, g_cumCost));
   if(MQLInfoInteger(MQL_TESTER))
     {
      int mk = FileOpen(StringFormat("CM_DONE_%s.txt", InpReportTag), FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_COMMON);
      if(mk != INVALID_HANDLE)
        {
         FileWrite(mk, StringFormat("equity=%.2f locks=%d cost=%.2f", AccountInfoDouble(ACCOUNT_EQUITY), g_riskLocks, g_cumCost));
         FileClose(mk);
        }
     }
   GlobalVariablesFlush();
  }

void OnTick()
  {
   EvaluateRisk();
   if(g_locked)
     {
      if(InpHardClose && CountPositions() > 0) CloseAll("locked retry", 1);
      return;
     }
   ManagePositions();
   int base = EffectiveBaseArch();
   if(base == 0) HandleBreakout();
   else HandleMomentum();
  }

void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
  {
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD) return;
   if(!HistoryDealSelect(trans.deal)) return;
   if(HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol) return;
   if((long)HistoryDealGetInteger(trans.deal, DEAL_MAGIC) != (long)InpMagic) return;
   long entry = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
   if(entry != DEAL_ENTRY_OUT && entry != DEAL_ENTRY_OUT_BY) return;
   WriteTrade(trans.deal);
   ulong posId = (ulong)HistoryDealGetInteger(trans.deal, DEAL_POSITION_ID);
   if(!PositionSelectByTicket(posId))
     {
      RemovePos(posId);
      if(EffectiveBaseArch() == 1 && InpMomCooldownBars > 0)
         g_cooldownUntil = TimeCurrent() + InpMomCooldownBars * 3600;
     }
  }
//+------------------------------------------------------------------+
