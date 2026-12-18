param([string]$Name, [switch]$Contains, [string]$Text = "")
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type -AssemblyName Microsoft.VisualBasic
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class RMGUC {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
}
"@
[RMGUC]::SetProcessDPIAware() | Out-Null
$p = Get-Process terminal64 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($p -eq $null) { Write-Output "no terminal"; exit }
try { [Microsoft.VisualBasic.Interaction]::AppActivate($p.Id) | Out-Null } catch { }
$root = [System.Windows.Automation.AutomationElement]::FromHandle($p.MainWindowHandle)
$all = $root.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)
$target = $null
foreach ($e in $all) {
  $n = $e.Current.Name
  if ($n -eq $null -or $n -eq "") { continue }
  if ($Contains) { if ($n.Contains($Name)) { $target = $e; break } }
  else { if ($n -eq $Name) { $target = $e; break } }
}
if ($target -eq $null) { Write-Output "not found: $Name"; exit 1 }
$r = $target.Current.BoundingRectangle
$cx = [int]($r.X + $r.Width / 2)
$cy = [int]($r.Y + $r.Height / 2)
[RMGUC]::SetCursorPos($cx, $cy) | Out-Null
Start-Sleep -Milliseconds 250
[RMGUC]::mouse_event(2, 0, 0, 0, 0)
[RMGUC]::mouse_event(4, 0, 0, 0, 0)
Start-Sleep -Milliseconds 350
if ($Text -ne "") {
  $ws = New-Object -ComObject WScript.Shell
  $ws.SendKeys('^a')
  Start-Sleep -Milliseconds 150
  $ws.SendKeys($Text)
  Start-Sleep -Milliseconds 200
  $ws.SendKeys('{ENTER}')
  Start-Sleep -Milliseconds 400
}
Write-Output ("clicked {0} at {1},{2}" -f $Name, $cx, $cy)
