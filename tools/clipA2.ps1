Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGNatA {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
[RMGNatA]::SetProcessDPIAware() | Out-Null
function Bezier([int]$x0,[int]$y0,[int]$x1,[int]$y1,[int]$x2,[int]$y2,[int]$x3,[int]$y3,[int]$ms) {
  $steps = [Math]::Max(24, [int]($ms / 16))
  for ($i = 1; $i -le $steps; $i++) {
    $t = $i / $steps; $u = 1 - $t
    $x = $u*$u*$u*$x0 + 3*$u*$u*$t*$x1 + 3*$u*$t*$t*$x2 + $t*$t*$t*$x3
    $y = $u*$u*$u*$y0 + 3*$u*$u*$t*$y1 + 3*$u*$t*$t*$y2 + $t*$t*$t*$y3
    [RMGNatA]::SetCursorPos([int]$x, [int]$y) | Out-Null
    Start-Sleep -Milliseconds 16
  }
}
[RMGNatA]::SetCursorPos(1400, 800) | Out-Null
Start-Sleep -Milliseconds 500
Bezier 1400 800 1200 600 950 350 760 300 2200
Start-Sleep -Milliseconds 1000
Bezier 760 300 740 340 720 390 700 470 1600
Start-Sleep -Milliseconds 900
Bezier 700 470 720 540 760 600 850 640 1600
Start-Sleep -Milliseconds 900
Write-Output "clipA2 done"
