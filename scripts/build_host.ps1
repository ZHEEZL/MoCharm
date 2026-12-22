# Builds the native host DLL (mojojo_host.dll) and stages its import library + Scintilla.
param([switch]$Clean)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'build\bin'
$obj = Join-Path $root 'build\obj'
New-Item -ItemType Directory -Force -Path $bin, $obj | Out-Null
if ($Clean) { Remove-Item -Force -ErrorAction SilentlyContinue "$obj\*.obj", "$bin\mojojo_host.*" }

function Find-VcVars64 {
    if ($env:VCVARS64 -and (Test-Path $env:VCVARS64)) { return $env:VCVARS64 }
    $candidates = @(
        'D:\VSBuildTools\VC\Auxiliary\Build\vcvars64.bat',
        'C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat',
        'C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat',
        'C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat',
        'C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat'
    )
    foreach ($c in $candidates) {
        if (Test-Path $c) { return $c }
    }
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    if (Test-Path $vswhere) {
        $inst = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null
        if ($inst) {
            $vc = Join-Path ($inst.Trim()) 'VC\Auxiliary\Build\vcvars64.bat'
            if (Test-Path $vc) { return $vc }
        }
    }
    throw "Could not locate vcvars64.bat. Install Visual Studio Build Tools (C++ x64) or set VCVARS64."
}

$vcvars = Find-VcVars64
$src = @('native\mc_gfx.cpp', 'native\mc_sys.cpp')
$cl = "call `"$vcvars`" >nul && cl /nologo /std:c++17 /O2 /EHsc /utf-8 /LD $($src -join ' ') /Fe:`"$bin\mojojo_host.dll`" /Fo:`"$obj\\`" /link /IMPLIB:`"$bin\mojojo_host.lib`" d2d1.lib dwrite.lib dwmapi.lib uxtheme.lib ole32.lib shell32.lib user32.lib gdi32.lib advapi32.lib oleacc.lib"
Push-Location $root
try {
    $out = cmd /c $cl 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { Write-Host $out; throw "host build failed ($LASTEXITCODE)" }
    Copy-Item -Force 'third_party\scintilla\Scintilla.dll' $bin
    Write-Host "host: $bin\mojojo_host.dll"
} finally { Pop-Location }
