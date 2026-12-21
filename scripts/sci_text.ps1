# Dumps the text of every Scintilla view in a running MoCharm process.
# Reads character by character with SCI_GETCHARAT (reliable across views).
# Usage: sci_text.ps1 -ProcessId 123
param([Parameter(Mandatory = $true)][int]$ProcessId)
Add-Type @'
using System;
using System.Runtime.InteropServices;
using System.Text;
using System.Collections.Generic;
public static class SciDumpText {
    public delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr p, EnumProc cb, IntPtr l);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, StringBuilder sb, int n);
    [DllImport("user32.dll", EntryPoint="SendMessageW")] public static extern IntPtr Send(IntPtr h, uint msg, IntPtr wp, IntPtr lp);
    public static List<string> Dump(IntPtr main) {
        var r = new List<string>();
        EnumChildWindows(main, (h, l) => {
            var sb = new StringBuilder(64); GetClassNameW(h, sb, 64);
            if (sb.ToString() == "Scintilla") {
                int len = (int)Send(h, 2006, IntPtr.Zero, IntPtr.Zero);
                var bytes = new byte[len];
                for (int i = 0; i < len; i++) bytes[i] = (byte)(long)Send(h, 2007, (IntPtr)i, IntPtr.Zero);
                string t = Encoding.UTF8.GetString(bytes);
                r.Add("hwnd=" + h + " len=" + len + " text=[" + t.Replace("\r", "\\r").Replace("\n", "\\n") + "]");
            }
            return true;
        }, IntPtr.Zero);
        return r;
    }
}
'@
$p = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
if (-not $p) { throw "process $ProcessId not found" }
[SciDumpText]::Dump($p.MainWindowHandle) | ForEach-Object { Write-Output $_ }
