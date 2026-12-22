"""Typed bindings to the native moJoJo host library (mojojo_host.dll).

The host is linked through its import library (mojojo_host.lib) so every
wrapper below is a direct C call. All coordinates are logical pixels
(96 DPI); the host applies the monitor DPI scale.
"""

from std.ffi import external_call
from std.collections import List


# --- event types -----------------------------------------------------------
comptime EV_QUIT = 1
comptime EV_RESIZE = 2
comptime EV_MOUSE_MOVE = 3
comptime EV_MOUSE_DOWN = 4
comptime EV_MOUSE_UP = 5
comptime EV_MOUSE_LEAVE = 6
comptime EV_MOUSE_WHEEL = 7
comptime EV_KEY_DOWN = 8
comptime EV_KEY_UP = 9
comptime EV_CHAR = 10
comptime EV_TICK = 11
comptime EV_FOCUS_IN = 12
comptime EV_FOCUS_OUT = 13
comptime EV_SCI = 15
comptime EV_DEACTIVATE = 16

comptime MOD_SHIFT = 1
comptime MOD_CTRL = 2
comptime MOD_ALT = 4

comptime SCIN_CHARADDED = 2001
comptime SCIN_SAVEPOINTREACHED = 2002
comptime SCIN_SAVEPOINTLEFT = 2003
comptime SCIN_UPDATEUI = 2007
comptime SCIN_MODIFIED = 2008
comptime SCIN_MARGINCLICK = 2010
comptime SCIN_DWELLSTART = 2016
comptime SCIN_DWELLEND = 2017

# --- text alignment flags --------------------------------------------------
comptime TA_CENTER = 1
comptime TA_RIGHT = 2
comptime TA_VCENTER = 4
comptime TA_WRAP = 8
comptime TA_ELLIPSIS = 16
comptime TA_BOTTOM = 64

comptime FONT_UI = 0
comptime FONT_MONO = 1

# --- cursor types ----------------------------------------------------------
comptime CURSOR_ARROW = 0
comptime CURSOR_HAND = 1
comptime CURSOR_IBEAM = 2
comptime CURSOR_SIZEWE = 3
comptime CURSOR_SIZENWSE = 4
comptime CURSOR_SIZENS = 5
comptime CURSOR_CROSS = 6

# --- virtual keys ----------------------------------------------------------
comptime VK_BACK = 8
comptime VK_TAB = 9
comptime VK_RETURN = 13
comptime VK_SHIFT = 16
comptime VK_CONTROL = 17
comptime VK_ESCAPE = 27
comptime VK_SPACE = 32
comptime VK_PRIOR = 33
comptime VK_NEXT = 34
comptime VK_END = 35
comptime VK_HOME = 36
comptime VK_LEFT = 37
comptime VK_UP = 38
comptime VK_RIGHT = 39
comptime VK_DOWN = 40
comptime VK_DELETE = 46
comptime VK_F1 = 112
comptime VK_F2 = 113
comptime VK_F3 = 114
comptime VK_F4 = 115
comptime VK_F5 = 116
comptime VK_F6 = 117
comptime VK_F7 = 118
comptime VK_F9 = 120
comptime VK_OEM_PLUS = 187
comptime VK_OEM_COMMA = 188
comptime VK_OEM_MINUS = 189
comptime VK_OEM_PERIOD = 190
comptime VK_OEM_2 = 191


# --- lifecycle -------------------------------------------------------------
def init() -> Bool:
    return external_call["mc_init", Int32]() != 0


def welcome_create(title: String, w: Int, h: Int) -> Bool:
    return (
        external_call["mc_welcome_create", Int32](
            title.unsafe_ptr(), Int32(title.byte_length()), Int32(w), Int32(h)
        )
        != 0
    )


def welcome_show(visible: Bool):
    external_call["mc_welcome_show", NoneType](Int32(1) if visible else Int32(0))


def welcome_is_visible() -> Bool:
    return external_call["mc_welcome_is_visible", Int32]() != 0


def welcome_client_size(buf: List[Int32]):
    external_call["mc_welcome_client_size", NoneType](buf.unsafe_ptr())


def welcome_close():
    external_call["mc_welcome_close", NoneType]()


def main_show(visible: Bool):
    external_call["mc_main_show", NoneType](Int32(1) if visible else Int32(0))


