# moJoJo automatic Mojo SDK installer for Windows x64
# Installs Mojo automatically when not found on this PC:
#   1. If -SdkUrl or $env:MOJO_SDK_URL is provided -> downloads & extracts native Windows SDK ZIP.
#   2. If WSL2 is available -> installs Pixi + official Modular Mojo inside WSL2 and creates
#      a transparent native Windows shim at %LOCALAPPDATA%\moJoJo\sdk\mojo.cmd.
#   3. If WSL2 is not installed -> attempts `wsl --install` and explains next step.
param(
    [string]$SdkUrl = $env:MOJO_SDK_URL,
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'moJoJo\sdk')
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "============================================================"
Write-Host "  moJoJo — Automatic Mojo SDK Installer (Windows x64)"
Write-Host "============================================================"
Write-Host "Target directory: $InstallDir"
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

# 0) Check if mojo is already installed on PATH
$existing = Get-Command mojo.cmd, mojo.exe -ErrorAction SilentlyContinue | Select-Object -First 1
if ($existing -and -not $SdkUrl) {
    Write-Host "[OK] Found existing Mojo toolchain at: $($existing.Source)"
    exit 0
}

# 1) Optional direct native Windows Mojo SDK archive URL
if ($SdkUrl) {
    Write-Host "[1/2] Downloading native Windows Mojo SDK from: $SdkUrl"
    $zipPath = Join-Path $env:TEMP 'mojo_sdk_download.zip'
    Invoke-WebRequest -Uri $SdkUrl -OutFile $zipPath -UseBasicParsing
    Write-Host "[2/2] Extracting SDK to $InstallDir ..."
    Expand-Archive -Path $zipPath -DestinationPath $InstallDir -Force
    Remove-Item -Force -ErrorAction SilentlyContinue $zipPath
    $found = Get-ChildItem -Path $InstallDir -Recurse -Include 'mojo.cmd','mojo.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) {
        Write-Host "[OK] Native Mojo SDK installed: $($found.FullName)"
        exit 0
    }
    Write-Error "Downloaded archive did not contain mojo.cmd or mojo.exe."
    exit 1
}

# 2) Official Modular path on Windows: WSL2 + Pixi + Modular Conda channel
Write-Host "[1/4] Checking WSL2 availability..."
$wslCmd = Get-Command wsl.exe -ErrorAction SilentlyContinue
$wslReady = $false
if ($wslCmd) {
    try {
        $probe = & wsl.exe -e bash -lc "echo WSL_OK" 2>&1
        if ($LASTEXITCODE -eq 0 -and ($probe -join ' ') -match 'WSL_OK') {
            $wslReady = $true
        }
    } catch { $wslReady = $false }
}

if (-not $wslReady) {
    Write-Host "[!] WSL2 Linux distribution is not yet ready on this Windows machine."
    Write-Host "    Modular officially distributes Mojo for Windows via WSL2 + Pixi."
    Write-Host ""
    Write-Host "    To enable WSL2 automatically, run this in an Administrator PowerShell:"
    Write-Host "        wsl --install -d Ubuntu"
    Write-Host "    Then reboot once and click 'Install Mojo SDK' in moJoJo again!"
    Write-Host ""
    Write-Host "    (Or pass a native Windows Mojo SDK URL via MOJO_SDK_URL / Settings -> Browse.)"
    exit 2
}

Write-Host "[2/4] Installing Pixi package manager inside WSL2 (if needed)..."
$installScript = @'
set -e
export PATH="$HOME/.pixi/bin:$PATH"
if ! command -v pixi >/dev/null 2>&1; then
    echo "[WSL] Downloading Pixi from https://pixi.sh/install.sh ..."
    curl -fsSL https://pixi.sh/install.sh | sh
    export PATH="$HOME/.pixi/bin:$PATH"
fi
echo "[WSL] Pixi version: $(pixi --version)"
mkdir -p "$HOME/.mojojo-sdk"
cd "$HOME/.mojojo-sdk"
if [ ! -f pixi.toml ]; then
    echo "[WSL] Initializing Modular Mojo environment..."
    pixi init . -c https://conda.modular.com/max -c conda-forge
fi
echo "[WSL] Installing Mojo compiler & stdlib via Pixi..."
pixi add mojo
echo "[WSL] Verifying Mojo..."
pixi run mojo --version
'@ -replace "`r`n", "`n"

& wsl.exe -e bash -lc $installScript
if ($LASTEXITCODE -ne 0) {
    Write-Error "WSL2 Mojo installation failed (exit code $LASTEXITCODE)."
    exit $LASTEXITCODE
}

Write-Host "[3/4] Creating native Windows bridge: $InstallDir\mojo.cmd ..."
$bridge = @'
@echo off
setlocal enabledelayedexpansion
set "ARGS="
:loop
if "%~1"=="" goto run
set "ARG=%~1"
echo !ARG! | findstr /R "^[A-Za-z]:\\" >nul
if !errorlevel! equ 0 (
    for /f "usebackq delims=" %%P in (`wsl.exe wslpath -a "!ARG!"`) do set "ARG=%%P"
)
set "ARGS=!ARGS! "!ARG!""
shift
goto loop
:run
wsl.exe -e bash -lc "export PATH=\"$HOME/.pixi/bin:$PATH\"; exec pixi run --manifest-path \"$HOME/.mojojo-sdk/pixi.toml\" mojo %ARGS%"
exit /b %errorlevel%
'@
$shimPath = Join-Path $InstallDir 'mojo.cmd'
Set-Content -Path $shimPath -Value $bridge -Encoding ASCII

Write-Host "[4/4] Verifying Windows bridge..."
& $shimPath --version
if ($LASTEXITCODE -ne 0) {
    Write-Error "Bridge verification failed."
    exit 1
}
Write-Host ""
Write-Host "[OK] Mojo SDK successfully installed at: $shimPath"
Write-Host "     moJoJo will automatically detect and use this SDK."
exit 0
