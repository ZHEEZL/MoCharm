# moJoJo build script.
#   .\build.ps1            build host DLL + moJoJo.exe into build\bin
#   .\build.ps1 -Host      rebuild only the native host (C++)
#   .\build.ps1 -Clean     remove build\obj and build\bin first
param(
    [switch]$Clean,
    [switch]$HostOnly,
    [switch]$Release,
    [string]$MojoCmd = '',
    [string]$Optimize = '-O2',
    [string]$TargetCpu = 'x86-64'
)
$ErrorActionPreference = 'Stop'
if ($Release) { $Optimize = '-O3' }
if (-not $MojoCmd) {
    if ($env:MOJO_CMD -and (Test-Path $env:MOJO_CMD)) { $MojoCmd = $env:MOJO_CMD }
    elseif ($env:MOJO_HOME -and (Test-Path (Join-Path $env:MOJO_HOME 'mojo.cmd'))) { $MojoCmd = Join-Path $env:MOJO_HOME 'mojo.cmd' }
    elseif (Get-Command mojo.cmd -ErrorAction SilentlyContinue) { $MojoCmd = (Get-Command mojo.cmd).Source }
    elseif (Get-Command mojo.exe -ErrorAction SilentlyContinue) { $MojoCmd = (Get-Command mojo.exe).Source }
}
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
if (-not $MojoCmd -or -not (Test-Path $MojoCmd)) {
    throw "Mojo compiler not found. Pass -MojoCmd <path\to\mojo.cmd>, set MOJO_CMD/MOJO_HOME, or add mojo.cmd to PATH."
}
$exe = Join-Path $bin 'moJoJo.exe'
$lib = Join-Path $bin 'mojojo_host.lib'
Push-Location $root
try {
    $t0 = Get-Date
    # mojo prints compiler warnings to stderr; Windows PowerShell 5.1 turns those
    # into NativeCommandError under ErrorActionPreference=Stop, so relax it here
    # and judge success by the exit code only.
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $targetArgs = @('--target-triple', 'x86_64-pc-windows-msvc')
    if ($TargetCpu -and $TargetCpu -ne 'native') {
        $targetArgs += @('--target-cpu', $TargetCpu)
    }
    $out = & $MojoCmd build 'src\main.mojo' -o $exe @targetArgs -Xlinker $lib -Xlinker '/SUBSYSTEM:WINDOWS' -Xlinker '/ENTRY:mainCRTStartup' $Optimize 2>&1 | Out-String
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    if ($code -ne 0) { Write-Host $out; throw "mojo build failed ($code)" }
    Write-Host ("app: {0} ({1:N0} bytes, target={2}, {3:N1}s)" -f $exe, (Get-Item $exe).Length, $TargetCpu, ((Get-Date) - $t0).TotalSeconds)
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
$ico = Join-Path $root 'assets\mojojo.ico'
if (Test-Path $ico) { Copy-Item -Force $ico $bin }
$inst = Join-Path $root 'scripts\install_mojo.ps1'
if (Test-Path $inst) { Copy-Item -Force $inst $bin }
$fontsSrc = Join-Path $root 'assets\fonts'
if (Test-Path $fontsSrc) {
    $fontsDst = Join-Path $bin 'fonts'
    New-Item -ItemType Directory -Force -Path $fontsDst | Out-Null
    Copy-Item -Force "$fontsSrc\*.ttf" $fontsDst
}
Write-Host "staged: $bin"
