Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGSmB {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
[RMGSmB]::SetProcessDPIAware() | Out-Null
function Bezier([int]$x0,[int]$y0,[int]$x1,[int]$y1,[int]$x2,[int]$y2,[int]$x3,[int]$y3,[int]$ms) {
  $steps = [Math]::Max(20, [int]($ms / 16))
  for ($i = 1; $i -le $steps; $i++) {
    $t = $i / $steps; $u = 1 - $t
    $x = $u*$u*$u*$x0 + 3*$u*$u*$t*$x1 + 3*$u*$t*$t*$x2 + $t*$t*$t*$x3
    $y = $u*$u*$u*$y0 + 3*$u*$u*$t*$y1 + 3*$u*$t*$t*$y2 + $t*$t*$t*$y3
    [RMGSmB]::SetCursorPos([int]$x, [int]$y) | Out-Null
    Start-Sleep -Milliseconds 16
  }
}
function Click() {
  Start-Sleep -Milliseconds 120
  [RMGSmB]::mouse_event(2,0,0,0,0)
  [RMGSmB]::mouse_event(4,0,0,0,0)
}
# ---- Clip B: confirmation flow ----
[RMGSmB]::SetCursorPos(1200, 780) | Out-Null
Start-Sleep -Milliseconds 500
Bezier 1200 780 1000 700 700 600 460 515 1800
Click
Start-Sleep -Milliseconds 2200
Click
Start-Sleep -Milliseconds 2000
Bezier 460 515 520 500 600 505 660 515 900
Click
Start-Sleep -Milliseconds 2200
Click
Start-Sleep -Milliseconds 2600
Bezier 660 515 800 480 950 420 1100 380 1400
Write-Output "clipB done"
