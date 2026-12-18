//+------------------------------------------------------------------+
//| Pure calculation helpers for the Risk-Managed Grid EA            |
//| No terminal/account calls. Deterministic and unit-testable.      |
//+------------------------------------------------------------------+
double RMG_DrawdownPct(const double peak, const double equity)
  {
   if(peak <= 0.0)
      return 0.0;
   double d = (peak - equity) / peak * 100.0;
   return (d < 0.0 ? 0.0 : d);
  }

double RMG_LossPct(const double baseline, const double equity)
  {
   if(baseline <= 0.0)
      return 0.0;
   double l = (baseline - equity) / baseline * 100.0;
   return (l < 0.0 ? 0.0 : l);
  }

int RMG_DayKey(const datetime serverTime)
  {
   MqlDateTime p;
   TimeToStruct(serverTime, p);
   return p.year * 10000 + p.mon * 100 + p.day;
  }

bool RMG_InSession(const int hour, const int startHour, const int endHour)
  {
   int s = startHour, e = endHour;
   if(s < 0) s = 0;
   if(s > 23) s = 23;
   if(e < 0) e = 0;
   if(e > 24) e = 24;
   if(s == e) return true;
   if(s < e) return (hour >= s && hour < e);
   return (hour >= s || hour < e);
  }

int RMG_VolumeDigits(const double step)
  {
   int d = 0;
   double s = step;
   while(d < 8 && MathAbs(s - MathRound(s)) > 1e-7) { s *= 10.0; d++; }
   return d;
  }

double RMG_FloorVolume(const double volume, const double vmin, const double vmax, const double vstep)
  {
   if(volume <= 0.0 || vstep <= 0.0 || vmax <= 0.0 || vmax < vmin)
      return 0.0;
   int digits = RMG_VolumeDigits(vstep);
   double steps = MathFloor(volume / vstep + 1e-7);
   double v = steps * vstep;
   if(v > vmax)
      v = MathFloor(vmax / vstep + 1e-7) * vstep;
   v = NormalizeDouble(v, digits);
   if(v < vmin - 1e-9)
      return 0.0;
   return v;
  }

double RMG_BasketAverage(const double &prices[], const double &volumes[], const int count)
  {
   int n = (int)MathMin(count, MathMin(ArraySize(prices), ArraySize(volumes)));
   double pv = 0.0, v = 0.0;
   for(int i = 0; i < n; i++) { pv += prices[i] * volumes[i]; v += volumes[i]; }
   if(v <= 0.0) return 0.0;
   return pv / v;
  }

double RMG_ProfitPoints(const bool isBuy, const double avg, const double price, const double point)
  {
   if(point <= 0.0) return 0.0;
   return (isBuy ? (price - avg) : (avg - price)) / point;
  }

double RMG_CappedLot(const double baseLot, const int levelIndex, const double mult, const double maxMult)
  {
   if(baseLot <= 0.0) return 0.0;
   if(mult <= 1.0 || levelIndex <= 1) return baseLot;
   double f = MathPow(mult, (double)(levelIndex - 1));
   if(maxMult > 0.0 && f > maxMult) f = maxMult;
   return baseLot * f;
  }

double RMG_GridNextLevel(const double lastPrice, const double stepPoints, const double point, const bool isBuy)
  {
   double d = stepPoints * point;
   if(d <= 0.0) return lastPrice;
   return isBuy ? (lastPrice - d) : (lastPrice + d);
  }

bool RMG_StopDistanceValid(const double entry, const double stop, const long stopsPoints, const double point, const bool isBuy)
  {
   if(point <= 0.0) return false;
   double d = isBuy ? (entry - stop) : (stop - entry);
   if(d <= 0.0) return false;
   double minD = (double)(stopsPoints > 0 ? stopsPoints : 0) * point;
   return (d >= minD - point * 1e-4);
  }

bool RMG_DistanceValid(const double price, const double level, const long stopsPoints, const double point)
  {
   if(point <= 0.0) return false;
   double d = MathAbs(level - price);
   double minD = (double)(stopsPoints > 0 ? stopsPoints : 0) * point;
   return (d >= minD - point * 1e-4);
  }

double RMG_LotForRisk(const double balance, const double riskPct, const double stopPoints,
                      const double valuePerPointPerLot, const double vmin, const double vmax, const double vstep)
  {
   if(balance <= 0.0 || riskPct <= 0.0 || stopPoints <= 0.0 || valuePerPointPerLot <= 0.0)
      return 0.0;
   double raw = (balance * riskPct / 100.0) / (stopPoints * valuePerPointPerLot);
   return RMG_FloorVolume(raw, vmin, vmax, vstep);
  }

bool RMG_SpreadAllowed(const long spreadPoints, const int limitPoints)
  {
   if(limitPoints <= 0) return true;
   return (spreadPoints <= (long)limitPoints);
  }

bool RMG_MarginBreached(const double marginLevel, const double minLevelPct, const int positions)
  {
   if(positions <= 0 || marginLevel <= 0.0) return false;
   return (marginLevel <= minLevelPct);
  }

double RMG_NormalizePrice(const double price, const int digits)
  {
   return NormalizeDouble(price, digits);
  }