def window_create(title: String, w: Int, h: Int) -> Bool:
    return (
        external_call["mc_window_create", Int32](
            title.unsafe_ptr(), Int32(title.byte_length()), Int32(w), Int32(h)
        )
        != 0
    )


def quit_window():
    external_call["mc_quit", NoneType]()


def set_title(title: String):
    external_call["mc_set_title", NoneType](title.unsafe_ptr(), Int32(title.byte_length()))


def set_dark_title(dark: Bool):
    external_call["mc_set_dark_title", NoneType](Int32(1) if dark else Int32(0))


def set_frame_colors(bg: UInt32, border: UInt32, text: UInt32):
    external_call["mc_set_frame_colors", NoneType](bg, border, text)


def set_header_bar(drag_h: Int):
    external_call["mc_set_header_bar", NoneType](Int32(drag_h))


def header_reset():
    external_call["mc_header_reset", NoneType]()


def header_exclude(x: Int, y: Int, w: Int, h: Int):
    external_call["mc_header_exclude", NoneType](Int32(x), Int32(y), Int32(w), Int32(h))


def set_min_size(w: Int, h: Int):
    external_call["mc_set_min_size", NoneType](Int32(w), Int32(h))


def get_dpi_scale() -> Float32:
    return external_call["mc_get_dpi_scale", Float32]()


def client_size(buf: List[Int32]):
    external_call["mc_client_size", NoneType](buf.unsafe_ptr())


def window_is_maximized() -> Bool:
    return external_call["mc_window_is_maximized", Int32]() != 0


def minimize():
    external_call["mc_minimize", NoneType]()


def maximize():
    external_call["mc_maximize", NoneType]()


def restore():
    external_call["mc_restore", NoneType]()


def window_get_rect(buf: List[Int32]):
    external_call["mc_window_get_rect", NoneType](buf.unsafe_ptr())


def window_set_rect(x: Int, y: Int, w: Int, h: Int):
    external_call["mc_window_set_rect", NoneType](Int32(x), Int32(y), Int32(w), Int32(h))


def set_cursor(t: Int):
    external_call["mc_set_cursor", NoneType](Int32(t))


def focus_main():
    external_call["mc_focus_main", NoneType]()


def focus_state() -> Int:
    return Int(external_call["mc_focus_state", Int32]())


def foreground() -> Bool:
    return external_call["mc_foreground", Int32]() != 0


def pump(timeout_ms: Int) -> Int:
    return Int(external_call["mc_pump", Int32](Int32(timeout_ms)))


def next_event(buf: List[Int32]) -> Bool:
    return external_call["mc_next_event", Int32](buf.unsafe_ptr()) != 0


def set_animating(on: Bool):
    external_call["mc_set_animating", NoneType](Int32(1) if on else Int32(0))


# --- popup surface ---------------------------------------------------------
def popup_show(x: Int, y: Int, w: Int, h: Int):
    external_call["mc_popup_show", NoneType](Int32(x), Int32(y), Int32(w), Int32(h))


def popup_show_ex(x: Int, y: Int, w: Int, h: Int, capture: Bool):
    external_call["mc_popup_show_ex", NoneType](
        Int32(x), Int32(y), Int32(w), Int32(h), Int32(1) if capture else Int32(0)
    )


def popup_show_mode(x: Int, y: Int, w: Int, h: Int, mode: Int):
    external_call["mc_popup_show_ex", NoneType](
        Int32(x), Int32(y), Int32(w), Int32(h), Int32(mode)
    )


def popup_hide():
    external_call["mc_popup_hide", NoneType]()


def popup_is_visible() -> Bool:
    return external_call["mc_popup_is_visible", Int32]() != 0


# --- display list ----------------------------------------------------------
def set_surface_bg(s: Int, color: UInt32):
    external_call["mc_set_surface_bg", NoneType](Int32(s), color)


def frame_begin(s: Int):
    external_call["mc_frame_begin", NoneType](Int32(s))


def frame_end(s: Int):
    external_call["mc_frame_end", NoneType](Int32(s))


def invalidate():
    external_call["mc_invalidate", NoneType]()


def draw_rect(
    s: Int, x: Float32, y: Float32, w: Float32, h: Float32, color: UInt32, radius: Float32, stroke: Float32
):
    external_call["mc_draw_rect", NoneType](
        Int32(s), x, y, w, h, color, radius, stroke
    )


