// moJoJo native host layer - Scintilla hosting, child processes, ConPTY, native dialogs.
#include "mc_internal.h"
#include <algorithm>
#include <cwctype>
#include <shellapi.h>
#include <vector>
#include <string>

extern bool g_sciSuppress;

// Scintilla message constants (verified against Scintilla.h 5.x).
enum {
    SCI_ADDTEXT = 2001,
    SCI_GETLENGTH = 2006,
    SCI_GETCURRENTPOS = 2008,
    SCI_STARTSTYLING = 2032,
    SCI_SETSTYLING = 2033,
    SCI_SETTEXT = 2181,
    SCI_GETTEXT = 2182,
    SCI_SETFOLDLEVEL = 2222,
    SCI_GETTARGETSTART = 2191,
    SCI_GETTARGETEND = 2193,
    SCI_SETTARGETSTART = 2190,
    SCI_SETTARGETEND = 2192,
    SCI_SEARCHINTARGET = 2197,
    SCI_REPLACETARGET = 2194,
    SCI_SETSEARCHFLAGS = 2198,
    SCI_BEGINUNDOACTION = 2078,
    SCI_ENDUNDOACTION = 2079,
    SCI_GOTOLINE = 2024,
    SCI_SETSEL = 2160,
    SCI_SCROLLCARET = 2169,
    SCI_POSITIONFROMLINE = 2167,
    SCI_LINEFROMPOSITION = 2166,
    SCI_GETCOLUMN = 2129,
    SCI_GETFIRSTVISIBLELINE = 2152,
    SCI_SETFIRSTVISIBLELINE = 2613,
    SCI_GETLINECOUNT = 2154,
    SCI_LINESONSCREEN = 2370,
    SCI_GETXOFFSET = 2398,
    SCI_SETXOFFSET = 2397,
    SCI_GETSCROLLWIDTH = 2275,
    SCI_SETSCROLLWIDTH = 2274,
    SCI_SETSCROLLWIDTHTRACKING = 2516,
    SCI_SETHSCROLLBAR = 2130,
    SCI_SETVSCROLLBAR = 2280,
    SCI_POINTXFROMPOSITION = 2164,
    SCI_POINTYFROMPOSITION = 2165,
    SCI_GETLINE = 2153,
    SCI_LINELENGTH = 2350,
    SCI_STYLESETFORE = 2051,
    SCI_STYLESETBACK = 2052,
    SCI_STYLESETBOLD = 2053,
    SCI_STYLESETITALIC = 2054,
    SCI_STYLESETSIZE = 2055,
    SCI_STYLESETFONT = 2056,
    SCI_STYLESETUNDERLINE = 2059,
    SCI_STYLESETSIZEFRACTIONAL = 2061,
    SCI_SETEMPTYSELECTION = 2556,
    SCI_REPLACESEL = 2170,
};

static std::wstring mc_w(const char* p, int n) { return mc_utf8_to_wide(p, n); }

static std::wstring module_dir() {
    wchar_t buf[1024];
    DWORD n = GetModuleFileNameW(g.hinst, buf, 1024);
    if (n == 0) return L"";
    std::wstring s(buf, n);
    size_t pos = s.find_last_of(L"\\/");
    return pos == std::wstring::npos ? L"." : s.substr(0, pos);
}

// ---------------------------------------------------------------------------
// Scintilla hosting (native scrollbars hidden; Mojo draws PyCharm overlay bars)
// ---------------------------------------------------------------------------
static HWND sci_t() {
    if (g.sciTarget == 1 && g.sci2) return g.sci2;
    if (g.sciTarget == 2 && g.sci3) return g.sci3;
    return g.sci;
}

static HWND sci_make_child(int id) {
    HWND h = CreateWindowExW(0, L"Scintilla", L"",
                             WS_CHILD | WS_CLIPCHILDREN | WS_CLIPSIBLINGS,
                             0, 0, 100, 100, g.hwnd, (HMENU)(INT_PTR)id, g.hinst, nullptr);
    if (h) {
        // Hide native Win32 scrollbars so no light bar ever clashes with dark themes.
        // Mojo renders custom Direct2D PyCharm-style overlay scrollbars synced to Scintilla.
        SendMessageW(h, SCI_SETHSCROLLBAR, 0, 0);
        SendMessageW(h, SCI_SETVSCROLLBAR, 0, 0);
        SendMessageW(h, SCI_SETSCROLLWIDTHTRACKING, 1, 0);
        SendMessageW(h, 2611, 3, 0); // SCI_SETFONTQUALITY = SC_EFF_QUALITY_LCD_OPTIMIZED
        SendMessageW(h, 2371, 0, 0); // SCI_USEPOPUP = SC_POPUP_NEVER (moJoJo draws dark PyCharm menu)
    }
    return h;
}

MC_API int mc_sci_create(void) {
    if (g.sci) return 1;
    if (!g.hwnd || !g.hinst) return 0;
    if (!g.sciMod) {
        std::wstring path = module_dir() + L"\\Scintilla.dll";
        g.sciMod = LoadLibraryW(path.c_str());
        if (!g.sciMod) return 0;
        WNDCLASSEXW wc{};
        wc.cbSize = sizeof(wc);
        if (!GetClassInfoExW(g.sciMod, L"Scintilla", &wc)) {
            typedef int (*RegFn)(void*);
            auto reg = (RegFn)GetProcAddress(g.sciMod, "Scintilla_RegisterClasses");
            if (reg) reg(g.hinst);
        }
    }
    g.sci = sci_make_child(1001);
    if (!g.sci) return 0;
    ShowWindow(g.sci, SW_HIDE);
    return 1;
}

MC_API int mc_sci_split_create(void) {
    if (g.sci2) return 1;
    if (!g.sci) return 0;
    g.sci2 = sci_make_child(1002);
    if (!g.sci2) return 0;
    ShowWindow(g.sci2, SW_HIDE);
    long long doc = (long long)SendMessageW(g.sci, 2357, 0, 0); // SCI_GETDOCPOINTER
    if (doc) {
        SendMessageW(g.sci, 2376, 0, (LPARAM)doc);              // SCI_ADDREFDOCUMENT
        SendMessageW(g.sci2, 2358, 0, (LPARAM)doc);             // SCI_SETDOCPOINTER
    }
    return 1;
}

MC_API void mc_sci_split_rect(int x, int y, int w, int h) {
    if (!g.sci2) return;
    int px = (int)lroundf((float)x * g.scale);
    int py = (int)lroundf((float)y * g.scale);
    int pw = std::max(1, (int)lroundf((float)w * g.scale));
    int ph = std::max(1, (int)lroundf((float)h * g.scale));
    SetWindowPos(g.sci2, nullptr, px, py, pw, ph, SWP_NOZORDER | SWP_NOACTIVATE);
}

MC_API void mc_sci_split_show(int visible) {
    if (!g.sci2) return;
    ShowWindow(g.sci2, visible ? SW_SHOWNA : SW_HIDE);
}

MC_API void mc_sci_target(int which) {
    g.sciTarget = (which >= 0 && which <= 2) ? which : 0;
}

MC_API int mc_sci_split_exists(void) { return g.sci2 ? 1 : 0; }

MC_API int mc_sci_minimap_create(void) {
    if (g.sci3) return 1;
    if (!g.sci) return 0;
    g.sci3 = sci_make_child(1003);
    if (!g.sci3) return 0;
    ShowWindow(g.sci3, SW_HIDE);
    long long doc = (long long)SendMessageW(g.sci, 2357, 0, 0);
    if (doc) {
        SendMessageW(g.sci, 2376, 0, (LPARAM)doc);
        SendMessageW(g.sci3, 2358, 0, (LPARAM)doc);
    }
    EnableWindow(g.sci3, FALSE);
    return 1;
}

MC_API void mc_sci_minimap_rect(int x, int y, int w, int h) {
    if (!g.sci3) return;
    int px = (int)lroundf((float)x * g.scale);
    int py = (int)lroundf((float)y * g.scale);
    int pw = std::max(1, (int)lroundf((float)w * g.scale));
    int ph = std::max(1, (int)lroundf((float)h * g.scale));
    SetWindowPos(g.sci3, nullptr, px, py, pw, ph, SWP_NOZORDER | SWP_NOACTIVATE);
}

MC_API void mc_sci_minimap_show(int visible) {
    if (!g.sci3) return;
    ShowWindow(g.sci3, visible ? SW_SHOWNA : SW_HIDE);
}

MC_API int mc_sci_minimap_exists(void) { return g.sci3 ? 1 : 0; }

MC_API void mc_sci_set_rect(int x, int y, int w, int h) {
    if (!sci_t()) return;
    int px = (int)lroundf((float)x * g.scale);
    int py = (int)lroundf((float)y * g.scale);
    int pw = std::max(1, (int)lroundf((float)w * g.scale));
    int ph = std::max(1, (int)lroundf((float)h * g.scale));
    SetWindowPos(sci_t(), nullptr, px, py, pw, ph, SWP_NOZORDER | SWP_NOACTIVATE);
}

