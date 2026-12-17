param([switch]$Extended,[switch]$SkipImport,[string[]]$Only=@())
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'engine.ps1')
$binary = Resolve-LastExposureEngine
$project = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
Initialize-LastExposureCaptures

function Test-LastExposureScene([string]$Scene,[string]$Pass,[string[]]$Extras=@(),[string]$Suffix='') {
    if ($Only.Count -and ($Scene -notin $Only)) {return}
    $label = $Scene + $Suffix
    $file = "captures/test_$label.log"
    $timer = [Diagnostics.Stopwatch]::StartNew()
    & $binary --headless --path . --script "res://tests/$Scene.gd" --fixed-fps 60 --quit-after 45000 -- @Extras 2>&1 | Set-Content -LiteralPath $file -Encoding utf8
    $code = $LASTEXITCODE
    $timer.Stop()
    $content = Get-Content -LiteralPath $file
    if ($code -ne 0 -or ($content -match 'ERROR:|SCRIPT ERROR|SHADER ERROR|FAILED ') -or -not ($content -match $Pass)) {
        $content | Select-Object -Last 36 | Write-Output
        throw "Test failed in $Scene. Read $file"
    }
    $summary = ($content -match $Pass | Select-Object -Last 1)
    Write-Output ('{0,-21} {1,6:N2}s  {2}' -f $label,$timer.Elapsed.TotalSeconds,$summary)
}