def draw_grad_rect(
    s: Int,
    x: Float32,
    y: Float32,
    w: Float32,
    h: Float32,
    c0: UInt32,
    c1: UInt32,
    radius: Float32,
    vertical: Bool = False,
):
    external_call["mc_draw_grad_rect", NoneType](
        Int32(s), x, y, w, h, c0, c1, radius, Int32(1) if vertical else Int32(0)
    )


def draw_line(
    s: Int, x1: Float32, y1: Float32, x2: Float32, y2: Float32, color: UInt32, width: Float32
):
    external_call["mc_draw_line", NoneType](Int32(s), x1, y1, x2, y2, color, width)


def draw_circle(s: Int, cx: Float32, cy: Float32, r: Float32, color: UInt32, stroke: Float32):
    external_call["mc_draw_circle", NoneType](Int32(s), cx, cy, r, color, stroke)


def draw_arc(
    s: Int, cx: Float32, cy: Float32, r: Float32, a0: Float32, sweep: Float32, color: UInt32, width: Float32
):
    external_call["mc_draw_arc", NoneType](Int32(s), cx, cy, r, a0, sweep, color, width)


def draw_poly(
    s: Int, pts: List[Float32], color: UInt32, width: Float32, closed: Bool, fill: Bool
):
    external_call["mc_draw_poly", NoneType](
        Int32(s),
        pts.unsafe_ptr(),
        Int32(len(pts) // 2),
        color,
        width,
        Int32(1) if closed else Int32(0),
        Int32(1) if fill else Int32(0),
    )


def draw_text(
    s: Int,
    text: String,
    x: Float32,
    y: Float32,
    w: Float32,
    h: Float32,
    size: Float32,
    weight: Int,
    color: UInt32,
    flags: Int = 0,
    fam: Int = FONT_UI,
):
    var n = text.byte_length()
    if n == 0:
        return
    external_call["mc_draw_text", NoneType](
        Int32(s),
        text.unsafe_ptr(),
        Int32(n),
        x,
        y,
        w,
        h,
        size,
        Int32(weight),
        color,
        Int32(flags),
        Int32(fam),
    )


def text_width(
    text: String, size: Float32, weight: Int = 400, fam: Int = FONT_UI
) -> Float32:
    var n = text.byte_length()
    if n == 0:
        return Float32(0)
    return external_call["mc_text_width", Float32](
        text.unsafe_ptr(), Int32(n), size, Int32(weight), Int32(fam)
    )


def push_clip(s: Int, x: Float32, y: Float32, w: Float32, h: Float32):
    external_call["mc_push_clip", NoneType](Int32(s), x, y, w, h)


def pop_clip(s: Int):
    external_call["mc_pop_clip", NoneType](Int32(s))


# --- Scintilla host --------------------------------------------------------
def sci_create() -> Bool:
    return external_call["mc_sci_create", Int32]() != 0


def sci_set_rect(x: Int, y: Int, w: Int, h: Int):
    external_call["mc_sci_set_rect", NoneType](Int32(x), Int32(y), Int32(w), Int32(h))


def sci_show(visible: Bool):
    external_call["mc_sci_show", NoneType](Int32(1) if visible else Int32(0))


def sci_set_dark(dark: Bool):
    external_call["mc_sci_set_dark", NoneType](Int32(1) if dark else Int32(0))


def sci_split_create() -> Bool:
    return external_call["mc_sci_split_create", Int32]() != 0


def sci_split_rect(x: Int, y: Int, w: Int, h: Int):
    external_call["mc_sci_split_rect", NoneType](Int32(x), Int32(y), Int32(w), Int32(h))


def sci_split_show(visible: Bool):
    external_call["mc_sci_split_show", NoneType](Int32(1) if visible else Int32(0))


def sci_target(which: Int):
    external_call["mc_sci_target", NoneType](Int32(which))


def sci_split_exists() -> Bool:
    return external_call["mc_sci_split_exists", Int32]() != 0


def sci_minimap_create() -> Bool:
    return external_call["mc_sci_minimap_create", Int32]() != 0


def sci_minimap_rect(x: Int, y: Int, w: Int, h: Int):
    external_call["mc_sci_minimap_rect", NoneType](Int32(x), Int32(y), Int32(w), Int32(h))


def sci_minimap_show(visible: Bool):
    external_call["mc_sci_minimap_show", NoneType](Int32(1) if visible else Int32(0))


def sci_minimap_exists() -> Bool:
    return external_call["mc_sci_minimap_exists", Int32]() != 0


def sci_focus():
    external_call["mc_sci_focus", NoneType]()


def sci_has_focus() -> Bool:
    return external_call["mc_sci_has_focus", Int32]() != 0


def sci_set_text(var text: String):
    var n = text.byte_length()
    if n == 0:
        external_call["mc_sci_clear", NoneType]()
    else:
        external_call["mc_sci_set_text", NoneType](text.unsafe_ptr(), Int32(n))


def sci_get_text(buf: List[Byte]) -> String:
    var n = Int(external_call["mc_sci_get_text", Int32](buf.unsafe_ptr(), Int32(len(buf)) - 1))
    if n < 0:
        n = 0
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))





