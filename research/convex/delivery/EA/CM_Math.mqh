//+------------------------------------------------------------------+
//| Convex trend EA - pure calculation helpers                       |
//+------------------------------------------------------------------+
double CM_DrawdownPct(const double peak, const double equity)
  {
   if(peak <= 0.0) return 0.0;
   double d = (peak - equity) / peak * 100.0;
   return (d < 0.0 ? 0.0 : d);
  }

double CM_LossPct(const double baseline, const double equity)
  {
   if(baseline <= 0.0) return 0.0;
   double l = (baseline - equity) / baseline * 100.0;
   return (l < 0.0 ? 0.0 : l);
  }

double CM_GainPct(const double baseline, const double equity)
  {
   if(baseline <= 0.0) return 0.0;
   double g = (equity - baseline) / baseline * 100.0;
   return (g < 0.0 ? 0.0 : g);
  }

int CM_DayKey(const datetime serverTime)
  {
   MqlDateTime p;
   TimeToStruct(serverTime, p);
   return p.year * 10000 + p.mon * 100 + p.day;
  }

bool CM_InSession(const int hour, const int startHour, const int endHour)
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

int CM_VolumeDigits(const double step)
  {
   int d = 0;
   double s = step;
   while(d < 8 && MathAbs(s - MathRound(s)) > 1e-7) { s *= 10.0; d++; }
   return d;
  }

double CM_FloorVolume(const double volume, const double vmin, const double vmax, const double vstep)
  {
   if(volume <= 0.0 || vstep <= 0.0 || vmax <= 0.0 || vmax < vmin) return 0.0;
   int digits = CM_VolumeDigits(vstep);
   double steps = MathFloor(volume / vstep + 1e-7);
   double v = steps * vstep;
   if(v > vmax) v = MathFloor(vmax / vstep + 1e-7) * vstep;
   v = NormalizeDouble(v, digits);
   if(v < vmin - 1e-9) return 0.0;
   return v;
  }

double CM_Clamp(const double v, const double lo, const double hi)
  {
   if(v < lo) return lo;
   if(v > hi) return hi;
   return v;
  }

double CM_VolFactor(const double atrPoints, const double targetATR, const double minF, const double maxF)
  {
   if(atrPoints <= 0.0 || targetATR <= 0.0) return 1.0;
   return CM_Clamp(targetATR / atrPoints, (minF > 0.0 ? minF : 0.1), (maxF > 0.0 ? maxF : 5.0));
  }

int CM_ParseRatchet(const string map, double &milestones[], double &mults[])
  {
   ArrayResize(milestones, 0);
   ArrayResize(mults, 0);
   int n = StringLen(map);
   if(n == 0) return 0;
   string parts[];
   int cnt = StringSplit(map, ',', parts);
   for(int i = 0; i < cnt; i++)
     {
      string p = parts[i];
      StringTrimLeft(p);
      StringTrimRight(p);
      if(StringLen(p) == 0) continue;
      string kv[];
      int k = StringSplit(p, ':', kv);
      if(k < 2) continue;
      double m = StringToDouble(kv[0]);
      double f = StringToDouble(kv[1]);
      if(m <= 0.0 || f <= 0.0) continue;
      int sz = ArraySize(milestones);
      ArrayResize(milestones, sz + 1);
      ArrayResize(mults, sz + 1);
      milestones[sz] = m;
      mults[sz] = f;
     }
   int count = ArraySize(milestones);
   for(int i = 1; i < count; i++)
     {
      double km = milestones[i], kf = mults[i];
      int j = i - 1;
      while(j >= 0 && milestones[j] > km)
        {
         milestones[j + 1] = milestones[j];
         mults[j + 1] = mults[j];
         j--;
        }
      milestones[j + 1] = km;
      mults[j + 1] = kf;
     }
   return count;
  }

double CM_RatchetMult(const double equity, const double &milestones[], const double &mults[], const int count)
  {
   int n = (int)MathMin(count, MathMin(ArraySize(milestones), ArraySize(mults)));
   double f = 1.0;
   for(int i = 0; i < n; i++)
      if(equity >= milestones[i]) f = mults[i];
   return f;
  }