MC_API void mc_sci_set_dark(int dark) {
    if (!sci_t()) return;
    BOOL d = dark ? TRUE : FALSE;
    DwmSetWindowAttribute(sci_t(), 20, &d, sizeof(d));
    DwmSetWindowAttribute(sci_t(), 19, &d, sizeof(d));
    SetWindowTheme(sci_t(), dark ? L"DarkMode_Explorer" : L"Explorer", nullptr);
    SendMessageW(sci_t(), SCI_SETHSCROLLBAR, 0, 0);
    SendMessageW(sci_t(), SCI_SETVSCROLLBAR, 0, 0);
}

MC_API void mc_sci_show(int visible) {
    if (!sci_t()) return;
    ShowWindow(sci_t(), visible ? SW_SHOWNA : SW_HIDE);
}

MC_API void mc_sci_focus(void) {
    if (sci_t()) SetFocus(sci_t());
}

MC_API int mc_sci_has_focus(void) {
    return (sci_t() && GetFocus() == sci_t()) ? 1 : 0;
}

MC_API void mc_sci_set_text(const char* utf8, int len) {
    if (!sci_t()) return;
    if (!utf8) { if (len > 0) return; len = 0; }
    if (len < 0) len = (int)strlen(utf8);
    std::string s(utf8 ? utf8 : "", (size_t)len);
    g_sciSuppress = true;
    SendMessageW(sci_t(), SCI_SETTEXT, 0, (LPARAM)s.c_str());
    g_sciSuppress = false;
}

MC_API void mc_sci_clear(void) {
    if (!sci_t()) return;
    g_sciSuppress = true;
    SendMessageW(sci_t(), SCI_SETTEXT, 0, (LPARAM)"");
    g_sciSuppress = false;
}

MC_API int mc_sci_get_text(char* out, int cap) {
    if (!sci_t()) return 0;
    int len = (int)SendMessageW(sci_t(), SCI_GETLENGTH, 0, 0);
    if (!out || cap <= 0) return len;
    std::string tmp((size_t)len + 1, '\0');
    SendMessageW(sci_t(), SCI_GETTEXT, (WPARAM)(len + 1), (LPARAM)tmp.data());
    int n = std::min(len, cap - 1);
    if (n < 0) n = 0;
    memcpy(out, tmp.data(), (size_t)n);
    out[n] = 0;
    return n;
}

MC_API int mc_sci_get_line(int line0, char* out, int cap) {
    if (!sci_t() || !out || cap <= 0 || line0 < 0) return 0;
    int len = (int)SendMessageW(sci_t(), SCI_LINELENGTH, (WPARAM)line0, 0);
    if (len <= 0) { out[0] = 0; return 0; }
    std::string tmp((size_t)len + 2, '\0');
    int got = (int)SendMessageW(sci_t(), SCI_GETLINE, (WPARAM)line0, (LPARAM)tmp.data());
    if (got < 0) got = 0;
    int n = std::min(got, cap - 1);
    memcpy(out, tmp.data(), (size_t)n);
    out[n] = 0;
    return n;
}

MC_API void mc_sci_add_text(const char* utf8, int len) {
    if (!sci_t() || !utf8 || len <= 0) return;
    std::string s(utf8, (size_t)len);
    g_sciSuppress = true;
    SendMessageW(sci_t(), SCI_ADDTEXT, (WPARAM)len, (LPARAM)s.c_str());
    g_sciSuppress = false;
}

MC_API void mc_sci_replace_sel(const char* utf8, int len) {
    if (!sci_t() || !utf8) return;
    std::string s(utf8, (size_t)(len > 0 ? len : 0));
    SendMessageW(sci_t(), SCI_REPLACESEL, 0, (LPARAM)s.c_str());
}

MC_API long long mc_sci_send(unsigned int msg, long long wp, long long lp) {
    if (!sci_t()) return 0;
    return (long long)SendMessageW(sci_t(), (UINT)msg, (WPARAM)wp, (LPARAM)lp);
}

MC_API int mc_sci_apply_styles(const int* starts, const int* lengths, const int* styles, int count) {
    if (!sci_t() || !starts || !lengths || !styles) return 0;
    int total = (int)SendMessageW(sci_t(), SCI_GETLENGTH, 0, 0);
    if (total > 0) {
        SendMessageW(sci_t(), SCI_STARTSTYLING, 0, 0);
        SendMessageW(sci_t(), SCI_SETSTYLING, (WPARAM)total, 0);
    }
    int applied = 0;
    for (int i = 0; i < count; i++) {
        if (lengths[i] <= 0) continue;
        SendMessageW(sci_t(), SCI_STARTSTYLING, (WPARAM)starts[i], 0);
        SendMessageW(sci_t(), SCI_SETSTYLING, (WPARAM)lengths[i], (LPARAM)styles[i]);
        applied++;
    }
    return applied;
}

MC_API int mc_sci_set_fold_levels(const int* lines, const int* levels, int count) {
    if (!sci_t() || !lines || !levels) return 0;
    for (int i = 0; i < count; i++) {
        SendMessageW(sci_t(), SCI_SETFOLDLEVEL, (WPARAM)lines[i], (LPARAM)levels[i]);
    }
    return count;
}

#ifndef SCI_EOLANNOTATIONSETTEXT
#define SCI_EOLANNOTATIONSETTEXT 2740
#define SCI_EOLANNOTATIONSETSTYLE 2742
#define SCI_EOLANNOTATIONCLEARALL 2744
#endif

MC_API void mc_sci_eol_annot(int line0, const char* utf8, int len, int style) {
    if (!sci_t() || line0 < 0 || !utf8 || len <= 0) return;
    std::string s(utf8, (size_t)len);
    SendMessageW(sci_t(), SCI_EOLANNOTATIONSETTEXT, (WPARAM)line0, (LPARAM)s.c_str());
    SendMessageW(sci_t(), SCI_EOLANNOTATIONSETSTYLE, (WPARAM)line0, (LPARAM)style);
}

MC_API void mc_sci_eol_annot_clear(void) {
    if (!sci_t()) return;
    SendMessageW(sci_t(), SCI_EOLANNOTATIONCLEARALL, 0, 0);
}

static inline COLORREF to_colorref(unsigned int c) {
    return (COLORREF)(((c & 0xFF) << 16) | (c & 0xFF00) | ((c >> 16) & 0xFF));
}

MC_API void mc_sci_style_set(int style, unsigned int fg, unsigned int bg, int bold, int italic,
                             int underline, const char* font_utf8, int font_len, float size_logical_px) {
    if (!sci_t()) return;
    std::string font_s = (font_utf8 && font_len > 0) ? std::string(font_utf8, (size_t)font_len) : std::string("JetBrains Mono");
    // Scintilla already scales point sizes by monitor DPI (LOGPIXELSY / 72).
    // Convert logical px (at 96 DPI) -> hundredths of a point without multiplying by g.scale.
    int size_pt_100 = (int)lroundf(size_logical_px * 75.0f);
    if (size_pt_100 < 200) size_pt_100 = 200;
    SendMessageW(sci_t(), SCI_STYLESETFORE, (WPARAM)style, (LPARAM)to_colorref(fg));
    SendMessageW(sci_t(), SCI_STYLESETBACK, (WPARAM)style, (LPARAM)to_colorref(bg));
    SendMessageW(sci_t(), SCI_STYLESETBOLD, (WPARAM)style, (LPARAM)(bold ? 1 : 0));
    SendMessageW(sci_t(), SCI_STYLESETITALIC, (WPARAM)style, (LPARAM)(italic ? 1 : 0));
    SendMessageW(sci_t(), SCI_STYLESETUNDERLINE, (WPARAM)style, (LPARAM)(underline ? 1 : 0));
    SendMessageW(sci_t(), SCI_STYLESETFONT, (WPARAM)style, (LPARAM)font_s.c_str());
    SendMessageW(sci_t(), SCI_STYLESETSIZEFRACTIONAL, (WPARAM)style, (LPARAM)size_pt_100);
}

MC_API void mc_sci_caret_xy(int* out2) {
    if (!out2) return;
    if (!sci_t()) { out2[0] = 0; out2[1] = 0; return; }
    int pos = (int)SendMessageW(sci_t(), SCI_GETCURRENTPOS, 0, 0);
    int px = (int)SendMessageW(sci_t(), SCI_POINTXFROMPOSITION, 0, (LPARAM)pos);
    int py = (int)SendMessageW(sci_t(), SCI_POINTYFROMPOSITION, 0, (LPARAM)pos);
    out2[0] = mc_logical(px);
    out2[1] = mc_logical(py);
}

