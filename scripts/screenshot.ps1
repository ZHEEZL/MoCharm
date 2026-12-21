# Brings a window to the foreground and captures its client area to a PNG.
param(
    [string]$Title = '',
    [int]$ProcessId = 0,
    [Parameter(Mandatory = $true)][string]$Out,
    [int]$WaitMs = 0,
    [switch]$ClientOnly
)
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class McWin {
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    public static IntPtr Find(string title) { return FindWindowW(null, title); }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string c, string t);
}
'@
[McWin]::SetProcessDPIAware() | Out-Null
if ($WaitMs -gt 0) { Start-Sleep -Milliseconds $WaitMs }
$hwnd = [IntPtr]::Zero
$deadline = (Get-Date).AddSeconds(10)
while ((Get-Date) -lt $deadline) {
    if ($Title) { $hwnd = [McWin]::Find($Title) }
    elseif ($ProcessId -gt 0) { $p = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue; if ($p) { $hwnd = $p.MainWindowHandle } }
    if ($hwnd -ne [IntPtr]::Zero) { break }
    Start-Sleep -Milliseconds 100
}
if ($hwnd -eq [IntPtr]::Zero) { throw "window not found (title='$Title' pid=$ProcessId)" }
[McWin]::ShowWindow($hwnd, 9) | Out-Null
[McWin]::BringWindowToTop($hwnd) | Out-Null
[McWin]::SetWindowPos($hwnd, [IntPtr](-1), 0, 0, 0, 0, 0x0003) | Out-Null
[McWin]::SetForegroundWindow($hwnd) | Out-Null
Start-Sleep -Milliseconds 400
$x = 0; $y = 0; $w = 0; $h = 0
if ($ClientOnly) {
    $rc = [McWin+RECT]::new()
    [McWin]::GetClientRect($hwnd, [ref]$rc) | Out-Null
    $pt = [McWin+POINT]::new()
    [McWin]::ClientToScreen($hwnd, [ref]$pt) | Out-Null
    $x = $pt.X; $y = $pt.Y; $w = $rc.R - $rc.L; $h = $rc.B - $rc.T
} else {
    $rc = [McWin+RECT]::new()
    [McWin]::GetWindowRect($hwnd, [ref]$rc) | Out-Null
    $x = $rc.L; $y = $rc.T; $w = $rc.R - $rc.L; $h = $rc.B - $rc.T
}
$bmp = [System.Drawing.Bitmap]::new($w, $h)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($x, $y, 0, 0, ([System.Drawing.Size]::new($w, $h)))
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
[McWin]::SetWindowPos($hwnd, [IntPtr](-2), 0, 0, 0, 0, 0x0003) | Out-Null
Write-Host "saved $Out (${w}x${h} at $x,$y)"
