#property copyright "Hamza Nadeem"
#property version   "1.00"
#property description "Symbol suitability scanner for a small-account risk-managed grid."

#include "..\\src\\RMG_Math.mqh"

input string InpSymbolsList = "EURUSD,GBPUSD,USDCHF,USDJPY,EURUSD_RMG"; // CSV symbol list
input double InpBudget       = 50.0;    // Account budget (account currency)
input double InpCapPct       = 5.0;     // Drawdown cap (%)
input int    InpLevels       = 5;       // Grid levels to evaluate
input int    InpStepPts      = 200;     // Grid step (points)
input int    InpSlPts        = 600;     // Protective stop (points)

int g_atr = INVALID_HANDLE;

double ATRPoints(const string sym)
  {
   int h = iATR(sym, PERIOD_H1, 14);
   if(h == INVALID_HANDLE) return 0.0;
   double buf[];
   double pts = 0.0;
   for(int tries = 0; tries < 20; tries++)
     {
      if(CopyBuffer(h, 0, 0, 1, buf) == 1 && buf[0] > 0.0)
        {
         double p = SymbolInfoDouble(sym, SYMBOL_POINT);
         if(p > 0.0) { pts = buf[0] / p; break; }
        }
      Sleep(150);
     }
   IndicatorRelease(h);
   return pts;
  }

void OnStart()
  {
   for(int tries = 0; tries < 120 && !TerminalInfoInteger(TERMINAL_CONNECTED); tries++) Sleep(200);
   Sleep(1500);

   string parts[];
   int n = StringSplit(InpSymbolsList, ',', parts);
   int f = FileOpen("Suitability.csv", FILE_WRITE | FILE_CSV | FILE_ANSI, ',');
   if(f != INVALID_HANDLE)
      FileWrite(f, "symbol", "point", "tick_value", "min_lot", "spread_pts", "atr_h1_pts",
                "spread_to_atr", "worst_cfg_pct", "max_safe_levels", "cent_max_safe", "score");

   PrintFormat("[SUIT] budget=%.2f cap=%.1f%% levels=%d step=%d sl=%d", InpBudget, InpCapPct, InpLevels, InpStepPts, InpSlPts);
   string bestNames[];
   double bestScores[];
   int bestN = 0;

   for(int i = 0; i < n; i++)
     {
      string sym = parts[i];
      StringTrimLeft(sym); StringTrimRight(sym);
      if(StringLen(sym) == 0) continue;
      bool sel = false;
      for(int a = 0; a < 10 && !sel; a++) { sel = SymbolSelect(sym, true); if(!sel) Sleep(200); }
      if(!sel) { PrintFormat("[SUIT] %s: not available", sym); continue; }

      double point = SymbolInfoDouble(sym, SYMBOL_POINT);
      double tsize = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_SIZE);
      double tvalue= SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_VALUE);
      double vmin  = SymbolInfoDouble(sym, SYMBOL_VOLUME_MIN);
      double vstep = SymbolInfoDouble(sym, SYMBOL_VOLUME_STEP);
      if(point <= 0.0 || tsize <= 0.0 || tvalue <= 0.0) { PrintFormat("[SUIT] %s: no spec", sym); continue; }
      double vpp = tvalue * (point / tsize);
      double minLot = MathMax(vmin, vstep);
      if(minLot <= 1e-9) minLot = 0.01;

      double atr = ATRPoints(sym);
      double spread = (double)SymbolInfoInteger(sym, SYMBOL_SPREAD);
      double s2a = (atr > 0.0 ? spread / atr : -1.0);
      double worst = vpp * minLot * RMG_WorstPointsPerLot(InpLevels, InpStepPts, InpSlPts);
      double worstPct = (InpBudget > 0.0 ? worst / InpBudget * 100.0 : 0.0);
      int maxSafe = RMG_MaxSafeLevels(vpp, minLot, InpStepPts, InpSlPts, InpBudget, InpCapPct, 20);
      int centSafe = RMG_MaxSafeLevels(vpp, minLot, InpStepPts, InpSlPts, InpBudget * 100.0, InpCapPct, 20);
      double score = (double)maxSafe * 10.0 - (s2a > 0.0 ? s2a * 100.0 : 0.0);

      PrintFormat("[SUIT] %s vpp=%.6f minLot=%.4f spread=%.0f atr=%.0f s2a=%.3f worst=%.1f%% maxSafe=%d centMax=%d score=%.1f",
                  sym, vpp, minLot, spread, atr, s2a, worstPct, maxSafe, centSafe, score);
      if(f != INVALID_HANDLE)
         FileWrite(f, sym, DoubleToString(point, 6), DoubleToString(tvalue, 6), DoubleToString(minLot, 4),
                   DoubleToString(spread, 0), DoubleToString(atr, 0), DoubleToString(s2a, 3),
                   DoubleToString(worstPct, 2), IntegerToString(maxSafe), IntegerToString(centSafe),
                   DoubleToString(score, 1));

      ArrayResize(bestNames, bestN + 1); ArrayResize(bestScores, bestN + 1);
      bestNames[bestN] = sym; bestScores[bestN] = score; bestN++;
     }
   if(f != INVALID_HANDLE) FileClose(f);

   for(int i = 0; i < bestN; i++)
      for(int j = i + 1; j < bestN; j++)
         if(bestScores[j] > bestScores[i])
           { double ts = bestScores[i]; bestScores[i] = bestScores[j]; bestScores[j] = ts;
             string tn = bestNames[i]; bestNames[i] = bestNames[j]; bestNames[j] = tn; }

   string top = "";
   for(int i = 0; i < MathMin(3, bestN); i++) top += (i > 0 ? ", " : "") + bestNames[i];
   PrintFormat("[SUIT] TOP3: %s", top);

   Sleep(500);
   TerminalClose(0);
  }
//+------------------------------------------------------------------+
