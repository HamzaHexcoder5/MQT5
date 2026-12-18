Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGNat {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
[RMGNat]::SetProcessDPIAware() | Out-Null
function Bezier([int]$x0,[int]$y0,[int]$x1,[int]$y1,[int]$x2,[int]$y2,[int]$x3,[int]$y3,[int]$ms) {
  $steps = [Math]::Max(24, [int]($ms / 16))
  for ($i = 1; $i -le $steps; $i++) {
    $t = $i / $steps; $u = 1 - $t
    $x = $u*$u*$u*$x0 + 3*$u*$u*$t*$x1 + 3*$u*$t*$t*$x2 + $t*$t*$t*$x3
    $y = $u*$u*$u*$y0 + 3*$u*$u*$t*$y1 + 3*$u*$t*$t*$y2 + $t*$t*$t*$y3
    [RMGNat]::SetCursorPos([int]$x, [int]$y) | Out-Null
    Start-Sleep -Milliseconds 16
  }
}
function Click() {
  Start-Sleep -Milliseconds 140
  [RMGNat]::mouse_event(2,0,0,0,0)
  [RMGNat]::mouse_event(4,0,0,0,0)
}
[RMGNat]::SetCursorPos(1250, 760) | Out-Null
Start-Sleep -Milliseconds 600
Bezier 1250 760 1050 700 850 620 673 528 1700
Click
Start-Sleep -Milliseconds 2400
Bezier 673 528 620 540 550 540 479 528 900
Click
Start-Sleep -Milliseconds 2400
Click
Start-Sleep -Milliseconds 2200
Bezier 479 528 650 480 850 420 1080 360 1500
Write-Output "clipB2 done"
