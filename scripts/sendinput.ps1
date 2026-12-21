# Sends real keyboard input to a window using virtual-key codes (not SendKeys,
# which delivers characters as VK_PACKET and breaks Ctrl+letter shortcuts).
# Usage: sendinput.ps1 -ProcessId 123 -Sequence "ctrl+f|text:Hello|enter|esc"
param(
    [Parameter(Mandatory = $true)][int]$ProcessId,
    [Parameter(Mandatory = $true)][string]$Sequence,
    [int]$DelayMs = 120
)
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class McInput {
    [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
    [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int MapVirtualKeyW(uint code, uint mapType);
    public const uint KEYUP = 0x0002;
    public static void Key(byte vk, bool up) { keybd_event(vk, (byte)MapVirtualKeyW(vk, 0), up ? KEYUP : 0, UIntPtr.Zero); }
    public static void Chord(byte[] mods, byte vk) {
        foreach (var m in mods) Key(m, false);
        Key(vk, false); Key(vk, true);
        for (int i = mods.Length - 1; i >= 0; i--) Key(mods[i], true);
    }
    public static void TypeChar(char ch) {
        // WM_CHAR path: keybd_event with unicode scan is unreliable; use SendInput unicode.
        INPUT[] inputs = new INPUT[2];
        inputs[0].type = 1; inputs[0].u.ki.wVk = 0; inputs[0].u.ki.wScan = ch; inputs[0].u.ki.dwFlags = 0x0004;
        inputs[1].type = 1; inputs[1].u.ki.wVk = 0; inputs[1].u.ki.wScan = ch; inputs[1].u.ki.dwFlags = 0x0004 | KEYUP;
        SendInput(2, inputs, Marshal.SizeOf(typeof(INPUT)));
    }
    [StructLayout(LayoutKind.Sequential)] public struct INPUT { public uint type; public InputUnion u; }
    [StructLayout(LayoutKind.Explicit)] public struct InputUnion { [FieldOffset(0)] public KEYBDINPUT ki; [FieldOffset(0)] public MOUSEINPUT mi; }
    [StructLayout(LayoutKind.Sequential)] public struct KEYBDINPUT { public ushort wVk; public ushort wScan; public uint dwFlags; public uint time; public IntPtr dwExtraInfo; }
    [StructLayout(LayoutKind.Sequential)] public struct MOUSEINPUT { public int dx; public int dy; public uint mouseData; public uint dwFlags; public uint time; public IntPtr dwExtraInfo; }
    [DllImport("user32.dll", SetLastError = true)] public static extern uint SendInput(uint n, INPUT[] inputs, int size);
}
'@
$p = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
if (-not $p) { throw "process $ProcessId not found" }
$hwnd = $p.MainWindowHandle
if ($hwnd -eq [IntPtr]::Zero) { throw "no main window for pid $ProcessId" }
function Focus-Target {
    [McInput]::ShowWindow($hwnd, 9) | Out-Null
    [McInput]::BringWindowToTop($hwnd) | Out-Null
    [uint32]$fgPid = 0
    $fg = [McInput]::GetForegroundWindow()
    [McInput]::GetWindowThreadProcessId($fg, [ref]$fgPid) | Out-Null
    if ($fgPid -ne $ProcessId) {
        [uint32]$cur = [McInput]::GetCurrentThreadId()
        [uint32]$t = [McInput]::GetWindowThreadProcessId($fg, [ref]$fgPid)
        [McInput]::AttachThreadInput($cur, $t, $true) | Out-Null
        [McInput]::SetForegroundWindow($hwnd) | Out-Null
        [McInput]::AttachThreadInput($cur, $t, $false) | Out-Null
    }
    Start-Sleep -Milliseconds 250
    $fg = [McInput]::GetForegroundWindow()
    [uint32]$fgPid = 0
    [McInput]::GetWindowThreadProcessId($fg, [ref]$fgPid) | Out-Null
    return ($fgPid -eq $ProcessId)
}
$ok = $false
for ($i = 0; $i -lt 5 -and -not $ok; $i++) {
    $ok = Focus-Target
    if (-not $ok) {
        # minimize/restore forces the window to the foreground on Windows
        [McInput]::ShowWindow($hwnd, 6) | Out-Null
        Start-Sleep -Milliseconds 150
        [McInput]::ShowWindow($hwnd, 9) | Out-Null
        Start-Sleep -Milliseconds 150
        $ok = Focus-Target
    }
}
if (-not $ok) { throw "could not bring pid $ProcessId to the foreground" }

$VK = @{ space = 0x20; ctrl = 0x11; shift = 0x10; alt = 0x12; enter = 0x0D; esc = 0x1B; tab = 0x09; backspace = 0x08; delete = 0x2E; f2 = 0x71; f3 = 0x72; f5 = 0x74; f12 = 0x7B; period = 0xBE; comma = 0xBC; down = 0x28; up = 0x26; left = 0x25; right = 0x27; home = 0x24; end = 0x23 }
foreach ($tok in $Sequence.Split('|')) {
    $tok = $tok.Trim()
    if (-not $tok) { continue }
    if ($tok -like 'text:*') {
        foreach ($ch in $tok.Substring(5).ToCharArray()) { [McInput]::TypeChar($ch); Start-Sleep -Milliseconds 25 }
    }
    elseif ($tok -like 'vk:*') {
        $code = [Convert]::ToByte($tok.Substring(3))
        [McInput]::Key($code, $false); [McInput]::Key($code, $true)
    }
    elseif ($tok.Contains('+')) {
        $parts = $tok.Split('+')
        $mods = @()
        for ($i = 0; $i -lt $parts.Length - 1; $i++) { $mods += [byte]$VK[$parts[$i]] }
        $last = $parts[$parts.Length - 1]
        $code = if ($VK.ContainsKey($last)) { [byte]$VK[$last] } else { [byte][char]($last.ToUpper()) }
        [McInput]::Chord([byte[]]$mods, $code)
    }
    else {
        $code = if ($VK.ContainsKey($tok)) { [byte]$VK[$tok] } else { [byte][char]($tok.ToUpper()) }
        [McInput]::Key($code, $false); [McInput]::Key($code, $true)
    }
    Start-Sleep -Milliseconds $DelayMs
}
