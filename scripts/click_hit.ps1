# Clicks the centre of a hit region from the moJoJo UI dump.
# Usage: click_hit.ps1 -ProcessId 123 -Action 119 -Dump build\ui_dump.txt
param(
    [Parameter(Mandatory = $true)][int]$ProcessId,
    [Parameter(Mandatory = $true)][int]$Action,
    [string]$Dump = (Join-Path (Split-Path -Parent $PSScriptRoot) 'build\ui_dump.txt'),
    [int]$Index = 0
)
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class McClickHit {
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
    [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    public static void Click(IntPtr h, int lx, int ly, double scale) {
        ShowWindow(h, 9); BringWindowToTop(h);
        IntPtr fg = GetForegroundWindow(); uint fgPid = 0; GetWindowThreadProcessId(fg, out fgPid);
        uint pid = 0; GetWindowThreadProcessId(h, out pid);
        if (fgPid != pid) {
            uint cur = GetCurrentThreadId();
            uint t = GetWindowThreadProcessId(fg, out fgPid);
            AttachThreadInput(cur, t, true); SetForegroundWindow(h); AttachThreadInput(cur, t, false);
        }
        System.Threading.Thread.Sleep(200);
        POINT p = new POINT(); p.X = 0; p.Y = 0; ClientToScreen(h, ref p);
        int sx = p.X + (int)Math.Round(lx * scale); int sy = p.Y + (int)Math.Round(ly * scale);
        SetCursorPos(sx, sy); System.Threading.Thread.Sleep(150);
        mouse_event(2, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(60); mouse_event(4, 0, 0, 0, UIntPtr.Zero);
        Console.WriteLine("click logical=(" + lx + "," + ly + ") screen=(" + sx + "," + sy + ") scale=" + scale);
    }
}
'@
[McClickHit]::SetProcessDPIAware() | Out-Null
$p = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
if (-not $p) { throw "process $ProcessId not found" }
$hwnd = $p.MainWindowHandle
$lines = Get-Content $Dump -ErrorAction SilentlyContinue
$found = @()
foreach ($l in $lines) {
    $parts = $l -split ' '
    if ($parts.Count -eq 6 -and $parts[0] -eq "$Action") {
        $found += ,@([int]$parts[2], [int]$parts[3], [int]$parts[4], [int]$parts[5])
    }
}
if ($found.Count -le $Index) { throw "action $Action hit #$Index not found in dump (found $($found.Count))" }
$r = $found[$Index]
$dpi = [McClickHit]::GetDpiForWindow($hwnd)
$scale = if ($dpi -gt 0) { $dpi / 96.0 } else { 1.0 }
Write-Output "hit action=$Action rect=($($r[0]),$($r[1]),$($r[2]),$($r[3])) dpi=$dpi scale=$scale"
[McClickHit]::Click($hwnd, $r[0] + [int]($r[2] / 2), $r[1] + [int]($r[3] / 2), $scale)
