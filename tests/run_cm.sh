#!/bin/bash
set -u
SPEC="$1"
ROOT="/d/RiskManagedGrid_v2"
GEN="$ROOT/tests/gen_cm"
CF="/c/Users/Hamza/AppData/Roaming/MetaQuotes/Terminal/Common/Files"
mkdir -p "$GEN"
while IFS='|' read -r tag symbol period from to deposit lev extra; do
  [ -z "${tag:-}" ] && continue
  case "$tag" in \#*) continue;; esac
  ini_win="D:\RiskManagedGrid_v2\tests\gen_cm\${tag}.ini"
  {
    echo "[Tester]"
    echo "Expert=ConvexTrendEA"
    echo "Symbol=$symbol"
    echo "Period=$period"
    echo "Model=1"
    echo "Optimization=0"
    echo "FromDate=$from"
    echo "ToDate=$to"
    echo "Deposit=$deposit"
    echo "Currency=USD"
    echo "Leverage=1:$lev"
    echo "ExecutionMode=0"
    echo "ShutdownTerminal=1"
    echo "[TesterInputs]"
    echo "InpReportTag=$tag"
    echo "InpShowPanel=false"
    if [ -n "${extra:-}" ]; then echo "$extra" | tr ';' '\n'; fi
  } > "$GEN/$tag.ini"
  rm -f "$CF/CM_DONE_$tag.txt" "$CF/CM_TRADES_$tag.csv" "$CF/CM_DAILY_$tag.csv"
  rm -f "/d/MT5H/MQL5/Profiles/Tester/ConvexTrendEA.set"
  powershell -NoProfile -Command "Get-Process metatester64,terminal64 -ErrorAction SilentlyContinue | Where-Object { \$_.Path -like '*MT5H*' } | Stop-Process -Force" >/dev/null 2>&1
  sleep 1
  start=$(date +%s)
  powershell -NoProfile -Command "Start-Process -FilePath 'D:\MT5H\terminal64.exe' -ArgumentList '/portable','/config:$ini_win'" >/dev/null 2>&1
  ok=0
  for w in $(seq 1 600); do
    if [ -f "$CF/CM_DONE_$tag.txt" ]; then ok=1; break; fi
    sleep 1
  done
  sleep 1
  powershell -NoProfile -Command "Get-Process metatester64,terminal64 -ErrorAction SilentlyContinue | Where-Object { \$_.Path -like '*MT5H*' } | Stop-Process -Force" >/dev/null 2>&1
  dur=$(( $(date +%s) - start ))
  if [ "$ok" = "1" ]; then echo "OK   $tag (${dur}s)"; else echo "FAIL $tag (${dur}s)"; fi
done < "$SPEC"
echo "SWEEP COMPLETE"