def sci_add_text(var text: String):
    external_call["mc_sci_add_text", NoneType](text.unsafe_ptr(), Int32(text.byte_length()))


def sci_send(msg: Int, wp: Int, lp: Int) -> Int:
    return Int(
        external_call["mc_sci_send", Int64](
            UInt32(msg), Int64(wp), Int64(lp)
        )
    )


def sci_apply_styles(
    starts: List[Int32], lengths: List[Int32], styles: List[Int32], count: Int
):
    external_call["mc_sci_apply_styles", Int32](
        starts.unsafe_ptr(), lengths.unsafe_ptr(), styles.unsafe_ptr(), Int32(count)
    )


def sci_set_fold_levels(lines: List[Int32], levels: List[Int32], count: Int):
    external_call["mc_sci_set_fold_levels", Int32](
        lines.unsafe_ptr(), levels.unsafe_ptr(), Int32(count)
    )


def sci_eol_annot(line0: Int, text: String, style: Int):
    external_call["mc_sci_eol_annot", NoneType](
        Int32(line0), text.unsafe_ptr(), Int32(text.byte_length()), Int32(style)
    )


def sci_eol_annot_clear():
    external_call["mc_sci_eol_annot_clear", NoneType]()


def sci_style_set(
    style: Int,
    fg: UInt32,
    bg: UInt32,
    bold: Bool,
    italic: Bool,
    underline: Bool,
    font: String,
    size_px: Float32,
):
    external_call["mc_sci_style_set", NoneType](
        Int32(style),
        fg,
        bg,
        Int32(1) if bold else Int32(0),
        Int32(1) if italic else Int32(0),
        Int32(1) if underline else Int32(0),
        font.unsafe_ptr(),
        Int32(font.byte_length()),
        size_px,
    )


def sci_search(
    var needle: String, flags: Int, start: Int, end: Int, out_pair: List[Int32]
) -> Bool:
    return (
        external_call["mc_sci_search", Int32](
            needle.unsafe_ptr(),
            Int32(needle.byte_length()),
            Int32(flags),
            Int32(start),
            Int32(end),
            out_pair.unsafe_ptr(),

        )
        != 0
    )


def sci_replace_sel(var text: String):
    external_call["mc_sci_replace_sel", NoneType](text.unsafe_ptr(), Int32(text.byte_length()))


def sci_replace_target(var text: String):
    external_call["mc_sci_replace_target", Int32](
        text.unsafe_ptr(), Int32(text.byte_length())
    )


def sci_replace_one(
    var find: String, var repl: String, flags: Int, start: Int, end: Int, out_pair: List[Int32]
) -> Bool:
    return (
        external_call["mc_sci_replace_one", Int32](
            find.unsafe_ptr(),
            Int32(find.byte_length()),
            repl.unsafe_ptr(),
            Int32(repl.byte_length()),
            Int32(flags),
            Int32(start),
            Int32(end),
            out_pair.unsafe_ptr(),

        )
        != 0
    )


def sci_replace_all(
    var find: String, var repl: String, flags: Int, out_count: List[Int32]
) -> Bool:
    return (
        external_call["mc_sci_replace_all", Int32](
            find.unsafe_ptr(),
            Int32(find.byte_length()),
            repl.unsafe_ptr(),
            Int32(repl.byte_length()),
            Int32(flags),
            out_count.unsafe_ptr(),
        )
        != 0
    )


def sci_goto(line0: Int, col0: Int):
    external_call["mc_sci_goto", NoneType](Int32(line0), Int32(col0))


def sci_goto_line(line1: Int):
    external_call["mc_sci_goto_line", NoneType](Int32(line1))


