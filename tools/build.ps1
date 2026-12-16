param([switch]$Verify,[switch]$Full,[string]$Destination='')
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'engine.ps1')
Initialize-LastExposureCaptures
$project=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
if (-not $Destination) { $Destination = Join-Path $project '..\LastExposure-build\留影\LastExposure.exe' }
$Destination=[IO.Path]::GetFullPath($Destination)
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Destination))
$binary=Resolve-LastExposureEngine
function Invoke-LastExposureBuild([string]$Step,[string[]]$Extra) {
    $log="captures/build_$Step.log"
    $timer=[Diagnostics.Stopwatch]::StartNew()
    & $binary --headless --path . @Extra 2>&1 | Set-Content -LiteralPath $log -Encoding utf8
    $code=$LASTEXITCODE
    $timer.Stop()
    if ($code -ne 0 -or (Select-String -LiteralPath $log -Pattern 'ERROR:|SHADER ERROR|SCRIPT ERROR' -Quiet)) {
        Get-Content -LiteralPath $log -Tail 36
        throw "Failed to $Step. See $log"
    }
    Select-String -LiteralPath $log -Pattern 'WARNING:' | ForEach-Object { Write-Output $_.Line }
    Write-Output ('{0,-12} {1,6:N2}s' -f $Step,$timer.Elapsed.TotalSeconds)
}
Push-Location -LiteralPath $project
try {
    Invoke-LastExposureBuild 'preflight' @('--script','res://tools/preflight.gd')
    Invoke-LastExposureBuild 'import' @('--import')
    if ($Full) {
        & (Join-Path $PSScriptRoot 'preview.ps1') -Script texture_audit -Shots all -Size 960x540 -Limit 90
    }
    Invoke-LastExposureBuild 'export' @('--export-release','Windows Desktop',$Destination)
    $application=Get-Item -LiteralPath $Destination
    if ($application.Length -lt 130000000) { throw 'Embedded game data is missing.' }
    Write-Output ("{0}   {1:N1} MiB   {2}" -f $application.FullName,($application.Length/1MB),$application.VersionInfo.ProductVersion)
    if ($Full) {
        foreach($renderer in 'forward_plus','mobile','gl_compatibility') {
            $pixels=if ($renderer -eq 'forward_plus') {'1600x900'} else {'1280x720'}
            & (Join-Path $PSScriptRoot 'verify.ps1') -Executable $Destination -Renderer $renderer -Size $pixels -Full
        }
    } elseif ($Verify) {
        & (Join-Path $PSScriptRoot 'verify.ps1') -Executable $Destination
    }
} finally { Pop-Location }
