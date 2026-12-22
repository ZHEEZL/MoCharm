// moJoJo native host layer - shared internal declarations.
// Thin platform shim: Win32 frameless window + Direct2D/DirectWrite command
// replay, event queue, Scintilla hosting, ConPTY/process capture and native
// dialogs. All application logic lives in Mojo (src/).
#pragma once
#define UNICODE
#define _UNICODE
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <windowsx.h>
#include <d2d1.h>
#include <dwrite.h>
#include <dwrite_3.h>
#include <dwmapi.h>
#include <uxtheme.h>
#include <shobjidl.h>
#include <shlobj.h>
#include <shellapi.h>
#include <objbase.h>
#include <wrl/client.h>
#include <string>
#include <vector>
#include <mutex>
#include <thread>
#include <atomic>
#include <unordered_map>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <cstdint>

#define MC_API extern "C" __declspec(dllexport)

// Event types (mirrored in src/platform/host.mojo).
enum McEventType {
    EV_NONE = 0,
    EV_QUIT = 1,
    EV_RESIZE = 2,
    EV_MOUSE_MOVE = 3,
    EV_MOUSE_DOWN = 4,
    EV_MOUSE_UP = 5,
    EV_MOUSE_LEAVE = 6,
    EV_MOUSE_WHEEL = 7,
    EV_KEY_DOWN = 8,
    EV_KEY_UP = 9,
    EV_CHAR = 10,
    EV_TICK = 11,
    EV_FOCUS_IN = 12,
    EV_FOCUS_OUT = 13,
    EV_SCI = 15,
    EV_DEACTIVATE = 16,
};

// Modifier bits.
enum { MC_MOD_SHIFT = 1, MC_MOD_CTRL = 2, MC_MOD_ALT = 4 };

// Scintilla notification codes forwarded in EV_SCI (a = code).
enum {
    SCIN_CHARADDED = 2001,
    SCIN_SAVEPOINTREACHED = 2002,
    SCIN_SAVEPOINTLEFT = 2003,
    SCIN_UPDATEUI = 2007,
    SCIN_MODIFIED = 2008,
    SCIN_MARGINCLICK = 2010,
    SCIN_DWELLSTART = 2016,
    SCIN_DWELLEND = 2017,
};

struct McEvent {
    int type;
    int x, y;
    int a, b, c, d;
    int surface;
};

// Display list commands.
enum McCmdType {
    CMD_RECT = 1,
    CMD_LINE = 2,
    CMD_CIRCLE = 3,
    CMD_ARC = 4,
    CMD_POLY = 5,
    CMD_TEXT = 6,
    CMD_PUSHCLIP = 7,
    CMD_POPCLIP = 8,
    CMD_GRAD_RECT = 9,
};

struct McCmd {
    int type;
    float x, y, w, h;
    float p0, p1, p2, p3;
    unsigned int color;
    int i0, i1, i2, i3;
};

constexpr int MC_CMD_MAX = 32768;
constexpr int MC_PT_MAX = 24576;
constexpr int MC_TXT_MAX = 1 << 20; // 1 MiB per surface
constexpr int MC_EVENT_MAX = 2048;
constexpr int MC_HDR_RECT_MAX = 64;

struct McCmdList {
    std::vector<McCmd> cmds;
    int count = 0;
    std::vector<float> pts;
    int ptCount = 0;
    std::vector<char> txt;
    int txtCount = 0;
    int clipPops = 0;
    bool ready = false;
    unsigned int bg = 0xFF26282E;

    void ensure_alloc() {
        if (cmds.empty()) cmds.resize(MC_CMD_MAX);
        if (pts.empty()) pts.resize(MC_PT_MAX);
        if (txt.empty()) txt.resize(MC_TXT_MAX);
    }
};

struct McState {
    HINSTANCE hinst = nullptr;
    HWND hwnd = nullptr;
    HWND popup = nullptr;
    HWND welcome = nullptr;
    bool welcomeVisible = false;
    HMODULE sciMod = nullptr;
    HWND sci = nullptr;
    HWND sci2 = nullptr;      // split view sharing the document
    HWND sci3 = nullptr;      // minimap sharing the document
    int sciTarget = 0;        // 0 = main, 1 = split, 2 = minimap
    bool popupVisible = false;
    bool popupCaptured = false;
    int popupMode = 0;        // 0 = hover/sig, 1 = captured modal/menu, 2 = live autocomplete
    bool animating = false;
    bool darkTitle = true;
    bool customFrame = true;
    unsigned int frameBg = 0xFF26282E;
    unsigned int frameBorder = 0xFF393B40;
    unsigned int frameText = 0xFFBCBEC4;
    int titleDragH = 40;
    RECT titleExcl[MC_HDR_RECT_MAX]{};
    int titleExclCount = 0;
    int minW = 760, minH = 500;
    int cursorType = 0;
    float scale = 1.0f;
    int mods = 0;
    HICON iconBig = nullptr;
    HICON iconSmall = nullptr;
    McEvent events[MC_EVENT_MAX];
    int evHead = 0, evTail = 0;
    McCmdList lists[3];
    Microsoft::WRL::ComPtr<ID2D1Factory> d2d;
    Microsoft::WRL::ComPtr<IDWriteFactory> dw;
    Microsoft::WRL::ComPtr<IDWriteFontCollection1> privateFonts;
    Microsoft::WRL::ComPtr<ID2D1HwndRenderTarget> rt[3];
    Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> brush[3];
    Microsoft::WRL::ComPtr<ID2D1StrokeStyle> roundStroke;
    Microsoft::WRL::ComPtr<ID2D1StrokeStyle> flatStroke;
    wchar_t uiFamily[128] = L"Segoe UI";
    wchar_t monoFamily[128] = L"JetBrains Mono";
};

extern McState g;

// Event helpers (mc_gfx.cpp).
void mc_push_event(int type, int x = 0, int y = 0, int a = 0, int b = 0, int c = 0, int d = 0, int surface = 0);
int mc_mods_key();
int mc_mods_mouse(WPARAM wParam);
int mc_logical(int px);
HWND mc_main_hwnd();
HWND mc_active_hwnd();
void mc_apply_dark_title();
bool mc_is_global_shortcut(int vk, int mods);

// Text helpers (mc_gfx.cpp).
std::wstring mc_utf8_to_wide(const char* s, int len = -1);
std::string mc_wide_to_utf8(const wchar_t* s, int len = -1);

// Process subsystem init (mc_sys.cpp).
void mc_procs_init();
