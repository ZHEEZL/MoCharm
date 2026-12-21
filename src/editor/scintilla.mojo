"""Scintilla editor configuration and text access for moJoJo."""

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
comptime SCI_EMPTYUNDOBUFFER = 2175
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

# folding / braces / multiple selection / line endings
comptime SCI_SETFOLDLEVEL = 2222
comptime SCI_SETFOLDFLAGS = 2233
comptime SCI_TOGGLEFOLD = 2231
comptime SCI_GETFOLDLEVEL = 2223
comptime SCI_SETMARGINMASKN = 2244
comptime SCI_SETMARGINSENSITIVEN = 2246
comptime SCI_SETMARGINBACKN = 2250
comptime SCI_SETFOLDMARGINCOLOUR = 2290
comptime SCI_SETFOLDMARGINHICOLOUR = 2291
comptime SCI_MARKERDEFINE = 2040
comptime SCI_MARKERSETFORE = 2041
comptime SCI_MARKERSETBACK = 2042
comptime SCI_BRACEHIGHLIGHT = 2351
comptime SCI_BRACEBADLIGHT = 2352
comptime SCI_BRACEMATCH = 2353
comptime SCI_SETTABINDENTS = 2260
comptime SCI_SETBACKSPACEUNINDENTS = 2262
comptime SCI_SETMULTIPLESELECTION = 2563
comptime SCI_SETADDITIONALSELECTIONTYPING = 2565
comptime SCI_SETMULTIPASTE = 2614
comptime SCI_SETCARETWIDTH = 2188
comptime SCI_SETREADONLY = 2171
comptime SCI_SETHSCROLLBAR = 2130
comptime SCI_SETVSCROLLBAR = 2280
comptime SCI_SETSCROLLWIDTH = 2274
comptime SCI_SETZOOM = 2373
comptime SCI_REPLACESEL = 2170
comptime SCI_GETLINEINDENTATION = 2127
comptime SCI_GETLINEINDENTPOSITION = 2128
comptime SCI_GETCURLINE = 2027
comptime SCI_POSITIONFROMLINE = 2167
comptime SCI_GETANCHOR = 2009
comptime SCI_GETEOLMODE = 2030
comptime SCI_SETEOLMODE = 2031
comptime SCI_CONVERTEOLS = 2029
comptime SCI_LINEFROMPOSITION = 2166
comptime SCI_GETLINEENDPOSITION = 2136
comptime SCI_GETCHARAT = 2007
comptime SCI_INSERTTEXT = 2003
comptime SCI_SETEMPTYSELECTION = 2556
comptime SCI_GETSELECTIONSTART = 2143
comptime SCI_GETSELECTIONEND = 2145
# Inline diagnostics: indicator 0 = error squiggle, 1 = warning squiggle.
# Numbers verified against Scintilla.h (build/Scintilla.h).
comptime SCI_INDICSETSTYLE = 2080
comptime SCI_INDICSETFORE = 2082
comptime SCI_INDICSETALPHA = 2523
comptime SCI_SETINDICATORCURRENT = 2500
comptime SCI_INDICATORFILLRANGE = 2504
comptime SCI_INDICATORCLEARRANGE = 2505
comptime INDIC_SQUIGGLE = 1
comptime INDIC_ERROR = 0
comptime INDIC_WARNING = 1

comptime SC_MARGIN_SYMBOL = 0
comptime SC_MARGIN_COLOUR = 6
comptime SC_MASK_FOLDERS = 0xFE000000
# Scintilla folding marker numbers (see Scintilla.h SC_MARKNUM_FOLDER*).
comptime SC_MARKNUM_FOLDEREND = 25
comptime SC_MARKNUM_FOLDEROPENMID = 26
comptime SC_MARKNUM_FOLDERMIDTAIL = 27
comptime SC_MARKNUM_FOLDERTAIL = 28
comptime SC_MARKNUM_FOLDERSUB = 29
comptime SC_MARKNUM_FOLDER = 30
comptime SC_MARKNUM_FOLDEROPEN = 31
comptime SC_MARK_BOXMINUS = 14
comptime SC_MARK_BOXPLUS = 12
comptime SC_MARK_VLINE = 9
comptime SC_MARK_LCORNER = 10
comptime SC_MARK_TCORNER = 11
comptime SC_FOLDLEVELHEADERFLAG = 0x2000
comptime SC_FOLDLEVELBASE = 0x400
comptime SC_FOLDFLAG_LINEAFTER_CONTRACTED = 0x10
comptime SC_FOLDFLAG_LINEAFTER_EXPANDED = 0x08

