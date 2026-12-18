param([int]$X, [int]$Y, [string]$Type = "")
Add-Type -AssemblyName Microsoft.VisualBasic
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGClick {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
[RMGClick]::SetProcessDPIAware() | Out-Null
$p = Get-Process terminal64 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($p -ne $null) { try { [Microsoft.VisualBasic.Interaction]::AppActivate($p.Id) | Out-Null } catch { } }
Start-Sleep -Milliseconds 500
[RMGClick]::SetCursorPos($X, $Y) | Out-Null
Start-Sleep -Milliseconds 200
[RMGClick]::mouse_event(2, 0, 0, 0, 0)
[RMGClick]::mouse_event(4, 0, 0, 0, 0)
Start-Sleep -Milliseconds 400
if ($Type -ne "") {
  $ws = New-Object -ComObject WScript.Shell
  $ws.SendKeys($Type)
}
Write-Output "clicked $X,$Y"
