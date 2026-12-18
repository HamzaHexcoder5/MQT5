#property copyright "Hamza Nadeem"
#property version   "2.00"
#property description "Unit tests for RMG_Math.mqh."

#include "..\src\RMG_Math.mqh"

int g_pass = 0;
int g_fail = 0;
string g_failLog = "";

void CheckBool(const string n, const bool c)
  {
   if(c) { g_pass++; PrintFormat("PASS  %s", n); }
   else { g_fail++; g_failLog += "BOOL " + n + "\n"; PrintFormat("FAIL  %s", n); }
  }
void CheckNear(const string n, const double a, const double e, const double eps)
  {
   if(MathAbs(a - e) <= eps) { g_pass++; PrintFormat("PASS  %s (%.10f)", n, a); }
   else { g_fail++; g_failLog += StringFormat("NEAR %s actual=%.10f expected=%.10f\n", n, a, e); PrintFormat("FAIL  %s actual=%.10f expected=%.10f", n, a, e); }
  }
void CheckInt(const string n, const int a, const int e)
  {
   if(a == e) { g_pass++; PrintFormat("PASS  %s (%d)", n, a); }
   else { g_fail++; g_failLog += StringFormat("INT %s actual=%d expected=%d\n", n, a, e); PrintFormat("FAIL  %s actual=%d expected=%d", n, a, e); }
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

   //--- Work Package H
   CheckNear("h worst points", RMG_WorstPointsPerLot(3, 200, 600), 2400.0, 1e-9);
   double hlots[3] = {0.01, 0.01, 0.01};
   CheckNear("h basket worst money", RMG_BasketWorstMoney(0.01, hlots, 3, 200, 600), 0.24, 1e-9);
   CheckInt("h max safe levels", RMG_MaxSafeLevels(1.0, 0.01, 100, 0, 100.0, 5.0, 64), 3);
   CheckNear("h min balance", RMG_MinBalanceForLevels(1.0, 0.01, 100, 0, 3, 5.0), 60.0, 1e-6);
   CheckNear("h equity scaled", RMG_EquityScaledLot(0.01, 2000, 1000, 100, 0.1, 0.01, 0.01), 0.02, 1e-9);
   CheckNear("h equity cap", RMG_EquityScaledLot(0.01, 4000, 1000, 100, 0.03, 0.01, 0.01), 0.03, 1e-9);
   CheckNear("h basket risk lot", RMG_LotForBasketRisk(1000, 1, 2400, 0.01, 0.01, 100, 0.01), 0.41, 1e-9);
   CheckNear("h display cent", RMG_DisplayMoney(5000, 100), 50.0, 1e-9);
   CheckNear("h display std", RMG_DisplayMoney(5000, 1), 5000.0, 1e-9);

   //--- ATFR-CBG v4
   CheckNear("clamp low", RMG_Clamp(-1.0, 0.0, 10.0), 0.0, 1e-9);
   CheckNear("clamp high", RMG_Clamp(15.0, 0.0, 10.0), 10.0, 1e-9);
   CheckNear("clamp in", RMG_Clamp(4.0, 0.0, 10.0), 4.0, 1e-9);
   CheckNear("adaptive step atr", RMG_AdaptiveStep(100, 1.5, 60, 600), 150.0, 1e-9);
   CheckNear("adaptive step min", RMG_AdaptiveStep(20, 1.5, 60, 600), 60.0, 1e-9);
   CheckNear("adaptive step max", RMG_AdaptiveStep(1000, 1.5, 60, 600), 600.0, 1e-9);
   CheckNear("adaptive step zero", RMG_AdaptiveStep(0, 1.5, 60, 600), 0.0, 1e-9);
   CheckInt("bias up", RMG_TrendBias(1.105, 1.100), 1);
   CheckInt("bias down", RMG_TrendBias(1.095, 1.100), -1);
   CheckInt("bias none", RMG_TrendBias(0, 1.100), 0);
   CheckBool("rsi buy pullback", RMG_RSIPullbackOK(40, 1, 45, 55));
   CheckBool("rsi buy extended", !RMG_RSIPullbackOK(70, 1, 45, 55));
   CheckBool("rsi sell pullback", RMG_RSIPullbackOK(62, -1, 45, 55));
   CheckBool("rsi sell weak", !RMG_RSIPullbackOK(30, -1, 45, 55));
   CheckNear("quality all", RMG_QualityScore(true, 30, true, 20, true, 20, true, 15, true, 15), 100.0, 1e-9);
   CheckNear("quality half", RMG_QualityScore(true, 30, false, 20, true, 20, false, 15, true, 15), 65.0, 1e-9);
   CheckNear("quality none", RMG_QualityScore(false, 30, false, 20, false, 20, false, 15, false, 15), 0.0, 1e-9);
   CheckInt("daily normal", RMG_DailyStage(0.5, 2.0, 50, 75, 95), 0);
   CheckInt("daily reduce", RMG_DailyStage(1.0, 2.0, 50, 75, 95), 1);
   CheckInt("daily strong", RMG_DailyStage(1.5, 2.0, 50, 75, 95), 2);
   CheckInt("daily block", RMG_DailyStage(1.92, 2.0, 50, 75, 95), 3);
   CheckInt("daily breach", RMG_DailyStage(2.0, 2.0, 50, 75, 95), 4);
   CheckBool("news inside", RMG_NewsWindow(D'2026.01.01 10:00', D'2026.01.01 10:20', 1800, 1800));
   CheckBool("news before", RMG_NewsWindow(D'2026.01.01 09:40', D'2026.01.01 10:00', 1800, 1800));
   CheckBool("news outside", !RMG_NewsWindow(D'2026.01.01 12:00', D'2026.01.01 10:00', 1800, 1800));
   CheckBool("budget ok", RMG_RiskBudgetOK(100.0, 50.0, 5000.0, 5.0, 1.0));
   CheckBool("budget over", !RMG_RiskBudgetOK(240.0, 20.0, 5000.0, 5.0, 1.0));
   CheckBool("budget throttle", !RMG_RiskBudgetOK(120.0, 10.0, 5000.0, 5.0, 0.5));
   CheckNear("compound none", RMG_CompoundFactor(5000, 5000, 5, 0.1, 1.5), 1.0, 1e-9);
   CheckNear("compound one", RMG_CompoundFactor(5250, 5000, 5, 0.1, 1.5), 1.1, 1e-9);
   CheckNear("compound cap", RMG_CompoundFactor(9000, 5000, 5, 0.1, 1.5), 1.5, 1e-9);
   CheckNear("profit floor off", RMG_ProfitFloor(5000, 5400, 10, 40), 0.0, 1e-9);
   CheckNear("profit floor on", RMG_ProfitFloor(5000, 5600, 10, 40), 5240.0, 1e-9);
   CheckNear("partial volume", RMG_PartialVolume(1.0, 50, 0.01, 0.01), 0.5, 1e-9);
   CheckNear("partial volume all", RMG_PartialVolume(0.01, 50, 0.01, 0.01), 0.0, 1e-9);
   CheckNear("add risk money", RMG_AddRiskMoney(0.02, 2, 0.01, 100, 200, 0.01), 0.13, 1e-9);
   CheckInt("recon hedging", RMG_ReconciledLevels(false, 3, 9, 0.03, 0.01), 3);
   CheckInt("recon net stored", RMG_ReconciledLevels(true, 1, 4, 0.04, 0.01), 4);
   CheckInt("recon net derive", RMG_ReconciledLevels(true, 1, 0, 0.03, 0.01), 3);
   CheckInt("recon net min", RMG_ReconciledLevels(true, 1, 0, 0.005, 0.01), 1);
   CheckInt("recon net none", RMG_ReconciledLevels(true, 0, 3, 0.0, 0.01), 0);
   CheckInt("state normal", RMG_RiskStateCode(1.0, 0.5, 1000, 2, 5, 2, 200, 50, 80), 0);
   CheckInt("state caution", RMG_RiskStateCode(2.6, 0.5, 1000, 2, 5, 2, 200, 50, 80), 1);
   CheckInt("state warning", RMG_RiskStateCode(4.1, 0.5, 1000, 2, 5, 2, 200, 50, 80), 2);
   CheckInt("state dd breach", RMG_RiskStateCode(5.0, 0.0, 1000, 2, 5, 2, 200, 50, 80), 3);
   CheckInt("state daily breach", RMG_RiskStateCode(0.0, 2.0, 1000, 2, 5, 2, 200, 50, 80), 3);
   CheckInt("state margin breach", RMG_RiskStateCode(0.0, 0.0, 200, 2, 5, 2, 200, 50, 80), 3);
   CheckInt("state margin none", RMG_RiskStateCode(0.0, 0.0, 0.0, 0, 5, 2, 200, 50, 80), 0);
   CheckBool("di long ok", RMG_DIAlignOK(28, 12, 1));
   CheckBool("di long against", !RMG_DIAlignOK(12, 28, 1));
   CheckBool("di short ok", RMG_DIAlignOK(12, 28, -1));
   CheckBool("di short against", !RMG_DIAlignOK(28, 12, -1));
   CheckBool("di unknown", RMG_DIAlignOK(0, 0, 1));
   CheckBool("bias dist ok", RMG_BiasFilterOK(1.10, 1.09, 0.005, 1, 1.0, 0.0, 0.0));
   CheckBool("bias dist fail", !RMG_BiasFilterOK(1.10, 1.09, 0.005, 1, 3.0, 0.0, 0.0));
   CheckBool("bias dist short ok", RMG_BiasFilterOK(1.08, 1.09, 0.005, -1, 1.0, 0.0, 0.0));
   CheckBool("bias slope ok", RMG_BiasFilterOK(1.10, 1.09, 0.005, 1, 0.0, 0.002, 0.3));
   CheckBool("bias slope fail", !RMG_BiasFilterOK(1.10, 1.09, 0.005, 1, 0.0, 0.002, 0.5));
   CheckBool("bias want zero", !RMG_BiasFilterOK(1.10, 1.09, 0.005, 0, 0.0, 0.0, 0.0));

   PrintFormat("RMG UNIT TESTS RESULT: %d passed, %d failed, total %d", g_pass, g_fail, g_pass + g_fail);
   int f = FileOpen("unit_results.txt", FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(f != INVALID_HANDLE)
     {
      FileWrite(f, StringFormat("passed=%d failed=%d total=%d", g_pass, g_fail, g_pass + g_fail));
      if(g_failLog != "") { FileWrite(f, "FAILURES:"); FileWrite(f, g_failLog); }
      FileClose(f);
     }
   return INIT_SUCCEEDED;
  }

void OnTick() { }
//+------------------------------------------------------------------+
