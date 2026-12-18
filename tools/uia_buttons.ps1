Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
$p = Get-Process terminal64 -ErrorAction SilentlyContinue | Select-Object -First 1
if ($p -eq $null) { Write-Output "no terminal"; exit }
$root = [System.Windows.Automation.AutomationElement]::FromHandle($p.MainWindowHandle)
$all = $root.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)
Write-Output ("count=" + $all.Count)
foreach ($e in $all) {
  $n = $e.Current.Name
  $ct = $e.Current.ControlType.ProgrammaticName
  $r = $e.Current.BoundingRectangle
  if ($n -ne "" -and $n -ne $null) {
    Write-Output ("{0} | {1} | {2},{3},{4},{5}" -f $ct, $n, [int]$r.X, [int]$r.Y, [int]$r.Width, [int]$r.Height)
  }
}
