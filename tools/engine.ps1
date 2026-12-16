# Resolve to a native executable so captures can run out of view on Windows.
function Resolve-LastExposureEngine {
    $path = $env:GODOT
    if (-not $path) {
        $entry = Get-Command godot -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $entry){ throw 'Install Godot 4.8 or set GODOT to its console executable.' }
        $path = $entry.Source
    }
    $binary = Get-Item -LiteralPath $path
    if ($binary.Extension -in '.cmd','.bat') {
        $source = Get-Content -LiteralPath $binary.FullName -Raw
        if ($source -match '(?i)"%~dp0([^"]+?\.exe)"') {
            $binary = Get-Item -LiteralPath (Join-Path $binary.DirectoryName $Matches[1])
        }
    }
    if ($binary.Extension -eq '.exe' -and -not $binary.Name.EndsWith('_console.exe')) {
        $console = Join-Path $binary.DirectoryName ($binary.BaseName + '_console.exe')
        if (Test-Path -LiteralPath $console) { $binary = Get-Item -LiteralPath $console }
    }
    if ($IsWindows -and $binary.Extension -ne '.exe') { throw 'Set GODOT to the full Godot console .exe path.' }
    return $binary.FullName
}

function Initialize-LastExposureCaptures {
    $target = Join-Path $PSScriptRoot '..\captures'
    [void][IO.Directory]::CreateDirectory($target)
    $exclude = Join-Path $target '.gdignore'
    if (-not (Test-Path -LiteralPath $exclude)) { [IO.File]::WriteAllText($exclude,'') }
}
