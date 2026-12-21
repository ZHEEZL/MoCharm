# Builds the native host DLL (mocharm_host.dll) and stages its import library + Scintilla.
param([switch]$Clean)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'build\bin'
$obj = Join-Path $root 'build\obj'
New-Item -ItemType Directory -Force -Path $bin, $obj | Out-Null
if ($Clean) { Remove-Item -Force -ErrorAction SilentlyContinue "$obj\*.obj", "$bin\mocharm_host.*" }

$vcvars = 'D:\VSBuildTools\VC\Auxiliary\Build\vcvars64.bat'
$src = @('native\mc_gfx.cpp', 'native\mc_sys.cpp')
$cl = "call `"$vcvars`" >nul && cl /nologo /std:c++17 /O2 /EHsc /utf-8 /LD $($src -join ' ') /Fe:`"$bin\mocharm_host.dll`" /Fo:`"$obj\\`" /link /IMPLIB:`"$bin\mocharm_host.lib`" d2d1.lib dwrite.lib dwmapi.lib uxtheme.lib ole32.lib shell32.lib user32.lib gdi32.lib advapi32.lib oleacc.lib"
Push-Location $root
try {
    $out = cmd /c $cl 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { Write-Host $out; throw "host build failed ($LASTEXITCODE)" }
    Copy-Item -Force 'third_party\scintilla\Scintilla.dll' $bin
    Write-Host "host: $bin\mocharm_host.dll"
} finally { Pop-Location }
