#property copyright "Hamza Nadeem"
#property version   "2.00"
#property description "Unit tests for RMG_Math.mqh."

#include "..\src\RMG_Math.mqh"

int g_pass = 0;
int g_fail = 0;

void CheckBool(const string n, const bool c)
  {
   if(c) { g_pass++; PrintFormat("PASS  %s", n); }
   else { g_fail++; PrintFormat("FAIL  %s", n); }
  }
void CheckNear(const string n, const double a, const double e, const double eps)
  {
   if(MathAbs(a - e) <= eps) { g_pass++; PrintFormat("PASS  %s (%.10f)", n, a); }
   else { g_fail++; PrintFormat("FAIL  %s actual=%.10f expected=%.10f", n, a, e); }
  }
void CheckInt(const string n, const int a, const int e)
  {
   if(a == e) { g_pass++; PrintFormat("PASS  %s (%d)", n, a); }
   else { g_fail++; PrintFormat("FAIL  %s actual=%d expected=%d", n, a, e); }
  }

int OnInit()
  {
   Print("RMG UNIT TESTS START");
   CheckNear("dd 5pct", RMG_DrawdownPct(1000, 950), 5.0, 1e-9);
   CheckNear("dd above peak", RMG_DrawdownPct(1000, 1050), 0.0, 1e-9);
   CheckNear("dd zero peak", RMG_DrawdownPct(0, 100), 0.0, 1e-9);
   CheckNear("loss 2pct", RMG_LossPct(1000, 980), 2.0, 1e-9);
   CheckNear("loss positive", RMG_LossPct(1000, 1010), 0.0, 1e-9);
   CheckInt("day key", RMG_DayKey(D'2026.11.23 05:30'), 20261123);
   CheckBool("session in", RMG_InSession(9, 8, 17));
   CheckBool("session end excl", !RMG_InSession(17, 8, 17));
   CheckBool("session before", !RMG_InSession(7, 8, 17));
   CheckBool("session wrap late", RMG_InSession(23, 22, 6));
   CheckBool("session wrap early", RMG_InSession(2, 22, 6));
   CheckBool("session wrap out", !RMG_InSession(12, 22, 6));
   CheckBool("session allday", RMG_InSession(3, 0, 24));
   CheckBool("session equal", RMG_InSession(3, 5, 5));
   CheckNear("floor 0.019", RMG_FloorVolume(0.019, 0.01, 10, 0.01), 0.01, 1e-9);
   CheckNear("floor below min", RMG_FloorVolume(0.001, 0.01, 10, 0.01), 0.0, 1e-9);
   CheckNear("floor above max", RMG_FloorVolume(20, 0.01, 10, 0.01), 10.0, 1e-9);
   CheckNear("floor step 0.1", RMG_FloorVolume(0.123, 0.1, 10, 0.1), 0.1, 1e-9);
   CheckNear("floor zero", RMG_FloorVolume(0.0, 0.01, 10, 0.01), 0.0, 1e-9);

   double p[3] = {1.10, 1.09, 1.08};
   double v[3] = {0.01, 0.02, 0.01};
   CheckNear("basket avg", RMG_BasketAverage(p, v, 3), 1.09, 1e-9);
   CheckNear("points buy", RMG_ProfitPoints(true, 1.1, 1.102, 0.00001), 200.0, 1e-6);
   CheckNear("points sell", RMG_ProfitPoints(false, 1.1, 1.098, 0.00001), 200.0, 1e-6);
   CheckNear("capped L1", RMG_CappedLot(0.01, 1, 1.5, 4), 0.01, 1e-9);
   CheckNear("capped L3", RMG_CappedLot(0.01, 3, 1.5, 4), 0.0225, 1e-9);
   CheckNear("capped L10", RMG_CappedLot(0.01, 10, 1.5, 4), 0.04, 1e-9);
   CheckNear("grid buy", RMG_GridNextLevel(1.1, 200, 0.00001, true), 1.098, 1e-9);
   CheckNear("grid sell", RMG_GridNextLevel(1.1, 200, 0.00001, false), 1.102, 1e-9);
   CheckBool("stop valid", RMG_StopDistanceValid(1.1, 1.098, 100, 0.00001, true));
   CheckBool("stop invalid", !RMG_StopDistanceValid(1.1, 1.09995, 100, 0.00001, true));
   CheckBool("tp sell dist", RMG_DistanceValid(1.1, 1.098, 100, 0.00001));
   CheckBool("tp buy dist", RMG_DistanceValid(1.1, 1.102, 100, 0.00001));
   CheckBool("tp too close", !RMG_DistanceValid(1.1, 1.09995, 100, 0.00001));
   CheckNear("lot risk 1pct", RMG_LotForRisk(1000, 1, 200, 0.1, 0.01, 100, 0.01), 0.5, 1e-9);
   CheckNear("lot risk below min", RMG_LotForRisk(50, 0.1, 200, 0.1, 0.1, 100, 0.1), 0.0, 1e-9);
   CheckBool("spread at limit", RMG_SpreadAllowed(30, 30));
   CheckBool("spread above", !RMG_SpreadAllowed(31, 30));
   CheckBool("spread disabled", RMG_SpreadAllowed(500, 0));
   CheckBool("margin breach", RMG_MarginBreached(150, 200, 2));
   CheckBool("margin ok", !RMG_MarginBreached(300, 200, 2));
   CheckBool("margin no pos", !RMG_MarginBreached(50, 200, 0));
   CheckNear("price round", RMG_NormalizePrice(1.234567, 5), 1.23457, 1e-9);

   PrintFormat("RMG UNIT TESTS RESULT: %d passed, %d failed, total %d", g_pass, g_fail, g_pass + g_fail);
   int f = FileOpen("unit_results.txt", FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(f != INVALID_HANDLE)
     {
      FileWrite(f, StringFormat("passed=%d failed=%d total=%d", g_pass, g_fail, g_pass + g_fail));
      FileClose(f);
     }
   return INIT_SUCCEEDED;
  }

void OnTick() { }
//+------------------------------------------------------------------+
