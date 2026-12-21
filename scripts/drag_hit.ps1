# Drags from one logical point to another inside the MoCharm window (DPI-aware).
# Usage: drag_hit.ps1 -ProcessId 123 -X1 350 -Y1 90 -X2 700 -Y2 90
param(
    [Parameter(Mandatory = $true)][int]$ProcessId,
    [Parameter(Mandatory = $true)][int]$X1,
    [Parameter(Mandatory = $true)][int]$Y1,
    [Parameter(Mandatory = $true)][int]$X2,
    [Parameter(Mandatory = $true)][int]$Y2,
    [int]$Steps = 12
)
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class McDrag {
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    public static void Drag(IntPtr h, int x1, int y1, int x2, int y2, int steps, double scale) {
        ShowWindow(h, 9); BringWindowToTop(h); SetForegroundWindow(h);
        System.Threading.Thread.Sleep(250);
        POINT o = new POINT(); o.X = 0; o.Y = 0; ClientToScreen(h, ref o);
        int sx1 = o.X + (int)Math.Round(x1 * scale), sy1 = o.Y + (int)Math.Round(y1 * scale);
        int sx2 = o.X + (int)Math.Round(x2 * scale), sy2 = o.Y + (int)Math.Round(y2 * scale);
        SetCursorPos(sx1, sy1); System.Threading.Thread.Sleep(150);
        mouse_event(2, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(120);
        for (int i = 1; i <= steps; i++) {
            int x = sx1 + (sx2 - sx1) * i / steps;
            int y = sy1 + (sy2 - sy1) * i / steps;
            SetCursorPos(x, y); System.Threading.Thread.Sleep(40);
        }
        System.Threading.Thread.Sleep(120);
        mouse_event(4, 0, 0, 0, UIntPtr.Zero);
        Console.WriteLine("drag (" + sx1 + "," + sy1 + ") -> (" + sx2 + "," + sy2 + ") scale=" + scale);
    }
}
'@
[McDrag]::SetProcessDPIAware() | Out-Null
$p = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
if (-not $p) { throw "process $ProcessId not found" }
$hwnd = $p.MainWindowHandle
$dpi = [McDrag]::GetDpiForWindow($hwnd)
$scale = if ($dpi -gt 0) { $dpi / 96.0 } else { 1.0 }
[McDrag]::Drag($hwnd, $X1, $Y1, $X2, $Y2, $Steps, $scale)
