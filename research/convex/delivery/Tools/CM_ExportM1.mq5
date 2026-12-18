#property strict
int OnInit()
  {
   string sym = "XAUUSD";
   int f = FileOpen("XAU_M1.csv", FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(f == INVALID_HANDLE) { TerminalClose(1); return INIT_FAILED; }
   FileWriteString(f, "time,open,high,low,close,volume,spread\n");
   FileFlush(f);
   SymbolSelect(sym, true);
   Sleep(3000);
   int total = 0;
   for(int y = 2019; y <= 2026; y++)
     {
      for(int m = 1; m <= 12; m++)
        {
         datetime from = StringToTime(StringFormat("%04d.%02d.01", y, m));
         int ny = (m == 12 ? y + 1 : y);
         int nm = (m == 12 ? 1 : m + 1);
         datetime to = StringToTime(StringFormat("%04d.%02d.01", ny, nm)) - 60;
         MqlRates r[];
         int n = CopyRates(sym, PERIOD_M1, from, to, r);
         for(int i = 0; i < n; i++)
           {
            FileWriteString(f, StringFormat("%s,%.2f,%.2f,%.2f,%.2f,%d,%d\n",
                            TimeToString(r[i].time, TIME_DATE | TIME_MINUTES),
                            r[i].open, r[i].high, r[i].low, r[i].close,
                            (int)r[i].tick_volume, (int)r[i].spread));
            total++;
           }
         FileFlush(f);
        }
     }
   FileClose(f);
   int mk = FileOpen("XAU_M1_done.txt", FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(mk != INVALID_HANDLE) { FileWrite(mk, IntegerToString(total)); FileClose(mk); }
   TerminalClose(0);
   return INIT_SUCCEEDED;
  }
void OnTick() { }
