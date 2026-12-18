Add-Type -AssemblyName Microsoft.VisualBasic
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public class RMGAct2 {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, int extra);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
}
"@
$p = Get-Process terminal64 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($p -eq $null) { Write-Output "no terminal"; exit }
[RMGAct2]::ShowWindow($p.MainWindowHandle, 9) | Out-Null
Start-Sleep -Milliseconds 300
[RMGAct2]::keybd_event(0x12, 0, 0, 0)
[RMGAct2]::keybd_event(0x12, 0, 2, 0)
[RMGAct2]::BringWindowToTop($p.MainWindowHandle) | Out-Null
[RMGAct2]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
try { [Microsoft.VisualBasic.Interaction]::AppActivate($p.Id) | Out-Null } catch { }
Start-Sleep -Milliseconds 800
$h = [RMGAct2]::GetForegroundWindow()
$sb = New-Object System.Text.StringBuilder 512
[RMGAct2]::GetWindowText($h, $sb, 512) | Out-Null
Write-Output ("foreground: " + $sb.ToString())
