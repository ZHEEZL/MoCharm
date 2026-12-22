# Verifies every SCI_* constant in src/editor/scintilla.mojo and native/mc_sys.cpp
# against the real Scintilla.h. Fails on any mismatch or unknown name.
# Usage: powershell -File scripts\verify_scintilla_consts.ps1
param(
    [string]$Header = ''
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $Header) { $Header = Join-Path $root 'build\Scintilla.h' }
if (-not (Test-Path $Header)) {
    $url = 'https://raw.githubusercontent.com/mirror/scintilla/master/include/Scintilla.h'
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Header) | Out-Null
    (Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 60).Content | Out-File -Encoding utf8 $Header
}
$hdr = @{}
foreach ($l in Get-Content $Header) {
    if ($l -match '^#define\s+(SCI_[A-Z0-9_]+)\s+(\d+)') { $hdr[$Matches[1]] = [int]$Matches[2] }
}
$bad = @()
$ok = 0
foreach ($l in Get-Content (Join-Path $root 'src\editor\scintilla.mojo')) {
    if ($l -match '^comptime\s+(SCI_[A-Z0-9_]+)\s*=\s*(\d+)') {
        $n = $Matches[1]; $v = [int]$Matches[2]
        if (-not $hdr.ContainsKey($n)) { $bad += "scintilla.mojo: $n = $v (not in Scintilla.h)" }
        elseif ($hdr[$n] -ne $v) { $bad += "scintilla.mojo: $n = $v (should be $($hdr[$n]))" }
        else { $ok++ }
    }
}
$txt = Get-Content (Join-Path $root 'native\mc_sys.cpp') -Raw
foreach ($m in [regex]::Matches($txt, '(SCI_[A-Z0-9_]+)\s*=\s*(\d+)')) {
    $n = $m.Groups[1].Value; $v = [int]$m.Groups[2].Value
    if (-not $hdr.ContainsKey($n)) { $bad += "mc_sys.cpp: $n = $v (not in Scintilla.h)" }
    elseif ($hdr[$n] -ne $v) { $bad += "mc_sys.cpp: $n = $v (should be $($hdr[$n]))" }
    else { $ok++ }
}
Write-Output "constants OK: $ok"
if ($bad.Count -gt 0) {
    $bad | ForEach-Object { Write-Output "MISMATCH $_" }
    exit 1
}
Write-Output 'all constants match Scintilla.h'
