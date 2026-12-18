#property strict
void OnStart()
  {
   int f = FileOpen("spec_probe.txt", FILE_WRITE | FILE_TXT | FILE_ANSI);
   SymbolSelect("XAUUSD", true);
   SymbolSelect("EURUSD", true);
   string s[] = {"XAUUSD","EURUSD"};
   for(int i=0;i<2;i++)
     {
      string y=s[i];
      FileWrite(f, y);
      FileWrite(f, StringFormat("digits=%d point=%.6f spread=%d contract=%.1f minlot=%.3f step=%.3f maxlot=%.1f",
        (int)SymbolInfoInteger(y,SYMBOL_DIGITS), SymbolInfoDouble(y,SYMBOL_POINT), (int)SymbolInfoInteger(y,SYMBOL_SPREAD),
        SymbolInfoDouble(y,SYMBOL_TRADE_CONTRACT_SIZE), SymbolInfoDouble(y,SYMBOL_VOLUME_MIN),
        SymbolInfoDouble(y,SYMBOL_VOLUME_STEP), SymbolInfoDouble(y,SYMBOL_VOLUME_MAX)));
      FileWrite(f, StringFormat("tickval=%.5f tickval_profit=%.5f swapL=%.3f swapS=%.3f swapmode=%d swap3=%d stops=%d freeze=%d",
        SymbolInfoDouble(y,SYMBOL_TRADE_TICK_VALUE), SymbolInfoDouble(y,SYMBOL_TRADE_TICK_VALUE_PROFIT),
        SymbolInfoDouble(y,SYMBOL_SWAP_LONG), SymbolInfoDouble(y,SYMBOL_SWAP_SHORT),
        (int)SymbolInfoInteger(y,SYMBOL_SWAP_MODE), (int)SymbolInfoInteger(y,SYMBOL_SWAP_ROLLOVER3DAYS),
        (int)SymbolInfoInteger(y,SYMBOL_TRADE_STOPS_LEVEL), (int)SymbolInfoInteger(y,SYMBOL_TRADE_FREEZE_LEVEL)));
      MqlRates r[];
      int n=CopyRates(y,PERIOD_D1,D'2019.01.01',D'2027.01.01',r);
      FileWrite(f, StringFormat("D1 n=%d first=%s last=%s", n, n>0?TimeToString(r[0].time,TIME_DATE):"na", n>0?TimeToString(r[n-1].time,TIME_DATE):"na"));
     }
   FileClose(f);
   TerminalClose(0);
  }
