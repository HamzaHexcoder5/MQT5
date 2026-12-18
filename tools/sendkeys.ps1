param([string]$Keys, [int]$WaitMs = 2000)
$p = Get-Process terminal64 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($p -ne $null) { try { [Microsoft.VisualBasic.Interaction]::AppActivate($p.Id) | Out-Null } catch { } }
Start-Sleep -Milliseconds 600
$ws = New-Object -ComObject WScript.Shell
$ws.SendKeys($Keys)
Start-Sleep -Milliseconds $WaitMs
Write-Output "sent $Keys"
