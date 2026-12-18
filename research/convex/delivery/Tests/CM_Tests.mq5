#property strict
#include "..\CM_Math.mqh"

int g_pass = 0;
int g_fail = 0;
string g_failLog = "";

void CB(const string n, const bool c)
  {
   if(c) { g_pass++; PrintFormat("PASS  %s", n); }
   else { g_fail++; g_failLog += "BOOL " + n + "\n"; PrintFormat("FAIL  %s", n); }
  }
void CN(const string n, const double a, const double e, const double eps)
  {
   if(MathAbs(a - e) <= eps) { g_pass++; PrintFormat("PASS  %s (%.10f)", n, a); }
   else { g_fail++; g_failLog += StringFormat("NEAR %s actual=%.10f expected=%.10f\n", n, a, e); PrintFormat("FAIL  %s actual=%.10f expected=%.10f", n, a, e); }
  }
void CI(const string n, const int a, const int e)
  {
   if(a == e) { g_pass++; PrintFormat("PASS  %s (%d)", n, a); }
   else { g_fail++; g_failLog += StringFormat("INT %s actual=%d expected=%d\n", n, a, e); PrintFormat("FAIL  %s actual=%d expected=%d", n, a, e); }
  }

int OnInit()
  {
   Print("CM UNIT TESTS START");
   CN("dd 5pct", CM_DrawdownPct(1000, 950), 5.0, 1e-9);
   CN("dd above peak", CM_DrawdownPct(1000, 1050), 0.0, 1e-9);
   CN("dd zero peak", CM_DrawdownPct(0, 100), 0.0, 1e-9);
   CN("loss 2pct", CM_LossPct(1000, 980), 2.0, 1e-9);
   CN("loss positive", CM_LossPct(1000, 1010), 0.0, 1e-9);
   CN("gain 10pct", CM_GainPct(1000, 1100), 10.0, 1e-9);
   CN("gain negative", CM_GainPct(1000, 900), 0.0, 1e-9);
   CI("day key", CM_DayKey(D'2026.11.23 05:30'), 20261123);
   CB("session in", CM_InSession(10, 9, 18));
   CB("session end excl", !CM_InSession(18, 9, 18));
   CB("session wrap", CM_InSession(23, 22, 6));
   CB("session wrap out", !CM_InSession(12, 22, 6));
   CB("session equal", CM_InSession(3, 5, 5));
   CN("floor 0.019", CM_FloorVolume(0.019, 0.01, 100, 0.01), 0.01, 1e-9);
   CN("floor below min", CM_FloorVolume(0.001, 0.01, 100, 0.01), 0.0, 1e-9);
   CN("floor above max", CM_FloorVolume(20, 0.01, 10, 0.01), 10.0, 1e-9);
   CN("floor step 0.1", CM_FloorVolume(0.123, 0.1, 100, 0.1), 0.1, 1e-9);
   CN("clamp", CM_Clamp(5, 1, 3), 3.0, 1e-9);
   CN("volfactor low vol", CM_VolFactor(1000, 2000, 0.5, 1.5), 1.5, 1e-9);
   CN("volfactor high vol", CM_VolFactor(4000, 2000, 0.5, 1.5), 0.5, 1e-9);
   CN("volfactor none", CM_VolFactor(0, 2000, 0.5, 1.5), 1.0, 1e-9);

   double m[], f[];
   int n = CM_ParseRatchet("7500:0.8, 10000:0.65,15000:0.5,20000:0.4", m, f);
   CI("ratchet parse count", n, 4);
   CN("ratchet first m", m[0], 7500.0, 1e-9);
   CN("ratchet first f", f[0], 0.8, 1e-9);
   CN("ratchet below", CM_RatchetMult(5000, m, f, n), 1.0, 1e-9);
   CN("ratchet at 7500", CM_RatchetMult(7500, m, f, n), 0.8, 1e-9);
   CN("ratchet at 12000", CM_RatchetMult(12000, m, f, n), 0.65, 1e-9);
   CN("ratchet at 25000", CM_RatchetMult(25000, m, f, n), 0.4, 1e-9);
   double e1[], f1[];
   CI("ratchet empty", CM_ParseRatchet("", e1, f1), 0);
   CN("ratchet empty mult", CM_RatchetMult(9999, e1, f1, 0), 1.0, 1e-9);

   CN("risk lots 1pct", CM_RiskLots(5000, 1, 1000, 1.0, 0.01, 100, 0.01), 0.05, 1e-9);
   CN("risk lots floor", CM_RiskLots(50, 1, 5000, 1.0, 0.01, 100, 0.01), 0.0, 1e-9);
   CN("risk lots min clamp", CM_RiskLots(100000, 0.1, 100, 1.0, 0.01, 100, 0.01), 1.0, 1e-9);
   CN("r multiple 1", CM_RMultiple(true, 2000, 2100, 100), 1.0, 1e-9);
   CN("r multiple short", CM_RMultiple(false, 2000, 1900, 100), 1.0, 1e-9);
   CN("r negative", CM_RMultiple(true, 2000, 1950, 100), -0.5, 1e-9);
   CN("partial 50", CM_PartialVolume(1.0, 50, 0.01, 0.01), 0.5, 1e-9);
   CN("partial all", CM_PartialVolume(0.01, 50, 0.01, 0.01), 0.0, 1e-9);
   CB("daily lock hit", CM_DailyLock(1000, 1020, 2.0));
   CB("daily lock miss", !CM_DailyLock(1000, 1010, 2.0));
   CB("daily lock off", !CM_DailyLock(1000, 2000, 0.0));
   CB("margin ok", CM_MarginOK(5000, 500, 500, 200));
   CB("margin fail", !CM_MarginOK(5000, 2400, 400, 200));
   CN("projected margin", CM_ProjectedMarginLevel(5000, 1000, 1000), 250.0, 1e-9);
   CB("range width ok", CM_RangeWidthOK(0.5, 100, 0.5, 2.0, 0.01));
   CB("range too tight", !CM_RangeWidthOK(0.2, 100, 0.5, 2.0, 0.01));
   CB("range too wide", !CM_RangeWidthOK(3, 100, 0.5, 2.0, 0.01));
   CB("breakout buy", CM_Breakout(true, 2100, 2090, 5));
   CB("breakout buy inside", !CM_Breakout(true, 2092, 2090, 5));
   CB("breakout sell", CM_Breakout(false, 1900, 1910, 5));
   CN("trail buy", CM_TrailStop(true, 2100, 50, 2), 2000.0, 1e-9);
   CN("trail sell", CM_TrailStop(false, 1900, 50, 2), 2000.0, 1e-9);
   CB("news inside", CM_NewsWindow(D'2026.01.01 10:00', D'2026.01.01 10:20', 1800, 1800));
   CB("news before", CM_NewsWindow(D'2026.01.01 09:40', D'2026.01.01 10:00', 1800, 1800));
   CB("news outside", !CM_NewsWindow(D'2026.01.01 12:00', D'2026.01.01 10:00', 1800, 1800));
   CB("pyramid ok", CM_PyramidOK(true, 2000, 2100, 100, 0, 2));
   CB("pyramid too soon", !CM_PyramidOK(true, 2000, 2050, 100, 0, 2));
   CB("pyramid max", !CM_PyramidOK(true, 2000, 2300, 100, 2, 2));
   CI("state normal", CM_RiskStateCode(1, 0.5, 1000, 1, 5, 2, 200), 0);
   CI("state dd breach", CM_RiskStateCode(5.0, 0.0, 1000, 1, 5, 2, 200), 3);
   CI("state daily breach", CM_RiskStateCode(0.0, 2.0, 1000, 1, 5, 2, 200), 3);
   CI("state margin breach", CM_RiskStateCode(0.0, 0.0, 200, 1, 5, 2, 200), 3);
   CI("state no pos margin", CM_RiskStateCode(0.0, 0.0, 100, 0, 5, 2, 200), 0);

   PrintFormat("CM UNIT TESTS RESULT: %d passed, %d failed, total %d", g_pass, g_fail, g_pass + g_fail);
   int fh = FileOpen("cm_unit_results.txt", FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(fh != INVALID_HANDLE)
     {
      FileWrite(fh, StringFormat("passed=%d failed=%d total=%d", g_pass, g_fail, g_pass + g_fail));
      if(g_failLog != "") { FileWrite(fh, "FAILURES:"); FileWrite(fh, g_failLog); }
      FileClose(fh);
     }
   return INIT_SUCCEEDED;
  }

void OnTick() { }