//+------------------------------------------------------------------+
//| Work Package H helpers                                           |
//+------------------------------------------------------------------+

// Worst-case money loss (account currency) for a fully filled one-sided grid
// when price travels (levels-1)*stepPoints to fill every level and then a
// further slPoints to the protective stop.  levels are ordered first->last.
double RMG_BasketWorstMoney(const double valuePerPointPerLot, const double &lots[],
                            const int levels, const int stepPoints, const int slPoints)
  {
   if(valuePerPointPerLot <= 0.0 || levels <= 0 || stepPoints < 0 || slPoints < 0)
      return 0.0;
   int n = (int)MathMin(levels, ArraySize(lots));
   if(n <= 0) return 0.0;
   int total = (levels - 1) * stepPoints + slPoints;
   double units = 0.0;      // sum of lots * adverse-points
   for(int k = 0; k < n; k++)
     {
      int adv = total - k * stepPoints;
      if(adv > 0) units += lots[k] * (double)adv;
     }
   return units * valuePerPointPerLot;
  }

// Worst-case points per 1.0 lot with every level at 1.0 lot (for basket-risk sizing).
double RMG_WorstPointsPerLot(const int levels, const int stepPoints, const int slPoints)
  {
   if(levels <= 0 || stepPoints < 0 || slPoints < 0) return 0.0;
   int total = (levels - 1) * stepPoints + slPoints;
   double sum = 0.0;
   for(int k = 0; k < levels; k++)
     {
      int adv = total - k * stepPoints;
      if(adv > 0) sum += (double)adv;
     }
   return sum;
  }

// Largest number of levels (<= maxConfigured) whose worst case fits the cap.
int RMG_MaxSafeLevels(const double valuePerPointPerLot, const double baseLot,
                      const int stepPoints, const int slPoints,
                      const double equity, const double capPct, const int maxConfigured)
  {
   if(equity <= 0.0 || capPct <= 0.0 || baseLot <= 0.0) return 0;
   double lots[64];
   int hi = (int)MathMin(maxConfigured, 64);
   for(int i = 0; i < hi; i++) lots[i] = baseLot;
   for(int n = hi; n >= 1; n--)
     {
      double wc = RMG_BasketWorstMoney(valuePerPointPerLot, lots, n, stepPoints, slPoints);
      if(wc / equity * 100.0 <= capPct + 1e-9) return n;
     }
   return 0;
  }

// Minimum equity so that an `levels`-tall grid at baseLot stays inside capPct.
double RMG_MinBalanceForLevels(const double valuePerPointPerLot, const double baseLot,
                               const int stepPoints, const int slPoints,
                               const int levels, const double capPct)
  {
   if(valuePerPointPerLot <= 0.0 || baseLot <= 0.0 || levels <= 0 || capPct <= 0.0)
      return 0.0;
   double lots[64];
   int n = (int)MathMin(levels, 64);
   for(int i = 0; i < n; i++) lots[i] = baseLot;
   double wc = RMG_BasketWorstMoney(valuePerPointPerLot, lots, n, stepPoints, slPoints);
   return wc * 100.0 / capPct;
  }

// Compounding lot: +1 progression step each time equity grows by stepPct% from start,
// limited by maxLot.  Returns a floored, valid volume.
double RMG_EquityScaledLot(const double baseLot, const double equity, const double startEquity,
                           const double stepPct, const double maxLot,
                           const double vmin, const double vstep)
  {
   if(baseLot <= 0.0 || vstep <= 0.0) return 0.0;
   double lot = baseLot;
   if(equity > 0.0 && startEquity > 0.0 && stepPct > 0.0)
     {
      double ratio = equity / startEquity;
      if(ratio > 1.0)
        {
         int steps = (int)MathFloor((ratio - 1.0) * 100.0 / stepPct);
         if(steps > 0) lot = baseLot * MathPow(1.0 + stepPct / 100.0, (double)steps);
        }
     }
   if(maxLot > 0.0 && lot > maxLot) lot = maxLot;
   return RMG_FloorVolume(lot, vmin, (maxLot > 0.0 ? maxLot : 1e9), vstep);
  }

// Lot that keeps the fully-filled basket's worst case at riskPct% of equity.
double RMG_LotForBasketRisk(const double equity, const double riskPct, const double worstPointsPerLot,
                            const double valuePerPointPerLot, const double vmin,
                            const double vmax, const double vstep)
  {
   if(equity <= 0.0 || riskPct <= 0.0 || worstPointsPerLot <= 0.0 || valuePerPointPerLot <= 0.0)
      return 0.0;
   double allowed = equity * riskPct / 100.0;
   double perLot = worstPointsPerLot * valuePerPointPerLot;
   if(perLot <= 0.0) return 0.0;
   double raw = allowed / perLot;
   return RMG_FloorVolume(raw, vmin, vmax, vstep);
  }

// Divide account-currency money by the display scale to show "real units".
double RMG_DisplayMoney(const double value, const double scale)
  {
   if(scale <= 0.0) return value;
   return value / scale;
  }
//+------------------------------------------------------------------+
