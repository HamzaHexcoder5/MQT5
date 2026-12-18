#property copyright "Hamza Nadeem"
#property version   "1.01"
#property description "Opens the offline research chart and applies the UI template."

void St(const string t)
  {
   int f = FileOpen("openui_status.txt", FILE_READ | FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(f != INVALID_HANDLE) { FileSeek(f, 0, SEEK_END); FileWrite(f, t); FileClose(f); }
  }

void OnStart()
  {
   ResetLastError();
   bool exists = SymbolInfoInteger("EURUSD_RMG", SYMBOL_EXIST) == 1;
   St(StringFormat("exists=%s err=%d", exists ? "yes" : "no", GetLastError()));
   ResetLastError();
   bool sel = SymbolSelect("EURUSD_RMG", true);
   St(StringFormat("select=%s err=%d", sel ? "yes" : "no", GetLastError()));
   ResetLastError();
   long id = ChartOpen("EURUSD_RMG", PERIOD_M5);
   St(StringFormat("chart=%s err=%d", IntegerToString((long)id), GetLastError()));
   if(id == 0) return;
   Sleep(4000);
   ResetLastError();
   bool tpl = ChartApplyTemplate(id, "RMG_UI.tpl");
   St(StringFormat("tpl=%s err=%d", tpl ? "yes" : "no", GetLastError()));
  }
//+------------------------------------------------------------------+