MC_API void mc_sci_scroll_info(int* out6) {
    if (!out6) return;
    HWND h = sci_t();
    if (!h) { memset(out6, 0, sizeof(int) * 6); return; }
    RECT rc{};
    GetClientRect(h, &rc);
    int first = (int)SendMessageW(h, SCI_GETFIRSTVISIBLELINE, 0, 0);
    int on_scr = (int)SendMessageW(h, SCI_LINESONSCREEN, 0, 0);
    int total = (int)SendMessageW(h, SCI_GETLINECOUNT, 0, 0);
    int xoff = (int)SendMessageW(h, SCI_GETXOFFSET, 0, 0);
    int sw = (int)SendMessageW(h, SCI_GETSCROLLWIDTH, 0, 0);
    int vw = rc.right - rc.left;
    // Subtract margin widths from text viewport width for horizontal scrollbar math.
    int mw = 0;
    for (int m = 0; m <= 3; m++) mw += (int)SendMessageW(h, 2243, (WPARAM)m, 0); // SCI_GETMARGINWIDTHN
    int text_vw = std::max(1, vw - mw);
    out6[0] = first;
    out6[1] = std::max(1, on_scr);
    out6[2] = std::max(1, total);
    out6[3] = xoff;
    out6[4] = std::max(1, sw);
    out6[5] = text_vw;
}

MC_API void mc_sci_set_scroll(int first_line, int x_offset) {
    HWND h = sci_t();
    if (!h) return;
    if (first_line >= 0) SendMessageW(h, SCI_SETFIRSTVISIBLELINE, (WPARAM)first_line, 0);
    if (x_offset >= 0) SendMessageW(h, SCI_SETXOFFSET, (WPARAM)x_offset, 0);
}

static int sci_search_raw(const char* needle, int nlen, int flags, int from, int to,
                          int* out_start, int* out_end) {
    if (!sci_t() || nlen <= 0) return 0;
    std::string s(needle, (size_t)nlen);
    SendMessageW(sci_t(), SCI_SETSEARCHFLAGS, (WPARAM)flags, 0);
    SendMessageW(sci_t(), SCI_SETTARGETSTART, (WPARAM)from, 0);
    SendMessageW(sci_t(), SCI_SETTARGETEND, (WPARAM)to, 0);
    LRESULT pos = SendMessageW(sci_t(), SCI_SEARCHINTARGET, (WPARAM)nlen, (LPARAM)s.c_str());
    if (pos < 0) return 0;
    if (out_start) *out_start = (int)SendMessageW(sci_t(), SCI_GETTARGETSTART, 0, 0);
    if (out_end) *out_end = (int)SendMessageW(sci_t(), SCI_GETTARGETEND, 0, 0);
    return 1;
}

MC_API int mc_sci_search(const char* needle, int nlen, int flags, int from, int to, int* out2) {
    int s0 = 0, e0 = 0;
    if (!sci_search_raw(needle, nlen, flags, from, to, &s0, &e0)) return 0;
    if (out2) { out2[0] = s0; out2[1] = e0; }
    return 1;
}

MC_API int mc_sci_replace_target(const char* text, int len) {
    if (!sci_t()) return 0;
    if (!text) len = 0;
    std::string s(text ? text : "", (size_t)(len > 0 ? len : 0));
    return (int)SendMessageW(sci_t(), SCI_REPLACETARGET, (WPARAM)len, (LPARAM)s.c_str());
}

MC_API int mc_sci_replace_one(const char* find, int flen, const char* repl, int rlen, int flags,
                              int from, int to, int* out2) {
    if (!sci_t() || flen <= 0) return 0;
    int s0 = 0, e0 = 0;
    if (!sci_search_raw(find, flen, flags, from, to, &s0, &e0)) return 0;
    std::string r(repl ? repl : "", (size_t)(repl && rlen > 0 ? rlen : 0));
    int n = (int)SendMessageW(sci_t(), SCI_REPLACETARGET, (WPARAM)r.size(), (LPARAM)r.c_str());
    if (out2) { out2[0] = s0; out2[1] = s0 + n; }
    return 1;
}

MC_API int mc_sci_replace_all(const char* find, int flen, const char* repl, int rlen, int flags,
                              int* out_count) {
    if (!sci_t() || flen <= 0) return 0;
    std::string f(find, (size_t)flen);
    std::string r(repl ? repl : "", (size_t)(repl && rlen > 0 ? rlen : 0));
    int count = 0;
    SendMessageW(sci_t(), SCI_BEGINUNDOACTION, 0, 0);
    SendMessageW(sci_t(), SCI_SETSEARCHFLAGS, (WPARAM)flags, 0);
    int end = (int)SendMessageW(sci_t(), SCI_GETLENGTH, 0, 0);
    int pos = 0;
    while (pos <= end) {
        SendMessageW(sci_t(), SCI_SETTARGETSTART, (WPARAM)pos, 0);
        SendMessageW(sci_t(), SCI_SETTARGETEND, (WPARAM)end, 0);
        LRESULT found = SendMessageW(sci_t(), SCI_SEARCHINTARGET, (WPARAM)flen, (LPARAM)f.c_str());
        if (found < 0) break;
        int ts = (int)SendMessageW(sci_t(), SCI_GETTARGETSTART, 0, 0);
        int te = (int)SendMessageW(sci_t(), SCI_GETTARGETEND, 0, 0);
        int tlen = (int)SendMessageW(sci_t(), SCI_REPLACETARGET, (WPARAM)r.size(), (LPARAM)r.c_str());
        count++;
        if (te <= ts) pos = ts + 1;
        else pos = ts + tlen;
        end = (int)SendMessageW(sci_t(), SCI_GETLENGTH, 0, 0);
        if (count > 500000) break;
    }
    SendMessageW(sci_t(), SCI_ENDUNDOACTION, 0, 0);
    if (out_count) *out_count = count;
    return 1;
}

MC_API void mc_sci_goto(int line0, int col0) {
    if (!sci_t()) return;
    if (line0 < 0) line0 = 0;
    if (col0 < 0) col0 = 0;
    int base = (int)SendMessageW(sci_t(), SCI_POSITIONFROMLINE, (WPARAM)line0, 0);
    int pos = base + col0;
    SendMessageW(sci_t(), SCI_SETSEL, (WPARAM)pos, (LPARAM)pos);
    SendMessageW(sci_t(), SCI_SCROLLCARET, 0, 0);
}

MC_API void mc_sci_goto_line(int line1) {
    if (!sci_t()) return;
    if (line1 < 1) line1 = 1;
    SendMessageW(sci_t(), SCI_GOTOLINE, (WPARAM)(line1 - 1), 0);
    SendMessageW(sci_t(), SCI_SCROLLCARET, 0, 0);
}

MC_API void mc_sci_get_caret(int* out) {
    if (!out) return;
    if (!sci_t()) { out[0] = 1; out[1] = 1; out[2] = 0; out[3] = 0; return; }
    int pos = (int)SendMessageW(sci_t(), SCI_GETCURRENTPOS, 0, 0);
    int line = (int)SendMessageW(sci_t(), SCI_LINEFROMPOSITION, (WPARAM)pos, 0);
    int col = (int)SendMessageW(sci_t(), SCI_GETCOLUMN, (WPARAM)pos, 0);
    out[0] = line + 1;
    out[1] = col + 1;
    out[2] = pos;
    out[3] = (int)SendMessageW(sci_t(), SCI_GETLENGTH, 0, 0);
}

// ---------------------------------------------------------------------------
// Child processes (CreateProcessW + pipes + reader thread + job object)
// ---------------------------------------------------------------------------
struct ProcSlot {
    bool used = false;
    bool closing = false;
    HANDLE hProcess = nullptr;
    HANDLE hJob = nullptr;
    HANDLE hThread = nullptr;
    HANDLE hStdinWrite = nullptr;
    HANDLE hReadPipe = nullptr;
    std::thread reader;
    std::mutex mu;
    std::string out;
    std::atomic<bool> exited{false};
    DWORD exitCode = 0;
};

static const int PROC_MAX = 8;
static ProcSlot g_procs[PROC_MAX];
static std::mutex g_procMu;

void mc_procs_init() {
    // Prevent cmd.exe and CreateProcess from resolving bare executables in the
    // current working directory (e.g., an untrusted repo's git.bat/git.exe).
    SetEnvironmentVariableW(L"NoDefaultCurrentDirectoryInExePath", L"1");
}

static void proc_reader(ProcSlot* p);

