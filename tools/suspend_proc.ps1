param([int]$ProcId,[string]$Action)
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class ProcCtl {
  [DllImport("ntdll.dll")] public static extern int NtSuspendProcess(IntPtr h);
  [DllImport("ntdll.dll")] public static extern int NtResumeProcess(IntPtr h);
}
"@
$p = Get-Process -Id $ProcId -ErrorAction Stop
if($Action -eq "suspend"){ [ProcCtl]::NtSuspendProcess($p.Handle) | Out-Null; "suspended" }
else { [ProcCtl]::NtResumeProcess($p.Handle) | Out-Null; "resumed" }
