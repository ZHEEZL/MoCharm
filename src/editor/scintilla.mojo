"""Scintilla editor configuration and text access for MoCharm."""

from std.collections import List
from src.platform import host
from src.ui.theme import Theme
from src.editor.lexer import (
    LexResult,
    ST_KEYWORD,
    ST_TYPE,
    ST_STRING,
    ST_COMMENT,
    ST_OPERATOR,
    ST_FUNC,
    ST_DECORATOR,
    ST_SELF,
    ST_NUMBER,
)

comptime SCI_GETLENGTH = 2006
comptime SCI_GETCURRENTPOS = 2008
comptime SCI_REDO = 2011
comptime SCI_SELECTALL = 2013
comptime SCI_SETSAVEPOINT = 2014
comptime SCI_GOTOPOS = 2025
comptime SCI_SETTABWIDTH = 2036
comptime SCI_SETCODEPAGE = 2037
comptime SCI_STYLECLEARALL = 2050
comptime SCI_SETCARETFORE = 2069
comptime SCI_SETSELBACK = 2068
comptime SCI_SETSELFORE = 2067
comptime SCI_SETCARETLINEVISIBLE = 2096
comptime SCI_SETCARETLINEBACK = 2098
comptime SCI_GETMODIFY = 2159
comptime SCI_SETSEL = 2160
comptime SCI_EMPTYUNDOBUFFER = 2171
comptime SCI_UNDO = 2176
comptime SCI_CUT = 2177
comptime SCI_COPY = 2178
comptime SCI_PASTE = 2179
comptime SCI_CLEAR = 2180
comptime SCI_SETUSETABS = 2124
comptime SCI_GETLINECOUNT = 2154
comptime SCI_SETMARGINTYPEN = 2240
comptime SCI_SETMARGINWIDTHN = 2242
comptime SCI_SETWRAPMODE = 2268
comptime SCI_GETFIRSTVISIBLELINE = 2152
comptime SCI_SETFIRSTVISIBLELINE = 2613
comptime SCI_SETLINENUMBERS = 2284

comptime STYLE_DEFAULT = 32
comptime STYLE_LINENUMBER = 33


def _ref(c: UInt32) -> Int:
    return Int(((c & 0xFF) << 16) | (c & 0xFF00) | ((c >> 16) & 0xFF))


def configure(th: Theme, font: String, size_px: Float32, scale: Float32) -> None:
    host.sci_set_dark(th.is_dark)
    # Default style first, then propagate to every style id.
    host.sci_style_set(STYLE_DEFAULT, th.editor_fg, th.editor_bg, False, False, False, font, size_px)
    host.sci_send(SCI_STYLECLEARALL, 0, 0)

    host.sci_style_set(1, th.syn_keyword, th.editor_bg, True, False, False, font, size_px)
    host.sci_style_set(2, th.syn_type, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(3, th.syn_string, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(4, th.syn_comment, th.editor_bg, False, True, False, font, size_px)
    host.sci_style_set(5, th.syn_operator, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(6, th.syn_func, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(7, th.syn_decorator, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(8, th.syn_self, th.editor_bg, False, False, False, font, size_px)
    host.sci_style_set(9, th.syn_number, th.editor_bg, False, False, False, font, size_px)
    var small = size_px - Float32(1.0)
    if small < Float32(9.0):
        small = Float32(9.0)
    host.sci_style_set(STYLE_LINENUMBER, th.gutter_fg, th.gutter_bg, False, False, False, font, small)
    host.sci_style_set(37, th.gutter_fg, th.gutter_bg, False, False, False, font, small)

    host.sci_send(SCI_SETMARGINTYPEN, 0, 1)  # SC_MARGIN_NUMBER
    host.sci_send(SCI_SETMARGINWIDTHN, 0, Int(Float32(44) * scale))
    host.sci_send(SCI_SETMARGINWIDTHN, 1, 0)
    host.sci_send(SCI_SETMARGINWIDTHN, 2, 0)
    host.sci_send(SCI_SETTABWIDTH, 4, 0)
    host.sci_send(SCI_SETUSETABS, 0, 0)
    host.sci_send(SCI_SETWRAPMODE, 0, 0)
    host.sci_send(SCI_SETCARETFORE, _ref(th.caret), 0)
    host.sci_send(SCI_SETSELBACK, 1, _ref(th.select_bg))
    host.sci_send(SCI_SETCARETLINEVISIBLE, 1, 0)
    host.sci_send(SCI_SETCARETLINEBACK, _ref(th.cur_line), 0)


def set_text(text: String) -> None:
    host.sci_set_text(text)
    host.sci_send(SCI_EMPTYUNDOBUFFER, 0, 0)
    host.sci_send(SCI_SETSAVEPOINT, 0, 0)


def get_text() -> String:
    var n = Int(host.sci_send(SCI_GETLENGTH, 0, 0))
    var buf = List[Byte](length=n + 16, fill=0)
    return host.sci_get_text(buf)


def get_line_count() -> Int:
    return Int(host.sci_send(SCI_GETLINECOUNT, 0, 0))


def is_modified() -> Bool:
    return host.sci_send(SCI_GETMODIFY, 0, 0) != 0


def mark_saved() -> None:
    host.sci_send(SCI_SETSAVEPOINT, 0, 0)


def apply_lex(res: LexResult) -> None:
    host.sci_apply_styles(res.starts, res.lengths, res.styles, len(res.starts))


def goto_pos(pos: Int) -> None:
    host.sci_send(SCI_GOTOPOS, pos, 0)


def goto_line_col(line1: Int, col1: Int) -> None:
    var ln = line1
    if ln < 1:
        ln = 1
    var cl = col1
    if cl < 1:
        cl = 1
    host.sci_goto(ln - 1, cl - 1)


def get_top_line() -> Int:
    return Int(host.sci_send(SCI_GETFIRSTVISIBLELINE, 0, 0))


def set_top_line(line: Int) -> None:
    var ln = line
    if ln < 0:
        ln = 0
    host.sci_send(SCI_SETFIRSTVISIBLELINE, ln, 0)


def get_pos() -> Int:
    return Int(host.sci_send(SCI_GETCURRENTPOS, 0, 0))


def undo() -> None:
    _ = host.sci_send(SCI_UNDO, 0, 0)


def redo() -> None:
    _ = host.sci_send(SCI_REDO, 0, 0)


def cut() -> None:
    _ = host.sci_send(SCI_CUT, 0, 0)


def copy() -> None:
    _ = host.sci_send(SCI_COPY, 0, 0)


def paste() -> None:
    _ = host.sci_send(SCI_PASTE, 0, 0)


def clear_sel() -> None:
    _ = host.sci_send(SCI_CLEAR, 0, 0)


def select_all() -> None:
    _ = host.sci_send(SCI_SELECTALL, 0, 0)


def set_save_marker() -> None:
    _ = host.sci_send(SCI_SETSAVEPOINT, 0, 0)
