#!/bin/bash
# Generators for the non-frontier sweeps.
D="/d/RiskManagedGrid_v2/tests"

# ---------- risk ladder (for return tiers) ----------
L="$D/ladder_spec.txt"; : > "$L"
for acct in "10000|10000|1" "50cent|5000|2"; do
  IFS='|' read -r al dep sc <<< "$acct"
  for cap in 5 10 15 20 30 50; do
    risk=$(python -c "print(round($cap*0.4,1))")
    daily=$(python -c "print(round($cap*0.4,1))")
    ack=$([ "$cap" -gt 5 ] && echo true || echo false)
    tag="LAD_${al}_c${cap}_20"
    echo "${tag}|EURUSD_RMG|M5|2026.09.15|2026.10.05|${dep}|500|InpAccountScale=${sc};InpPreset=3;InpStepPoints=150;InpMaxLevelsPerSide=6;InpFixedLot=0.01;InpLotMode=4;InpRiskPerBasketPct=${risk};InpUseEquityScaling=true;InpEquityScaleStepPct=25;InpMaxLotPerOrder=1.0;InpMaxTotalLots=10.0;InpBasketTPPoints=250;InpSlPointsPerTrade=800;InpMaxSpreadPoints=40;InpUseSessionFilter=false;InpUseTrailing=true;InpTrailingStart=200;InpTrailingDistance=100;InpMaxDrawdownPct=${cap}.0;InpDailyLossPct=${daily};InpGrowthProfileAck=${ack};InpProfitLockTriggerPct=20.0;InpRiskShareAfterLockPct=50.0" >> "$L"
  done
done

# ---------- entry-quality filters ----------
F="$D/filters_spec.txt"; : > "$F"
BASE="InpAccountScale=1;InpPreset=1;InpStepPoints=200;InpMaxLevelsPerSide=5;InpFixedLot=0.01;InpLotMode=0;InpMaxLotPerOrder=0.10;InpMaxTotalLots=0.50;InpBasketTPPoints=300;InpSlPointsPerTrade=600;InpMaxSpreadPoints=30;InpUseSessionFilter=false;InpMaxDrawdownPct=5.0;InpDailyLossPct=2.0"
declare -A VAR
VAR[base]=""
VAR[pull]=";InpUsePullbackEntry=true;InpPullbackMAPeriod=20"
VAR[vol]=";InpUseVolRegime=true;InpMinATRPoints=0;InpMaxATRPoints=180"
VAR[s2a]=";InpUseSpreadATRRatio=true;InpMaxSpreadATRRatio=0.15"
VAR[combo]=";InpUsePullbackEntry=true;InpPullbackMAPeriod=20;InpUseVolRegime=true;InpMaxATRPoints=180;InpUseSpreadATRRatio=true;InpMaxSpreadATRRatio=0.15"
for name in base pull vol s2a combo; do
  for w in "IS|2026.09.15|2026.10.05" "OOS|2026.11.01|2026.11.30"; do
    IFS='|' read -r wl from to <<< "$w"
    tag="FLT_${name}_${wl}"
    echo "${tag}|EURUSD_RMG|M5|${from}|${to}|1000|500|${BASE}${VAR[$name]}" >> "$F"
  done
done

# ---------- walk-forward TP/step/levels ----------
W="$D/wf_spec.txt"; : > "$W"
i=0
while read -r step tp lvl; do
  [ -z "$step" ] && continue
  i=$((i+1))
  for w in "IS|2026.09.15|2026.10.05" "OOS|2026.11.01|2026.11.30"; do
    IFS='|' read -r wl from to <<< "$w"
    tag="WF_${i}_${wl}"
    echo "${tag}|EURUSD_RMG|M5|${from}|${to}|1000|500|InpAccountScale=1;InpPreset=4;InpStepPoints=${step};InpMaxLevelsPerSide=${lvl};InpFixedLot=0.01;InpLotMode=0;InpMaxLotPerOrder=0.10;InpMaxTotalLots=0.50;InpBasketTPPoints=${tp};InpSlPointsPerTrade=600;InpMaxSpreadPoints=30;InpUseSessionFilter=false;InpMaxDrawdownPct=5.0;InpDailyLossPct=2.0" >> "$W"
  done
done <<'EOF'
150 300 4
200 300 5
300 250 3
150 200 6
250 350 4
200 400 5
EOF

# ---------- forced breach on final binary ----------
B="$D/breach_spec.txt"; : > "$B"
echo "BR_FORCE|EURUSD_RMG|M5|2026.09.15|2026.10.31|1000|500|InpAccountScale=1;InpPreset=1;InpStepPoints=200;InpMaxLevelsPerSide=5;InpFixedLot=0.01;InpLotMode=0;InpMaxLotPerOrder=0.10;InpMaxTotalLots=0.50;InpBasketTPPoints=300;InpSlPointsPerTrade=600;InpMaxSpreadPoints=30;InpUseSessionFilter=false;InpMaxDrawdownPct=0.5;InpDailyLossPct=0.5;InpHardCloseOnBreach=true;InpRiskLockMode=0" >> "$B"

for f in "$L" "$F" "$W" "$B"; do echo "$(wc -l < "$f") lines -> $f"; done