Push-Location -LiteralPath $project
try {
    if (-not $SkipImport) {
        & $binary --headless --path . --import 2>&1 | Set-Content -LiteralPath captures/test_import.log -Encoding utf8
        if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath captures/test_import.log -Pattern 'ERROR:|SCRIPT ERROR' -Quiet)) {
            throw 'Import failed, see captures/test_import.log'
        }
    }
    Test-LastExposureScene 'storage' '^STORAGE .+ 0 failures'
    Test-LastExposureScene 'workshop' '^WORKSHOP .+ 0 failures'
    Test-LastExposureScene 'cast_check' '^CAST_CHECK .+ 0 failures'
    Test-LastExposureScene 'reel_run' '^FIRST_REEL .+ 0 failures'
    Test-LastExposureScene 'showcase' '^SHOWCASE .+ 0 failures'
    Test-LastExposureScene 'showcase' '^SHOWCASE .+ 0 failures' @('silent','reduced','assist') '_silent'
    Test-LastExposureScene 'courtyard' '^COURTYARD .+ 0 failures'
    Test-LastExposureScene 'courtyard' '^COURTYARD .+ 0 failures' @('silent','reduced','assist') '_silent'
    Test-LastExposureScene 'payphone' '^PAYPHONE .+ 0 failures'
    Test-LastExposureScene 'payphone' '^PAYPHONE .+ 0 failures' @('silent','reduced','assist') '_silent'
    Test-LastExposureScene 'field_manual' '^FIELD_MANUAL .+ 0 failures'
    Test-LastExposureScene 'lane_guide' '^LANE_GUIDE .+ 0 failures'
    Test-LastExposureScene 'play_record' '^PLAY_RECORD .+ 0 failures'
    Test-LastExposureScene 'play_record' '^PLAY_RECORD .+ 0 failures' @('silent','assist','reduced') '_silent'
    Test-LastExposureScene 'photographer' '^PHOTOGRAPHER .+ 0 failures'
    Test-LastExposureScene 'photographer' '^PHOTOGRAPHER .+ 0 failures' @('silent','assist','reduced') '_silent'
    Test-LastExposureScene 'shutter' '^SHUTTER .+ 0 failures'
    Test-LastExposureScene 'acoustics' '^ACOUSTICS .+ 0 failures' @('measure')
    Test-LastExposureScene 'audio_bank' '^AUDIO_BANK .+ 0 failures'
    Test-LastExposureScene 'lab_save' '^LAB_SAVE .+ 0 failures'
    Test-LastExposureScene 'sleeve' '^SLEEVE .+ 0 failures'
    Test-LastExposureScene 'sleeve' '^SLEEVE .+ 0 failures' @('silent','reduced','assist') '_silent'
    Test-LastExposureScene 'second_reel' '^SECOND_REEL .+ 0 failures'
    Test-LastExposureScene 'pursuit' '^PURSUIT .+ 0 failures'
    Test-LastExposureScene 'pursuit' '^PURSUIT .+ 0 failures' @('silent','assist','reduced') '_reduced'
    Test-LastExposureScene 'safelight' '^SAFELIGHT .+ 0 failures'
    Test-LastExposureScene 'safelight' '^SAFELIGHT .+ 0 failures' @('silent','assist','reduced') '_reduced'
    Test-LastExposureScene 'chase_lights' '^CHASE_LIGHTS .+ 0 failures'
    Test-LastExposureScene 'chase_lights' '^CHASE_LIGHTS .+ 0 failures' @('low','silent','assist','reduced') '_low'
    Test-LastExposureScene 'exposure' '^EXPOSURE .+ 0 failures'
    Test-LastExposureScene 'exposure' '^EXPOSURE .+ 0 failures' @('silent','assist','reduced') '_reduced'
    Test-LastExposureScene 'archives' '^ARCHIVES .+ 0 failures'
    Test-LastExposureScene 'archives' '^ARCHIVES .+ 0 failures' @('silent','assist','reduced') '_silent'
    Test-LastExposureScene 'tape_join' '^TAPE_JOIN .+ 0 failures'
    Test-LastExposureScene 'tape_join' '^TAPE_JOIN .+ 0 failures' @('silent','assist','reduced') '_silent'
    Test-LastExposureScene 'threshold' '^THRESHOLD .+ 0 failures'
    Test-LastExposureScene 'threshold' '^THRESHOLD .+ 0 failures' @('silent','assist','reduced') '_silent'
    Test-LastExposureScene 'supper' '^SUPPER .+ 0 failures'
    Test-LastExposureScene 'supper' '^SUPPER .+ 0 failures' @('early') '_early'
    Test-LastExposureScene 'supper' '^SUPPER .+ 0 failures' @('other','silent','assist','reduced') '_other'
    Test-LastExposureScene 'last_roll' '^LAST_ROLL .+ 0 failures'
    Test-LastExposureScene 'last_roll' '^LAST_ROLL .+ 0 failures' @('silent','assist','reduced') '_assist'
    Test-LastExposureScene 'dawn' '^DAWN .+ 0 failures'
    Test-LastExposureScene 'dawn' '^DAWN .+ 0 failures' @('silent','assist','reduced') '_assist'
    Test-LastExposureScene 'receipt' '^RECEIPT .+ 0 failures'
    Test-LastExposureScene 'return_visit' '^RETURN_VISIT .+ 0 failures'
    Test-LastExposureScene 'ending_album' '^ENDING_ALBUM .+ 0 failures'
    Test-LastExposureScene 'ending_album' '^ENDING_ALBUM .+ 0 failures' @('silent','assist','reduced') '_silent'
    Test-LastExposureScene 'walk37' '^WALK_37 .+ 0 failures'
    Test-LastExposureScene 'walk37' '^WALK_37 .+ 0 failures' @('flash','assist','reduced') '_flash'
    Test-LastExposureScene 'walk37' '^WALK_37 .+ 0 failures' @('last','sun') '_sun'
    Test-LastExposureScene 'walk37' '^WALK_37 .+ 0 failures' @('last','joinseat') '_seat'
    Test-LastExposureScene 'walk37' '^WALK_37 .+ 0 failures' @('courtyard','verbose') '_yard'
    Test-LastExposureScene 'walk37' '^WALK_37 .+ 0 failures' @('courtyard','silent','reduced','assist') '_yard_calm'
    Test-LastExposureScene 'itinerary' '^ITINERARY .+ 0 failures'
    Test-LastExposureScene 'routes' 'assertions\s+0 failures'
    Test-LastExposureScene 'accessibility' 'samples, 0 failures'
    Test-LastExposureScene 'hunt' 'checks, 0 errors'
    Test-LastExposureScene 'controller' '^PAD_OK'
    Test-LastExposureScene 'exterior' '^EXTERIOR_OK'
    Test-LastExposureScene 'echoes' '^CONTACTS_OK'
    Test-LastExposureScene 'double' '^SECOND_PRINTS .+ 0 failures'
    Test-LastExposureScene 'cinema' '^ENDING_FILMS .+ 0 failures'
    Test-LastExposureScene 'deck' '^PLAYBACK .+ 0 failures'
    Test-LastExposureScene 'souvenir' '^SOUVENIR .+ 0 failures'
    Test-LastExposureScene 'callback' '^CALLBACK_OK' @('reload')
    Test-LastExposureScene 'integration' '^INTEGRATION .+ 0 failures'
    Test-LastExposureScene 'night' '^NIGHT .+ 0 failures'
    Test-LastExposureScene 'playthrough' '^WALK_OK' @('standard')
    Test-LastExposureScene 'night_walk' '^NIGHT_WALK_OK' @('17440','fast') '_17440'
    if ($Extended) {
        Test-LastExposureScene 'callback' '^CALLBACK_OK' @('assist','hold','fast','reload') '_assist'
        Test-LastExposureScene 'playthrough' '^WALK_OK' @('assist','fast','bike_first','hints') '_assist'
        foreach($seed in 2026,112,544,15623,339,504,1101,12,14,319,6001,720,8731,167882,1996,628,33,53,4211) {
            Test-LastExposureScene 'night_walk' '^NIGHT_WALK_OK' @("$seed",'fast') "_$seed"
        }
    }
    Write-Output 'All selected scenes passed.'
} finally { Pop-Location }