comptime STYLE_DEFAULT = 32
comptime STYLE_LINENUMBER = 33
comptime STYLE_BRACELIGHT = 34
comptime STYLE_BRACEBAD = 35
comptime STYLE_FOLDMARGIN = 39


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
    # margin 2: folding symbols. SC_MARGIN_COLOUR (6) is required for
    # SCI_SETMARGINBACKN to take effect; with SC_MARGIN_SYMBOL the margin keeps
    # the system 3DFace colour (white on a dark theme).
    host.sci_send(SCI_SETMARGINTYPEN, 2, SC_MARGIN_COLOUR)
    host.sci_send(SCI_SETMARGINMASKN, 2, SC_MASK_FOLDERS)
    host.sci_send(SCI_SETMARGINWIDTHN, 2, Int(Float32(16) * scale))
    host.sci_send(SCI_SETMARGINSENSITIVEN, 2, 1)
    host.sci_send(SCI_SETMARGINBACKN, 2, _ref(th.gutter_bg))
    host.sci_send(SCI_SETFOLDMARGINCOLOUR, 1, _ref(th.gutter_bg))
    host.sci_send(SCI_SETFOLDMARGINHICOLOUR, 1, _ref(th.gutter_bg))
    # Folding markers: Scintilla uses fixed marker numbers 25..31 for these.
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDER, SC_MARK_BOXPLUS)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDEROPEN, SC_MARK_BOXMINUS)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDERSUB, SC_MARK_VLINE)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDERTAIL, SC_MARK_LCORNER)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDERMIDTAIL, SC_MARK_TCORNER)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDEREND, SC_MARK_BOXPLUS)
    host.sci_send(SCI_MARKERDEFINE, SC_MARKNUM_FOLDEROPENMID, SC_MARK_BOXMINUS)
    host.sci_send(SCI_MARKERSETFORE, SC_MARKNUM_FOLDER, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDER, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETFORE, SC_MARKNUM_FOLDEROPEN, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDEROPEN, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDERSUB, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDERTAIL, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDERMIDTAIL, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETFORE, SC_MARKNUM_FOLDEREND, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDEREND, _ref(th.gutter_fg))
    host.sci_send(SCI_MARKERSETFORE, SC_MARKNUM_FOLDEROPENMID, _ref(th.gutter_bg))
    host.sci_send(SCI_MARKERSETBACK, SC_MARKNUM_FOLDEROPENMID, _ref(th.gutter_fg))
    host.sci_send(SCI_SETFOLDFLAGS, SC_FOLDFLAG_LINEAFTER_CONTRACTED | SC_FOLDFLAG_LINEAFTER_EXPANDED, 0)
    # brace highlight styles
    host.sci_style_set(STYLE_BRACELIGHT, th.accent, th.editor_bg, True, False, False, font, size_px)
    host.sci_style_set(STYLE_BRACEBAD, th.error, th.editor_bg, True, False, False, font, size_px)
    host.sci_send(SCI_SETTABWIDTH, 4, 0)
    host.sci_send(SCI_SETUSETABS, 0, 0)
    host.sci_send(SCI_SETTABINDENTS, 1, 0)
    host.sci_send(SCI_SETBACKSPACEUNINDENTS, 1, 0)
    host.sci_send(SCI_SETWRAPMODE, 0, 0)
    host.sci_send(SCI_SETCARETFORE, _ref(th.caret), 0)
    host.sci_send(SCI_SETSELBACK, 1, _ref(th.select_bg))
    host.sci_send(SCI_SETCARETLINEVISIBLE, 1, 0)
    host.sci_send(SCI_SETCARETLINEBACK, _ref(th.cur_line), 0)
    # multiple selections: Ctrl+Click adds a cursor, typing goes to all
    host.sci_send(SCI_SETMULTIPLESELECTION, 1, 0)
    host.sci_send(SCI_SETADDITIONALSELECTIONTYPING, 1, 0)
    host.sci_send(SCI_SETMULTIPASTE, 1, 0)


