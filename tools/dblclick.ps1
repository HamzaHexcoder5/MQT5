param([int]$X, [int]$Y)
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGDbl2 {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
[RMGDbl2]::SetProcessDPIAware() | Out-Null
[RMGDbl2]::SetCursorPos($X, $Y) | Out-Null
Start-Sleep -Milliseconds 200
[RMGDbl2]::mouse_event(2, 0, 0, 0, 0)
[RMGDbl2]::mouse_event(4, 0, 0, 0, 0)
Start-Sleep -Milliseconds 120
[RMGDbl2]::mouse_event(2, 0, 0, 0, 0)
[RMGDbl2]::mouse_event(4, 0, 0, 0, 0)
Write-Output "dbl $X,$Y"
