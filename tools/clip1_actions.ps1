Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGLive {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
[RMGLive]::SetProcessDPIAware() | Out-Null
function Click([int]$x, [int]$y) {
  [RMGLive]::SetCursorPos($x, $y) | Out-Null
  Start-Sleep -Milliseconds 180
  [RMGLive]::mouse_event(2, 0, 0, 0, 0)
  [RMGLive]::mouse_event(4, 0, 0, 0, 0)
  Start-Sleep -Milliseconds 350
}
function Glide([int]$x1, [int]$y1, [int]$x2, [int]$y2) {
  for ($i = 0; $i -le 20; $i++) {
    $x = [int]($x1 + ($x2 - $x1) * $i / 20)
    $y = [int]($y1 + ($y2 - $y1) * $i / 20)
    [RMGLive]::SetCursorPos($x, $y) | Out-Null
    Start-Sleep -Milliseconds 40
  }
}
# start position
[RMGLive]::SetCursorPos(500, 450) | Out-Null
Start-Sleep -Milliseconds 500
Glide 500 450 480 250
Start-Sleep -Milliseconds 1200
Glide 480 250 700 330
Start-Sleep -Milliseconds 1200
Glide 700 330 660 500
Start-Sleep -Milliseconds 1200
# collapse / expand
Click 712 153
Start-Sleep -Milliseconds 1600
Click 712 153
Start-Sleep -Milliseconds 1600
# reset arm
Click 479 528
Start-Sleep -Milliseconds 2500
Click 1000 400
Start-Sleep -Milliseconds 1200
# close arm
Click 673 528
Start-Sleep -Milliseconds 2500
Click 1000 400
Start-Sleep -Milliseconds 1200
Write-Output "clip1 actions done"