static int proc_start_impl(const wchar_t* app_name, std::wstring wcmd, const char* cwd_utf8, int cwd_len) {
    std::lock_guard<std::mutex> lk(g_procMu);
    int idx = -1;
    for (int i = 0; i < PROC_MAX; i++) {
        if (!g_procs[i].used) { idx = i; break; }
    }
    if (idx < 0) return -1;
    ProcSlot* p = &g_procs[idx];
    SECURITY_ATTRIBUTES sa{};
    sa.nLength = sizeof(sa);
    sa.bInheritHandle = TRUE;
    HANDLE outRead = nullptr, outWrite = nullptr, inRead = nullptr, inWrite = nullptr;
    if (!CreatePipe(&outRead, &outWrite, &sa, 0)) return -1;
    if (!CreatePipe(&inRead, &inWrite, &sa, 0)) {
        CloseHandle(outRead); CloseHandle(outWrite);
        return -1;
    }
    SetHandleInformation(outRead, HANDLE_FLAG_INHERIT, 0);
    SetHandleInformation(inWrite, HANDLE_FLAG_INHERIT, 0);

    std::wstring wcwd = mc_w(cwd_utf8, cwd_len);
    STARTUPINFOW si{};
    si.cb = sizeof(si);
    si.dwFlags = STARTF_USESTDHANDLES | STARTF_USESHOWWINDOW;
    si.wShowWindow = SW_HIDE;
    si.hStdOutput = outWrite;
    si.hStdError = outWrite;
    si.hStdInput = inRead;
    PROCESS_INFORMATION pi{};
    std::vector<wchar_t> cmdbuf(wcmd.begin(), wcmd.end());
    cmdbuf.push_back(L'\0');
    BOOL ok = CreateProcessW(app_name, cmdbuf.data(), nullptr, nullptr, TRUE,
                             CREATE_NO_WINDOW | CREATE_UNICODE_ENVIRONMENT | CREATE_SUSPENDED, nullptr,
                             wcwd.empty() ? nullptr : wcwd.c_str(), &si, &pi);
    CloseHandle(outWrite);
    CloseHandle(inRead);
    if (!ok) {
        CloseHandle(outRead);
        CloseHandle(inWrite);
        return -1;
    }
    p->used = true;
    p->hProcess = pi.hProcess;
    p->hThread = pi.hThread;
    p->hStdinWrite = inWrite;
    p->hReadPipe = outRead;
    p->exited = false;
    p->exitCode = 0;
    {
        std::lock_guard<std::mutex> lk2(p->mu);
        p->out.clear();
    }
    p->hJob = CreateJobObjectW(nullptr, nullptr);
    if (p->hJob) {
        JOBOBJECT_EXTENDED_LIMIT_INFORMATION jeli{};
        jeli.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
        SetInformationJobObject(p->hJob, JobObjectExtendedLimitInformation, &jeli, sizeof(jeli));
        AssignProcessToJobObject(p->hJob, p->hProcess);
    }
    ResumeThread(pi.hThread);
    p->reader = std::thread(proc_reader, p);
    return idx + 1;
}

static void proc_reader(ProcSlot* p) {
    char buf[4096];
    DWORD n = 0;
    while (ReadFile(p->hReadPipe, buf, sizeof(buf), &n, nullptr) && n > 0) {
        std::lock_guard<std::mutex> lk(p->mu);
        if (p->out.size() < (64u << 20)) p->out.append(buf, (size_t)n);
    }
    CloseHandle(p->hReadPipe);
    p->hReadPipe = nullptr;
}

MC_API int mc_proc_start(const char* cmdline_utf8, int cmd_len, const char* cwd_utf8, int cwd_len) {
    if (!cmdline_utf8 || cmd_len <= 0) return -1;
    std::wstring wcmd = L"cmd.exe /d /s /c \"" + mc_w(cmdline_utf8, cmd_len) + L"\"";
    return proc_start_impl(nullptr, std::move(wcmd), cwd_utf8, cwd_len);
}

MC_API int mc_proc_start_direct(const char* exe_utf8, int exe_len, const char* args_utf8, int args_len,
                                const char* cwd_utf8, int cwd_len) {
    if (!exe_utf8 || exe_len <= 0) return -1;
    std::wstring wexe = mc_w(exe_utf8, exe_len);
    std::wstring wargs = mc_w(args_utf8, args_len);
    std::wstring wcmd = L"\"" + wexe + L"\"";
    if (!wargs.empty()) {
        wcmd += L" ";
        wcmd += wargs;
    }
    return proc_start_impl(wexe.c_str(), std::move(wcmd), cwd_utf8, cwd_len);
}

static ProcSlot* proc_get(int id) {
    int idx = id - 1;
    if (idx < 0 || idx >= PROC_MAX) return nullptr;
    ProcSlot* p = &g_procs[idx];
    if (!p->used) return nullptr;
    return p;
}

MC_API int mc_proc_running(int id) {
    std::lock_guard<std::mutex> lk(g_procMu);
    ProcSlot* p = proc_get(id);
    if (!p) return -1;
    if (p->exited.load()) return 0;
    if (WaitForSingleObject(p->hProcess, 0) == WAIT_OBJECT_0) {
        DWORD code = 0;
        GetExitCodeProcess(p->hProcess, &code);
        p->exitCode = code;
        p->exited.store(true);
        return 0;
    }
    return 1;
}

MC_API int mc_proc_exit_code(int id) {
    std::lock_guard<std::mutex> lk(g_procMu);
    ProcSlot* p = proc_get(id);
    if (!p) return -1;
    if (!p->exited.load() && WaitForSingleObject(p->hProcess, 0) == WAIT_OBJECT_0) {
        DWORD code = 0;
        GetExitCodeProcess(p->hProcess, &code);
        p->exitCode = code;
        p->exited.store(true);
    }
    return (int)p->exitCode;
}

MC_API int mc_proc_read(int id, char* buf, int cap) {
    ProcSlot* p = proc_get(id);
    if (!p || !buf || cap <= 0) return 0;
    std::lock_guard<std::mutex> lk(p->mu);
    int n = (int)p->out.size();
    if (n > cap) {
        n = cap;
        for (int k = n - 1; k > 0; k--) {
            if (p->out[(size_t)k] == '\n') { n = k + 1; break; }
        }
    }
    if (n > 0) {
        memcpy(buf, p->out.data(), (size_t)n);
        p->out.erase(0, (size_t)n);
    }
    return n;
}

MC_API int mc_proc_write(int id, const char* buf, int len) {
    ProcSlot* p = proc_get(id);
    if (!p || !p->hStdinWrite || !buf || len <= 0) return 0;
    DWORD written = 0;
    if (!WriteFile(p->hStdinWrite, buf, (DWORD)len, &written, nullptr)) return 0;
    return (int)written;
}

MC_API void mc_proc_kill(int id) {
    std::lock_guard<std::mutex> lk(g_procMu);
    ProcSlot* p = proc_get(id);
    if (!p) return;
    if (p->hJob) TerminateJobObject(p->hJob, 1);
    if (p->hProcess) TerminateProcess(p->hProcess, 1);
}

MC_API void mc_proc_close(int id) {
    ProcSlot* p = nullptr;
    {
        std::lock_guard<std::mutex> lk(g_procMu);
        p = proc_get(id);
        if (!p || p->closing) return;
        p->closing = true;
    }
    if (p->hJob) TerminateJobObject(p->hJob, 1);
    if (p->reader.joinable()) p->reader.join();
    if (p->hReadPipe) { CloseHandle(p->hReadPipe); p->hReadPipe = nullptr; }
    if (p->hStdinWrite) { CloseHandle(p->hStdinWrite); p->hStdinWrite = nullptr; }
    if (p->hThread) { CloseHandle(p->hThread); p->hThread = nullptr; }
    if (p->hProcess) { CloseHandle(p->hProcess); p->hProcess = nullptr; }
    if (p->hJob) { CloseHandle(p->hJob); p->hJob = nullptr; }
    {
        std::lock_guard<std::mutex> lk2(p->mu);
        p->out.clear();
    }
    {
        std::lock_guard<std::mutex> lk(g_procMu);
        p->used = false;
        p->closing = false;
    }
}

// ---------------------------------------------------------------------------
// Integrated terminal (Windows ConPTY)
// ---------------------------------------------------------------------------
typedef HRESULT (WINAPI *CreatePseudoConsoleFn)(COORD, HANDLE, HANDLE, DWORD, HPCON*);
typedef HRESULT (WINAPI *ResizePseudoConsoleFn)(HPCON, COORD);
typedef void (WINAPI *ClosePseudoConsoleFn)(HPCON);

struct TermSlot {
    bool used = false;
    HPCON hpc = nullptr;
    HANDLE hPipeIn = nullptr;
    HANDLE hPipeOut = nullptr;
    HANDLE hProcess = nullptr;
    HANDLE hThread = nullptr;
    std::thread reader;
    std::mutex mu;
    std::string out;
    std::atomic<bool> exited{false};
    DWORD exitCode = 0;
};

static TermSlot g_term;
static std::mutex g_termMu;

static void term_reader(TermSlot* t) {
    char buf[4096];
    DWORD n = 0;
    while (ReadFile(t->hPipeOut, buf, sizeof(buf), &n, nullptr) && n > 0) {
        std::lock_guard<std::mutex> lk(t->mu);
        if (t->out.size() < (1u << 20)) t->out.append(buf, (size_t)n);
    }
}

