"""Persistent settings and session state stored under %APPDATA%\\moJoJo."""

from std.collections import List
from src.platform import host
from src.core.paths import join
from src.core.util import substr, str_find, str_strip, split_lines


@fieldwise_init
struct Settings(Movable, Copyable, ImplicitlyCopyable):
    var theme: Int
    var font_size: Int
    var editor_font: String
    var sdk_path: String
    var last_project: String
    var sidebar_open: Bool
    var panel_open: Bool
    var bottom_tab: Int
    var config: Int
    var window_w: Int
    var window_h: Int
    var recent: String  # recent project folders, one per line, most recent first
    var accent: String  # custom accent colour "RRGGBB", empty = theme default
    var shell: Int      # 0 = cmd.exe, 1 = PowerShell
    var minimap: Bool   # show editor minimap
    var breadcrumbs: Bool  # show editor breadcrumbs bar
    var menu_bar: Bool  # show classic PyCharm main menu bar


def default_settings() -> Settings:
    return Settings(
        theme=0,
        font_size=13,
        editor_font="JetBrains Mono",
        sdk_path="",
        last_project="",
        sidebar_open=True,
        panel_open=False,
        bottom_tab=0,
        config=0,
        window_w=0,
        window_h=0,
        recent="",
        accent="",
        shell=1,
        minimap=False,
        breadcrumbs=True,
        menu_bar=False,
    )


def settings_file() -> String:
    return join(host.fs_config_dir(), "settings.cfg")


def session_file() -> String:
    return join(host.fs_config_dir(), "session.cfg")


def _to_int(s: String) -> Int:
    try:
        return Int(str_strip(s))
    except e:
        return 0


def load_settings() -> Settings:
    var s = default_settings()
    var text = host.fs_read(settings_file())
    if text.byte_length() == 0:
        return s
    var lines = split_lines(text)
    for k in range(len(lines)):
        var line = str_strip(lines[k])
        if line.byte_length() == 0:
            continue
        var eq = str_find(line, "=")
        if eq <= 0:
            continue
        var key = substr(line, 0, eq)
        var val = substr(line, eq + 1, line.byte_length())
        if key == "theme":
            s.theme = _to_int(val)
        elif key == "font_size":
            var fs = _to_int(val)
            if fs < 9:
                fs = 9
            if fs > 28:
                fs = 28
            s.font_size = fs
        elif key == "editor_font":
            s.editor_font = val
        elif key == "sdk_path":
            s.sdk_path = val
        elif key == "last_project":
            s.last_project = val
        elif key == "sidebar":
            s.sidebar_open = _to_int(val) != 0
        elif key == "panel":
            s.panel_open = _to_int(val) != 0
        elif key == "bottom_tab":
            s.bottom_tab = _to_int(val)
        elif key == "config":
            s.config = _to_int(val)
        elif key == "window_w":
            s.window_w = _to_int(val)
        elif key == "window_h":
            s.window_h = _to_int(val)
        elif key == "recent":
            s.recent = val
        elif key == "accent":
            s.accent = val
        elif key == "shell":
            s.shell = 1 if _to_int(val) != 0 else 0
        elif key == "minimap":
            s.minimap = _to_int(val) != 0
        elif key == "breadcrumbs":
            s.breadcrumbs = _to_int(val) != 0
        elif key == "menu_bar":
            s.menu_bar = _to_int(val) != 0
    return s


def recent_list(s: Settings) -> List[String]:
    # Stored as one line, entries separated by "|" (paths never contain it).
    var out = List[String]()
    if s.recent.byte_length() == 0:
        return out^
    var start = 0
    var n = s.recent.byte_length()
    for k in range(n + 1):
        if k == n or Int(s.recent.unsafe_ptr()[k]) == 124:
            var p = str_strip(substr(s.recent, start, k))
            if p.byte_length() > 0:
                out.append(p)
            start = k + 1
    return out^


def recent_add(mut s: Settings, path: String) -> None:
    # Most recent first, no duplicates (case-insensitive), capped at 10.
    var cur = recent_list(s)
    var out = List[String]()
    out.append(path)
    for k in range(len(cur)):
        if cur[k].lower() != path.lower():
            out.append(cur[k])
    while len(out) > 10:
        _ = out.pop()
    var joined = String()
    for k in range(len(out)):
        if k > 0:
            joined += "|"
        joined += out[k]
    s.recent = joined