def sci_get_caret(buf: List[Int32]):
    external_call["mc_sci_get_caret", NoneType](buf.unsafe_ptr())


def sci_caret_xy(buf: List[Int32]):
    external_call["mc_sci_caret_xy", NoneType](buf.unsafe_ptr())


def sci_scroll_info(buf: List[Int32]):
    external_call["mc_sci_scroll_info", NoneType](buf.unsafe_ptr())


def sci_set_scroll(first_line: Int, x_offset: Int):
    external_call["mc_sci_set_scroll", NoneType](Int32(first_line), Int32(x_offset))


def sci_get_line(line0: Int, buf: List[Byte]) -> String:
    var n = Int(external_call["mc_sci_get_line", Int32](Int32(line0), buf.unsafe_ptr(), Int32(len(buf))))
    if n <= 0:
        return String()
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))


# --- processes -------------------------------------------------------------
def term_start(cwd: String, cols: Int, rows: Int) -> Bool:
    return (
        external_call["mc_term_start", Int32](
            cwd.unsafe_ptr(), Int32(cwd.byte_length()), Int32(cols), Int32(rows)
        )
        != 0
    )


def term_start_ex(cwd: String, cols: Int, rows: Int, shell_kind: Int) -> Bool:
    return (
        external_call["mc_term_start_ex", Int32](
            cwd.unsafe_ptr(),
            Int32(cwd.byte_length()),
            Int32(cols),
            Int32(rows),
            Int32(shell_kind),
        )
        != 0
    )


def term_read(buf: List[Byte]) -> Int:
    return Int(external_call["mc_term_read", Int32](buf.unsafe_ptr(), Int32(len(buf))))


def term_write(var text: String) -> Int:
    return Int(
        external_call["mc_term_write", Int32](text.unsafe_ptr(), Int32(text.byte_length()))
    )


def term_running() -> Bool:
    return external_call["mc_term_running", Int32]() != 0


def term_resize(cols: Int, rows: Int):
    external_call["mc_term_resize", NoneType](Int32(cols), Int32(rows))


def term_stop():
    external_call["mc_term_stop", NoneType]()


def proc_start(cmdline: String, cwd: String) -> Int:
    return Int(
        external_call["mc_proc_start", Int32](
            cmdline.unsafe_ptr(), Int32(cmdline.byte_length()),
            cwd.unsafe_ptr(), Int32(cwd.byte_length()),
        )
    )


def proc_running(id: Int) -> Int:
    return Int(external_call["mc_proc_running", Int32](Int32(id)))


def proc_exit_code(id: Int) -> Int:
    return Int(external_call["mc_proc_exit_code", Int32](Int32(id)))


def proc_read(id: Int, buf: List[Byte]) -> Int:
    return Int(
        external_call["mc_proc_read", Int32](Int32(id), buf.unsafe_ptr(), Int32(len(buf)))
    )


def proc_write(id: Int, var text: String) -> Int:
    return Int(
        external_call["mc_proc_write", Int32](
            Int32(id), text.unsafe_ptr(), Int32(text.byte_length())
        )
    )


def proc_kill(id: Int):
    external_call["mc_proc_kill", NoneType](Int32(id))


def proc_close(id: Int):
    external_call["mc_proc_close", NoneType](Int32(id))


# --- dialogs / clipboard / shell ------------------------------------------
def dialog_open_file(title: String, init_dir: String, buf: List[Byte]) -> String:
    var ok = external_call["mc_dialog_open_file", Int32](
        title.unsafe_ptr(), Int32(title.byte_length()),
        init_dir.unsafe_ptr(), Int32(init_dir.byte_length()),
        buf.unsafe_ptr(),
        Int32(len(buf)),
    )
    if ok == 0:
        return String()
    return _buf_to_string(buf)


def dialog_save_file(
    title: String, init_dir: String, default_name: String, buf: List[Byte]
) -> String:
    var ok = external_call["mc_dialog_save_file", Int32](
        title.unsafe_ptr(), Int32(title.byte_length()),
        init_dir.unsafe_ptr(), Int32(init_dir.byte_length()),
        default_name.unsafe_ptr(), Int32(default_name.byte_length()),
        buf.unsafe_ptr(),
        Int32(len(buf)),
    )
    if ok == 0:
        return String()
    return _buf_to_string(buf)


