// MoCharm native host layer - shared internal declarations.
// This layer is a thin platform shim: window + Direct2D/DirectWrite command
// replay, event queue, Scintilla hosting, child process capture and native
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
    SCIN_MODIFIED = 2008,
    SCIN_UPDATEUI = 2007,
    SCIN_MARGINCLICK = 2010,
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
};

struct McCmd {
    int type;
    float x, y, w, h;
    float p0, p1, p2, p3;
    unsigned int color;
    int i0, i1, i2, i3;
};

constexpr int MC_CMD_MAX = 24576;
constexpr int MC_PT_MAX = 16384;
constexpr int MC_TXT_MAX = 1 << 20; // 1 MiB per surface
constexpr int MC_EVENT_MAX = 2048;

struct McCmdList {
    McCmd cmds[MC_CMD_MAX];
    int count = 0;
    float pts[MC_PT_MAX];
    int ptCount = 0;
    char txt[MC_TXT_MAX];
    int txtCount = 0;
    int clipPops = 0;
    bool ready = false;
    unsigned int bg = 0xFF181A1F;
};

struct McState {
    HINSTANCE hinst = nullptr;
    HWND hwnd = nullptr;
    HWND popup = nullptr;
    HWND welcome = nullptr;   // separate welcome window (surface 2)
    bool welcomeVisible = false;
    bool classWelcome = false;
    HMODULE sciMod = nullptr;
    HWND sci = nullptr;
    HWND sci2 = nullptr;      // split view: second Scintilla sharing the document
    HWND sci3 = nullptr;      // minimap: third Scintilla sharing the document
    int sciTarget = 0;        // 0 = main view, 1 = split view, 2 = minimap
    bool popupVisible = false;
    bool popupCaptured = false;
    bool classMain = false;
    bool classPopup = false;
    bool animating = false;
    bool darkTitle = true;
    int minW = 640, minH = 480;
    int cursorType = 0;
    float scale = 1.0f;
    // Modifier state tracked from keyboard messages themselves. GetKeyState is
    // read when the queue is drained, by which time a fast Ctrl+F may already
    // have released Ctrl, so the shortcut would arrive as a plain 'f'.
    int mods = 0;
    McEvent events[MC_EVENT_MAX];
    int evHead = 0, evTail = 0;
    McCmdList lists[3];
    Microsoft::WRL::ComPtr<ID2D1Factory> d2d;
    Microsoft::WRL::ComPtr<IDWriteFactory> dw;
    Microsoft::WRL::ComPtr<ID2D1HwndRenderTarget> rt[3];
    Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> brush[3];
    Microsoft::WRL::ComPtr<ID2D1StrokeStyle> roundStroke;
    wchar_t uiFamily[128] = L"Segoe UI";
    wchar_t monoFamily[128] = L"Consolas";
    RECT popupLogicalScreen{}; // unused
};

extern McState g;

// Event helpers (mc_gfx.cpp).
void mc_push_event(int type, int x = 0, int y = 0, int a = 0, int b = 0, int c = 0, int d = 0, int surface = 0);
int mc_mods_key();
int mc_mods_mouse(WPARAM wParam);
int mc_logical(int px);
HWND mc_main_hwnd();
void mc_apply_dark_title();
bool mc_is_global_shortcut(int vk, int mods);

// Text helpers (mc_gfx.cpp).
std::wstring mc_utf8_to_wide(const char* s, int len = -1);
std::string mc_wide_to_utf8(const wchar_t* s, int len = -1);

// Process subsystem init (mc_sys.cpp).
void mc_procs_init();