def save_settings(s: Settings) -> None:
    var out = String()
    out += "theme=" + String(s.theme) + "\n"
    out += "font_size=" + String(s.font_size) + "\n"
    out += "editor_font=" + s.editor_font + "\n"
    out += "sdk_path=" + s.sdk_path + "\n"
    out += "last_project=" + s.last_project + "\n"
    out += "sidebar=" + (String(1) if s.sidebar_open else String(0)) + "\n"
    out += "panel=" + (String(1) if s.panel_open else String(0)) + "\n"
    out += "bottom_tab=" + String(s.bottom_tab) + "\n"
    out += "config=" + String(s.config) + "\n"
    out += "window_w=" + String(s.window_w) + "\n"
    out += "window_h=" + String(s.window_h) + "\n"
    out += "recent=" + s.recent + "\n"
    out += "accent=" + s.accent + "\n"
    out += "shell=" + String(s.shell) + "\n"
    out += "minimap=" + (String(1) if s.minimap else String(0)) + "\n"
    out += "breadcrumbs=" + (String(1) if s.breadcrumbs else String(0)) + "\n"
    out += "menu_bar=" + (String(1) if s.menu_bar else String(0)) + "\n"
    _ = host.fs_write(settings_file(), out)


@fieldwise_init
struct Session(Movable, Copyable):
    var project: String
    var tabs: List[String]
    var active: Int


def lock_file() -> String:
    return join(host.fs_config_dir(), "session.lock")


def recovery_dir() -> String:
    return join(host.fs_config_dir(), "recovery")


def recovery_file(index: Int) -> String:
    return join(recovery_dir(), "buf-" + String(index) + ".txt")


def recovery_meta() -> String:
    return join(recovery_dir(), "meta.txt")


def write_lock() -> None:
    # Written at startup and removed on a clean exit. If it is still there on
    # the next start, the previous run crashed and recovery/ may hold buffers.
    _ = host.fs_write(lock_file(), "running")


def clear_lock() -> None:
    _ = host.fs_remove(lock_file())


def crashed_last_run() -> Bool:
    return host.fs_exists(lock_file())


def save_recovery(buffers: List[String], paths: List[String]) -> None:
    # Persist unsaved buffers: buf-N.txt holds the text, meta.txt the origin.
    _ = host.fs_mkdirs(recovery_dir())
    var meta = String()
    for k in range(len(buffers)):
        var p = ""
        if k < len(paths):
            p = paths[k]
        meta += "buf " + String(k) + " " + p + "\n"
        _ = host.fs_write(recovery_file(k), buffers[k])
    _ = host.fs_write(recovery_meta(), meta)


def load_recovery() -> List[String]:
    # Returns recovered buffers as "path\ttext" pairs (path may be empty).
    var out = List[String]()
    var meta = host.fs_read(recovery_meta())
    if meta.byte_length() == 0:
        return out^
    var lines = split_lines(meta)
    for k in range(len(lines)):
        var line = lines[k]
        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        if not line.startswith("buf "):
            continue
        var rest = substr(line, 4, line.byte_length())
        var sp = str_find(rest, " ")
        if sp <= 0:
            continue
        var idx = _to_int(substr(rest, 0, sp))
        var path = substr(rest, sp + 1, rest.byte_length())
        var text = host.fs_read(recovery_file(idx))
        if text.byte_length() > 0:
            out.append(path + "\t" + text)
    return out^


def clear_recovery() -> None:
    var meta = host.fs_read(recovery_meta())
    if meta.byte_length() > 0:
        var lines = split_lines(meta)
        for k in range(len(lines)):
            var line = lines[k]
            if line.startswith("buf "):
                var rest = substr(line, 4, line.byte_length())
                var sp = str_find(rest, " ")
                if sp > 0:
                    var idx = _to_int(substr(rest, 0, sp))
                    _ = host.fs_remove(recovery_file(idx))
    _ = host.fs_remove(recovery_meta())


def save_session(tabs: List[String], active: Int, project: String) -> None:
    var out = String()
    out += "project=" + project + "\n"
    out += "active=" + String(active) + "\n"
    for k in range(len(tabs)):
        out += "tab=" + tabs[k] + "\n"
    _ = host.fs_write(session_file(), out)


def load_session() -> Session:
    var sess = Session("", List[String](), 0)
    var text = host.fs_read(session_file())
    if text.byte_length() == 0:
        return sess^
    var lines = split_lines(text)
    for k in range(len(lines)):
        var line = lines[k]
        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        if line.startswith("project="):
            sess.project = substr(line, 8, line.byte_length())
        elif line.startswith("active="):
            sess.active = _to_int(substr(line, 7, line.byte_length()))
        elif line.startswith("tab="):
            var p = substr(line, 4, line.byte_length())
            if host.fs_exists(p):
                sess.tabs.append(p)
    return sess^
