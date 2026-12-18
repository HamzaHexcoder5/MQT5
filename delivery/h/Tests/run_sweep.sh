#!/bin/bash
# Sequential portable-MT5 tester driver.
# Spec line format (pipe-delimited):
#   tag|symbol|period|from|to|deposit|leverage|extraInputs
# extraInputs: semicolon-separated Key=Value (may be empty).
set -u
SPEC="$1"
ROOT="/d/RiskManagedGrid_v2"
GEN="$ROOT/tests/gen"
CF="/c/Users/Hamza/AppData/Roaming/MetaQuotes/Terminal/Common/Files"
mkdir -p "$GEN"

portable_pids() {
  powershell -NoProfile -Command "(Get-Process terminal64 -ErrorAction SilentlyContinue | Where-Object { \$_.Path -like '*MT5H*' } | Select-Object -ExpandProperty Id) -join ','" 2>/dev/null | tr -d '\r'
}
kill_portable() {
  local ids; ids=$(portable_pids)
  [ -n "$ids" ] && powershell -NoProfile -Command "Stop-Process -Id ($ids -split ',') -Force -ErrorAction SilentlyContinue" 2>/dev/null
}

while IFS='|' read -r tag symbol period from to deposit lev extra; do
  [ -z "${tag:-}" ] && continue
  case "$tag" in \#*) continue;; esac
  ini_win="D:\\RiskManagedGrid_v2\\tests\\gen\\${tag}.ini"
  {
    echo "[Tester]"
    echo "Expert=RiskManagedGridEA"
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

  rm -f "$CF/RMG_H_SUM_$tag.csv" 2>/dev/null
  kill_portable >/dev/null 2>&1
  # Reset the tester's persisted input set so unspecified inputs = code defaults.
  rm -f "/d/MT5H/MQL5/Profiles/Tester/RiskManagedGridEA.set" 2>/dev/null
  sleep 1

  start=$(date +%s)
  powershell -NoProfile -Command "Start-Process -FilePath 'D:\MT5H\terminal64.exe' -ArgumentList '/portable','/config:$ini_win'" >/dev/null 2>&1
  sleep 2

  ok=0
  for w in $(seq 1 70); do
    if [ -f "$CF/RMG_H_SUM_$tag.csv" ]; then ok=1; break; fi
    sleep 1
  done
  sleep 1
  kill_portable >/dev/null 2>&1
  dur=$(( $(date +%s) - start ))
  if [ "$ok" = "1" ]; then echo "OK   $tag (${dur}s)"; else echo "FAIL $tag (${dur}s)"; fi
done < "$SPEC"
echo "SWEEP COMPLETE"
