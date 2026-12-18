#property copyright "Hamza Nadeem"
#property version   "1.02"
#property description "Creates the offline EURUSD_RMG custom symbol from EURUSD_M1.csv."

input string InpSymbolName = "EURUSD_RMG";

void Status(const string text)
  {
   int f = FileOpen("make_symbol_status.txt", FILE_READ | FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(f != INVALID_HANDLE)
     {
      FileSeek(f, 0, SEEK_END);
      FileWrite(f, text);
      FileClose(f);
     }
  }

void OnStart()
  {
   string sym = InpSymbolName;
   Status("start");
   CustomSymbolDelete(sym);
   bool created = CustomSymbolCreate(sym, "RMG", "EURUSD research series");
   Status(StringFormat("created=%s err=%d", created ? "yes" : "no", GetLastError()));

   CustomSymbolSetInteger(sym, SYMBOL_DIGITS, 5);
   CustomSymbolSetDouble(sym, SYMBOL_POINT, 0.00001);
   CustomSymbolSetDouble(sym, SYMBOL_TRADE_TICK_SIZE, 0.00001);
   CustomSymbolSetDouble(sym, SYMBOL_TRADE_TICK_VALUE, 1.0);
   CustomSymbolSetDouble(sym, SYMBOL_TRADE_TICK_VALUE_PROFIT, 1.0);
   CustomSymbolSetDouble(sym, SYMBOL_TRADE_TICK_VALUE_LOSS, 1.0);
   CustomSymbolSetDouble(sym, SYMBOL_TRADE_CONTRACT_SIZE, 100000.0);
   CustomSymbolSetDouble(sym, SYMBOL_VOLUME_MIN, 0.01);
   CustomSymbolSetDouble(sym, SYMBOL_VOLUME_STEP, 0.01);
   CustomSymbolSetDouble(sym, SYMBOL_VOLUME_MAX, 100.0);
   CustomSymbolSetInteger(sym, SYMBOL_TRADE_CALC_MODE, SYMBOL_CALC_MODE_FOREX);
   CustomSymbolSetInteger(sym, SYMBOL_TRADE_MODE, SYMBOL_TRADE_MODE_FULL);
   CustomSymbolSetInteger(sym, SYMBOL_TRADE_STOPS_LEVEL, 0);
   CustomSymbolSetInteger(sym, SYMBOL_TRADE_FREEZE_LEVEL, 0);
   CustomSymbolSetInteger(sym, SYMBOL_FILLING_MODE, SYMBOL_FILLING_FOK | SYMBOL_FILLING_IOC);
   CustomSymbolSetInteger(sym, SYMBOL_SPREAD, 10);
   CustomSymbolSetString(sym, SYMBOL_CURRENCY_BASE, "EUR");
   CustomSymbolSetString(sym, SYMBOL_CURRENCY_PROFIT, "USD");
   CustomSymbolSetString(sym, SYMBOL_CURRENCY_MARGIN, "USD");
   CustomSymbolSetString(sym, SYMBOL_DESCRIPTION, "EURUSD research series");

   int h = FileOpen("EURUSD_M1.csv", FILE_READ | FILE_TXT | FILE_ANSI);
   Status(StringFormat("file=%s err=%d", h == INVALID_HANDLE ? "fail" : "ok", GetLastError()));
   if(h == INVALID_HANDLE) return;

   int total = 0;
   while(!FileIsEnding(h))
     {
      string l = FileReadString(h);
      if(StringLen(l) > 10) total++;
     }
   FileSeek(h, 0, SEEK_SET);
   Status(StringFormat("lines=%d", total));

   MqlRates rates[];
   ArrayResize(rates, total);
   int n = 0, bad = 0;
   while(!FileIsEnding(h) && n < total)
     {
      string line = FileReadString(h);
      StringReplace(line, "\r", "");
      if(StringLen(line) < 10) continue;
      string p[];
      int k = StringSplit(line, ',', p);
      if(k < 6) { bad++; continue; }
      datetime dt = StringToTime(p[0] + " " + p[1]);
      double o = StringToDouble(p[2]);
      double hi = StringToDouble(p[3]);
      double lo = StringToDouble(p[4]);
      double c = StringToDouble(p[5]);
      double vol = (k > 6) ? StringToDouble(p[6]) : 1.0;
      if(dt <= 0 || o <= 0 || hi <= 0 || lo <= 0 || c <= 0) { bad++; continue; }
      rates[n].time = dt;
      rates[n].open = o;
      rates[n].high = MathMax(hi, MathMax(o, c));
      rates[n].low = MathMin(lo, MathMin(o, c));
      rates[n].close = c;
      rates[n].tick_volume = (long)MathMax(1.0, vol);
      rates[n].real_volume = 0;
      rates[n].spread = 10;
      n++;
     }
   FileClose(h);
   Status(StringFormat("parsed=%d bad=%d", n, bad));

   int copied = CustomRatesUpdate(sym, rates);
   int err = GetLastError();
   SymbolSelect(sym, true);
   Status(StringFormat("copied=%d err=%d first=%s last=%s", copied, err,
                       n > 0 ? TimeToString(rates[0].time) : "na",
                       n > 0 ? TimeToString(rates[n-1].time) : "na"));
   Sleep(3000);
   TerminalClose(0);
  }
//+------------------------------------------------------------------+