MC_API int mc_term_start_ex(const char* cwd_utf8, int cwd_len, int cols, int rows, int shell_kind) {
    std::lock_guard<std::mutex> lk(g_termMu);
    if (g_term.used) return 0;
    HMODULE k = GetModuleHandleW(L"kernel32.dll");
    auto fnCreate = k ? (CreatePseudoConsoleFn)GetProcAddress(k, "CreatePseudoConsole") : nullptr;
    auto fnClose = k ? (ClosePseudoConsoleFn)GetProcAddress(k, "ClosePseudoConsole") : nullptr;
    if (!fnCreate || !fnClose) return 0;
    if (cols < 20) cols = 20;
    if (rows < 5) rows = 5;
    HANDLE inRead = nullptr, inWrite = nullptr, outRead = nullptr, outWrite = nullptr;
    if (!CreatePipe(&inRead, &inWrite, nullptr, 0)) return 0;
    if (!CreatePipe(&outRead, &outWrite, nullptr, 0)) {
        CloseHandle(inRead); CloseHandle(inWrite);
        return 0;
    }
    HPCON hpc = nullptr;
    COORD size{ (SHORT)cols, (SHORT)rows };
    HRESULT hr = fnCreate(size, inRead, outWrite, 0, &hpc);
    if (FAILED(hr) || !hpc) {
        CloseHandle(inRead); CloseHandle(inWrite);
        CloseHandle(outRead); CloseHandle(outWrite);
        return 0;
    }
    std::wstring cmd = (shell_kind == 1) ? L"powershell.exe -NoLogo" : L"cmd.exe";
    if (shell_kind == 1) {
        wchar_t pwshPath[MAX_PATH];
        DWORD n = SearchPathW(nullptr, L"pwsh.exe", nullptr, MAX_PATH, pwshPath, nullptr);
        if (n > 0 && n < MAX_PATH) cmd = L"pwsh.exe -NoLogo";
    }
    std::vector<wchar_t> cmdbuf(cmd.begin(), cmd.end());
    cmdbuf.push_back(L'\0');
    std::wstring wcwd = mc_w(cwd_utf8, cwd_len);
    DWORD flags = EXTENDED_STARTUPINFO_PRESENT | CREATE_UNICODE_ENVIRONMENT;
    STARTUPINFOEXW six{};
    six.StartupInfo.cb = sizeof(six);
    six.StartupInfo.dwFlags = STARTF_USESTDHANDLES;
    SIZE_T attrSize = 0;
    InitializeProcThreadAttributeList(nullptr, 1, 0, &attrSize);
    std::vector<BYTE> attrBuf(attrSize);
    auto attrList = (LPPROC_THREAD_ATTRIBUTE_LIST)attrBuf.data();
    if (!InitializeProcThreadAttributeList(attrList, 1, 0, &attrSize)) {
        fnClose(hpc);
        CloseHandle(inRead); CloseHandle(inWrite);
        CloseHandle(outRead); CloseHandle(outWrite);
        return 0;
    }
    UpdateProcThreadAttribute(attrList, 0, PROC_THREAD_ATTRIBUTE_PSEUDOCONSOLE, hpc, sizeof(hpc), nullptr, nullptr);
    six.lpAttributeList = attrList;
    PROCESS_INFORMATION pi{};
    BOOL ok = CreateProcessW(nullptr, cmdbuf.data(), nullptr, nullptr, FALSE, flags, nullptr,
                             wcwd.empty() ? nullptr : wcwd.c_str(), &six.StartupInfo, &pi);
    DeleteProcThreadAttributeList(attrList);
    CloseHandle(inRead);
    CloseHandle(outWrite);
    if (!ok) {
        fnClose(hpc);
        CloseHandle(inWrite);
        CloseHandle(outRead);
        return 0;
    }
    g_term.used = true;
    g_term.hpc = hpc;
    g_term.hPipeIn = inWrite;
    g_term.hPipeOut = outRead;
    g_term.hProcess = pi.hProcess;
    g_term.hThread = pi.hThread;
    g_term.exited = false;
    g_term.exitCode = 0;
    {
        std::lock_guard<std::mutex> lk2(g_term.mu);
        g_term.out.clear();
    }
    g_term.reader = std::thread(term_reader, &g_term);
    return 1;
}

MC_API int mc_term_start(const char* cwd_utf8, int cwd_len, int cols, int rows) {
    return mc_term_start_ex(cwd_utf8, cwd_len, cols, rows, 0);
}

MC_API int mc_term_running(void) {
    if (!g_term.used) return 0;
    if (g_term.exited.load()) return 0;
    if (WaitForSingleObject(g_term.hProcess, 0) == WAIT_OBJECT_0) {
        DWORD code = 0;
        GetExitCodeProcess(g_term.hProcess, &code);
        g_term.exitCode = code;
        g_term.exited.store(true);
        return 0;
    }
    return 1;
}

MC_API int mc_term_read(char* buf, int cap) {
    if (!g_term.used || !buf || cap <= 0) return 0;
    std::lock_guard<std::mutex> lk(g_term.mu);
    int n = (int)g_term.out.size();
    if (n > cap) n = cap;
    if (n > 0) {
        memcpy(buf, g_term.out.data(), (size_t)n);
        g_term.out.erase(0, (size_t)n);
    }
    return n;
}

MC_API int mc_term_write(const char* buf, int len) {
    if (!g_term.used || !g_term.hPipeIn || !buf || len <= 0) return 0;
    DWORD written = 0;
    if (!WriteFile(g_term.hPipeIn, buf, (DWORD)len, &written, nullptr)) return 0;
    return (int)written;
}

MC_API void mc_term_resize(int cols, int rows) {
    if (!g_term.used || !g_term.hpc) return;
    auto fnResize = (ResizePseudoConsoleFn)GetProcAddress(GetModuleHandleW(L"kernel32.dll"), "ResizePseudoConsole");
    if (!fnResize) return;
    if (cols < 20) cols = 20;
    if (rows < 5) rows = 5;
    COORD size{ (SHORT)cols, (SHORT)rows };
    fnResize(g_term.hpc, size);
}

MC_API void mc_term_stop(void) {
    if (!g_term.used) return;
    if (g_term.hProcess) TerminateProcess(g_term.hProcess, 1);
    auto fnClose = (ClosePseudoConsoleFn)GetProcAddress(GetModuleHandleW(L"kernel32.dll"), "ClosePseudoConsole");
    if (g_term.hpc && fnClose) fnClose(g_term.hpc);
    g_term.hpc = nullptr;
    if (g_term.hPipeIn) { CloseHandle(g_term.hPipeIn); g_term.hPipeIn = nullptr; }
    if (g_term.reader.joinable()) g_term.reader.join();
    if (g_term.hPipeOut) { CloseHandle(g_term.hPipeOut); g_term.hPipeOut = nullptr; }
    if (g_term.hThread) { CloseHandle(g_term.hThread); g_term.hThread = nullptr; }
    if (g_term.hProcess) { CloseHandle(g_term.hProcess); g_term.hProcess = nullptr; }
    g_term.used = false;
    g_term.exited = true;
}

// ---------------------------------------------------------------------------
// Native dialogs (parented to active window: Welcome or Main)
// ---------------------------------------------------------------------------
static bool com_ready() {
    HRESULT hr = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    return SUCCEEDED(hr) || hr == RPC_E_CHANGED_MODE || hr == S_FALSE;
}

static void add_mojo_filters(IFileDialog* dlg) {
    static const wchar_t* names[] = {L"Mojo Files (*.mojo)", L"All Files (*.*)"};
    static const wchar_t* specs[] = {L"*.mojo;*.md;*.txt;*.toml;*.json;*.yaml;*.yml;*.c;*.h;*.cpp", L"*.*"};
    COMDLG_FILTERSPEC f[2];
    for (int i = 0; i < 2; i++) { f[i].pszName = names[i]; f[i].pszSpec = specs[i]; }
    dlg->SetFileTypes(2, f);
    dlg->SetFileTypeIndex(1);
}

static int finish_dialog(IFileDialog* dlg, char* out, int cap) {
    IShellItem* item = nullptr;
    if (FAILED(dlg->GetResult(&item)) || !item) return 0;
    PWSTR path = nullptr;
    int ok = 0;
    if (SUCCEEDED(item->GetDisplayName(SIGDN_FILESYSPATH, &path)) && path) {
        std::string u = mc_wide_to_utf8(path);
        if (out && cap > 0) {
            int n = std::min((int)u.size(), cap - 1);
            memcpy(out, u.data(), (size_t)n);
            out[n] = 0;
            ok = 1;
        }
        CoTaskMemFree(path);
    }
    item->Release();
    return ok;
}

static void set_dialog_folder(IFileDialog* dlg, const wchar_t* init_dir) {
    if (!init_dir || !init_dir[0]) return;
    IShellItem* folder = nullptr;
    if (SUCCEEDED(SHCreateItemFromParsingName(init_dir, nullptr, IID_PPV_ARGS(&folder))) && folder) {
        dlg->SetFolder(folder);
        folder->Release();
    }
}

MC_API int mc_dialog_open_file(const char* title, int title_len, const char* init_dir, int init_len,
                               char* out, int cap) {
    HWND owner = mc_active_hwnd();
    if (!owner || !com_ready()) return 0;
    IFileOpenDialog* dlg = nullptr;
    if (FAILED(CoCreateInstance(CLSID_FileOpenDialog, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dlg))) || !dlg) return 0;
    DWORD opts = 0;
    dlg->GetOptions(&opts);
    dlg->SetOptions(opts | FOS_FORCEFILESYSTEM | FOS_FILEMUSTEXIST | FOS_PATHMUSTEXIST);
    { std::wstring wt = mc_w(title, title_len); if (!wt.empty()) dlg->SetTitle(wt.c_str()); }
    add_mojo_filters(dlg);
    { std::wstring wd = mc_w(init_dir, init_len); set_dialog_folder(dlg, wd.c_str()); }
    int ok = 0;
    if (SUCCEEDED(dlg->Show(owner))) ok = finish_dialog(dlg, out, cap);
    dlg->Release();
    return ok;
}

