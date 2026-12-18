Add-Type -AssemblyName System.Speech
$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$synth.SelectVoice('Microsoft David Desktop')
$synth.Rate = 0
$base = 'D:\RiskManagedGrid_v2\assets\video'
$lines = @{
  'v1' = 'This is a risk managed grid expert advisor for MetaTrader 5. It is built around drawdown control first, and growth second.'
  'v2' = 'The dashboard shows equity, peak, drawdown against the cap, daily loss, margin, exposure, spread, session and trading status. Both controls use a confirmation step.'
  'v3' = 'The risk engine is the core. Five percent peak drawdown, two percent daily loss, a two hundred percent margin floor, spread and session filters, and hard position caps. On a breach it closes all positions, verifies the result, and locks.'
  'v4' = 'On eighty three days of real euro dollar data, the independent replay finished at minus three point nine percent, with maximum drawdown capped at four point nine five percent. That is measured performance, not a forecast, and it is not the MetaTrader tester.'
  'v5' = 'You receive the source, the compiled EA, three presets, full documentation and seven days of bug fix support. Load a preset on your broker account and review it on demo before going live.'
}
foreach ($k in $lines.Keys) {
  $synth.SetOutputToWaveFile("$base\$k.wav")
  $synth.Speak($lines[$k])
  $synth.SetOutputToNull()
}
Write-Output 'tts done'
