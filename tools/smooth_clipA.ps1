Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGSm {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
[RMGSm]::SetProcessDPIAware() | Out-Null
function Bezier([int]$x0,[int]$y0,[int]$x1,[int]$y1,[int]$x2,[int]$y2,[int]$x3,[int]$y3,[int]$ms) {
  $steps = [Math]::Max(20, [int]($ms / 16))
  for ($i = 1; $i -le $steps; $i++) {
    $t = $i / $steps
    $u = 1 - $t
    $x = $u*$u*$u*$x0 + 3*$u*$u*$t*$x1 + 3*$u*$t*$t*$x2 + $t*$t*$t*$x3
    $y = $u*$u*$u*$y0 + 3*$u*$u*$t*$y1 + 3*$u*$t*$t*$y2 + $t*$t*$t*$y3
    [RMGSm]::SetCursorPos([int]$x, [int]$y) | Out-Null
    Start-Sleep -Milliseconds 16
  }
}
function Click() {
  Start-Sleep -Milliseconds 120
  [RMGSm]::mouse_event(2,0,0,0,0)
  [RMGSm]::mouse_event(4,0,0,0,0)
}
# ---- Clip A: dashboard, collapse/expand, natural movement ----
[RMGSm]::SetCursorPos(1500, 820) | Out-Null
Start-Sleep -Milliseconds 600
Bezier 1500 820 1350 400 1050 260 850 300 2200
Start-Sleep -Milliseconds 900
Bezier 850 300 780 330 720 380 700 430 1200
Start-Sleep -Milliseconds 800
Bezier 700 430 690 300 680 200 712 153 1500
Click
Start-Sleep -Milliseconds 2800
Bezier 712 153 730 180 750 220 712 153 900
Click
Start-Sleep -Milliseconds 2600
Bezier 712 153 850 250 950 400 1050 600 1400
Write-Output "clipA done"
