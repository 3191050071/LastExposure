param(
    [string]$Executable=(Join-Path $PSScriptRoot '..\..\LastExposure-build\留影\LastExposure.exe'),
    [ValidateSet('forward_plus','mobile','gl_compatibility')][string]$Renderer='forward_plus',
    [string]$Size='1280x720',
    [switch]$SafeMode,
    [switch]$Full
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'engine.ps1')
Initialize-LastExposureCaptures
$project=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$exe=Get-Item -LiteralPath $Executable
$log=Join-Path $project ("captures\release_"+$Renderer+".log")
$out=Join-Path $project ("captures\release_"+$Renderer+"_stdout.log")
$err=Join-Path $project ("captures\release_"+$Renderer+"_stderr.log")
$opts=@('--audio-driver','Dummy','--windowed','--resolution',$Size,'--position','-3200,-2500','--log-file',('"{0}"' -f $log),'--rendering-method',$Renderer,'--disable-vsync','--','--verify')
if ($SafeMode) { $opts+='--safe' }
if ($Full) {
    $opts+='--tour'
}
$clock=[System.Diagnostics.Stopwatch]::StartNew()
$p=Start-Process -FilePath $exe.FullName -ArgumentList $opts -WorkingDirectory $exe.DirectoryName -WindowStyle Hidden -PassThru -RedirectStandardOutput $out -RedirectStandardError $err
$limit=if ($Full) { 150000 } else { 75000 }
if (-not $p.WaitForExit($limit)){
    Stop-Process -Id $p.Id -ErrorAction SilentlyContinue
    throw "Verification timed out."
}
$clock.Stop()
$logs=@($out,$err,$log) | Where-Object {Test-Path -LiteralPath $_}
$combined=@(Get-Content -LiteralPath $logs)
$combined | Select-Object -Unique | Select-Object -Last 26
Write-Output ("Exit {0} / {1} ms / {2}" -f $p.ExitCode,$clock.ElapsedMilliseconds,$Renderer)
$expected=if ($Full) {'INSTALLATION_OK tour \d+ checks / 0 failures'} else {'INSTALLATION_OK'}
if ($p.ExitCode -ne 0 -or ($combined -match 'SCRIPT ERROR|SHADER ERROR|ERROR:') -or -not ($combined -match $expected)) {
    throw "Verification failed. Inspect $log"
}
