Add-Type -AssemblyName Microsoft.VisualBasic
Add-Type -AssemblyName System.Windows.Forms
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGUI {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
$p = Get-Process terminal64 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($p -eq $null) { Write-Output "no terminal"; exit }
try { [Microsoft.VisualBasic.Interaction]::AppActivate($p.Id) | Out-Null } catch { }
Start-Sleep -Milliseconds 800
$ws = New-Object -ComObject WScript.Shell
$OFFSET = 246
function Click([int]$x, [int]$y) {
  [RMGUI]::SetCursorPos($x, [Math]::Max(1, $y - $OFFSET)) | Out-Null
  Start-Sleep -Milliseconds 180
  [RMGUI]::mouse_event(2, 0, 0, 0, 0)
  [RMGUI]::mouse_event(4, 0, 0, 0, 0)
  Start-Sleep -Milliseconds 350
}
# Symbol combo
Click 475 398
Start-Sleep -Milliseconds 400
$ws.SendKeys('EURUSD')
Start-Sleep -Milliseconds 600
$ws.SendKeys('{ENTER}')
Start-Sleep -Milliseconds 600
# From date
Click 600 438
Start-Sleep -Milliseconds 250
$ws.SendKeys('^a')
$ws.SendKeys('2026.09.01')
$ws.SendKeys('{ENTER}')
Start-Sleep -Milliseconds 500
# To date
Click 830 438
Start-Sleep -Milliseconds 250
$ws.SendKeys('^a')
$ws.SendKeys('2026.10.31')
$ws.SendKeys('{ENTER}')
Start-Sleep -Milliseconds 700
Write-Output "setup sent"