MC_API int mc_dialog_save_file(const char* title, int title_len, const char* init_dir, int init_len,
                               const char* default_name, int default_len, char* out, int cap) {
    HWND owner = mc_active_hwnd();
    if (!owner || !com_ready()) return 0;
    IFileSaveDialog* dlg = nullptr;
    if (FAILED(CoCreateInstance(CLSID_FileSaveDialog, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dlg))) || !dlg) return 0;
    DWORD opts = 0;
    dlg->GetOptions(&opts);
    dlg->SetOptions(opts | FOS_FORCEFILESYSTEM | FOS_OVERWRITEPROMPT | FOS_PATHMUSTEXIST);
    { std::wstring wt = mc_w(title, title_len); if (!wt.empty()) dlg->SetTitle(wt.c_str()); }
    { std::wstring wn = mc_w(default_name, default_len); if (!wn.empty()) dlg->SetFileName(wn.c_str()); }
    add_mojo_filters(dlg);
    { std::wstring wd = mc_w(init_dir, init_len); set_dialog_folder(dlg, wd.c_str()); }
    int ok = 0;
    if (SUCCEEDED(dlg->Show(owner))) ok = finish_dialog(dlg, out, cap);
    dlg->Release();
    return ok;
}

MC_API int mc_dialog_pick_folder(const char* title, int title_len, const char* init_dir, int init_len,
                                 char* out, int cap) {
    HWND owner = mc_active_hwnd();
    if (!owner || !com_ready()) return 0;
    IFileOpenDialog* dlg = nullptr;
    if (FAILED(CoCreateInstance(CLSID_FileOpenDialog, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dlg))) || !dlg) return 0;
    DWORD opts = 0;
    dlg->GetOptions(&opts);
    dlg->SetOptions(opts | FOS_FORCEFILESYSTEM | FOS_PICKFOLDERS | FOS_PATHMUSTEXIST);
    { std::wstring wt = mc_w(title, title_len); if (!wt.empty()) dlg->SetTitle(wt.c_str()); }
    { std::wstring wd = mc_w(init_dir, init_len); set_dialog_folder(dlg, wd.c_str()); }
    int ok = 0;
    if (SUCCEEDED(dlg->Show(owner))) ok = finish_dialog(dlg, out, cap);
    dlg->Release();
    return ok;
}

// ---------------------------------------------------------------------------
// Clipboard / shell / misc
// ---------------------------------------------------------------------------
MC_API void mc_clipboard_set(const char* utf8, int len) {
    HWND owner = mc_active_hwnd();
    if (!owner || !utf8) return;
    std::wstring w = mc_utf8_to_wide(utf8, len);
    if (!OpenClipboard(owner)) return;
    EmptyClipboard();
    SIZE_T bytes = (w.size() + 1) * sizeof(wchar_t);
    HGLOBAL h = GlobalAlloc(GMEM_MOVEABLE, bytes);
    if (h) {
        void* dst = GlobalLock(h);
        if (dst) {
            memcpy(dst, w.c_str(), bytes);
            GlobalUnlock(h);
            SetClipboardData(CF_UNICODETEXT, h);
        } else {
            GlobalFree(h);
        }
    }
    CloseClipboard();
}

MC_API int mc_clipboard_get(char* out, int cap) {
    HWND owner = mc_active_hwnd();
    if (!owner || !out || cap <= 0) return 0;
    if (!OpenClipboard(owner)) return 0;
    int n = 0;
    HANDLE h = GetClipboardData(CF_UNICODETEXT);
    if (h) {
        const wchar_t* w = (const wchar_t*)GlobalLock(h);
        if (w) {
            std::string u = mc_wide_to_utf8(w);
            n = std::min((int)u.size(), cap - 1);
            memcpy(out, u.data(), (size_t)n);
            out[n] = 0;
            GlobalUnlock(h);
        }
    }
    CloseClipboard();
    return n;
}

MC_API void mc_open_url(const char* url_utf8, int url_len) {
    if (!url_utf8) return;
    std::wstring w = mc_w(url_utf8, url_len);
    ShellExecuteW(mc_active_hwnd(), L"open", w.c_str(), nullptr, nullptr, SW_SHOWNORMAL);
}

MC_API void mc_msgbox(const char* title, int title_len, const char* text, int text_len) {
    std::wstring wt = mc_w(title, title_len);
    std::wstring wx = mc_w(text, text_len);
    MessageBoxW(mc_active_hwnd(), wx.c_str(), wt.c_str(), MB_OK | MB_ICONINFORMATION);
}

static std::vector<std::wstring> g_cliArgs;
static bool g_cliArgsInit = false;
static void init_cli_args() {
    if (g_cliArgsInit) return;
    g_cliArgsInit = true;
    int n = 0;
    LPWSTR* argv = CommandLineToArgvW(GetCommandLineW(), &n);
    if (argv) {
        for (int i = 0; i < n; i++) g_cliArgs.push_back(argv[i]);
        LocalFree(argv);
    }
}
MC_API int mc_arg_count(void) { init_cli_args(); return (int)g_cliArgs.size(); }
MC_API int mc_arg(int i, char* out, int cap) {
    init_cli_args();
    if (i < 0 || i >= (int)g_cliArgs.size() || !out || cap <= 0) return 0;
    int n = WideCharToMultiByte(CP_UTF8, 0, g_cliArgs[i].c_str(), (int)g_cliArgs[i].size(), out, cap - 1, nullptr, nullptr);
    if (n < 0) n = 0;
    out[n] = 0;
    return n;
}

MC_API int mc_get_cwd(char* out, int cap) {
    if (!out || cap <= 0) return 0;
    wchar_t w[4096];
    DWORD n = GetCurrentDirectoryW(4096, w);
    if (n == 0 || n >= 4096) { out[0] = 0; return 0; }
    std::string u = mc_wide_to_utf8(w, (int)n);
    int len = std::min((int)u.size(), cap - 1);
    if (len > 0) memcpy(out, u.data(), (size_t)len);
    out[len] = 0;
    return len;
}

MC_API int mc_get_exe_dir(char* out, int cap) {
    if (!out || cap <= 0) return 0;
    std::wstring d = module_dir();
    std::string u = mc_wide_to_utf8(d.c_str(), (int)d.size());
    int len = std::min((int)u.size(), cap - 1);
    if (len > 0) memcpy(out, u.data(), (size_t)len);
    out[len] = 0;
    return len;
}

MC_API int mc_confirm(const char* title, int title_len, const char* text, int text_len) {
    std::wstring wt = mc_w(title, title_len);
    std::wstring wx = mc_w(text, text_len);
    int r = MessageBoxW(mc_active_hwnd(), wx.c_str(), wt.c_str(), MB_YESNOCANCEL | MB_ICONQUESTION);
    if (r == IDYES) return 1;
    if (r == IDNO) return 0;
    return -1;
}

MC_API long long mc_time_ms(void) {
    return (long long)GetTickCount64();
}

MC_API int mc_load_icon(const char* ico_path_utf8, int len) {
    if (!ico_path_utf8) return 0;
    std::wstring w = mc_w(ico_path_utf8, len);
    HICON icoBig = (HICON)LoadImageW(nullptr, w.c_str(), IMAGE_ICON, 48, 48, LR_LOADFROMFILE);
    if (!icoBig) icoBig = (HICON)LoadImageW(nullptr, w.c_str(), IMAGE_ICON, 0, 0, LR_LOADFROMFILE | LR_DEFAULTSIZE);
    HICON icoSmall = (HICON)LoadImageW(nullptr, w.c_str(), IMAGE_ICON, 16, 16, LR_LOADFROMFILE);
    if (icoBig) g.iconBig = icoBig;
    if (icoSmall) g.iconSmall = icoSmall;
    if (g.hwnd) {
        if (g.iconBig) SendMessageW(g.hwnd, WM_SETICON, ICON_BIG, (LPARAM)g.iconBig);
        if (g.iconSmall) SendMessageW(g.hwnd, WM_SETICON, ICON_SMALL, (LPARAM)g.iconSmall);
    }
    if (g.welcome) {
        if (g.iconBig) SendMessageW(g.welcome, WM_SETICON, ICON_BIG, (LPARAM)g.iconBig);
        if (g.iconSmall) SendMessageW(g.welcome, WM_SETICON, ICON_SMALL, (LPARAM)g.iconSmall);
    }
    return (icoBig || icoSmall) ? 1 : 0;
}

MC_API void mc_sleep_ms(int ms) {
    Sleep((DWORD)(ms < 0 ? 0 : ms));
}

MC_API void mc_copy_to_clipboard(const char* utf8, int len) {
    mc_clipboard_set(utf8, len);
}