def dialog_pick_folder(title: String, init_dir: String, buf: List[Byte]) -> String:
    var ok = external_call["mc_dialog_pick_folder", Int32](
        title.unsafe_ptr(), Int32(title.byte_length()),
        init_dir.unsafe_ptr(), Int32(init_dir.byte_length()),
        buf.unsafe_ptr(),
        Int32(len(buf)),
    )
    if ok == 0:
        return String()
    return _buf_to_string(buf)


def _buf_to_string(buf: List[Byte]) -> String:
    var n = 0
    while n < len(buf) and buf[n] != 0:
        n += 1
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))


def clipboard_set(text: String):
    external_call["mc_clipboard_set", NoneType](text.unsafe_ptr(), Int32(text.byte_length()))


def clipboard_get(buf: List[Byte]) -> String:
    var n = Int(external_call["mc_clipboard_get", Int32](buf.unsafe_ptr(), Int32(len(buf))))
    if n <= 0:
        return String()
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))


def open_url(url: String):
    external_call["mc_open_url", NoneType](url.unsafe_ptr(), Int32(url.byte_length()))


def msgbox(title: String, text: String):
    external_call["mc_msgbox", NoneType](
        title.unsafe_ptr(), Int32(title.byte_length()),
        text.unsafe_ptr(), Int32(text.byte_length()),
    )


def time_ms() -> Int:
    return Int(external_call["mc_time_ms", Int64]())


def load_icon(path: String) -> Bool:
    return external_call["mc_load_icon", Int32](path.unsafe_ptr(), Int32(path.byte_length())) != 0


def sleep_ms(ms: Int):
    external_call["mc_sleep_ms", NoneType](Int32(ms))


# --- filesystem -------------------------------------------------------------
def fs_exists(path: String) -> Bool:
    return external_call["mc_fs_exists", Int32](path.unsafe_ptr(), Int32(path.byte_length())) != 0


def fs_is_dir(path: String) -> Bool:
    return external_call["mc_fs_is_dir", Int32](path.unsafe_ptr(), Int32(path.byte_length())) != 0


def fs_mtime(path: String) -> Int:
    return Int(external_call["mc_fs_mtime", Int64](path.unsafe_ptr(), Int32(path.byte_length())))


def fs_size(path: String) -> Int:
    return Int(external_call["mc_fs_size", Int64](path.unsafe_ptr(), Int32(path.byte_length())))


def fs_read(path: String) -> String:
    var size = fs_size(path)
    if size < 0:
        return String()
    if size > 64 * 1024 * 1024:
        size = 64 * 1024 * 1024
    var buf = List[Byte](length=size + 16, fill=0)
    var n = Int(
        external_call["mc_fs_read", Int32](
            path.unsafe_ptr(), Int32(path.byte_length()), buf.unsafe_ptr(), Int32(size)
        )
    )
    if n < 0:
        return String()
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))


def fs_write(path: String, data: String) -> Bool:
    return (
        external_call["mc_fs_write", Int32](
            path.unsafe_ptr(),
            Int32(path.byte_length()),
            data.unsafe_ptr(),
            Int32(data.byte_length()),
        )
        != 0
    )


def fs_mkdirs(path: String) -> Bool:
    return external_call["mc_fs_mkdirs", Int32](path.unsafe_ptr(), Int32(path.byte_length())) != 0


def fs_copy(src: String, dst: String) -> Bool:
    return (
        external_call["mc_fs_copy", Int32](
            src.unsafe_ptr(), Int32(src.byte_length()), dst.unsafe_ptr(), Int32(dst.byte_length())
        )
        != 0
    )


def fs_remove(path: String) -> Bool:
    return external_call["mc_fs_remove", Int32](path.unsafe_ptr(), Int32(path.byte_length())) != 0


def fs_list(dir: String) -> String:
    var cap = 1024 * 1024
    var buf = List[Byte](length=cap, fill=0)
    var n = Int(
        external_call["mc_fs_list", Int32](
            dir.unsafe_ptr(), Int32(dir.byte_length()), buf.unsafe_ptr(), Int32(cap)
        )
    )
    if n <= 0:
        return String()
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))


def fs_config_dir() -> String:
    var buf = List[Byte](length=1024, fill=0)
    _ = external_call["mc_fs_config_dir", Int32](buf.unsafe_ptr(), Int32(1024))
    return _buf_to_string(buf)