double CM_RiskLots(const double equity, const double riskPct, const double stopPoints,
                   const double valuePerPointPerLot, const double vmin, const double vmax, const double vstep)
  {
   if(equity <= 0.0 || riskPct <= 0.0 || stopPoints <= 0.0 || valuePerPointPerLot <= 0.0)
      return 0.0;
   double raw = (equity * riskPct / 100.0) / (stopPoints * valuePerPointPerLot);
   return CM_FloorVolume(raw, vmin, vmax, vstep);
  }

double CM_RMultiple(const bool isBuy, const double entry, const double price, const double riskDist)
  {
   if(riskDist <= 0.0) return 0.0;
   return ((isBuy ? (price - entry) : (entry - price)) / riskDist);
  }

double CM_PartialVolume(const double totalVol, const double pct, const double vmin, const double vstep)
  {
   if(totalVol <= 0.0 || pct <= 0.0 || vstep <= 0.0) return 0.0;
   double raw = totalVol * CM_Clamp(pct, 0.0, 100.0) / 100.0;
   double v = CM_FloorVolume(raw, vmin, totalVol, vstep);
   if(v >= totalVol - 1e-9) return 0.0;
   return v;
  }

bool CM_DailyLock(const double dayBase, const double equity, const double lockPct)
  {
   if(lockPct <= 0.0 || dayBase <= 0.0) return false;
   return (equity >= dayBase * (1.0 + lockPct / 100.0));
  }

bool CM_MarginOK(const double equity, const double usedMargin, const double need, const double minPct)
  {
   if(need <= 0.0) return true;
   if(equity <= 0.0) return false;
   double projected = equity / (usedMargin + need) * 100.0;
   return (projected >= minPct);
  }

bool CM_RangeWidthOK(const double width, const double atrPoints, const double minATR, const double maxATR, const double point)
  {
   if(width <= 0.0 || atrPoints <= 0.0 || point <= 0.0) return false;
   double wPts = width / point;
   if(wPts < minATR * atrPoints) return false;
   if(maxATR > 0.0 && wPts > maxATR * atrPoints) return false;
   return true;
  }

bool CM_Breakout(const bool isBuy, const double price, const double level, const double buffer)
  {
   if(isBuy) return (price >= level + buffer);
   return (price <= level - buffer);
  }

double CM_TrailStop(const bool isBuy, const double extreme, const double atrPrice, const double mult)
  {
   if(atrPrice <= 0.0 || mult <= 0.0) return 0.0;
   return isBuy ? (extreme - atrPrice * mult) : (extreme + atrPrice * mult);
  }

bool CM_NewsWindow(const datetime now, const datetime eventTime, const int beforeSec, const int afterSec)
  {
   if(eventTime <= 0) return false;
   return (now >= eventTime - (datetime)beforeSec && now <= eventTime + (datetime)afterSec);
  }

bool CM_PyramidOK(const bool isBuy, const double entry, const double price, const double riskDist,
                  const int adds, const int maxAdds)
  {
   if(riskDist <= 0.0 || adds >= maxAdds) return false;
   double r = CM_RMultiple(isBuy, entry, price, riskDist);
   return (r >= 1.0 * (adds + 1));
  }

int CM_RiskStateCode(const double ddPct, const double dailyPct, const double marginLevel,
                     const int positions, const double maxDD, const double maxDaily, const double minMargin)
  {
   if(maxDD <= 0.0 || maxDaily <= 0.0) return 3;
   bool breach = (ddPct >= maxDD || dailyPct >= maxDaily ||
                 (positions > 0 && marginLevel > 0.0 && marginLevel <= minMargin));
   return (breach ? 3 : 0);
  }

double CM_ProjectedMarginLevel(const double equity, const double usedMargin, const double need)
  {
   if(equity <= 0.0) return 0.0;
   double total = usedMargin + need;
   if(total <= 0.0) return 1e9;
   return equity / total * 100.0;
  }
//+------------------------------------------------------------------+
