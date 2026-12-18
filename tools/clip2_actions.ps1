$ErrorActionPreference = 'Continue'
$tools = 'D:\RiskManagedGrid_v2\tools'
function K($keys) { powershell -ExecutionPolicy Bypass -File "$tools\sendkeys.ps1" -Keys $keys -WaitMs 1500 | Out-Null }
function U($name, $text = "") {
  if ($text -ne "") { powershell -ExecutionPolicy Bypass -File "$tools\uia_click.ps1" -Name $name -Text $text }
  else { powershell -ExecutionPolicy Bypass -File "$tools\uia_click.ps1" -Name $name }
}
K '^r'
Start-Sleep -Seconds 2
U 'Settings'
Start-Sleep -Milliseconds 700
U '2026.01.01' '2026.09.01'
U '2026.12.03' '2026.11.30'
Start-Sleep -Milliseconds 500
U 'Start'
Start-Sleep -Seconds 25
U 'Backtest'
Start-Sleep -Seconds 3
U 'Graph'
Start-Sleep -Seconds 4
Write-Output 'tester actions done'
