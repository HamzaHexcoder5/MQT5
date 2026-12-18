Add-Type -AssemblyName System.Speech
$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$synth.SelectVoice('Microsoft David Desktop')
$synth.Rate = 0
$base = 'D:\RiskManagedGrid_v2\assets\video2'
$lines = @{
  'v1' = 'This is a risk managed grid expert advisor for MetaTrader 5. It is built around drawdown control first, and growth second.'
  'v2' = 'The dashboard shows equity, peak, drawdown against the five percent cap, daily loss, margin, exposure, spread and session. Both controls require a second click to confirm.'
  'v3' = 'Every entry and every grid level passes one risk engine: five percent peak drawdown, two percent daily loss, a two hundred percent margin floor, spread and session filters, and hard lot caps. On a breach it closes everything, verifies the close, and locks.'
  'v4' = 'Here is the real MetaTrader 5 Strategy Tester, January to December twenty twenty six. Net profit three hundred sixteen dollars on ten thousand, profit factor one point one seven, nine hundred seventy eight trades, and maximum equity drawdown of zero point three nine percent. No risk breach fired.'
  'v5' = 'The equity curve rises steadily while drawdown stays flat, far below the five percent cap. These are measured results from the tester, not a forecast.'
  'v6' = 'You receive the source, the compiled EA, three presets, full documentation and seven days of support. Load a preset, review it on demo, then go live when you are satisfied.'
}
foreach ($k in $lines.Keys) {
  $synth.SetOutputToWaveFile("$base\$k.wav")
  $synth.Speak($lines[$k])
  $synth.SetOutputToNull()
}
Write-Output 'tts2 done'
