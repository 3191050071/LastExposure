$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'engine.ps1')
Initialize-LastExposureCaptures
$exec=Resolve-LastExposureEngine
Push-Location -LiteralPath (Join-Path $PSScriptRoot '..')
try {
    & $exec --headless --path . --import > .\captures\pre-import.log 2>&1
    if ($LASTEXITCODE -ne 0) { throw 'Import failed. See captures/pre-import.log' }
    foreach($file in Get-ChildItem -Path 'art\surfaces','art\prints' -File -Filter '*.png.import'){
        $prev = [System.IO.File]::ReadAllText($file.FullName)
        $new = $prev.Replace("mipmaps/generate=false","mipmaps/generate=true").Replace("detect_3d/compress_to=1","detect_3d/compress_to=0").Replace("compress/normal_map=0","compress/normal_map=2")
        if ($file.Directory.Name -eq 'surfaces') {
            $new = $new.Replace("compress/mode=0","compress/mode=2").Replace("compress/high_quality=false","compress/high_quality=true")
        }
        if ($new -ne $prev){[System.IO.File]::WriteAllText($file.FullName,$new)}
    }
    & $exec --headless --path . --import > .\captures\import.log 2>&1
    if ($LASTEXITCODE -ne 0) { throw 'Import failed. See captures/import.log' }
    Select-String -Path .\captures\import.log -Pattern 'ERROR|WARNING'
} finally {Pop-Location}
