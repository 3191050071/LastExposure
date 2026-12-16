# Local raw mono takes from Windows Speech. No recordings or network needed.
param([string]$Pattern='*')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Speech
$path = Join-Path $PSScriptRoot '../scripts/film37/lines.gd'
$data = ((Get-Content -LiteralPath $path -Encoding UTF8 -Raw) -split 'const LINES=',2)[-1] | ConvertFrom-Json
$dir = Join-Path $PSScriptRoot 'raw'
[void][IO.Directory]::CreateDirectory($dir)
$record = New-Object System.Speech.Synthesis.SpeechSynthesizer
try {
    foreach ($row in $data.PSObject.Properties) {
        if ($row.Name -notlike $Pattern) {continue}
        $dest=Join-Path $dir ("r37_"+$row.Name+".wav")
        $parts=$row.Value
        $voice = switch ($parts[2]) {
            'dad' {'Kangkang'}
            'self' {'Yaoyao'}
            'little' {'Yaoyao'}
            'hospital' {'Yaoyao'}
            default {'Huihui'}
        }
        $record.SelectVoice("Microsoft "+$voice)
        $record.Rate=[int]$parts[3]
        $record.Volume=94
        $record.SetOutputToWaveFile($dest)
        $record.Speak([string]$parts[1])
        $record.SetOutputToNull()
    }
} finally {$record.Dispose()}