def fs_temp_dir() -> String:
    var buf = List[Byte](length=1024, fill=0)
    _ = external_call["mc_fs_temp_dir", Int32](buf.unsafe_ptr(), Int32(1024))
    return _buf_to_string(buf)


def getenv(name: String) -> String:
    var buf = List[Byte](length=2048, fill=0)
    var ok = external_call["mc_getenv", Int32](
        name.unsafe_ptr(), Int32(name.byte_length()), buf.unsafe_ptr(), Int32(2048)
    )
    if ok == 0:
        return String()
    return _buf_to_string(buf)


def which(name: String) -> String:
    var buf = List[Byte](length=2048, fill=0)
    var ok = external_call["mc_which", Int32](
        name.unsafe_ptr(), Int32(name.byte_length()), buf.unsafe_ptr(), Int32(2048)
    )
    if ok == 0:
        return String()
    return _buf_to_string(buf)


def confirm(title: String, text: String) -> Int:
    return Int(external_call["mc_confirm", Int32](
        title.unsafe_ptr(), Int32(title.byte_length()),
        text.unsafe_ptr(), Int32(text.byte_length()),
    ))

def get_cwd() -> String:
    var buf = List[Byte](length=1024, fill=0)
    var n = Int(external_call["mc_get_cwd", Int32](buf.unsafe_ptr(), Int32(len(buf))))
    if n <= 0:
        return String()
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))


def get_exe_dir() -> String:
    var buf = List[Byte](length=1024, fill=0)
    var n = Int(external_call["mc_get_exe_dir", Int32](buf.unsafe_ptr(), Int32(len(buf))))
    if n <= 0:
        return String()
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))


def fs_is_binary(path: String) -> Int:
    return Int(external_call["mc_fs_is_binary", Int32](path.unsafe_ptr(), Int32(path.byte_length())))


def proc_start_direct(exe: String, args: String, cwd: String) -> Int:
    return Int(
        external_call["mc_proc_start_direct", Int32](
            exe.unsafe_ptr(),
            Int32(exe.byte_length()),
            args.unsafe_ptr(),
            Int32(args.byte_length()),
            cwd.unsafe_ptr(),
            Int32(cwd.byte_length()),
        )
    )


def proc_run_direct_bytes(
    exe: String, args: String, cwd: String, timeout_ms: Int = 4000
) -> Tuple[Int, List[Byte], Int]:
    var cap = 256 * 1024
    var buf = List[Byte](length=cap, fill=0)
    var out_len = List[Int32](length=1, fill=0)
    var code = Int(
        external_call["mc_proc_run_direct", Int32](
            exe.unsafe_ptr(),
            Int32(exe.byte_length()),
            args.unsafe_ptr(),
            Int32(args.byte_length()),
            cwd.unsafe_ptr(),
            Int32(cwd.byte_length()),
            buf.unsafe_ptr(),
            Int32(cap),
            Int32(timeout_ms),
            out_len.unsafe_ptr(),
        )
    )
    return (code, buf^, Int(out_len[0]))


def proc_run_direct(
    exe: String, args: String, cwd: String, timeout_ms: Int = 4000
) -> Tuple[Int, String]:
    var r = proc_run_direct_bytes(exe, args, cwd, timeout_ms)
    var n = r[2]
    if n <= 0:
        return (r[0], String())
    return (r[0], String(unsafe_from_utf8=Span(unsafe_ptr=r[1].unsafe_ptr(), length=n)))


def proc_run_sync(cmdline: String, cwd: String, timeout_ms: Int = 4000) -> Tuple[Int, String]:
    var cap = 256 * 1024
    var buf = List[Byte](length=cap, fill=0)
    var code = Int(
        external_call["mc_proc_run_sync", Int32](
            cmdline.unsafe_ptr(),
            Int32(cmdline.byte_length()),
            cwd.unsafe_ptr(),
            Int32(cwd.byte_length()),
            buf.unsafe_ptr(),
            Int32(cap),
            Int32(timeout_ms),
        )
    )
    var n = 0
    while n < cap and buf[n] != 0:
        n += 1
    return (code, String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n)))


def arg_count() -> Int:
    return Int(external_call["mc_arg_count", Int32]())


def arg(i: Int, buf: List[Byte]) -> String:
    var n = Int(external_call["mc_arg", Int32](Int32(i), buf.unsafe_ptr(), Int32(len(buf))))
    if n <= 0:
        return String()
    return String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))