param([string[]]$Shots = @('all'), [string]$Size = '1280x720',[string]$Script = 'preview',[int]$Limit = 80,[string]$Render = 'forward_plus')
$ErrorActionPreference = "Stop"
$project=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$log=Join-Path $project ("captures\"+$Script+".log")
$err=Join-Path $project ("captures\"+$Script+"-err.log")
. (Join-Path $PSScriptRoot 'engine.ps1')
Initialize-LastExposureCaptures
$exec=Resolve-LastExposureEngine
$opts=@('--path','.', '--audio-driver','Dummy','--windowed','--resolution',$Size,'--position','-3200,-2500','--disable-vsync','--rendering-method',$Render,'--script',("res://tests/"+$Script+".gd"),'--')+$Shots
if ($Script -eq 'trailer') { $opts=@('--fixed-fps','30')+$opts }
$p=Start-Process -FilePath $exec -ArgumentList $opts -WindowStyle Hidden -WorkingDirectory $project -RedirectStandardOutput $log -RedirectStandardError $err -PassThru
if (-not $p.WaitForExit(1000*$Limit)) {
    Stop-Process -Id $p.Id -ErrorAction SilentlyContinue
    throw "Render timed out"
}
Get-Content -LiteralPath $log -Tail 35
if ((Get-Item -LiteralPath $err).Length -gt 0){
    Get-Content -LiteralPath $err -TotalCount 68
}
if ($p.ExitCode -ne 0 -or (Select-String -LiteralPath $log,$err -Pattern 'ERROR:|SCRIPT ERROR|SHADER ERROR' -Quiet)) { throw "Failed to capture $Script" }