// ---------------------------------------------------------------------------
// Filesystem helpers
// ---------------------------------------------------------------------------
static std::wstring fs_w(const char* p, int n) { return mc_utf8_to_wide(p, n); }

static void fs_put_utf8(const std::wstring& w, char* out, int cap) {
    if (!out || cap <= 0) return;
    std::string u = mc_wide_to_utf8(w.c_str(), (int)w.size());
    int n = std::min((int)u.size(), cap - 1);
    if (n > 0) memcpy(out, u.data(), (size_t)n);
    out[n] = 0;
}

static bool mkdirs_w(const std::wstring& dir) {
    if (dir.empty()) return false;
    DWORD a = GetFileAttributesW(dir.c_str());
    if (a != INVALID_FILE_ATTRIBUTES) return (a & FILE_ATTRIBUTE_DIRECTORY) != 0;
    size_t pos = dir.find_last_of(L"\\/");
    if (pos != std::wstring::npos && pos > 0) {
        std::wstring parent = dir.substr(0, pos);
        if (!(parent.size() == 2 && parent[1] == L':')) {
            if (!mkdirs_w(parent)) return false;
        }
    }
    if (!CreateDirectoryW(dir.c_str(), nullptr)) {
        return GetLastError() == ERROR_ALREADY_EXISTS;
    }
    return true;
}

MC_API int mc_fs_exists(const char* p, int len) {
    std::wstring w = fs_w(p, len);
    if (w.empty()) return 0;
    return GetFileAttributesW(w.c_str()) != INVALID_FILE_ATTRIBUTES ? 1 : 0;
}

MC_API int mc_fs_is_dir(const char* p, int len) {
    std::wstring w = fs_w(p, len);
    if (w.empty()) return 0;
    DWORD a = GetFileAttributesW(w.c_str());
    return (a != INVALID_FILE_ATTRIBUTES && (a & FILE_ATTRIBUTE_DIRECTORY)) ? 1 : 0;
}

MC_API long long mc_fs_mtime(const char* p, int len) {
    std::wstring w = fs_w(p, len);
    WIN32_FILE_ATTRIBUTE_DATA d{};
    if (w.empty() || !GetFileAttributesExW(w.c_str(), GetFileExInfoStandard, &d)) return 0;
    return ((long long)d.ftLastWriteTime.dwHighDateTime << 32) | (long long)d.ftLastWriteTime.dwLowDateTime;
}

MC_API long long mc_fs_size(const char* p, int len) {
    std::wstring w = fs_w(p, len);
    WIN32_FILE_ATTRIBUTE_DATA d{};
    if (w.empty() || !GetFileAttributesExW(w.c_str(), GetFileExInfoStandard, &d)) return -1;
    return ((long long)d.nFileSizeHigh << 32) | (long long)d.nFileSizeLow;
}

