#!/bin/bash
OUT="/d/RiskManagedGrid_v2/tests/frontier_spec.txt"
: > "$OUT"

# account label | deposit | scale
ACCTS=("50std|50|1" "50cent|5000|2" "200|200|1" "1000|1000|1" "10000|10000|1")

make_extra() {
  local preset="$1" scale="$2"
  case "$preset" in
    cons)
      echo "InpAccountScale=$scale;InpPreset=0;InpStepPoints=300;InpMaxLevelsPerSide=3;InpOneSideAtATime=true;InpFixedLot=0.01;InpLotMode=0;InpLotMultiplier=1.0;InpMaxLotMultiplier=1.0;InpMaxLotPerOrder=0.01;InpMaxTotalLots=0.03;InpBasketTPPoints=250;InpSlPointsPerTrade=500;InpMaxSpreadPoints=20;InpUseBreakEven=true;InpBreakEvenTrigger=150;InpUseTrendFilter=true;InpUseSessionFilter=false;InpMaxDrawdownPct=5.0;InpDailyLossPct=2.0"
      ;;
    bal)
      echo "InpAccountScale=$scale;InpPreset=1;InpStepPoints=200;InpMaxLevelsPerSide=5;InpOneSideAtATime=false;InpFixedLot=0.01;InpLotMode=0;InpMaxLotPerOrder=0.10;InpMaxTotalLots=0.50;InpBasketTPPoints=300;InpSlPointsPerTrade=600;InpMaxSpreadPoints=30;InpUseBreakEven=false;InpUseTrendFilter=false;InpUseSessionFilter=false;InpMaxDrawdownPct=5.0;InpDailyLossPct=2.0"
      ;;
    agg)
      echo "InpAccountScale=$scale;InpPreset=2;InpStepPoints=150;InpMaxLevelsPerSide=6;InpFixedLot=0.01;InpLotMode=2;InpLotMultiplier=1.5;InpMaxLotMultiplier=4.0;InpMaxLotPerOrder=0.10;InpMaxTotalLots=0.50;InpBasketTPPoints=250;InpSlPointsPerTrade=800;InpMaxSpreadPoints=40;InpUseSessionFilter=false;InpUseTrailing=true;InpTrailingStart=200;InpTrailingDistance=100;InpMaxDrawdownPct=5.0;InpDailyLossPct=2.0"
      ;;
    growth)
      echo "InpAccountScale=$scale;InpPreset=3;InpStepPoints=150;InpMaxLevelsPerSide=6;InpFixedLot=0.01;InpLotMode=4;InpRiskPerBasketPct=2.0;InpUseEquityScaling=true;InpEquityScaleStepPct=25;InpMaxLotPerOrder=0.20;InpMaxTotalLots=2.0;InpBasketTPPoints=250;InpSlPointsPerTrade=800;InpMaxSpreadPoints=40;InpUseSessionFilter=false;InpUseTrailing=true;InpTrailingStart=200;InpTrailingDistance=100;InpMaxDrawdownPct=12.0;InpDailyLossPct=4.0;InpGrowthProfileAck=true;InpProfitLockTriggerPct=20.0;InpRiskShareAfterLockPct=50.0"
      ;;
  esac
}

for a in "${ACCTS[@]}"; do
  IFS='|' read -r alabel dep scale <<< "$a"
  for pr in cons bal agg growth; do
    for pd in "20|2026.09.15|2026.10.05" "full|2026.09.14|2026.12.04"; do
      IFS='|' read -r plabel from to <<< "$pd"
      tag="F_${alabel}_${pr}_${plabel}"
      echo "${tag}|EURUSD_RMG|M5|${from}|${to}|${dep}|500|$(make_extra "$pr" "$scale")" >> "$OUT"
    done
  done
done
wc -l "$OUT"
head -3 "$OUT"
