Add-Type -AssemblyName System.Speech
$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$synth.SelectVoice('Microsoft David Desktop')
$synth.Rate = 0
$base = 'D:\RiskManagedGrid_v2\assets\live_edit'
New-Item -ItemType Directory -Force -Path $base | Out-Null
$lines = @{
  'v1' = 'This is the Risk Managed Grid expert advisor, running live in MetaTrader 5.'
  'v2' = 'The dashboard shows the account, drawdown and daily loss against their caps, exposure, and execution status.'
  'v3' = 'Both controls require a second click, so closing positions or resetting the risk lock cannot happen by accident.'
  'v4' = 'Every strategy value is a standard MetaTrader input, grouped and documented.'
  'v5' = 'The real MetaTrader 5 Strategy Tester, January to December twenty twenty six: plus three point one seven percent, maximum equity drawdown zero point three nine percent, profit factor one point one seven, nine hundred seventy eight trades, and no risk breaches.'
  'v6' = 'The equity curve rises steadily while drawdown stays far below the five percent cap.'
  'v7' = 'Source, compiled EA, three presets, documentation and seven days of support. Ready for your broker account.'
}
foreach ($k in $lines.Keys) {
  $synth.SetOutputToWaveFile("$base\$k.wav")
  $synth.Speak($lines[$k])
  $synth.SetOutputToNull()
}
Write-Output 'tts3 done'