MC_API int mc_fs_read(const char* p, int plen, char* out, int cap) {
    std::wstring w = fs_w(p, plen);
    if (w.empty() || !out || cap < 0) return -1;
    HANDLE h = CreateFileW(w.c_str(), GENERIC_READ,
                           FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                           nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (h == INVALID_HANDLE_VALUE) return -1;
    DWORD n = 0;
    BOOL ok = ReadFile(h, out, (DWORD)cap, &n, nullptr);
    CloseHandle(h);
    return ok ? (int)n : -1;
}

// Detect UTF-16 BOM (returns 2) or NUL bytes anywhere in the file (returns 1).
// Returns 0 for valid UTF-8 / ASCII text (or unreadable/empty files).
MC_API int mc_fs_is_binary(const char* p, int plen) {
    std::wstring w = fs_w(p, plen);
    if (w.empty()) return 0;
    HANDLE h = CreateFileW(w.c_str(), GENERIC_READ,
                           FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                           nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (h == INVALID_HANDLE_VALUE) return 0;
    unsigned char buf[65536];
    DWORD n = 0;
    bool first = true;
    int result = 0;
    while (ReadFile(h, buf, sizeof(buf), &n, nullptr) && n > 0) {
        if (first) {
            first = false;
            if (n >= 2 && ((buf[0] == 0xFF && buf[1] == 0xFE) || (buf[0] == 0xFE && buf[1] == 0xFF))) {
                result = 2;
                break;
            }
        }
        if (memchr(buf, 0, (size_t)n) != nullptr) {
            result = 1;
            break;
        }
    }
    CloseHandle(h);
    return result;
}

// Atomic write: write to a sibling temp file, flush to disk, then replace target.
MC_API int mc_fs_write(const char* p, int plen, const char* data, int dlen) {
    std::wstring w = fs_w(p, plen);
    if (w.empty()) return 0;
    size_t pos = w.find_last_of(L"\\/");
    if (pos != std::wstring::npos && pos > 0) {
        std::wstring parent = w.substr(0, pos);
        if (!(parent.size() == 2 && parent[1] == L':')) mkdirs_w(parent);
    }
    static std::atomic<unsigned int> s_tmpSeq{0};
    unsigned int seq = ++s_tmpSeq;
    std::wstring tmp = w + L".mojojo.tmp." + std::to_wstring(GetCurrentProcessId())
                     + L"." + std::to_wstring(seq);
    HANDLE h = CreateFileW(tmp.c_str(), GENERIC_WRITE, 0, nullptr, CREATE_ALWAYS,
                           FILE_ATTRIBUTE_NORMAL, nullptr);
    if (h == INVALID_HANDLE_VALUE) return 0;
    int left = dlen > 0 ? dlen : 0;
    const char* ptr = data;
    BOOL ok = TRUE;
    while (left > 0) {
        DWORD written = 0;
        if (!WriteFile(h, ptr, (DWORD)left, &written, nullptr) || written == 0) {
            ok = FALSE;
            break;
        }
        ptr += written;
        left -= (int)written;
    }
    if (ok) FlushFileBuffers(h);
    CloseHandle(h);
    if (!ok) {
        DeleteFileW(tmp.c_str());
        return 0;
    }
    if (!MoveFileExW(tmp.c_str(), w.c_str(), MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH)) {
        DeleteFileW(tmp.c_str());
        return 0;
    }
    return 1;
}

MC_API int mc_fs_mkdirs(const char* p, int len) {
    std::wstring w = fs_w(p, len);
    if (w.empty()) return 0;
    return mkdirs_w(w) ? 1 : 0;
}

MC_API int mc_fs_copy(const char* src, int slen, const char* dst, int dlen) {
    std::wstring a = fs_w(src, slen), b = fs_w(dst, dlen);
    if (a.empty() || b.empty()) return 0;
    size_t pos = b.find_last_of(L"\\/");
    if (pos != std::wstring::npos && pos > 0) {
        std::wstring parent = b.substr(0, pos);
        if (!(parent.size() == 2 && parent[1] == L':')) mkdirs_w(parent);
    }
    return CopyFileW(a.c_str(), b.c_str(), FALSE) ? 1 : 0;
}

MC_API int mc_fs_remove(const char* p, int len) {
    std::wstring w = fs_w(p, len);
    if (w.empty()) return 0;
    return DeleteFileW(w.c_str()) ? 1 : 0;
}

MC_API int mc_fs_list(const char* p, int len, char* out, int cap) {
    if (!out || cap <= 0) return -1;
    out[0] = 0;
    std::wstring dir = fs_w(p, len);
    if (dir.empty()) return -1;
    if (dir.back() == L'\\' || dir.back() == L'/') dir.pop_back();
    WIN32_FIND_DATAW fd{};
    HANDLE h = FindFirstFileW((dir + L"\\*").c_str(), &fd);
    if (h == INVALID_HANDLE_VALUE) return -1;
    std::vector<std::pair<bool, std::wstring>> items;
    do {
        std::wstring name(fd.cFileName);
        if (name == L"." || name == L"..") continue;
        bool isDir = (fd.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0;
        items.emplace_back(isDir, name);
    } while (FindNextFileW(h, &fd));
    FindClose(h);
    std::sort(items.begin(), items.end(), [](const auto& a, const auto& b) {
        if (a.first != b.first) return a.first > b.first;
        std::wstring la = a.second, lb = b.second;
        for (auto& ch : la) ch = (wchar_t)towlower(ch);
        for (auto& ch : lb) ch = (wchar_t)towlower(ch);
        return la < lb;
    });
    int used = 0;
    for (auto& it : items) {
        std::string line = (it.first ? "D\t" : "F\t") + mc_wide_to_utf8(it.second.c_str(), (int)it.second.size()) + "\n";
        int need = (int)line.size();
        if (used + need > cap - 1) break;
        memcpy(out + used, line.data(), (size_t)need);
        used += need;
    }
    out[used] = 0;
    return used;
}

MC_API int mc_fs_config_dir(char* out, int cap) {
    wchar_t buf[1024];
    DWORD n = GetEnvironmentVariableW(L"APPDATA", buf, 1024);
    std::wstring dir = (n > 0 && n < 1024) ? std::wstring(buf, n) : std::wstring(L".");
    dir += L"\\moJoJo";
    bool firstTime = (GetFileAttributesW(dir.c_str()) == INVALID_FILE_ATTRIBUTES);
    mkdirs_w(dir);
    if (firstTime) {
        std::wstring oldDir = dir.substr(0, dir.size() - 6) + L"\\MoCharm";
        for (const wchar_t* name : { L"settings.cfg", L"session.cfg" }) {
            std::wstring dst = dir + L"\\" + name;
            std::wstring src = oldDir + L"\\" + name;
            if (GetFileAttributesW(dst.c_str()) == INVALID_FILE_ATTRIBUTES &&
                GetFileAttributesW(src.c_str()) != INVALID_FILE_ATTRIBUTES) {
                CopyFileW(src.c_str(), dst.c_str(), FALSE);
            }
        }
    }
    fs_put_utf8(dir, out, cap);
    return 1;
}

MC_API int mc_fs_temp_dir(char* out, int cap) {
    wchar_t buf[1024];
    DWORD n = GetTempPathW(1024, buf);
    fs_put_utf8(n > 0 ? std::wstring(buf, n) : std::wstring(L"."), out, cap);
    return 1;
}

MC_API int mc_getenv(const char* name, int nlen, char* out, int cap) {
    std::wstring w = fs_w(name, nlen);
    if (w.empty()) return 0;
    wchar_t buf[2048];
    DWORD n = GetEnvironmentVariableW(w.c_str(), buf, 2048);
    if (n == 0 || n >= 2048) { if (out && cap > 0) out[0] = 0; return 0; }
    fs_put_utf8(std::wstring(buf, n), out, cap);
    return 1;
}

MC_API int mc_which(const char* name, int nlen, char* out, int cap) {
    if (out && cap > 0) out[0] = 0;
    std::wstring exe = fs_w(name, nlen);
    if (exe.empty()) return 0;
    wchar_t buf[8192];
    DWORD n = GetEnvironmentVariableW(L"PATH", buf, 8192);
    if (n == 0 || n >= 8192) return 0;
    std::wstring path(buf, n);
    size_t start = 0;
    while (start <= path.size()) {
        size_t semi = path.find(L';', start);
        std::wstring dir = path.substr(start, semi == std::wstring::npos ? std::wstring::npos : semi - start);
        if (!dir.empty() && dir != L"." && dir != L".\\") {
            if (dir.back() == L'\\' || dir.back() == L'/') dir.pop_back();
            if (dir.size() >= 2 && dir[1] == L':') {
                std::wstring cand = dir + L"\\" + exe;
                DWORD a = GetFileAttributesW(cand.c_str());
                if (a != INVALID_FILE_ATTRIBUTES && !(a & FILE_ATTRIBUTE_DIRECTORY)) {
                    fs_put_utf8(cand, out, cap);
                    return 1;
                }
            }
        }
        if (semi == std::wstring::npos) break;
        start = semi + 1;
    }
    return 0;
}

static int proc_run_impl(const wchar_t* app_name, std::wstring wcmd, const char* cwd_utf8, int cwd_len,
                         char* out, int cap, int timeout_ms, int* out_len) {
    if (out_len) *out_len = 0;
    if (out && cap > 0) out[0] = 0;
    SECURITY_ATTRIBUTES sa{};
    sa.nLength = sizeof(sa);
    sa.bInheritHandle = TRUE;
    HANDLE outRead = nullptr, outWrite = nullptr;
    if (!CreatePipe(&outRead, &outWrite, &sa, 0)) return -1;
    SetHandleInformation(outRead, HANDLE_FLAG_INHERIT, 0);
    HANDLE nulIn = CreateFileW(L"NUL", GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE,
                               &sa, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    std::wstring wcwd = mc_w(cwd_utf8, cwd_len);
    STARTUPINFOW si{};
    si.cb = sizeof(si);
    si.dwFlags = STARTF_USESTDHANDLES | STARTF_USESHOWWINDOW;
    si.wShowWindow = SW_HIDE;
    si.hStdOutput = outWrite;
    si.hStdError = outWrite;
    si.hStdInput = (nulIn != INVALID_HANDLE_VALUE) ? nulIn : GetStdHandle(STD_INPUT_HANDLE);
    PROCESS_INFORMATION pi{};
    std::vector<wchar_t> cmdbuf(wcmd.begin(), wcmd.end());
    cmdbuf.push_back(L'\0');
    BOOL ok = CreateProcessW(app_name, cmdbuf.data(), nullptr, nullptr, TRUE,
                             CREATE_NO_WINDOW | CREATE_UNICODE_ENVIRONMENT | CREATE_SUSPENDED, nullptr,
                             wcwd.empty() ? nullptr : wcwd.c_str(), &si, &pi);
    CloseHandle(outWrite);
    if (nulIn != INVALID_HANDLE_VALUE) CloseHandle(nulIn);
    if (!ok) {
        CloseHandle(outRead);
        return -1;
    }
    HANDLE hJob = CreateJobObjectW(nullptr, nullptr);
    if (hJob) {
        JOBOBJECT_EXTENDED_LIMIT_INFORMATION jeli{};
        jeli.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
        SetInformationJobObject(hJob, JobObjectExtendedLimitInformation, &jeli, sizeof(jeli));
        AssignProcessToJobObject(hJob, pi.hProcess);
    }
    ResumeThread(pi.hThread);

    std::string acc;
    ULONGLONG startTick = GetTickCount64();
    ULONGLONG maxWait = (timeout_ms > 0) ? (ULONGLONG)timeout_ms : 4000ULL;
    char buf[4096];
    bool timedOut = false;
    while (true) {
        DWORD avail = 0;
        if (PeekNamedPipe(outRead, nullptr, 0, nullptr, &avail, nullptr) && avail > 0) {
            DWORD n = 0;
            DWORD toRead = std::min<DWORD>(avail, sizeof(buf));
            if (ReadFile(outRead, buf, toRead, &n, nullptr) && n > 0) {
                if (cap > 1 && (int)acc.size() < cap - 1) {
                    int keep = std::min<int>((int)n, (cap - 1) - (int)acc.size());
                    acc.append(buf, (size_t)keep);
                }
            }
            continue;
        }
        DWORD wait = WaitForSingleObject(pi.hProcess, 15);
        if (wait == WAIT_OBJECT_0) {
            while (PeekNamedPipe(outRead, nullptr, 0, nullptr, &avail, nullptr) && avail > 0) {
                DWORD n = 0;
                if (!ReadFile(outRead, buf, std::min<DWORD>(avail, sizeof(buf)), &n, nullptr) || n == 0) break;
                if (cap > 1 && (int)acc.size() < cap - 1) {
                    int keep = std::min<int>((int)n, (cap - 1) - (int)acc.size());
                    acc.append(buf, (size_t)keep);
                }
            }
            break;
        }
        if (GetTickCount64() - startTick > maxWait) {
            timedOut = true;
            if (hJob) TerminateJobObject(hJob, 1);
            TerminateProcess(pi.hProcess, 1);
            break;
        }
    }
    DWORD code = 0;
    GetExitCodeProcess(pi.hProcess, &code);
    if (timedOut && code == 0) code = 124;
    if (hJob) CloseHandle(hJob);
    CloseHandle(outRead);
    CloseHandle(pi.hThread);
    CloseHandle(pi.hProcess);
    if (out && cap > 0 && !acc.empty()) {
        int n = std::min((int)acc.size(), cap - 1);
        memcpy(out, acc.data(), (size_t)n);
        out[n] = 0;
        if (out_len) *out_len = n;
    }
    return (int)code;
}

// Run an executable directly (NO cmd.exe) with exact raw byte length (preserves NUL bytes).
MC_API int mc_proc_run_direct(const char* exe_utf8, int exe_len, const char* args_utf8, int args_len,
                              const char* cwd_utf8, int cwd_len, char* out, int cap, int timeout_ms,
                              int* out_len) {
    if (out_len) *out_len = 0;
    if (out && cap > 0) out[0] = 0;
    if (!exe_utf8 || exe_len <= 0) return -1;
    std::wstring wexe = mc_w(exe_utf8, exe_len);
    std::wstring wargs = mc_w(args_utf8, args_len);
    std::wstring wcmd = L"\"" + wexe + L"\"";
    if (!wargs.empty()) {
        wcmd += L" ";
        wcmd += wargs;
    }
    return proc_run_impl(wexe.c_str(), std::move(wcmd), cwd_utf8, cwd_len, out, cap, timeout_ms, out_len);
}

// Run a short external command synchronously via cmd.exe (with Job Object timeout).
MC_API int mc_proc_run_sync(const char* cmdline_utf8, int cmd_len, const char* cwd_utf8, int cwd_len,
                            char* out, int cap, int timeout_ms) {
    if (!cmdline_utf8 || cmd_len <= 0) return -1;
    std::wstring wcmd = L"cmd.exe /d /s /c \"" + mc_w(cmdline_utf8, cmd_len) + L"\"";
    return proc_run_impl(nullptr, std::move(wcmd), cwd_utf8, cwd_len, out, cap, timeout_ms, nullptr);
}
