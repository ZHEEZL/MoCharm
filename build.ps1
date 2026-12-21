# MoCharm build script.
#   .\build.ps1            build host DLL + MoCharm.exe into build\bin
#   .\build.ps1 -Host      rebuild only the native host (C++)
#   .\build.ps1 -Clean     remove build\obj and build\bin first
param(
    [switch]$Clean,
    [switch]$HostOnly,
    [string]$MojoCmd = 'D:\projects\mojo\windows\out\opt\mojo.cmd',
    [string]$Optimize = '-O2'
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$bin = Join-Path $root 'build\bin'

if ($Clean) {
    Remove-Item -Recurse -Force -ErrorAction SilentlyContinue (Join-Path $root 'build\obj'), $bin
}
New-Item -ItemType Directory -Force -Path $bin | Out-Null

# 1) Native host (Win32 + Direct2D + DirectWrite + Scintilla bridge)
& (Join-Path $root 'scripts\build_host.ps1') -Clean:$Clean
if ($LASTEXITCODE -ne 0) { throw 'host build failed' }

if ($HostOnly) { Write-Host 'host only: done'; exit 0 }

# 2) Mojo application
if (-not (Test-Path $MojoCmd)) { throw "mojo.cmd not found: $MojoCmd (pass -MojoCmd <path>)" }
$exe = Join-Path $bin 'MoCharm.exe'
$lib = Join-Path $bin 'mocharm_host.lib'
Push-Location $root
try {
    $t0 = Get-Date
    # mojo prints compiler warnings to stderr; Windows PowerShell 5.1 turns those
    # into NativeCommandError under ErrorActionPreference=Stop, so relax it here
    # and judge success by the exit code only.
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $out = & $MojoCmd build 'src\main.mojo' -o $exe -Xlinker $lib $Optimize 2>&1 | Out-String
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    if ($code -ne 0) { Write-Host $out; throw "mojo build failed ($code)" }
    Write-Host ("app: {0} ({1:N0} bytes, {2:N1}s)" -f $exe, (Get-Item $exe).Length, ((Get-Date) - $t0).TotalSeconds)
} finally { Pop-Location }

# 3) Runtime DLLs next to the exe so it starts from any folder
$stage = Split-Path -Parent $MojoCmd
$native = Join-Path $stage 'out\native'
if (-not (Test-Path $native)) { $native = Join-Path $stage 'native' }
foreach ($n in 'Compilation.dll', 'CompilerRT.dll', 'Globals.dll', 'LLVMSupport.dll', 'RuntimeGlobals.dll') {
    $src = Join-Path $native $n
    if (Test-Path $src) { Copy-Item -Force $src $bin }
}
Copy-Item -Force (Join-Path $root 'third_party\scintilla\Scintilla.dll') $bin
Write-Host "staged: $bin"