def configure_minimap(th: Theme, font: String) -> None:
    # Minimap: a read-only view of the same document, tiny and chrome-free.
    # Scintilla keeps styles per view, so this only affects the minimap.
    var tiny = Float32(3.0)
    host.sci_set_dark(th.is_dark)
    host.sci_style_set(STYLE_DEFAULT, th.editor_fg, th.editor_bg, False, False, False, font, tiny)
    host.sci_send(SCI_STYLECLEARALL, 0, 0)
    host.sci_style_set(1, th.syn_keyword, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(2, th.syn_type, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(3, th.syn_string, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(4, th.syn_comment, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(5, th.syn_operator, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(6, th.syn_func, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(7, th.syn_decorator, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(8, th.syn_self, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(9, th.syn_number, th.editor_bg, False, False, False, font, tiny)
    host.sci_style_set(STYLE_LINENUMBER, th.gutter_fg, th.gutter_bg, False, False, False, font, tiny)
    host.sci_send(SCI_SETMARGINWIDTHN, 0, 0)
    host.sci_send(SCI_SETMARGINWIDTHN, 1, 0)
    host.sci_send(SCI_SETMARGINWIDTHN, 2, 0)
    host.sci_send(SCI_SETWRAPMODE, 0, 0)
    host.sci_send(SCI_SETCARETLINEVISIBLE, 0, 0)
    host.sci_send(SCI_SETCARETWIDTH, 0, 0)
    # Do not call SCI_SETREADONLY here: the read-only flag belongs to the shared
    # Document and would make the main editor read-only too. The host disables
    # the minimap window so it cannot take input.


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


def text_length() -> Int:
    return Int(host.sci_send(SCI_GETLENGTH, 0, 0))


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


def set_fold_levels(lines: List[Int32], levels: List[Int32], count: Int) -> None:
    host.sci_set_fold_levels(lines, levels, count)


def brace_highlight(pos: Int) -> None:
    _ = host.sci_send(SCI_BRACEHIGHLIGHT, pos, pos)


def brace_bad_light(pos: Int) -> None:
    _ = host.sci_send(SCI_BRACEBADLIGHT, pos, 0)


def brace_match(pos: Int) -> Int:
    return Int(host.sci_send(SCI_BRACEMATCH, pos, 0))


def toggle_fold(line0: Int) -> None:
    _ = host.sci_send(SCI_TOGGLEFOLD, line0, 0)


def get_eol_mode() -> Int:
    return Int(host.sci_send(SCI_GETEOLMODE, 0, 0))


def set_eol_mode(mode: Int) -> None:
    _ = host.sci_send(SCI_SETEOLMODE, mode, 0)


def line_from_position(pos: Int) -> Int:
    return Int(host.sci_send(SCI_LINEFROMPOSITION, pos, 0))


def char_at(pos: Int) -> Int:
    return Int(host.sci_send(SCI_GETCHARAT, pos, 0))


def insert_at_caret(text: String) -> None:
    # SCI_ADDTEXT inserts at the current position and moves the caret past it.
    host.sci_add_text(text)


def replace_sel(text: String) -> None:
    # SCI_REPLACESEL replaces the selection (or inserts at the caret) and
    # keeps the undo history intact.
    host.sci_replace_sel(text)


def get_anchor() -> Int:
    return Int(host.sci_send(SCI_GETANCHOR, 0, 0))


def line_indent(line0: Int) -> Int:
    return Int(host.sci_send(SCI_GETLINEINDENTATION, line0, 0))


def line_indent_position(line0: Int) -> Int:
    return Int(host.sci_send(SCI_GETLINEINDENTPOSITION, line0, 0))


def position_from_line(line0: Int) -> Int:
    return Int(host.sci_send(SCI_POSITIONFROMLINE, line0, 0))


def set_sel(start: Int, end: Int) -> None:
    _ = host.sci_send(SCI_SETSEL, start, end)


def get_sel_start() -> Int:
    return Int(host.sci_send(SCI_GETSELECTIONSTART, 0, 0))


def get_sel_end() -> Int:
    return Int(host.sci_send(SCI_GETSELECTIONEND, 0, 0))


def configure_diagnostics(th: Theme) -> None:
    # Squiggle indicators for inline diagnostics (error = 0, warning = 1).
    host.sci_send(SCI_INDICSETSTYLE, INDIC_ERROR, INDIC_SQUIGGLE)
    host.sci_send(SCI_INDICSETFORE, INDIC_ERROR, _ref(th.error))
    host.sci_send(SCI_INDICSETSTYLE, INDIC_WARNING, INDIC_SQUIGGLE)
    host.sci_send(SCI_INDICSETFORE, INDIC_WARNING, _ref(th.warning))


def clear_diagnostics(length: Int) -> None:
    # Clear both diagnostic indicators over the whole document.
    if length <= 0:
        return
    host.sci_send(SCI_SETINDICATORCURRENT, INDIC_ERROR, 0)
    host.sci_send(SCI_INDICATORCLEARRANGE, 0, length)
    host.sci_send(SCI_SETINDICATORCURRENT, INDIC_WARNING, 0)
    host.sci_send(SCI_INDICATORCLEARRANGE, 0, length)


def mark_diagnostic(start: Int, length: Int, severity: Int) -> None:
    if length <= 0 or start < 0:
        return
    var ind = INDIC_ERROR if severity == 0 else INDIC_WARNING
    host.sci_send(SCI_SETINDICATORCURRENT, ind, 0)
    host.sci_send(SCI_INDICATORFILLRANGE, start, length)
