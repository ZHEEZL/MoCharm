# Packages moJoJo as a portable Windows x64 ZIP release with SHA256SUMS.txt.
param(
    [string]$Version = '1.0.0'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'build\bin'
$relRoot = Join-Path $root 'build\release'
$pkgDir = Join-Path $relRoot "moJoJo-$Version-win-x64"
$zipName = "moJoJo-$Version-win-x64.zip"
$zipPath = Join-Path $relRoot $zipName
$sumsPath = Join-Path $relRoot 'SHA256SUMS.txt'

if (-not (Test-Path (Join-Path $bin 'moJoJo.exe'))) {
    throw "moJoJo.exe not found in $bin. Run .\build.ps1 first."
}

if (Test-Path $relRoot) { Remove-Item -Recurse -Force $relRoot }
New-Item -ItemType Directory -Force -Path $pkgDir | Out-Null

$files = @(
    'moJoJo.exe',
    'mojojo_host.dll',
    'Scintilla.dll',
    'Compilation.dll',
    'CompilerRT.dll',
    'Globals.dll',
    'LLVMSupport.dll',
    'RuntimeGlobals.dll',
    'mojojo.ico'
)
foreach ($f in $files) {
    $src = Join-Path $bin $f
    if (Test-Path $src) { Copy-Item -Force $src $pkgDir }
}
Copy-Item -Force (Join-Path $root 'scripts\install_mojo.ps1') (Join-Path $pkgDir 'install_mojo.ps1')
$fontsSrc = Join-Path $root 'assets\fonts'
if (Test-Path $fontsSrc) {
    $fontsDst = Join-Path $pkgDir 'fonts'
    New-Item -ItemType Directory -Force -Path $fontsDst | Out-Null
    Copy-Item -Force "$fontsSrc\*.ttf" $fontsDst
    if (Test-Path (Join-Path $fontsSrc 'OFL.txt')) { Copy-Item -Force (Join-Path $fontsSrc 'OFL.txt') $fontsDst }
    if (Test-Path (Join-Path $fontsSrc 'OFL-Notice.txt')) { Copy-Item -Force (Join-Path $fontsSrc 'OFL-Notice.txt') $fontsDst }
}
if (Test-Path (Join-Path $root 'LICENSE')) { Copy-Item -Force (Join-Path $root 'LICENSE') (Join-Path $pkgDir 'LICENSE') }
Copy-Item -Force (Join-Path $root 'third_party\scintilla\License.txt') (Join-Path $pkgDir 'Scintilla-License.txt')
Copy-Item -Force (Join-Path $root 'README.md') (Join-Path $pkgDir 'README.md')

Compress-Archive -Path "$pkgDir\*" -DestinationPath $zipPath -Force
$hash = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  $zipName" | Set-Content -Path $sumsPath -Encoding ASCII
$sizeMB = [Math]::Round((Get-Item $zipPath).Length / 1MB, 2)
Write-Host "Packaged: $zipPath ($sizeMB MB)"
Write-Host "SHA256:   $hash"
