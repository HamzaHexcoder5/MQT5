#property script_show_inputs
#property strict

void W(const int f, const string s) { FileWrite(f, s); FileFlush(f); }

void Probe(const int f, const string sym)
  {
   bool sel = SymbolSelect(sym, true);
   if(!sel && SymbolInfoInteger(sym, SYMBOL_EXIST) == 0)
     {
      W(f, sym + " : not available");
      return;
     }
   W(f, sym + " : selected=" + (sel ? "yes" : "no"));
   W(f, StringFormat("  digits=%d point=%.6f spread=%d contract=%.1f minlot=%.2f step=%.2f maxlot=%.1f",
                     (int)SymbolInfoInteger(sym, SYMBOL_DIGITS), SymbolInfoDouble(sym, SYMBOL_POINT),
                     (int)SymbolInfoInteger(sym, SYMBOL_SPREAD), SymbolInfoDouble(sym, SYMBOL_TRADE_CONTRACT_SIZE),
                     SymbolInfoDouble(sym, SYMBOL_VOLUME_MIN), SymbolInfoDouble(sym, SYMBOL_VOLUME_STEP),
                     SymbolInfoDouble(sym, SYMBOL_VOLUME_MAX)));
   W(f, StringFormat("  tickvalue=%.5f swap_long=%.3f swap_short=%.3f swap_mode=%d trade_mode=%d",
                     SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_VALUE), SymbolInfoDouble(sym, SYMBOL_SWAP_LONG),
                     SymbolInfoDouble(sym, SYMBOL_SWAP_SHORT), (int)SymbolInfoInteger(sym, SYMBOL_SWAP_MODE),
                     (int)SymbolInfoInteger(sym, SYMBOL_TRADE_MODE)));

   MqlRates r[];
   int n = CopyRates(sym, PERIOD_D1, D'2021.01.01', D'2026.12.31', r);
   W(f, StringFormat("  D1 2021-2026: n=%d first=%s last=%s", n,
                     (n > 0 ? TimeToString(r[0].time, TIME_DATE) : "na"),
                     (n > 0 ? TimeToString(r[n-1].time, TIME_DATE) : "na")));

   int n21 = CopyRates(sym, PERIOD_M1, D'2021.01.01', D'2021.01.31', r);
   W(f, StringFormat("  M1 2021-01: n=%d", n21));
   int n24 = CopyRates(sym, PERIOD_M1, D'2024.01.01', D'2024.01.31', r);
   W(f, StringFormat("  M1 2024-01: n=%d first=%s last=%s", n24,
                     (n24 > 0 ? TimeToString(r[0].time, TIME_DATE | TIME_MINUTES) : "na"),
                     (n24 > 0 ? TimeToString(r[n24-1].time, TIME_DATE | TIME_MINUTES) : "na")));

   MqlTick t[];
   int t21 = CopyTicksRange(sym, t, COPY_TICKS_ALL, (long)D'2021.01.04' * 1000, (long)D'2021.01.05' * 1000);
   W(f, StringFormat("  ticks 2021-01-04: n=%d", t21));
   int t24 = CopyTicksRange(sym, t, COPY_TICKS_ALL, (long)D'2024.01.04' * 1000, (long)D'2024.01.05' * 1000);
   W(f, StringFormat("  ticks 2024-01-04: n=%d", t24));
   int t26 = CopyTicksRange(sym, t, COPY_TICKS_ALL, (long)D'2026.09.16' * 1000, (long)D'2026.09.17' * 1000);
   W(f, StringFormat("  ticks 2026-09-16: n=%d", t26));
  }

void OnStart()
  {
   int f = FileOpen("data_audit.txt", FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(f == INVALID_HANDLE) { Print("audit file failed"); return; }
   W(f, "DATA AUDIT " + TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS));
   string syms[] = {"XAUUSD", "XAUUSDm", "XAUUSD.", "XAUUSD.r", "GOLD", "GOLDm"};
   for(int i = 0; i < ArraySize(syms); i++) Probe(f, syms[i]);
   W(f, "DONE");
   FileClose(f);
   TerminalClose(0);
  }
