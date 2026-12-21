"""The moJoJo application: state, event handling, rendering, actions."""

from std.collections import List
from src.platform import host
from src.ui.theme import Theme, make_theme, apply_accent, parse_hex_color, theme_count, theme_name
from src.ui.model import (
    MB_H,
    TB_H,
    SB_H,
    ACTBAR_W,
    TABBAR_H,
    PANEL_HEAD_H,
    BODY_TOP,
    TREE_ROW_H,
    DIAG_ROW_H,
    POPUP_MENU,
    POPUP_CONFIG,
    POPUP_SETTINGS,
    POPUP_ABOUT,
    POPUP_GOTO,
    A_NONE,
    A_MENU_FILE,
    A_MENU_EDIT,
    A_MENU_VIEW,
    A_MENU_RUN,
    A_MENU_HELP,
    A_RUN,
    A_BUILD,
    A_STOP,
    A_RUN_EXE,
    A_CONFIG_COMBO,
    A_CONFIG_SET,
    A_ACT_FILES,
    A_ACT_RUN,
    A_ACT_SETTINGS,
    A_OPEN_FOLDER,
    A_REFRESH_TREE,
    A_TAB,
    A_TAB_CLOSE,
    A_TREE,
    A_PANEL_TAB,
    A_PANEL_CLOSE,
    A_DIAG,
    A_START_OPEN,
    A_START_NEW,
    A_START_FOLDER,
    A_NEW,
    A_OPEN_FILE,
    A_SAVE,
    A_SAVE_AS,
    A_CLOSE_TAB,
    A_EXIT,
    A_UNDO,
    A_REDO,
    A_CUT,
    A_COPY,
    A_PASTE,
    A_SELECT_ALL,
    A_TOGGLE_SIDEBAR,
    A_TOGGLE_PANEL,
    A_TOGGLE_THEME,
    A_FONT_UP,
    A_FONT_DOWN,
    A_FONT_RESET,
    A_ABOUT,
    A_GITHUB,
    A_SETTINGS,
    A_DLG_CLOSE,
    A_DLG_THEME_DARK,
    A_DLG_THEME_LIGHT,
    A_DLG_THEME_NEXT,
    A_DLG_ACCENT_FIELD,
    A_DLG_ACCENT_APPLY,
    A_DLG_ACCENT_RESET,
    A_DLG_FONT_MINUS,
    A_DLG_FONT_PLUS,
    A_DLG_BROWSE_SDK,
    A_DLG_AUTODETECT,
    A_DLG_CONFIG_DEBUG,
    A_DLG_CONFIG_RELEASE,
    A_DLG_APPLY,
    A_DLG_FIELD_SDK,
    A_DLG_FIELD_FONT,
    A_DLG_ABOUT_CLOSE,
    A_DLG_FONT_RESET,
    A_DRAG_SIDEBAR,
    A_DRAG_PANEL,
    A_FIND_OPEN,
    A_FIND_REPLACE,
    A_FIND_NEXT,
    A_FIND_PREV,
    A_FIND_CLOSE,
    A_FIND_FIELD,
    A_REPL_FIELD,
    A_FIND_CASE,
    A_REPLACE_ONE,
    A_REPLACE_ALL,
    A_FIND_REGEX,
    A_GOTO_OPEN,
    A_GOTO_FIELD,
    A_GOTO_APPLY,
    A_GOTO_CLOSE,
    A_EOL_TOGGLE,
    A_TOGGLE_SPLIT,
    A_TOGGLE_MINIMAP,
    A_START_RECENT,
    A_START_TEMPLATE,
    A_START_CLONE,
    A_START_SDK,
    A_CLONE_FIELD,
    A_CLONE_APPLY,
    A_CLONE_CLOSE,
    POPUP_CLONE,
    A_SEARCH_FIELD,
    A_SEARCH_RUN,
    A_SEARCH_CASE,
    A_SEARCH_HIT,
    A_SEARCH_CLEAR,
    A_TERM_START,
    A_TERM_FIELD,
    A_COMPLETE_OPEN,
    A_COMPLETE_PICK,
    A_GOTO_DEF,
    A_HOVER_DOC,
    A_FIND_USAGES,
    A_RENAME_OPEN,
    A_RENAME_FIELD,
    A_RENAME_APPLY,
    A_RENAME_CLOSE,
    A_FORMAT_DOC,
    A_QUICK_FIX,
    POPUP_COMPLETE,
    POPUP_HOVER,
    POPUP_RENAME,
    POPUP_SIG,
    Tab,
    Hit,
    PopupItem,
    menu_item,
    menu_sep,
)
from src.graphics.canvas import (
    Canvas,
    FONT_UI,
    FONT_MONO,
    LEFT,
    CENTER,
    RIGHT,
    VCENTER,
    ELLIPSIS,
    WRAP,
)
from src.ui import icons
from src.editor import scintilla
from src.editor.lexer import lex, compute_fold_levels
from src.core.paths import dir_name, file_name, join, stem, ext_lower, path_eq
from src.core.util import (
    split_lines,
    substr,
    str_find,
    str_strip,
    str_ends_with,
    bytes_to_string,
    utf8_append,
    utf8_pop,
    strip_bom,
    strip_ansi,
    with_alpha,
    spaces,
)
from src.settings.settings import (
    Settings,
    load_settings,
    save_settings,
    load_session,
    save_session,
    recent_list,
    recent_add,
    write_lock,
    clear_lock,
    crashed_last_run,
    save_recovery,
    load_recovery,
    clear_recovery,
    Session,
)
from src.workspace.project import Project, TreeRow
from src.workspace.search import Match, search_project, find_usages, rename_in_project
from src.language.index import Symbol, index_project, index_file, index_text, find_symbol, completions, word_at
from src.language.format import format_mojo
from src.language.imports import import_diagnostics
from src.compiler.sdk import Sdk, detect_sdk
from src.compiler.runner import (
    Job,
    empty_job,
    start_job,
    poll_job,
    kill_job,
    run_file_command,
    build_command,
    clone_command,
    copy_runtime_dlls,
    quote,
    JOB_NONE,
    JOB_RUN_FILE,
    JOB_BUILD,
    JOB_CLONE,
    JOB_RUN_EXE,
)
from src.compiler.diagnostics import (
    Diag,
    parse_diagnostics,
    count_errors,
    count_warnings,
)


def find_hit(hits: List[Hit], x: Int, y: Int) -> Int:
    var i = len(hits) - 1
    while i >= 0:
        if x >= hits[i].x and x < hits[i].x + hits[i].w and y >= hits[i].y and y < hits[i].y + hits[i].h:
            return i
        i -= 1
    return -1


def detect_eol(text: String) -> Int:
    # Scintilla SC_EOL_CRLF = 0, SC_EOL_LF = 2. Default to CRLF on Windows
    # when the file has no line break yet.
    var n = text.byte_length()
    var i = 0
    while i < n:
        if Int(text.unsafe_ptr()[i]) == 10:
            if i > 0 and Int(text.unsafe_ptr()[i - 1]) == 13:
                return 0
            return 2
        i += 1
    return 0


def eol_label(mode: Int) -> String:
    if mode == 2:
        return "LF"
    return "CRLF"


def clamp_int(v: Int, lo: Int, hi: Int) -> Int:
    if v < lo:
        return lo
    if v > hi:
        return hi
    return v


def config_label(cfg: Int) -> String:
    if cfg != 0:
        return "Release"
    return "Debug"


struct App(Movable):
    var settings: Settings
    var theme: Theme
    var sdk: Sdk
    var project: Project
    var tabs: List[Tab]
    var active: Int
    var diags: List[Diag]
    var import_diags: List[Diag]
    var job: Job
    var job_len: Int
    var last_exe: String
    var pending_exe: String
    var hits: List[Hit]
    var popup_hits: List[Hit]
    var hot: Int
    var popup_hot: Int
    var mx: Int
    var my: Int
    var popup_mx: Int
    var popup_my: Int
    var w: Int
    var h: Int
    var dirty: Bool
    var title: String
    var sidebar_open: Bool
    var sidebar_w: Int
    var panel_open: Bool
    var panel_h: Int
    var panel_h_cur: Int
    var bottom_tab: Int
    var drag: Int
    var drag_x: Int
    var drag_y: Int
    var drag_val: Int
    var popup_kind: Int
    var popup_x: Int
    var popup_y: Int
    var popup_w: Int
    var popup_h: Int
    var popup_items: List[PopupItem]
    var menu_which: Int
    var field_focus: Int
    var edit_sdk: String
    var edit_font: String
    var edit_accent: String
    var quit_requested: Bool
    var frame_no: Int
    var sci_x: Int
    var sci_y: Int
    var sci_w: Int
    var sci_h: Int
    var sci_visible: Bool
    var want_sci_focus: Bool
    var dump_path: String
    var status_msg: String
    var dpi: Int
    var animating: Bool
    var find_open: Bool
    var find_replace: Bool
    var find_text: String
    var repl_text: String
    var find_focus: Int
    var find_case: Bool
    var find_regex: Bool
    var find_msg: String
    var goto_text: String
    var goto_msg: String
    var clone_text: String
    var clone_msg: String
    var clone_busy: Bool
    var clone_target: String
    var tab_drag_idx: Int
    var tab_drag_x: Int
    var tab_drag_active: Bool
    var tab_drag_tw: Int
    var tab_drag_ed_x: Int
    var ext_check_ms: Int
    var recovery_ms: Int
    var symbols: List[Symbol]
    var index_root: String
    var complete_items: List[Symbol]
    var complete_prefix: String
    var complete_start: Int
    var hover_sym: Symbol
    var hover_on: Bool
    var sig_sym: Symbol
    var sig_arg: Int
    var autoclose_busy: Bool
    var split_on: Bool
    var split_x: Int
    var split_y: Int
    var split_w: Int
    var split_h: Int
    var split_visible: Bool
    var minimap_on: Bool
    var minimap_x: Int
    var minimap_y: Int
    var minimap_w: Int
    var minimap_h: Int
    var minimap_visible: Bool
    var welcome_on: Bool
    var welcome_w: Int
    var welcome_h: Int
    var welcome_hits: List[Hit]
    var welcome_hot: Int
    var welcome_mx: Int
    var welcome_my: Int
    var welcome_drawing: Bool
    var search_text: String
    var search_case: Bool
    var search_focus: Bool
    var search_msg: String
    var search_matches: List[Match]
    var search_scroll: Int
    var rename_text: String
    var rename_old: String
    var rename_msg: String
    var term_on: Bool
    var term_focus: Bool
    var term_out: String
    var term_raw: String
    var term_input: String

    def __init__(out self, st: Settings, sdk: Sdk):
        self.settings = st.copy()
        self.theme = make_theme(st.theme)
        if st.accent.byte_length() > 0:
            self.theme = apply_accent(self.theme, st.accent)
        self.sdk = sdk.copy()
        self.project = Project("", List[String](), List[TreeRow]())
        self.tabs = List[Tab]()
        self.active = -1
        self.diags = List[Diag]()
        self.import_diags = List[Diag]()
        self.job = empty_job()
        self.job_len = 0
        self.last_exe = ""
        self.pending_exe = ""
        self.hits = List[Hit]()
        self.popup_hits = List[Hit]()
        self.hot = -1
        self.popup_hot = -1
        self.mx = -1
        self.my = -1
        self.popup_mx = -1
        self.popup_my = -1
        self.w = 1200
        self.h = 800
        self.dirty = True
        self.title = ""
        self.sidebar_open = st.sidebar_open
        self.sidebar_w = 250
        self.panel_open = st.panel_open
        self.panel_h = 170
        self.panel_h_cur = 0
        self.bottom_tab = st.bottom_tab
        self.drag = 0
        self.drag_x = 0
        self.drag_y = 0
        self.drag_val = 0
        self.popup_kind = 0
        self.popup_x = 0
        self.popup_y = 0
        self.popup_w = 0
        self.popup_h = 0
        self.popup_items = List[PopupItem]()
        self.menu_which = -1
        self.field_focus = 0
        self.edit_sdk = ""
        self.edit_font = ""
        self.edit_accent = ""
        self.quit_requested = False
        self.frame_no = 0
        self.sci_x = -1
        self.sci_y = -1
        self.sci_w = -1
        self.sci_h = -1
        self.sci_visible = False
        self.want_sci_focus = False
        self.dump_path = host.getenv("MOJOJO_UI_DUMP")
        self.status_msg = ""
        self.dpi = 0
        self.animating = False
        self.find_open = False
        self.find_replace = False
        self.find_text = ""
        self.repl_text = ""
        self.find_focus = 0
        self.find_case = False
        self.find_regex = False
        self.find_msg = ""
        self.goto_text = ""
        self.goto_msg = ""
        self.clone_text = ""
        self.clone_msg = ""
        self.clone_busy = False
        self.clone_target = ""
        self.tab_drag_idx = -1
        self.tab_drag_x = 0
        self.tab_drag_active = False
        self.tab_drag_tw = 190
        self.tab_drag_ed_x = 0
        self.ext_check_ms = 0
        self.recovery_ms = 0
        self.symbols = List[Symbol]()
        self.index_root = ""
        self.complete_items = List[Symbol]()
        self.complete_prefix = ""
        self.complete_start = 0
        self.hover_sym = Symbol("", 0, "", 0, "", "")
        self.hover_on = False
        self.sig_sym = Symbol("", 0, "", 0, "", "")
        self.sig_arg = 0
        self.autoclose_busy = False
        self.split_on = False
        self.split_x = -1
        self.split_y = -1
        self.split_w = -1
        self.split_h = -1
        self.split_visible = False
        self.minimap_on = True
        self.minimap_x = -1
        self.minimap_y = -1
        self.minimap_w = -1
        self.minimap_h = -1
        self.minimap_visible = False
        self.welcome_on = False
        self.welcome_w = 0
        self.welcome_h = 0
        self.welcome_hits = List[Hit]()
        self.welcome_hot = -1
        self.welcome_mx = -1
        self.welcome_my = -1
        self.welcome_drawing = False
        self.search_text = ""
        self.search_case = False
        self.search_focus = False
        self.search_msg = ""
        self.search_matches = List[Match]()
        self.search_scroll = 0
        self.rename_text = ""
        self.rename_old = ""
        self.rename_msg = ""
        self.term_on = False
        self.term_focus = False
        self.term_out = ""
        self.term_raw = ""
        self.term_input = ""

    # ------------------------------------------------------------------ state

    def has_tab(self) -> Bool:
        return self.active >= 0 and self.active < len(self.tabs)

    def job_active(self) -> Bool:
        return self.job.kind != JOB_NONE and not self.job.done

    def _update_title(mut self) -> None:
        var t = "moJoJo"
        if self.has_tab():
            var tag = self.tabs[self.active].name
            if self.tabs[self.active].dirty:
                tag += " *"
            if self.project.root.byte_length() > 0:
                t = tag + " - " + self.project.name() + " - moJoJo"
            else:
                t = tag + " - moJoJo"
        if t != self.title:
            self.title = t
            host.set_title(t)

    def _save_session_state(self) -> None:
        var paths = List[String]()
        var act = 0
        for k in range(len(self.tabs)):
            if self.tabs[k].path.byte_length() > 0:
                if k == self.active:
                    act = len(paths)
                paths.append(self.tabs[k].path)
        if len(paths) == 0:
            act = 0
        save_session(paths, act, self.project.root)

    def _poll_caret(mut self) -> None:
        if not self.has_tab():
            return
        var b = List[Int32](length=4, fill=0)
        host.sci_get_caret(b)
        self.tabs[self.active].line = Int(b[0])
        self.tabs[self.active].col = Int(b[1])
        self.tabs[self.active].pos = Int(b[2])

    def refresh_lex(self) -> None:
        if not self.has_tab():
            return
        host.sci_target(0)
        var txt = scintilla.get_text()
        var lx = lex(txt)
        scintilla.apply_lex(lx)
        var folds = compute_fold_levels(txt)
        scintilla.set_fold_levels(folds[0], folds[1], len(folds[0]))
        self._update_braces()
        # the split view shares the document but has its own style/fold state
        if self.split_on and host.sci_split_exists():
            host.sci_target(1)
            scintilla.apply_lex(lx)
            scintilla.set_fold_levels(folds[0], folds[1], len(folds[0]))
            host.sci_target(0)
        if self.minimap_on and host.sci_minimap_exists():
            host.sci_target(2)
            scintilla.apply_lex(lx)
            host.sci_target(0)

    def _all_diags(self) -> List[Diag]:
        # Compiler diagnostics plus import-analysis warnings.
        var out = List[Diag]()
        for i in range(len(self.diags)):
            out.append(self.diags[i].copy())
        for i in range(len(self.import_diags)):
            out.append(self.import_diags[i].copy())
        return out^

    def _refresh_import_diags(mut self) -> None:
        # Re-check `from x import y` lines of the active buffer against the
        # project tree; unresolved modules become warnings.
        if not self.has_tab():
            self.import_diags = List[Diag]()
            return
        var path = self.tabs[self.active].path
        if path.byte_length() == 0:
            self.import_diags = List[Diag]()
            return
        var root = self.project.root
        if root.byte_length() == 0:
            root = dir_name(path)
        var text = scintilla.get_text()
        self.import_diags = import_diagnostics(root, path, text)

    def _apply_diag_marks(mut self) -> None:
        # Underline diagnostics of the active file in the editor (squiggles).
        if not self.has_tab():
            return
        host.sci_target(0)
        self._refresh_import_diags()
        var total = scintilla.text_length()
        scintilla.clear_diagnostics(total)
        var path = self.tabs[self.active].path
        if path.byte_length() == 0:
            return
        var lines = scintilla.get_line_count()
        var all = self._all_diags()
        for i in range(len(all)):
            var d = all[i].copy()
            if not path_eq(d.path, path):
                continue
            if d.line < 1 or d.line > lines:
                continue
            var start = scintilla.position_from_line(d.line - 1)
            var end = Int(host.sci_send(2136, d.line - 1, 0))  # SCI_GETLINEENDPOSITION
            var col_off = max(0, d.col - 1)
            var s = start + col_off
            if s >= end:
                s = start
            var length = min(end - s, max(1, 24))
            if length <= 0:
                continue
            scintilla.mark_diagnostic(s, length, d.severity)

    def reconfigure_editor(mut self) -> None:
        var scale = host.get_dpi_scale()
        scintilla.configure(self.theme, self.settings.editor_font, Float32(self.settings.font_size), scale)
        scintilla.configure_diagnostics(self.theme)
        if self.has_tab():
            self.refresh_lex()
            self._apply_diag_marks()
        self.dirty = True

    def _apply_theme(mut self) -> None:
        self.theme = make_theme(self.settings.theme)
        if self.settings.accent.byte_length() > 0:
            self.theme = apply_accent(self.theme, self.settings.accent)
        host.set_dark_title(self.theme.is_dark)
        self.reconfigure_editor()

    def _change_font(mut self, delta: Int) -> None:
        var fs = clamp_int(self.settings.font_size + delta, 9, 28)
        if fs != self.settings.font_size:
            self.settings.font_size = fs
            self.reconfigure_editor()
            save_settings(self.settings)
            self.status_msg = "Font size: " + String(fs) + " px"
            self.dirty = True
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()

    def _autoclose_after_char(mut self, pos: Int) -> None:
        # Called after a character was typed at `pos` (the position of the char).
        # Only acts on the main view. Pairs: ( ) [ ] { }
        if self.active < 0 or self.active >= len(self.tabs):
            return
        var ch = scintilla.char_at(pos)
        var close = ""
        if ch == 40:
            close = ")"
        elif ch == 91:
            close = "]"
        elif ch == 123:
            close = "}"
        if close.byte_length() > 0:
            # Insert the closing bracket right after the caret, then step back.
            self.autoclose_busy = True
            scintilla.set_sel(pos + 1, pos + 1)
            scintilla.insert_at_caret(close)
            scintilla.set_sel(pos + 1, pos + 1)
            self.autoclose_busy = False
            return
        if ch == 10 or ch == 13:
            # Scintilla already copies the previous line's indentation on Enter
            # (SCI_SETTABINDENTS), so do not add it again. Only the "Enter
            # between a pair" case needs help: put the closer on its own line
            # and leave the caret on an indented line in between.
            var line0 = scintilla.line_from_position(pos)
            var ind = scintilla.line_indent(line0)
            var after = scintilla.get_pos()
            var nxt = scintilla.char_at(after)
            if nxt == 41 or nxt == 93 or nxt == 125:
                var eol = "\r\n"
                if scintilla.get_eol_mode() != 0:
                    eol = "\n"
                var outer = spaces(ind)
                var inner = spaces(ind + 4)
                self.autoclose_busy = True
                scintilla.set_sel(after, after)
                scintilla.insert_at_caret(eol + outer)
                scintilla.set_sel(after, after)
                scintilla.insert_at_caret(inner)
                self.autoclose_busy = False

    def _update_braces(self) -> None:
        # Highlight the bracket pair at the caret, or mark it red when unmatched.
        var pos = scintilla.get_pos()
        var n = Int(host.sci_send(2006, 0, 0))  # SCI_GETLENGTH
        if n <= 0:
            return
        var ch = scintilla.char_at(pos)
        if ch == 40 or ch == 41 or ch == 91 or ch == 93 or ch == 123 or ch == 125:
            var m = scintilla.brace_match(pos)
            if m >= 0:
                scintilla.brace_highlight(pos)
                scintilla.brace_highlight(m)
            else:
                scintilla.brace_bad_light(pos)
            return
        if pos > 0:
            var prev = scintilla.char_at(pos - 1)
            if prev == 40 or prev == 41 or prev == 91 or prev == 93 or prev == 123 or prev == 125:
                var m2 = scintilla.brace_match(pos - 1)
                if m2 >= 0:
                    scintilla.brace_highlight(pos - 1)
                    scintilla.brace_highlight(m2)
                else:
                    scintilla.brace_bad_light(pos - 1)

    # ------------------------------------------------------------ find/replace

    def _find_flags(self) -> Int:
        # Scintilla search flags: SCS_CASEINSENSITIVE = 0x4, SCS_REGEXP = 0x200000.
        # "Aa" on means match case, which is Scintilla's default (no flag).
        var f = 0
        if not self.find_case:
            f |= 4
        if self.find_regex:
            f |= 0x200000
        return f

    def _find_open_bar(mut self, replace: Bool) -> None:
        if not self.has_tab():
            self.status_msg = "Open a file first"
            self.dirty = True
            return
        self.find_open = True
        self.find_replace = replace
        self.find_focus = 1
        self.find_msg = ""
        host.focus_main()
        self.dirty = True

    def _find_close_bar(mut self) -> None:
        self.find_open = False
        self.find_focus = 0
        self.find_msg = ""
        if self.sci_visible:
            host.sci_focus()
        self.dirty = True

    def _find_next(mut self, forward: Bool) -> None:
        if not self.has_tab() or self.find_text.byte_length() == 0:
            return
        var total = Int(host.sci_send(2006, 0, 0))  # SCI_GETLENGTH
        var caret = List[Int32](length=4, fill=0)
        host.sci_get_caret(caret)
        var pos = Int(caret[2])
        var pair = List[Int32](length=2, fill=0)
        var flags = self._find_flags()
        var needle = self.find_text.copy()
        var found = False
        if forward:
            found = host.sci_search(needle, flags, pos, total, pair)
            if not found and pos > 0:
                found = host.sci_search(needle, flags, 0, pos, pair)
        else:
            if pos > 0:
                found = host.sci_search(needle, flags, 0, pos, pair)
            if not found:
                found = host.sci_search(needle, flags, 0, total, pair)
        if found:
            host.sci_send(2160, Int(pair[0]), Int(pair[1]))  # SCI_SETSEL
            host.sci_send(2169, 0, 0)  # SCI_SCROLLCARET
            self.find_msg = ""
        else:
            self.find_msg = "No matches"
        self.dirty = True

    def _replace_one(mut self) -> None:
        if not self.has_tab() or self.find_text.byte_length() == 0:
            return
        var pair = List[Int32](length=2, fill=0)
        var total = Int(host.sci_send(2006, 0, 0))
        var caret = List[Int32](length=4, fill=0)
        host.sci_get_caret(caret)
        var pos = Int(caret[2])
        var flags = self._find_flags()
        var hit = host.sci_replace_one(self.find_text, self.repl_text, flags, pos, total, pair)
        if not hit and pos > 0:
            hit = host.sci_replace_one(self.find_text, self.repl_text, flags, 0, pos, pair)
        if hit:
            host.sci_send(2160, Int(pair[1]), Int(pair[1]))
            self.find_msg = ""
            self.refresh_lex()
        else:
            self.find_msg = "No matches"
        self.dirty = True

    def _replace_all(mut self) -> None:
        if not self.has_tab() or self.find_text.byte_length() == 0:
            return
        var cnt = List[Int32](length=1, fill=0)
        _ = host.sci_replace_all(self.find_text, self.repl_text, self._find_flags(), cnt)
        self.find_msg = "Replaced " + String(Int(cnt[0]))
        self.refresh_lex()
        self.dirty = True

    def _abs_path(self, path: String) -> String:
        var n = path.byte_length()
        if n == 0:
            return path
        if n >= 2 and Int(path.unsafe_ptr()[1]) == 58:
            return path
        if n >= 2 and Int(path.unsafe_ptr()[0]) == 92 and Int(path.unsafe_ptr()[1]) == 92:
            return path
        return join(host.get_cwd(), path)

    def _set_project(mut self, root: String) -> None:
        var r = self._abs_path(root)
        self.project = Project(r, List[String](), List[TreeRow]())
        self.project.refresh()
        self.settings.last_project = r
        recent_add(self.settings, r)
        save_settings(self.settings)
        self.sidebar_open = True
        self.status_msg = "Opened folder " + self.project.name()
        self.dirty = True
        self._save_session_state()
        # A project is open now: switch from the welcome window to the IDE.
        if self.welcome_on:
            self._hide_welcome()
        self._reindex()

    # ---------------------------------------------------- code intelligence

    def _reindex(mut self) -> None:
        # Build the symbol index for the open project (or the active file's folder).
        var root = self.project.root
        if root.byte_length() == 0 and self.has_tab():
            root = dir_name(self.tabs[self.active].path)
        if root.byte_length() == 0:
            self.symbols = List[Symbol]()
            self.index_root = ""
            return
        self.symbols = index_project(root)
        self.index_root = root

    def _complete_open(mut self) -> None:
        # Ctrl+Space: complete the identifier prefix before the caret.
        if not self.has_tab():
            return
        if len(self.symbols) == 0:
            self._reindex()
        var text = scintilla.get_text()
        var pos = scintilla.get_pos()
        var prefix = word_at(text, pos)
        var items = completions(self.symbols, prefix, 12)
        if len(items) == 0:
            self.status_msg = "No completions for \"" + prefix + "\""
            self.dirty = True
            return
        var nitems = len(items)
        self.complete_items = items^
        self.complete_prefix = prefix
        self.complete_start = pos - prefix.byte_length()
        self.popup_hot = 0
        self.popup_kind = POPUP_COMPLETE
        self.popup_w = 380
        self.popup_h = min(320, 12 + nitems * 24)
        # Place the popup under the caret line, clamped to the window.
        var px = self.sci_x + 60
        var py = self.sci_y + 40
        if px + self.popup_w > self.w - 10:
            px = self.w - self.popup_w - 10
        if py + self.popup_h > self.h - 10:
            py = self.h - self.popup_h - 10
        if px < 0:
            px = 0
        if py < 0:
            py = 0
        self.popup_x = px
        self.popup_y = py
        host.popup_show(px, py, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _complete_move(mut self, delta: Int) -> None:
        var n = len(self.complete_items)
        if n == 0:
            return
        var i = self.popup_hot + delta
        if i < 0:
            i = n - 1
        if i >= n:
            i = 0
        self.popup_hot = i
        self.draw_popup()

    def _complete_pick(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.complete_items):
            self.close_popup()
            return
        var nm = self.complete_items[idx].name
        var pos = scintilla.get_pos()
        # Replace the typed prefix with the full name (replace_sel deletes the
        # selection first; insert_at_caret would only insert at the caret).
        scintilla.set_sel(self.complete_start, pos)
        scintilla.replace_sel(nm)
        self.close_popup()
        self.status_msg = "Completed: " + nm
        self.dirty = True

    def _goto_definition(mut self) -> None:
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var word = word_at(text, scintilla.get_pos())
        if word.byte_length() == 0:
            self.status_msg = "No symbol under the caret"
            self.dirty = True
            return
        if len(self.symbols) == 0:
            self._reindex()
        var idx = find_symbol(self.symbols, word)
        if idx < 0:
            self.status_msg = "Definition not found: " + word
            self.dirty = True
            return
        var s = self.symbols[idx].copy()
        self.open_path(s.path)
        host.sci_goto(max(0, s.line - 1), 0)
        host.sci_focus()
        self.status_msg = "Definition: " + s.name + " -> " + file_name(s.path) + ":" + String(s.line)
        self.dirty = True

    def _hover_doc(mut self) -> None:
        # Show the signature and docstring of the symbol under the caret.
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var word = word_at(text, scintilla.get_pos())
        if word.byte_length() == 0:
            return
        if len(self.symbols) == 0:
            self._reindex()
        var idx = find_symbol(self.symbols, word)
        if idx < 0:
            self.status_msg = "No documentation for \"" + word + "\""
            self.dirty = True
            return
        self.hover_sym = self.symbols[idx].copy()
        self.hover_on = True
        self.popup_kind = POPUP_HOVER
        self.popup_w = 460
        self.popup_h = 96 if self.hover_sym.doc.byte_length() > 0 else 64
        var px = self.sci_x + 80
        var py = self.sci_y + 80
        if px + self.popup_w > self.w - 10:
            px = self.w - self.popup_w - 10
        if py + self.popup_h > self.h - 10:
            py = self.h - self.popup_h - 10
        if px < 0:
            px = 0
        if py < 0:
            py = 0
        self.popup_x = px
        self.popup_y = py
        host.popup_show(px, py, self.popup_w, self.popup_h)
        self.draw_popup()
        self.dirty = True

    def _quick_fix(mut self) -> None:
        # Ctrl+.: apply the compiler's first fix-it for the diagnostic on the
        # caret line (e.g. "did you mean 'helper'?").
        if not self.has_tab():
            return
        var path = self.tabs[self.active].path
        if path.byte_length() == 0:
            return
        var caret_line = scintilla.line_from_position(scintilla.get_pos()) + 1
        var best = -1
        for i in range(len(self.diags)):
            var d = self.diags[i].copy()
            if not path_eq(d.path, path):
                continue
            if d.fix_text.byte_length() == 0 or d.fix_line <= 0:
                continue
            if d.line == caret_line or d.fix_line == caret_line:
                best = i
                break
        if best < 0:
            self.status_msg = "No quick fix on this line"
            self.dirty = True
            return
        var d = self.diags[best].copy()
        var text = scintilla.get_text()
        var lines = split_lines(text)
        if d.fix_line < 1 or d.fix_line > len(lines) or d.fix_end_line < d.fix_line:
            self.status_msg = "Quick fix out of range"
            self.dirty = True
            return
        # Convert 1-based line:column spans to byte offsets.
        var start = 0
        for li in range(d.fix_line - 1):
            start += lines[li].byte_length() + 1
        start += max(0, d.fix_col - 1)
        var end = 0
        for li in range(d.fix_end_line - 1):
            end += lines[li].byte_length() + 1
        end += max(0, d.fix_end_col - 1)
        if end < start:
            end = start
        if end > text.byte_length():
            end = text.byte_length()
        var out = substr(text, 0, start) + d.fix_text + substr(text, end, text.byte_length())
        scintilla.set_text(out)
        scintilla.goto_pos(start + d.fix_text.byte_length())
        self.tabs[self.active].dirty = True
        self.tabs[self.active].text = out
        self.refresh_lex()
        # The fix invalidates the old diagnostics.
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._update_title()
        self.status_msg = "Applied fix: " + d.fix_text
        self.dirty = True

    def _format_document(mut self) -> None:
        # Edit > Format Document: conservative whitespace formatting of the
        # active buffer (the port has no mojo format binary).
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var fmt = format_mojo(text)
        if fmt == text:
            self.status_msg = "Already formatted"
            self.dirty = True
            return
        var pos = scintilla.get_pos()
        scintilla.set_text(fmt)
        scintilla.goto_pos(min(pos, fmt.byte_length()))
        self.tabs[self.active].dirty = True
        self.tabs[self.active].text = fmt
        self.refresh_lex()
        self._update_title()
        self.status_msg = "Formatted " + self.tabs[self.active].name
        self.dirty = True

    def _sig_arg_index(self, text: String, pos: Int) -> Int:
        # Number of top-level commas between the enclosing '(' and `pos`.
        var depth = 0
        var commas = 0
        var i = pos - 1
        while i >= 0:
            var c = Int(text.unsafe_ptr()[i])
            if c == 41:
                depth += 1
            elif c == 40:
                if depth == 0:
                    break
                depth -= 1
            elif c == 44 and depth == 0:
                commas += 1
            i -= 1
        return commas

    def _sig_after_char(mut self, pos: Int) -> None:
        # Signature help: typing '(' after a function name shows its signature;
        # ',' advances the argument index; ')' or Enter closes the card.
        var ch = scintilla.char_at(pos)
        if self.popup_kind == POPUP_SIG:
            if ch == 41 or ch == 10 or ch == 13:
                self.close_popup()
                return
            if ch == 44:
                var t0 = scintilla.get_text()
                self.sig_arg = self._sig_arg_index(t0, scintilla.get_pos())
                self.draw_popup()
                return
        if ch != 40:
            return
        var text = scintilla.get_text()
        var i = pos - 1
        while i >= 0 and Int(text.unsafe_ptr()[i]) == 32:
            i -= 1
        var e = i + 1
        while i >= 0:
            var c = Int(text.unsafe_ptr()[i])
            var ok = (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95
            if not ok:
                break
            i -= 1
        if e - (i + 1) <= 0:
            return
        var name = substr(text, i + 1, e)
        if len(self.symbols) == 0:
            self._reindex()
        var idx = find_symbol(self.symbols, name)
        var sym = Symbol("", 0, "", 0, "", "")
        if idx >= 0:
            sym = self.symbols[idx].copy()
        else:
            # Not in the project index (file outside the project folder or
            # not saved yet): look in the active file itself.
            var local = index_text(text, self.tabs[self.active].path)
            var li = find_symbol(local, name)
            if li >= 0:
                sym = local[li].copy()
        if sym.name.byte_length() == 0:
            return
        if sym.kind != 0:
            return
        self.sig_sym = sym.copy()
        self.sig_arg = 0
        self.popup_kind = POPUP_SIG
        self.popup_w = 480
        self.popup_h = 52
        var px = self.sci_x + 60
        var py = self.sci_y + 40
        if px + self.popup_w > self.w - 10:
            px = self.w - self.popup_w - 10
        if py + self.popup_h > self.h - 10:
            py = self.h - self.popup_h - 10
        if px < 0:
            px = 0
        if py < 0:
            py = 0
        self.popup_x = px
        self.popup_y = py
        host.popup_show(px, py, self.popup_w, self.popup_h)
        # Keep keyboard focus in the editor: the card is informational only.
        host.sci_focus()
        self.draw_popup()
        self.dirty = True

    def _draw_sig(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 8)
        c.outline(0, 0, pw, ph, th.border, 8)
        c.text(self.sig_sym.signature, 12, 6, pw - 24, 22, 12.0, 600, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        var hint = "arg " + String(self.sig_arg + 1) + "  |  " + file_name(self.sig_sym.path) + ":" + String(self.sig_sym.line)
        c.text(hint, 12, 28, pw - 24, 16, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

    def _project_root(self) -> String:
        # Project folder, unless the active file lives outside it (a file
        # opened from another folder): then search that file's own folder.
        var root = self.project.root
        if not self.has_tab():
            return root
        var p = self.tabs[self.active].path
        if p.byte_length() == 0:
            return root
        if root.byte_length() == 0:
            return dir_name(p)
        var low_r = root.lower()
        var low_p = p.lower()
        if low_p.byte_length() >= low_r.byte_length() and substr(low_p, 0, low_r.byte_length()) == low_r:
            return root
        return dir_name(p)

    def _find_usages(mut self) -> None:
        # Shift+F12: whole-word occurrences of the symbol under the caret in
        # the SEARCH panel tab.
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var word = word_at(text, scintilla.get_pos())
        if word.byte_length() == 0:
            self.status_msg = "No symbol under the caret"
            self.dirty = True
            return
        var root = self._project_root()
        if root.byte_length() == 0:
            self.status_msg = "Open a folder to find usages"
            self.dirty = True
            return
        self.search_matches = find_usages(root, word)
        self.search_scroll = 0
        self.search_text = word
        self.search_msg = (
            String(len(self.search_matches)) + " usage(s) of " + word
            if len(self.search_matches) > 0
            else "No usages for \"" + word + "\""
        )
        self.panel_open = True
        self.bottom_tab = 3
        self.settings.panel_open = True
        self.settings.bottom_tab = 3
        self.search_focus = False
        self.status_msg = self.search_msg
        self.dirty = True

    def _open_rename(mut self) -> None:
        # F2: rename the symbol under the caret across the project.
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var word = word_at(text, scintilla.get_pos())
        if word.byte_length() == 0:
            self.status_msg = "No symbol under the caret"
            self.dirty = True
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self.rename_old = word
        self.rename_text = word
        self.rename_msg = ""
        self.popup_hot = -1
        self.popup_kind = POPUP_RENAME
        self.popup_w = 360
        self.popup_h = 150
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(0, (self.h - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_rename(mut self) -> None:
        var new_word = str_strip(self.rename_text)
        if new_word.byte_length() == 0:
            self.rename_msg = "Enter a new name"
            self.draw_popup()
            return
        if new_word == self.rename_old:
            self.close_popup()
            return
        var root = self._project_root()
        if root.byte_length() == 0:
            self.rename_msg = "Open a folder to rename"
            self.draw_popup()
            return
        var n = rename_in_project(root, self.rename_old, new_word)
        self.close_popup()
        # Reload open tabs from disk so the editor shows the renamed text.
        for k in range(len(self.tabs)):
            var p = self.tabs[k].path
            if p.byte_length() > 0 and host.fs_exists(p) and not host.fs_is_dir(p):
                var fresh = host.fs_read(p)
                self.tabs[k].text = fresh
                self.tabs[k].mtime = host.fs_mtime(p)
                if k == self.active:
                    var pos = scintilla.get_pos()
                    scintilla.set_text(fresh)
                    scintilla.goto_pos(min(pos, fresh.byte_length()))
                    self.refresh_lex()
                self.tabs[k].dirty = False
        self._reindex()
        # Refresh the SEARCH panel if it was showing usages of the old name.
        if len(self.search_matches) > 0 and self.search_text == self.rename_old:
            self.search_matches = find_usages(root, new_word)
            self.search_text = new_word
            self.search_msg = String(len(self.search_matches)) + " usage(s) of " + new_word
        self.status_msg = "Renamed " + self.rename_old + " -> " + new_word + " (" + String(n) + " occurrence(s))"
        self.dirty = True

    # ------------------------------------------------------------ start screen

    def _create_project(mut self, template: Int) -> None:
        # Template 0 = Hello World, 1 = Benchmark, 2 = Package (lib + main).
        var buf = List[Byte](length=4096, fill=0)
        var parent = host.dialog_pick_folder("Choose a folder for the new project", self.settings.last_project, buf)
        if parent.byte_length() == 0:
            return
        var name = "hello-mojo"
        if template == 1:
            name = "bench-mojo"
        elif template == 2:
            name = "pkg-mojo"
        var root = join(parent, name)
        if not host.fs_mkdirs(root):
            host.msgbox("New project", "Could not create:\n" + root)
            return
        var main_src = String()
        if template == 0:
            main_src = "def main():\n    print(\"Hello, Mojo!\")\n"
        elif template == 1:
            main_src = (
                "from std.time import perf_counter_ns\n\n\n"
                + "def main():\n"
                + "    var t0 = perf_counter_ns()\n"
                + "    var total = 0\n"
                + "    for i in range(1_000_000):\n"
                + "        total += i\n"
                + "    var dt = perf_counter_ns() - t0\n"
                + "    print(\"sum =\", total)\n"
                + "    print(\"elapsed ms =\", dt / 1_000_000)\n"
            )
        else:
            main_src = (
                "from .lib import add\n\n\n"
                + "def main():\n"
                + "    print(\"2 + 3 =\", add(2, 3))\n"
            )
            _ = host.fs_write(join(root, "lib.mojo"), "def add(a: Int, b: Int) -> Int:\n    return a + b\n")
        _ = host.fs_write(join(root, "main.mojo"), main_src)
        self._set_project(root)
        self.open_path(join(root, "main.mojo"))
        self.status_msg = "Created project " + name

    def _open_recent(mut self, path: String) -> None:
        if not host.fs_is_dir(path):
            host.msgbox("Recent project", "Folder no longer exists:\n" + path)
            return
        self._set_project(path)

    def _open_clone(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.clone_text = ""
        self.clone_msg = ""
        self.clone_busy = False
        self.popup_hot = -1
        self.popup_kind = POPUP_CLONE
        self.popup_w = 460
        self.popup_h = 160
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(0, (self.h - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_clone(mut self) -> None:
        var url = str_strip(self.clone_text)
        if url.byte_length() == 0:
            self.clone_msg = "Enter a repository URL"
            self.dirty = True
            self.draw_popup()
            return
        if self.job_active():
            self.clone_msg = "A process is already running"
            self.dirty = True
            self.draw_popup()
            return
        # Target folder: last path segment of the URL, without ".git".
        var tail = url
        var slash = -1
        for k in range(tail.byte_length()):
            if Int(tail.unsafe_ptr()[k]) == 47 or Int(tail.unsafe_ptr()[k]) == 92:
                slash = k
        if slash >= 0:
            tail = substr(tail, slash + 1, tail.byte_length())
        if str_ends_with(tail.lower(), ".git"):
            tail = substr(tail, 0, tail.byte_length() - 4)
        if tail.byte_length() == 0:
            tail = "repo"
        var base = self.settings.last_project
        if base.byte_length() == 0:
            base = host.fs_config_dir()
        var target = join(base, tail)
        if host.fs_exists(target):
            self.clone_msg = "Folder already exists: " + target
            self.dirty = True
            self.draw_popup()
            return
        self.clone_target = target
        self.clone_busy = True
        self.clone_msg = "Cloning into " + target + "..."
        self.job = start_job(JOB_CLONE, "Cloning " + tail, clone_command(url, target), base)
        self._start_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.dirty = True
        self.draw_popup()
        if self.job.done:
            self._on_job_finished()

    def _open_sdk_setup(mut self) -> None:
        # Reuse the Settings dialog: the SDK path field is the first field.
        self.open_settings_dialog()
        self.field_focus = 1
        self.status_msg = "Set the Mojo SDK path (mojo.cmd) and press Apply"
        self.dirty = True
        self.draw_popup()

    def _load_file_tab(mut self, path: String) -> Int:
        var full = self._abs_path(path)
        for k in range(len(self.tabs)):
            if path_eq(self.tabs[k].path, full):
                return k
        if not host.fs_exists(full):
            return -1
        var text = strip_bom(host.fs_read(full))
        self.tabs.append(Tab(full, file_name(full), text, False, 1, 1, 0, 0, False, detect_eol(text), host.fs_mtime(full)))
        return len(self.tabs) - 1

    def open_path(mut self, path: String) -> None:
        var idx = self._load_file_tab(path)
        if idx < 0:
            self.status_msg = "Cannot open " + path
            self.dirty = True
            return
        self.activate(idx)
        self.status_msg = "Opened " + file_name(path)
        self._save_session_state()
        if self.welcome_on:
            self._hide_welcome()

    def _deactivate_active(mut self) -> None:
        if not self.has_tab():
            return
        self._poll_caret()
        self.tabs[self.active].text = scintilla.get_text()
        self.tabs[self.active].top_line = scintilla.get_top_line()

    def activate(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.tabs):
            self.active = -1
            self.dirty = True
            return
        if idx == self.active:
            host.sci_focus()
            return
        if self.active >= 0 and self.active < len(self.tabs):
            self._deactivate_active()
        self.active = idx
        var txt = self.tabs[idx].text
        scintilla.set_text(txt)
        scintilla.set_eol_mode(self.tabs[idx].eol)
        self.refresh_lex()
        self._apply_diag_marks()
        var pos = clamp_int(self.tabs[idx].pos, 0, txt.byte_length())
        scintilla.goto_pos(pos)
        scintilla.set_top_line(self.tabs[idx].top_line)
        self._poll_caret()
        self.want_sci_focus = True
        self._update_title()
        self.dirty = True

    def new_untitled(mut self) -> None:
        var n = 1
        while True:
            var candidate = "untitled-" + String(n) + ".mojo"
            var clash = False
            for k in range(len(self.tabs)):
                if self.tabs[k].name == candidate and self.tabs[k].path.byte_length() == 0:
                    clash = True
                    break
            if not clash:
                break
            n += 1
        var name = "untitled-" + String(n) + ".mojo"
        self.tabs.append(Tab("", name, "", False, 1, 1, 0, 0, True, 0, 0))
        self.activate(len(self.tabs) - 1)
        self.status_msg = "New file " + name
        if self.welcome_on:
            self._hide_welcome()
        self.dirty = True

    def _active_text(self) -> String:
        if self.has_tab():
            return scintilla.get_text()
        return String()

    def save_active(mut self) -> Bool:
        if not self.has_tab():
            return True
        var idx = self.active
        if self.tabs[idx].path.byte_length() == 0:
            return self.save_as_active()
        var text = scintilla.get_text()
        self.tabs[idx].eol = scintilla.get_eol_mode()
        if host.fs_write(self.tabs[idx].path, text):
            self.tabs[idx].mtime = host.fs_mtime(self.tabs[idx].path)
            self.tabs[idx].text = text
            self.tabs[idx].dirty = False
            self.status_msg = "Saved " + self.tabs[idx].name
            self._update_title()
            self._save_session_state()
            self.dirty = True
            return True
        host.msgbox("Save failed", "Could not write:\n" + self.tabs[idx].path)
        self.status_msg = "Save failed"
        self.dirty = True
        return False

    def save_as_active(mut self) -> Bool:
        if not self.has_tab():
            return False
        var idx = self.active
        var init_dir = self.project.root
        if init_dir.byte_length() == 0 and self.tabs[idx].path.byte_length() > 0:
            init_dir = dir_name(self.tabs[idx].path)
        var buf = List[Byte](length=4096, fill=0)
        var p = host.dialog_save_file("Save As", init_dir, self.tabs[idx].name, buf)
        if p.byte_length() == 0:
            return False
        if str_find(file_name(p), ".") < 0:
            p += ".mojo"
        var text = scintilla.get_text()
        if not host.fs_write(p, text):
            host.msgbox("Save failed", "Could not write:\n" + p)
            return False
        self.tabs[idx].path = p
        self.tabs[idx].name = file_name(p)
        self.tabs[idx].text = text
        self.tabs[idx].dirty = False
        self.tabs[idx].untitled = False
        self.tabs[idx].eol = scintilla.get_eol_mode()
        self.tabs[idx].mtime = host.fs_mtime(p)
        self.status_msg = "Saved " + self.tabs[idx].name
        if self.project.root.byte_length() > 0:
            self.project.refresh()
        self._update_title()
        self._save_session_state()
        self.dirty = True
        return True

    def open_file_dialog(mut self) -> None:
        var init_dir = self.project.root
        if init_dir.byte_length() == 0 and self.has_tab() and self.tabs[self.active].path.byte_length() > 0:
            init_dir = dir_name(self.tabs[self.active].path)
        var buf = List[Byte](length=4096, fill=0)
        var p = host.dialog_open_file("Open File", init_dir, buf)
        if p.byte_length() > 0:
            self.open_path(p)

    def open_folder_dialog(mut self) -> None:
        var buf = List[Byte](length=4096, fill=0)
        var p = host.dialog_pick_folder("Open Folder", self.project.root, buf)
        if p.byte_length() > 0:
            self._set_project(p)

    def close_tab(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.tabs):
            return
        if self.tabs[idx].dirty:
            var r = host.confirm(
                "Unsaved changes",
                "Save changes to \"" + self.tabs[idx].name + "\" before closing?",
            )
            if r < 0:
                return
            if r == 1:
                if self.active != idx:
                    self.activate(idx)
                if self.tabs[idx].untitled or self.tabs[idx].path.byte_length() == 0:
                    if not self.save_as_active():
                        return
                else:
                    if not self.save_active():
                        return
        var nt = List[Tab]()
        for k in range(len(self.tabs)):
            if k != idx:
                nt.append(self.tabs[k].copy())
        self.tabs = nt^
        self.active = -1
        self.active = -1
        if len(self.tabs) == 0:
            if self.sci_visible:
                host.sci_show(False)
                self.sci_visible = False
            self.want_sci_focus = False
            self._update_title()
            self._save_session_state()
            # Last tab closed: back to the welcome window, like PyCharm.
            self._show_welcome()
            self.dirty = True
            return
        var na = idx
        if na >= len(self.tabs):
            na = len(self.tabs) - 1
        self.active = -1
        self.activate(na)
        self._update_title()
        self._save_session_state()
        self.dirty = True

    def _autosave_recovery(mut self) -> None:
        # Every ~3 s, snapshot unsaved buffers so a crash does not lose them.
        var now = host.time_ms()
        if now - self.recovery_ms < 3000:
            return
        self.recovery_ms = now
        var bufs = List[String]()
        var paths = List[String]()
        for k in range(len(self.tabs)):
            if self.tabs[k].dirty:
                var text = self.tabs[k].text
                if k == self.active and self.has_tab():
                    text = scintilla.get_text()
                bufs.append(text)
                paths.append(self.tabs[k].path)
        if len(bufs) > 0:
            save_recovery(bufs, paths)
        else:
            clear_recovery()

    def _recover_after_crash(mut self) -> None:
        # Called at startup when the previous run left the lock file behind.
        var rec = load_recovery()
        if len(rec) == 0:
            return
        var restored = 0
        for k in range(len(rec)):
            var item = rec[k]
            var tab = str_find(item, "\t")
            if tab < 0:
                continue
            var path = substr(item, 0, tab)
            var text = substr(item, tab + 1, item.byte_length())
            var idx = -1
            if path.byte_length() > 0 and host.fs_exists(path):
                idx = self._load_file_tab(path)
            if idx < 0:
                # Untitled buffer: recreate it as a new tab.
                var name = "recovered-" + String(k + 1) + ".mojo"
                self.tabs.append(Tab("", name, text, True, 1, 1, 0, 0, True, 0, 0))
                idx = len(self.tabs) - 1
            else:
                self.tabs[idx].text = text
                self.tabs[idx].dirty = True
            restored += 1
        if restored > 0:
            self.active = -1
            self.activate(0)
            self.status_msg = "Recovered " + String(restored) + " unsaved buffer(s) after a crash"
            self.dirty = True

    def _restore_session(mut self) -> None:
        var sess = load_session()
        var root = sess.project
        if not host.fs_is_dir(root):
            root = self.settings.last_project
        if host.fs_is_dir(root):
            self.project = Project(root, List[String](), List[TreeRow]())
            self.project.refresh()
            self.settings.last_project = root
        for k in range(len(sess.tabs)):
            if len(self.tabs) >= 24:
                break
            _ = self._load_file_tab(sess.tabs[k])
        if len(self.tabs) > 0:
            var a = clamp_int(sess.active, 0, len(self.tabs) - 1)
            self.active = -1
            self.activate(a)

    def _open_cli(mut self) -> None:
        var n = host.arg_count()
        var buf = List[Byte](length=2048, fill=0)
        var opened = 0
        for i in range(1, n):
            var a = host.arg(i, buf)
            if a.byte_length() == 0:
                continue
            if a.startswith("--"):
                continue
            if host.fs_is_dir(a):
                self._set_project(a)
                opened += 1
            elif host.fs_exists(a):
                self.open_path(a)
                opened += 1
        if opened > 0:
            self.dirty = True

    # ------------------------------------------------------------------ jobs

    def _on_job_finished(mut self) -> None:
        var kind = self.job.kind
        var code = self.job.exit_code
        if kind == JOB_BUILD:
            if code == 0:
                self.last_exe = self.pending_exe
                var copied = copy_runtime_dlls(self.sdk.native_dir, dir_name(self.last_exe))
                self.job.output += (
                    "\n[moJoJo] Build succeeded -> "
                    + self.last_exe
                    + "  (runtime DLLs copied: "
                    + String(copied)
                    + ")\n"
                )
                self.status_msg = "Build succeeded: " + file_name(self.last_exe)
            else:
                self.job.output += "\n[moJoJo] Build failed (exit code " + String(code) + ")\n"
                self.status_msg = "Build failed"
            self.diags = parse_diagnostics(self.job.output, self.job.cwd)
            self._apply_diag_marks()
        elif kind == JOB_RUN_FILE:
            self.job.output += "\n[moJoJo] Process exited with code " + String(code) + "\n"
            self.diags = parse_diagnostics(self.job.output, self.job.cwd)
            self._apply_diag_marks()
            var errs = count_errors(self.diags)
            if errs > 0:
                self.status_msg = "Run failed with " + String(errs) + " error(s)"
            else:
                self.status_msg = "Process exited (" + String(code) + ")"
        elif kind == JOB_RUN_EXE:
            self.job.output += "\n[moJoJo] Built executable exited with code " + String(code) + "\n"
            self.status_msg = "Built executable exited (" + String(code) + ")"
        elif kind == JOB_CLONE:
            self.clone_busy = False
            if code == 0 and host.fs_is_dir(self.clone_target):
                var target = self.clone_target
                self.clone_msg = "Cloned into " + target
                self.close_popup()
                self._set_project(target)
                self.status_msg = "Cloned " + target
            else:
                self.clone_msg = "git clone failed (exit code " + String(code) + ")"
                self.status_msg = "Clone failed"
                if self.popup_kind == POPUP_CLONE:
                    self.draw_popup()
        self.animating = False
        host.set_animating(False)
        self.dirty = True

    def _stop_job(mut self) -> None:
        if not self.job_active():
            self.status_msg = "Nothing is running"
            self.dirty = True
            return
        kill_job(self.job)
        self.job.output += "\n[moJoJo] Stopped by user\n"
        self.status_msg = "Stopped"
        self.dirty = True

    def _ensure_saved(mut self) -> Bool:
        if not self.has_tab():
            self.status_msg = "Open a file first"
            self.panel_open = True
            self.bottom_tab = 1
            self.dirty = True
            return False
        if self.tabs[self.active].path.byte_length() == 0:
            if not self.save_as_active():
                return False
        elif self.tabs[self.active].dirty:
            if not self.save_active():
                return False
        return True

    def _check_sdk(mut self) -> Bool:
        if self.sdk.found and self.sdk.mojo_cmd.byte_length() > 0:
            return True
        self.status_msg = "Mojo SDK not found"
        host.msgbox(
            "Mojo SDK not found",
            "moJoJo could not locate mojo.cmd.\n\nSet the SDK path in Settings (File > Settings) or install the Mojo SDK and make mojo.cmd available on PATH.",
        )
        self.open_settings_dialog()
        return False

    def _start_panel(mut self) -> None:
        self.panel_open = True
        self.bottom_tab = 1
        self.settings.panel_open = True
        self.settings.bottom_tab = 1

    def run_current(mut self) -> None:
        if self.job_active():
            self.status_msg = "A process is already running (F9 to stop)"
            self.dirty = True
            return
        if not self._check_sdk():
            return
        if not self._ensure_saved():
            return
        var path = self.tabs[self.active].path
        var cwd = self.project.root
        if cwd.byte_length() == 0:
            cwd = dir_name(path)
        if cwd.byte_length() == 0:
            cwd = host.fs_config_dir()
        var cmd = run_file_command(self.sdk.mojo_cmd, path)
        self.job = start_job(JOB_RUN_FILE, "Running " + file_name(path), cmd, cwd)
        self.job_len = 0
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._start_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = "Running " + file_name(path)
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def build_current(mut self) -> None:
        if self.job_active():
            self.status_msg = "A process is already running (F9 to stop)"
            self.dirty = True
            return
        if not self._check_sdk():
            return
        if not self._ensure_saved():
            return
        var path = self.tabs[self.active].path
        var out_dir = join(self.project.root, "build") if self.project.root.byte_length() > 0 else join(dir_name(path), "build")
        var exe = join(out_dir, stem(file_name(path)) + ".exe")
        _ = host.fs_mkdirs(out_dir)
        var release = self.settings.config != 0
        var cmd = build_command(self.sdk.mojo_cmd, path, exe, release)
        var cwd = self.project.root
        if cwd.byte_length() == 0:
            cwd = dir_name(path)
        if cwd.byte_length() == 0:
            cwd = out_dir
        self.pending_exe = exe
        self.job = start_job(JOB_BUILD, "Building " + file_name(path), cmd, cwd)
        self.job_len = 0
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._start_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = "Building " + file_name(path) + " (" + config_label(self.settings.config) + ")"
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def run_built(mut self) -> None:
        if self.job_active():
            self.status_msg = "A process is already running (F9 to stop)"
            self.dirty = True
            return
        var exe = self.last_exe
        if exe.byte_length() == 0 or not host.fs_exists(exe):
            self.status_msg = "No built executable yet. Press Ctrl+B to build first."
            self.dirty = True
            return
        var cwd = self.project.root
        if cwd.byte_length() == 0:
            cwd = dir_name(exe)
        var cmd = "chcp 65001>nul & " + quote(exe)
        self.job = start_job(JOB_RUN_EXE, "Run " + file_name(exe), cmd, cwd)
        self.job_len = 0
        self._start_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = "Running " + file_name(exe)
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    # --------------------------------------------------------------- dialogs

    def open_settings_dialog(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.edit_sdk = self.settings.sdk_path
        self.edit_font = self.settings.editor_font
        self.edit_accent = self.settings.accent
        self.field_focus = 0
        self.popup_hot = -1
        self.popup_kind = POPUP_SETTINGS
        self.popup_w = 480
        self.popup_h = 480
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(0, (self.h - self.popup_h) // 2)
        host.focus_main()
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        self.draw_popup()
        self.dirty = True

    def open_about(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.popup_hot = -1
        self.popup_kind = POPUP_ABOUT
        self.popup_w = 420
        self.popup_h = 252
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(0, (self.h - self.popup_h) // 2)
        host.focus_main()
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        self.draw_popup()
        self.dirty = True

    def _apply_fields(mut self) -> None:
        var changed = False
        var sdk_in = str_strip(self.edit_sdk)
        if sdk_in != self.settings.sdk_path:
            self.settings.sdk_path = sdk_in
            changed = True
        var f = str_strip(self.edit_font)
        if f.byte_length() > 0 and f != self.settings.editor_font:
            self.settings.editor_font = f
            changed = True
        var acc = str_strip(self.edit_accent)
        if acc != self.settings.accent:
            # Accept "RRGGBB" or "#RRGGBB"; an invalid value is ignored.
            if acc.byte_length() == 0 or parse_hex_color(acc) != 0:
                self.settings.accent = acc
                self._apply_theme()
                changed = True
        if changed:
            self.sdk = detect_sdk(self.settings.sdk_path)
            self.reconfigure_editor()
            save_settings(self.settings)
            self.status_msg = "Settings saved"
            self.dirty = True

    def close_popup(mut self) -> None:
        if self.popup_kind == 0:
            return
        if self.popup_kind == POPUP_SETTINGS:
            self._apply_fields()
        host.popup_hide()
        self.popup_kind = 0
        self.popup_hot = -1
        self.menu_which = -1
        self.popup_items = List[PopupItem]()
        self.popup_hits = List[Hit]()
        if self.sci_visible:
            host.sci_focus()
        else:
            host.focus_main()
        self.dirty = True

    # ----------------------------------------------------------------- menus

    def _menu_items(self, which: Int) -> List[PopupItem]:
        var items = List[PopupItem]()
        var ed = self.has_tab()
        if which == 0:
            items.append(menu_item("New File", "Ctrl+N", A_NEW))
            items.append(menu_item("Open File...", "Ctrl+O", A_OPEN_FILE))
            items.append(menu_item("Open Folder...", "", A_OPEN_FOLDER))
            items.append(menu_sep())
            items.append(menu_item("Save", "Ctrl+S", A_SAVE))
            items.append(menu_item("Save As...", "Ctrl+Shift+S", A_SAVE_AS))
            items.append(menu_sep())
            items.append(PopupItem("Close Tab", "Ctrl+W", A_CLOSE_TAB, 0, ed, 0))
            items.append(menu_sep())
            items.append(menu_item("Exit", "Ctrl+Q", A_EXIT))
        elif which == 1:
            items.append(PopupItem("Undo", "Ctrl+Z", A_UNDO, 0, ed, 0))
            items.append(PopupItem("Redo", "Ctrl+Y", A_REDO, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Cut", "Ctrl+X", A_CUT, 0, ed, 0))
            items.append(PopupItem("Copy", "Ctrl+C", A_COPY, 0, ed, 0))
            items.append(PopupItem("Paste", "Ctrl+V", A_PASTE, 0, ed, 0))
            items.append(PopupItem("Select All", "Ctrl+A", A_SELECT_ALL, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Find...", "Ctrl+F", A_FIND_OPEN, 0, ed, 0))
            items.append(PopupItem("Replace...", "Ctrl+H", A_FIND_REPLACE, 0, ed, 0))
            items.append(PopupItem("Find Next", "F3", A_FIND_NEXT, 0, ed, 0))
            items.append(PopupItem("Go to Line...", "Ctrl+G", A_GOTO_OPEN, 0, ed, 0))
            items.append(PopupItem("Search in Project...", "Ctrl+Shift+F", A_SEARCH_FIELD, 0, True, 0))
            items.append(menu_sep())
            items.append(PopupItem("Find Usages", "Shift+F12", A_FIND_USAGES, 0, ed, 0))
            items.append(PopupItem("Rename Symbol...", "F2", A_RENAME_OPEN, 0, ed, 0))
            items.append(PopupItem("Format Document", "Ctrl+Shift+I", A_FORMAT_DOC, 0, ed, 0))
            items.append(PopupItem("Quick Fix", "Ctrl+.", A_QUICK_FIX, 0, ed, 0))
        elif which == 2:
            items.append(menu_item("Hide Split Editor" if self.split_on else "Split Editor", "", A_TOGGLE_SPLIT))
            items.append(menu_item("Hide Minimap" if self.minimap_on else "Show Minimap", "", A_TOGGLE_MINIMAP))
            items.append(menu_item("Hide Sidebar" if self.sidebar_open else "Show Sidebar", "", A_TOGGLE_SIDEBAR))
            items.append(menu_item("Hide Panel" if self.panel_open else "Show Panel", "Ctrl+J", A_TOGGLE_PANEL))
            items.append(menu_sep())
            items.append(
                menu_item(
                    "Switch to Light Theme" if self.theme.is_dark else "Switch to Dark Theme",
                    "",
                    A_TOGGLE_THEME,
                )
            )
            items.append(menu_sep())
            items.append(menu_item("Increase Font Size", "Ctrl+=", A_FONT_UP))
            items.append(menu_item("Decrease Font Size", "Ctrl+-", A_FONT_DOWN))
            items.append(menu_item("Reset Font Size", "Ctrl+0", A_FONT_RESET))
            items.append(menu_sep())
            items.append(menu_item("Settings...", "Ctrl+,", A_SETTINGS))
        elif which == 3:
            items.append(PopupItem("Run File", "F5", A_RUN, 0, not self.job_active(), 0))
            items.append(PopupItem("Build Executable", "Ctrl+B", A_BUILD, 0, not self.job_active(), 0))
            items.append(PopupItem("Run Built Executable", "F6", A_RUN_EXE, 0, not self.job_active(), 0))
            items.append(menu_sep())
            items.append(PopupItem("Stop", "F9", A_STOP, 0, self.job_active(), 0))
        elif which == 4:
            items.append(menu_item("About moJoJo", "F1", A_ABOUT))
            items.append(menu_item("moJoJo on GitHub", "", A_GITHUB))
            items.append(menu_sep())
            items.append(menu_item("Settings...", "Ctrl+,", A_SETTINGS))
        return items^

    def open_menu(mut self, which: Int, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = self._menu_items(which)
        var w = 236
        var h = 12
        var c = Canvas(0, self.theme)
        for k in range(len(items)):
            if items[k].kind == 1:
                h += 9
            else:
                h += 26
                var tw = c.text_w(items[k].label, 13.0, 400) + c.text_w(items[k].shortcut, 12.0, 400)
                if tw + 58 > w:
                    w = tw + 58
        if w > self.w - 12:
            w = self.w - 12
        if w < 120:
            w = 120
        var x = clamp_int(anchor_x, 6, max(6, self.w - 6 - w))
        var y = MB_H - 2
        if y + h > self.h - 6:
            y = max(6, self.h - 6 - h)
        self.popup_items = items^
        self.popup_kind = POPUP_MENU
        self.menu_which = which
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        self.draw_popup()
        self.dirty = True

    def open_config_popup(mut self, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = List[PopupItem]()
        items.append(PopupItem("Debug   fast builds (-O0 -g1)", "", A_CONFIG_SET, 0, True, 2))
        items.append(PopupItem("Release   optimized (-O3)", "", A_CONFIG_SET, 1, True, 2))
        var w = 262
        var h = 12 + 2 * 26
        var x = clamp_int(anchor_x, 6, max(6, self.w - 6 - w))
        var y = BODY_TOP + 2
        if y + h > self.h - 6:
            y = max(6, self.h - 6 - h)
        self.popup_items = items^
        self.popup_kind = POPUP_CONFIG
        self.menu_which = -1
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        self.draw_popup()
        self.dirty = True

    def _menu_item_at(self, y: Int) -> Int:
        var yy = 6
        for k in range(len(self.popup_items)):
            if self.popup_items[k].kind == 1:
                yy += 9
            else:
                if y >= yy and y < yy + 26:
                    return k
                yy += 26
        return -1

    def _menu_move_sel(mut self, delta: Int) -> None:
        var n = len(self.popup_items)
        if n == 0:
            return
        var cur = self.popup_hot
        var i = cur
        for _ in range(n):
            i += delta
            if i < 0:
                i = n - 1
            if i >= n:
                i = 0
            if self.popup_items[i].kind != 1 and self.popup_items[i].enabled:
                self.popup_hot = i
                self.draw_popup()
                return

    # ------------------------------------------------------------ dispatch

    def _dispatch(mut self, action: Int, arg: Int) -> None:
        if action >= A_MENU_FILE and action <= A_MENU_HELP:
            self.open_menu(action - A_MENU_FILE, arg)
            return
        if action == A_RUN:
            self.run_current()
        elif action == A_BUILD:
            self.build_current()
        elif action == A_RUN_EXE:
            self.run_built()
        elif action == A_STOP:
            self._stop_job()
        elif action == A_CONFIG_COMBO:
            self.open_config_popup(arg)
        elif action == A_CONFIG_SET:
            self.settings.config = arg
            save_settings(self.settings)
            self.status_msg = "Configuration: " + config_label(arg)
            self.dirty = True
        elif action == A_ACT_FILES:
            self.sidebar_open = not self.sidebar_open
            self.settings.sidebar_open = self.sidebar_open
            save_settings(self.settings)
            self.dirty = True
        elif action == A_ACT_RUN:
            self.panel_open = True
            self.bottom_tab = 1
            self.settings.panel_open = True
            self.settings.bottom_tab = 1
            save_settings(self.settings)
            self.dirty = True
        elif action == A_ACT_SETTINGS:
            self.open_settings_dialog()
        elif action == A_OPEN_FOLDER:
            self.open_folder_dialog()
        elif action == A_REFRESH_TREE:
            self.project.refresh()
            self.status_msg = "Explorer refreshed"
            self.dirty = True
        elif action == A_TAB:
            self.activate(arg)
        elif action == A_TAB_CLOSE:
            self.close_tab(arg)
        elif action == A_TREE:
            if arg >= 0 and arg < len(self.project.rows):
                var row = self.project.rows[arg].copy()
                if row.is_dir:
                    _ = self.project.toggle(row.path, True)
                    self.dirty = True
                else:
                    self.open_path(row.path)
        elif action == A_PANEL_TAB:
            self.bottom_tab = clamp_int(arg, 0, 3)
            self.settings.bottom_tab = self.bottom_tab
            save_settings(self.settings)
            self.dirty = True
        elif action == A_PANEL_CLOSE:
            self.panel_open = False
            self.settings.panel_open = False
            save_settings(self.settings)
            self.dirty = True
        elif action == A_DIAG:
            var all_click = self._all_diags()
            if arg >= 0 and arg < len(all_click):
                var d = all_click[arg].copy()
                self.open_path(d.path)
                host.sci_goto(max(0, d.line - 1), max(0, d.col - 1))
                host.sci_focus()
                self.status_msg = "Jumped to " + file_name(d.path) + ":" + String(d.line)
                self.dirty = True
        elif action == A_START_OPEN:
            self.open_file_dialog()
        elif action == A_START_NEW:
            self.new_untitled()
        elif action == A_START_FOLDER:
            self.open_folder_dialog()
        elif action == A_NEW:
            self.new_untitled()
        elif action == A_OPEN_FILE:
            self.open_file_dialog()
        elif action == A_SAVE:
            _ = self.save_active()
        elif action == A_SAVE_AS:
            _ = self.save_as_active()
        elif action == A_CLOSE_TAB:
            self.close_tab(self.active)
        elif action == A_EXIT:
            self._request_quit()
        elif action == A_UNDO:
            if self.has_tab():
                scintilla.undo()
                host.sci_focus()
                self.dirty = True
        elif action == A_REDO:
            if self.has_tab():
                scintilla.redo()
                host.sci_focus()
                self.dirty = True
        elif action == A_CUT:
            if self.has_tab():
                scintilla.cut()
                host.sci_focus()
                self.dirty = True
        elif action == A_COPY:
            if self.has_tab():
                scintilla.copy()
                host.sci_focus()
                self.dirty = True
        elif action == A_PASTE:
            if self.has_tab():
                scintilla.paste()
                host.sci_focus()
                self.dirty = True
        elif action == A_SELECT_ALL:
            if self.has_tab():
                scintilla.select_all()
                host.sci_focus()
                self.dirty = True
        elif action == A_TOGGLE_SIDEBAR:
            self.sidebar_open = not self.sidebar_open
            self.settings.sidebar_open = self.sidebar_open
            save_settings(self.settings)
            self.dirty = True
        elif action == A_TOGGLE_PANEL:
            self.panel_open = not self.panel_open
            self.settings.panel_open = self.panel_open
            save_settings(self.settings)
            self.dirty = True
        elif action == A_TOGGLE_THEME:
            self.settings.theme = 1 - self.settings.theme
            self._apply_theme()
            save_settings(self.settings)
            self.dirty = True
        elif action == A_FONT_UP:
            self._change_font(1)
        elif action == A_FONT_DOWN:
            self._change_font(-1)
        elif action == A_FONT_RESET:
            var fs = self.settings.font_size
            self._change_font(13 - fs)
        elif action == A_ABOUT:
            self.open_about()
        elif action == A_GITHUB:
            host.open_url("https://github.com/ZHEEZL/moJoJo")
        elif action == A_SETTINGS:
            self.open_settings_dialog()
        elif action == A_DLG_CLOSE:
            self.close_popup()
        elif action == A_DLG_THEME_DARK:
            if self.settings.theme != 0:
                self.settings.theme = 0
                self._apply_theme()
                save_settings(self.settings)
            self.draw_popup()
            self.dirty = True
        elif action == A_DLG_THEME_LIGHT:
            if self.settings.theme != 1:
                self.settings.theme = 1
                self._apply_theme()
                save_settings(self.settings)
            self.draw_popup()
            self.dirty = True
        elif action == A_DLG_THEME_NEXT:
            if arg >= 0 and arg < theme_count() and self.settings.theme != arg:
                self.settings.theme = arg
                self._apply_theme()
                save_settings(self.settings)
                self.status_msg = "Theme: " + theme_name(arg)
            self.draw_popup()
            self.dirty = True
        elif action == A_DLG_ACCENT_FIELD:
            self.field_focus = 3
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_ACCENT_APPLY:
            var acc = str_strip(self.edit_accent)
            if acc.byte_length() == 0 or parse_hex_color(acc) != 0:
                self.settings.accent = acc
                self._apply_theme()
                save_settings(self.settings)
                self.status_msg = "Accent colour applied"
            else:
                self.status_msg = "Accent must be RRGGBB hex"
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_ACCENT_RESET:
            self.edit_accent = ""
            self.settings.accent = ""
            self._apply_theme()
            save_settings(self.settings)
            self.status_msg = "Accent colour reset"
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_FONT_MINUS:
            self._change_font(-1)
        elif action == A_DLG_FONT_PLUS:
            self._change_font(1)
        elif action == A_DLG_FONT_RESET:
            self.edit_font = "Cascadia Code"
            self.status_msg = "Editor font reset to Cascadia Code (press Apply)"
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_BROWSE_SDK:
            host.popup_hide()
            var init_dir = self.project.root
            if self.edit_sdk.byte_length() > 0:
                init_dir = dir_name(self.edit_sdk)
            var buf = List[Byte](length=4096, fill=0)
            var p = host.dialog_open_file("Select mojo.cmd or mojo.exe", init_dir, buf)
            if p.byte_length() > 0:
                self.edit_sdk = p
                self.field_focus = 1
            host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
            host.focus_main()
            self.draw_popup()
            self.dirty = True
        elif action == A_DLG_AUTODETECT:
            self.edit_sdk = ""
            self.settings.sdk_path = ""
            self.sdk = detect_sdk("")
            save_settings(self.settings)
            self.status_msg = "SDK auto-detect: " + ("found" if self.sdk.found else "not found")
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_CONFIG_DEBUG:
            self.settings.config = 0
            save_settings(self.settings)
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_CONFIG_RELEASE:
            self.settings.config = 1
            save_settings(self.settings)
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_APPLY:
            self._apply_fields()
            self.status_msg = "Settings saved"
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_FIELD_SDK:
            self.field_focus = 1
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_FIELD_FONT:
            self.field_focus = 2
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_ABOUT_CLOSE:
            self.close_popup()
        elif action == A_FIND_OPEN:
            self._find_open_bar(False)
        elif action == A_FIND_REPLACE:
            self._find_open_bar(True)
        elif action == A_FIND_NEXT:
            self._find_next(True)
        elif action == A_FIND_PREV:
            self._find_next(False)
        elif action == A_FIND_CLOSE:
            self._find_close_bar()
        elif action == A_FIND_FIELD:
            self.find_focus = 1
            self.dirty = True
        elif action == A_REPL_FIELD:
            self.find_focus = 2
            self.dirty = True
        elif action == A_FIND_CASE:
            self.find_case = not self.find_case
            self.dirty = True
        elif action == A_REPLACE_ONE:
            self._replace_one()
        elif action == A_REPLACE_ALL:
            self._replace_all()
        elif action == A_FIND_REGEX:
            self.find_regex = not self.find_regex
            self.find_msg = ""
            self.dirty = True
        elif action == A_GOTO_OPEN:
            self._open_goto()
        elif action == A_GOTO_FIELD:
            self.goto_msg = ""
            self.dirty = True
            self.draw_popup()
        elif action == A_GOTO_APPLY:
            self._apply_goto()
        elif action == A_GOTO_CLOSE:
            self.close_popup()
        elif action == A_EOL_TOGGLE:
            self._toggle_eol()
        elif action == A_TOGGLE_SPLIT:
            self.split_on = not self.split_on
            self.status_msg = "Split editor: on" if self.split_on else "Split editor: off"
            self.dirty = True
        elif action == A_TOGGLE_MINIMAP:
            self.minimap_on = not self.minimap_on
            self.status_msg = "Minimap: on" if self.minimap_on else "Minimap: off"
            self.dirty = True
        elif action == A_START_RECENT:
            var rec = recent_list(self.settings)
            if arg >= 0 and arg < len(rec):
                self._open_recent(rec[arg])
        elif action == A_START_TEMPLATE:
            self._create_project(arg)
        elif action == A_START_CLONE:
            self._open_clone()
        elif action == A_START_SDK:
            self._open_sdk_setup()
        elif action == A_CLONE_FIELD:
            self.dirty = True
            self.draw_popup()
        elif action == A_CLONE_APPLY:
            self._apply_clone()
        elif action == A_CLONE_CLOSE:
            self.close_popup()
        elif action == A_SEARCH_FIELD:
            self.search_focus = True
            # Take keyboard focus away from Scintilla so typing lands in the field.
            host.focus_main()
            self.dirty = True
        elif action == A_SEARCH_RUN:
            self._run_search()
        elif action == A_SEARCH_CASE:
            self.search_case = not self.search_case
            self._run_search()
        elif action == A_SEARCH_CLEAR:
            self.search_text = ""
            self.search_matches = List[Match]()
            self.search_msg = ""
            self.search_scroll = 0
            self.dirty = True
        elif action == A_TERM_START:
            self._term_start()
        elif action == A_TERM_FIELD:
            self.term_focus = True
            host.focus_main()
            self.dirty = True
        elif action == A_COMPLETE_OPEN:
            self._complete_open()
        elif action == A_COMPLETE_PICK:
            self._complete_pick(arg)
        elif action == A_GOTO_DEF:
            self._goto_definition()
        elif action == A_HOVER_DOC:
            self._hover_doc()
        elif action == A_FIND_USAGES:
            self._find_usages()
        elif action == A_RENAME_OPEN:
            self._open_rename()
        elif action == A_RENAME_FIELD:
            self.dirty = True
        elif action == A_RENAME_APPLY:
            self._apply_rename()
        elif action == A_RENAME_CLOSE:
            self.close_popup()
        elif action == A_FORMAT_DOC:
            self._format_document()
        elif action == A_QUICK_FIX:
            self._quick_fix()
        elif action == A_SEARCH_HIT:
            if arg >= 0 and arg < len(self.search_matches):
                var m = self.search_matches[arg].copy()
                self.open_path(m.path)
                host.sci_goto(max(0, m.line - 1), max(0, m.col - 1))
                host.sci_focus()
                self.search_focus = False
                self.status_msg = file_name(m.path) + ":" + String(m.line)
                self.dirty = True

    def _run_search(mut self) -> None:
        # Project-wide text search into the SEARCH panel tab.
        var q = str_strip(self.search_text)
        if q.byte_length() == 0:
            self.search_matches = List[Match]()
            self.search_msg = ""
            self.dirty = True
            return
        if self.project.root.byte_length() == 0:
            self.search_matches = List[Match]()
            self.search_msg = "Open a folder to search the project"
            self.dirty = True
            return
        self.search_matches = search_project(self.project.root, q, self.search_case)
        self.search_scroll = 0
        if len(self.search_matches) == 0:
            self.search_msg = "No matches for \"" + q + "\""
        else:
            self.search_msg = String(len(self.search_matches)) + " match(es) in " + self.project.name()
        self.dirty = True

    def _toggle_eol(mut self) -> None:
        if not self.has_tab():
            return
        var cur = self.tabs[self.active].eol
        var nxt = 2 if cur == 0 else 0
        # Convert the whole buffer so the file is written with the chosen endings.
        _ = host.sci_send(2029, nxt, 0)  # SCI_CONVERTEOLS
        _ = host.sci_send(2031, nxt, 0)  # SCI_SETEOLMODE
        self.tabs[self.active].eol = nxt
        self.tabs[self.active].dirty = True
        self._update_title()
        self.status_msg = "Line endings: " + eol_label(nxt)
        self.dirty = True

    def _open_goto(mut self) -> None:
        if not self.has_tab():
            self.status_msg = "Open a file first"
            self.dirty = True
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self.goto_text = ""
        self.goto_msg = ""
        self.popup_hot = -1
        self.popup_kind = POPUP_GOTO
        self.popup_w = 320
        self.popup_h = 132
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(0, (self.h - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        # focus_main must come after popup_show: showing the popup takes the
        # foreground, and keyboard input would otherwise go to the popup window.
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_goto(mut self) -> None:
        var s = str_strip(self.goto_text)
        var n = 0
        var ok = s.byte_length() > 0
        if ok:
            for k in range(s.byte_length()):
                var ch = Int(s.unsafe_ptr()[k])
                if ch < 48 or ch > 57:
                    ok = False
                    break
                n = n * 10 + (ch - 48)
        if not ok or n < 1:
            self.goto_msg = "Enter a line number"
            self.dirty = True
            self.draw_popup()
            return
        var total = scintilla.get_line_count()
        if n > total:
            n = total
        self.close_popup()
        host.sci_goto_line(n)
        host.sci_focus()
        self.status_msg = "Line " + String(n)
        self._poll_caret()
        self.dirty = True

    def _request_quit(mut self) -> None:
        if self.popup_kind > 0:
            self.close_popup()
        var any_dirty = False
        for k in range(len(self.tabs)):
            if self.tabs[k].dirty:
                any_dirty = True
        if any_dirty:
            var r = host.confirm(
                "Unsaved changes",
                "You have unsaved changes.\n\nYes = save all and exit\nNo = discard changes and exit\nCancel = keep working",
            )
            if r < 0:
                return
            if r == 1:
                for k in range(len(self.tabs)):
                    if not self.tabs[k].dirty:
                        continue
                    if self.active != k:
                        self.activate(k)
                    if self.tabs[k].untitled or self.tabs[k].path.byte_length() == 0:
                        if not self.save_as_active():
                            return
                    else:
                        if not self.save_active():
                            return
        self.settings.window_w = self.w
        self.settings.window_h = self.h
        self.settings.sidebar_open = self.sidebar_open
        self.settings.panel_open = self.panel_open
        self.settings.bottom_tab = self.bottom_tab
        save_settings(self.settings)
        self._save_session_state()
        clear_recovery()
        clear_lock()
        self.quit_requested = True

    # --------------------------------------------------------------- input

    def _set_hover_cursor(self) -> None:
        if self.hot < 0:
            host.set_cursor(host.CURSOR_ARROW)
            return
        var a = self.hits[self.hot].action
        if a == A_DRAG_SIDEBAR:
            host.set_cursor(host.CURSOR_SIZEWE)
        elif a == A_DRAG_PANEL:
            host.set_cursor(host.CURSOR_SIZENS)
        else:
            host.set_cursor(host.CURSOR_HAND)

    def _check_external_changes(mut self) -> None:
        # Poll every ~1.5 s: if a file on disk changed under us, reload it when
        # the buffer is clean, or keep the buffer and flag it when it is dirty.
        var now = host.time_ms()
        if now - self.ext_check_ms < 1500:
            return
        self.ext_check_ms = now
        if not self.has_tab():
            return
        var idx = self.active
        var path = self.tabs[idx].path
        if path.byte_length() == 0:
            return
        var mt = host.fs_mtime(path)
        if mt == 0 or mt == self.tabs[idx].mtime:
            return
        self.tabs[idx].mtime = mt
        if self.tabs[idx].dirty:
            # Unsaved edits: never overwrite them. Tell the user instead.
            self.status_msg = self.tabs[idx].name + " changed on disk (unsaved changes kept)"
            self.dirty = True
            return
        var text = strip_bom(host.fs_read(path))
        self.tabs[idx].text = text
        self.tabs[idx].eol = detect_eol(text)
        scintilla.set_text(text)
        scintilla.set_eol_mode(self.tabs[idx].eol)
        self.refresh_lex()
        self.status_msg = self.tabs[idx].name + " reloaded from disk"
        self.dirty = True

    def _tab_drag_begin(mut self, x: Int, idx: Int) -> None:
        self.tab_drag_idx = idx
        self.tab_drag_x = x
        self.tab_drag_active = True

    def _tab_drag_move(mut self) -> None:
        if not self.tab_drag_active or self.tab_drag_idx < 0:
            return
        var nt = len(self.tabs)
        if nt < 2:
            return
        var dx = self.mx - self.tab_drag_x
        var tw = max(1, self.tab_drag_tw)
        var shift = dx // tw
        if shift == 0:
            return
        var target = clamp_int(self.tab_drag_idx + shift, 0, nt - 1)
        if target == self.tab_drag_idx:
            return
        # Move the dragged tab to the target slot, keeping the active tab active.
        var moving = self.tabs[self.tab_drag_idx].copy()
        var rest = List[Tab]()
        for k in range(nt):
            if k != self.tab_drag_idx:
                rest.append(self.tabs[k].copy())
        var out = List[Tab]()
        for k in range(nt):
            if k == target:
                out.append(moving)
            elif k < target:
                out.append(rest[k].copy())
            else:
                out.append(rest[k - 1].copy())
        self.tabs = out^
        var act = self.active
        if act == self.tab_drag_idx:
            act = target
        elif self.tab_drag_idx < target and act > self.tab_drag_idx and act <= target:
            act -= 1
        elif self.tab_drag_idx > target and act >= target and act < self.tab_drag_idx:
            act += 1
        self.active = act
        self.tab_drag_idx = target
        self.tab_drag_x = self.mx
        self.dirty = True

    def _drag_move(mut self) -> None:
        if self.drag == 1:
            var nw = self.drag_val + (self.mx - self.drag_x)
            nw = clamp_int(nw, 160, max(180, self.w - ACTBAR_W - 360))
            if nw != self.sidebar_w:
                self.sidebar_w = nw
                self.dirty = True
        elif self.drag == 2:
            var body = self.h - SB_H - BODY_TOP
            var maxh = max(80, body - 160)
            var nh = clamp_int(self.drag_val - (self.my - self.drag_y), 80, maxh)
            if nh != self.panel_h:
                self.panel_h = nh
                self.dirty = True

    def _main_mouse_down(mut self, x: Int, y: Int, btn: Int) -> None:
        self.mx = x
        self.my = y
        if btn != 0:
            return
        var idx = find_hit(self.hits, x, y)
        if idx < 0:
            if self.find_focus != 0:
                self.find_focus = 0
                self.dirty = True
            if self.search_focus:
                self.search_focus = False
                self.dirty = True
            return
        var h = self.hits[idx].copy()
        if self.search_focus and h.action != A_SEARCH_FIELD and h.action != A_SEARCH_CASE and h.action != A_SEARCH_RUN and h.action != A_SEARCH_CLEAR and h.action != A_SEARCH_HIT:
            self.search_focus = False
            self.dirty = True
        if self.find_focus != 0 and h.action != A_FIND_FIELD and h.action != A_REPL_FIELD and h.action != A_FIND_CASE and h.action != A_FIND_REGEX and h.action != A_FIND_NEXT and h.action != A_FIND_PREV and h.action != A_FIND_CLOSE and h.action != A_REPLACE_ONE and h.action != A_REPLACE_ALL:
            self.find_focus = 0
            self.dirty = True
        if h.action == A_DRAG_SIDEBAR:
            self.drag = 1
            self.drag_x = x
            self.drag_val = self.sidebar_w
            return
        if h.action == A_DRAG_PANEL:
            self.drag = 2
            self.drag_y = y
            self.drag_val = self.panel_h_cur
            return
        if h.action == A_TAB:
            self._tab_drag_begin(x, h.arg)
            self._dispatch(h.action, h.arg)
            return
        if h.action != A_NONE:
            self._dispatch(h.action, h.arg)

    def _popup_mouse_move(mut self, x: Int, y: Int) -> None:
        self.popup_mx = x
        self.popup_my = y
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG:
            var idx = self._menu_item_at(y)
            if idx >= 0 and (self.popup_items[idx].kind == 1 or not self.popup_items[idx].enabled):
                idx = -1
            if idx != self.popup_hot:
                self.popup_hot = idx
                self.draw_popup()
        elif self.popup_kind == POPUP_COMPLETE:
            # Hover over a completion row selects it; leaving the list keeps
            # the current selection (never reset popup_hot to -1 here).
            var idx = find_hit(self.popup_hits, x, y)
            if idx >= 0:
                var h = self.popup_hits[idx].copy()
                if h.action == A_COMPLETE_PICK and h.arg != self.popup_hot:
                    self.popup_hot = h.arg
                    self.draw_popup()
        elif self.popup_kind == POPUP_HOVER:
            return
        elif self.popup_kind >= POPUP_SETTINGS:
            var idx = find_hit(self.popup_hits, x, y)
            if idx != self.popup_hot:
                self.popup_hot = idx
                self.draw_popup()

    def _popup_mouse_down(mut self, x: Int, y: Int, btn: Int) -> None:
        if btn != 0:
            return
        if self.popup_kind == 0:
            return
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG:
            if x < 0 or y < 0 or x >= self.popup_w or y >= self.popup_h:
                self.close_popup()
                return
            var idx = self._menu_item_at(y)
            if idx >= 0 and self.popup_items[idx].enabled:
                var act = self.popup_items[idx].action
                var arg = self.popup_items[idx].arg
                self.close_popup()
                self._dispatch(act, arg)
            return
        if x < 0 or y < 0 or x >= self.popup_w or y >= self.popup_h:
            if self.popup_kind == POPUP_ABOUT or self.popup_kind == POPUP_GOTO or self.popup_kind == POPUP_HOVER or self.popup_kind == POPUP_RENAME:
                self.close_popup()
            return
        var idx = find_hit(self.popup_hits, x, y)
        if idx >= 0:
            var h = self.popup_hits[idx].copy()
            if h.action != A_NONE:
                self._dispatch(h.action, h.arg)

    def _dialog_key(mut self, vk: Int, mods: Int) -> None:
        if self.popup_kind == POPUP_ABOUT:
            if vk == host.VK_ESCAPE or vk == host.VK_RETURN or vk == host.VK_SPACE:
                self.close_popup()
            return
        if self.popup_kind == POPUP_GOTO:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_goto()
            elif vk == host.VK_BACK:
                self.goto_text = utf8_pop(self.goto_text)
                self.goto_msg = ""
                self.dirty = True
                self.draw_popup()
            return
        if self.popup_kind == POPUP_CLONE:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_clone()
            elif vk == host.VK_BACK:
                self.clone_text = utf8_pop(self.clone_text)
                self.clone_msg = ""
                self.dirty = True
                self.draw_popup()
            return
        if self.popup_kind == POPUP_RENAME:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_rename()
            elif vk == host.VK_BACK:
                self.rename_text = utf8_pop(self.rename_text)
                self.rename_msg = ""
                self.dirty = True
                self.draw_popup()
            return
        if vk == host.VK_ESCAPE:
            self.close_popup()
        elif vk == host.VK_RETURN:
            self._apply_fields()
            self.status_msg = "Settings saved"
            self.dirty = True
            self.draw_popup()
        elif vk == host.VK_TAB:
            if (mods & host.MOD_SHIFT) != 0:
                self.field_focus = (self.field_focus + 3) % 4
            else:
                self.field_focus = (self.field_focus + 1) % 4
            self.dirty = True
            self.draw_popup()
        elif vk == host.VK_BACK:
            if self.field_focus == 1:
                self.edit_sdk = utf8_pop(self.edit_sdk)
                self.dirty = True
                self.draw_popup()
            elif self.field_focus == 2:
                self.edit_font = utf8_pop(self.edit_font)
                self.dirty = True
                self.draw_popup()
            elif self.field_focus == 3:
                self.edit_accent = utf8_pop(self.edit_accent)
                self.dirty = True
                self.draw_popup()

    def _on_char(mut self, cp: Int) -> None:
        if self.popup_kind == 0 and self.term_focus and self.bottom_tab == 2:
            if cp >= 32 and cp != 127:
                self.term_input = utf8_append(self.term_input, cp)
                self.dirty = True
            return
        if self.popup_kind == 0 and self.search_focus and self.bottom_tab == 3:
            if cp >= 32 and cp != 127:
                self.search_text = utf8_append(self.search_text, cp)
                self.search_msg = ""
                self.dirty = True
            return
        if self.popup_kind == POPUP_CLONE:
            if cp >= 32 and cp != 127:
                self.clone_text = utf8_append(self.clone_text, cp)
                self.clone_msg = ""
                self.dirty = True
                self.draw_popup()
            return
        if self.popup_kind == POPUP_GOTO:
            if cp >= 48 and cp <= 57:
                self.goto_text = utf8_append(self.goto_text, cp)
                self.goto_msg = ""
                self.dirty = True
                self.draw_popup()
            return
        if self.popup_kind == POPUP_RENAME:
            if cp >= 32 and cp != 127:
                self.rename_text = utf8_append(self.rename_text, cp)
                self.rename_msg = ""
                self.dirty = True
                self.draw_popup()
            return
        if self.popup_kind == POPUP_SETTINGS and self.field_focus != 0:
            if cp >= 32 and cp != 127:
                if self.field_focus == 1:
                    self.edit_sdk = utf8_append(self.edit_sdk, cp)
                elif self.field_focus == 2:
                    self.edit_font = utf8_append(self.edit_font, cp)
                else:
                    self.edit_accent = utf8_append(self.edit_accent, cp)
                self.dirty = True
                self.draw_popup()
        elif self.popup_kind == 0 and self.find_open and self.find_focus != 0:
            if cp >= 32 and cp != 127:
                if self.find_focus == 1:
                    self.find_text = utf8_append(self.find_text, cp)
                else:
                    self.repl_text = utf8_append(self.repl_text, cp)
                self.find_msg = ""
                self.dirty = True

    def _find_key(mut self, vk: Int, mods: Int) -> Bool:
        # Returns True when the key was consumed by the find bar.
        if not self.find_open or self.popup_kind != 0:
            return False
        if vk == host.VK_ESCAPE:
            self._find_close_bar()
            return True
        if vk == host.VK_RETURN:
            if self.find_focus == 1:
                self._find_next((mods & host.MOD_SHIFT) == 0)
            elif self.find_focus == 2:
                self._replace_one()
            return True
        if vk == host.VK_BACK:
            if self.find_focus == 1:
                self.find_text = utf8_pop(self.find_text)
            elif self.find_focus == 2:
                self.repl_text = utf8_pop(self.repl_text)
            self.find_msg = ""
            self.dirty = True
            return True
        if vk == host.VK_TAB:
            if self.find_replace:
                self.find_focus = 1 if self.find_focus == 2 else self.find_focus + 1
                if self.find_focus > 2:
                    self.find_focus = 1
            else:
                self.find_focus = 1
            self.dirty = True
            return True
        if vk == host.VK_F3:
            self._find_next((mods & host.MOD_SHIFT) == 0)
            return True
        return False

    def _on_key(mut self, vk: Int, mods: Int) -> None:
        if self.popup_kind == POPUP_COMPLETE:
            # Completion list: Up/Down move, Enter/Tab accept, Esc dismiss.
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                self._complete_move(-1)
            elif vk == host.VK_DOWN:
                self._complete_move(1)
            elif vk == host.VK_RETURN or vk == host.VK_TAB:
                self._complete_pick(self.popup_hot)
            return
        if self.popup_kind == POPUP_HOVER:
            if vk == host.VK_ESCAPE or vk == host.VK_RETURN:
                self.close_popup()
            return
        if self.popup_kind == POPUP_SIG:
            # Informational card: Esc dismisses; any other key closes it and
            # still reaches the editor.
            self.close_popup()
            if vk == host.VK_ESCAPE:
                return
        if self.popup_kind >= POPUP_SETTINGS:
            self._dialog_key(vk, mods)
            return
        if self.popup_kind == 0 and self.term_focus and self.bottom_tab == 2:
            # The TERMINAL input line has keyboard focus.
            if vk == host.VK_ESCAPE:
                self.term_focus = False
                self.dirty = True
                return
            if vk == host.VK_RETURN:
                self._term_send()
                return
            if vk == host.VK_BACK:
                self.term_input = utf8_pop(self.term_input)
                self.dirty = True
                return
            if (mods & host.MOD_CTRL) == 0:
                return
        if self.popup_kind == 0 and self.search_focus and self.bottom_tab == 3:
            # The SEARCH panel field has keyboard focus.
            if vk == host.VK_ESCAPE:
                self.search_focus = False
                self.dirty = True
                return
            if vk == host.VK_RETURN:
                self._run_search()
                return
            if vk == host.VK_BACK:
                self.search_text = utf8_pop(self.search_text)
                self.search_msg = ""
                self.dirty = True
                return
            if (mods & host.MOD_CTRL) == 0:
                return
        if self.popup_kind == 0 and self.find_open:
            if self.find_focus != 0:
                if self._find_key(vk, mods):
                    return
                # typing goes to the find field; swallow editor shortcuts while it is focused
                if (mods & host.MOD_CTRL) == 0:
                    return
            elif vk == host.VK_ESCAPE:
                # focus moved to a button or the editor: ESC still closes the bar
                self._find_close_bar()
                return
            elif vk == host.VK_F3:
                self._find_next((mods & host.MOD_SHIFT) == 0)
                return
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                self._menu_move_sel(-1)
            elif vk == host.VK_DOWN:
                self._menu_move_sel(1)
            elif vk == host.VK_RETURN:
                if self.popup_hot >= 0 and self.popup_hot < len(self.popup_items):
                    if self.popup_items[self.popup_hot].enabled:
                        var act = self.popup_items[self.popup_hot].action
                        var arg = self.popup_items[self.popup_hot].arg
                        self.close_popup()
                        self._dispatch(act, arg)
            return
        var ctrl = (mods & host.MOD_CTRL) != 0
        var shift = (mods & host.MOD_SHIFT) != 0
        if vk == host.VK_F5:
            self._dispatch(A_RUN, 0)
        elif vk == host.VK_F6:
            self._dispatch(A_RUN_EXE, 0)
        elif vk == host.VK_F9:
            self._dispatch(A_STOP, 0)
        elif vk == host.VK_F1:
            self._dispatch(A_ABOUT, 0)
        elif vk == 123:
            # F12: go to definition; Shift+F12: find usages.
            if shift:
                self._dispatch(A_FIND_USAGES, 0)
            else:
                self._dispatch(A_GOTO_DEF, 0)
        elif vk == 113:
            # F2: rename the symbol under the caret.
            self._dispatch(A_RENAME_OPEN, 0)
        elif ctrl and vk == host.VK_SPACE:
            self._dispatch(A_COMPLETE_OPEN, 0)
        elif ctrl and vk == 75:
            self._dispatch(A_HOVER_DOC, 0)
        elif ctrl and vk == 83:
            self._dispatch(A_SAVE_AS if shift else A_SAVE, 0)
        elif ctrl and vk == 78:
            self._dispatch(A_NEW, 0)
        elif ctrl and vk == 79:
            self._dispatch(A_OPEN_FILE, 0)
        elif ctrl and vk == 87:
            self._dispatch(A_CLOSE_TAB, 0)
        elif ctrl and vk == 66:
            self._dispatch(A_BUILD, 0)
        elif ctrl and vk == 73 and shift:
            # Ctrl+Shift+I: format the active document.
            self._dispatch(A_FORMAT_DOC, 0)
        elif ctrl and vk == 70 and shift:
            # Ctrl+Shift+F: project-wide search in the bottom panel.
            self.panel_open = True
            self.bottom_tab = 3
            self.settings.panel_open = True
            self.settings.bottom_tab = 3
            save_settings(self.settings)
            self.search_focus = True
            host.focus_main()
            self.dirty = True
        elif ctrl and vk == 70:
            self._dispatch(A_FIND_OPEN, 0)
        elif ctrl and vk == 72:
            self._dispatch(A_FIND_REPLACE, 0)
        elif ctrl and vk == 71:
            self._dispatch(A_GOTO_OPEN, 0)
        elif vk == 114:
            self._dispatch(A_FIND_NEXT, 0)
        elif ctrl and vk == 74:
            self._dispatch(A_TOGGLE_PANEL, 0)
        elif ctrl and vk == 81:
            self._dispatch(A_EXIT, 0)
        elif ctrl and vk == 188:
            self._dispatch(A_SETTINGS, 0)
        elif ctrl and vk == 190:
            # Ctrl+.: apply the compiler quick fix on the caret line.
            self._dispatch(A_QUICK_FIX, 0)
        elif ctrl and (vk == host.VK_OEM_PLUS or vk == 107):
            self._dispatch(A_FONT_UP, 0)
        elif ctrl and (vk == host.VK_OEM_MINUS or vk == 109):
            self._dispatch(A_FONT_DOWN, 0)
        elif ctrl and vk == 48:
            self._dispatch(A_FONT_RESET, 0)
        elif ctrl and vk == host.VK_TAB:
            if len(self.tabs) > 1:
                var n = len(self.tabs)
                var k = self.active + (-1 if shift else 1)
                while k < 0:
                    k += n
                k = k % n
                self.activate(k)
        elif ctrl and (vk == host.VK_PRIOR or vk == host.VK_NEXT):
            if len(self.tabs) > 1:
                var n = len(self.tabs)
                var k = self.active + (-1 if vk == host.VK_PRIOR else 1)
                while k < 0:
                    k += n
                k = k % n
                self.activate(k)

    def _on_sci(mut self, code: Int, b: Int, c: Int, d: Int) -> None:
        if not self.has_tab():
            return
        if code == host.SCIN_CHARADDED:
            self.tabs[self.active].dirty = True
            if not self.autoclose_busy:
                self._autoclose_after_char(b)
                self._sig_after_char(b)
            self.refresh_lex()
            self._update_title()
            self.dirty = True
        elif code == host.SCIN_SAVEPOINTREACHED:
            self.tabs[self.active].dirty = False
            self._update_title()
            self.dirty = True
        elif code == host.SCIN_SAVEPOINTLEFT:
            self.tabs[self.active].dirty = True
            self._update_title()
            self.dirty = True
        elif code == host.SCIN_MODIFIED:
            if (c & 0x3) != 0:
                self.tabs[self.active].dirty = True
                self._update_title()
                self.dirty = True
        elif code == host.SCIN_MARGINCLICK:
            # b = click position, c = margin number; margin 2 is the fold margin.
            if c == 2:
                var line0 = scintilla.line_from_position(b)
                scintilla.toggle_fold(line0)
                self.dirty = True

    def _on_event(mut self, ev: List[Int32]) -> None:
        var t = Int(ev[0])
        # Events from the welcome window carry surface 2.
        if Int(ev[7]) == 2:
            if t == host.EV_MOUSE_MOVE:
                self.welcome_mx = Int(ev[1])
                self.welcome_my = Int(ev[2])
                var wi = find_hit(self.welcome_hits, self.welcome_mx, self.welcome_my)
                if wi != self.welcome_hot:
                    self.welcome_hot = wi
                    self._draw_welcome()
            elif t == host.EV_MOUSE_DOWN:
                self._welcome_mouse_down(Int(ev[1]), Int(ev[2]), Int(ev[3]))
            elif t == host.EV_MOUSE_LEAVE:
                if self.welcome_hot >= 0:
                    self.welcome_hot = -1
                    self._draw_welcome()
            elif t == host.EV_RESIZE:
                self._draw_welcome()
            elif t == host.EV_QUIT:
                self._request_quit()
            return
        if t == host.EV_MOUSE_MOVE:
            if Int(ev[7]) == 1:
                self._popup_mouse_move(Int(ev[1]), Int(ev[2]))
            else:
                self.mx = Int(ev[1])
                self.my = Int(ev[2])
                if self.drag != 0:
                    self._drag_move()
                elif self.tab_drag_active:
                    self._tab_drag_move()
                else:
                    var idx = find_hit(self.hits, self.mx, self.my)
                    if idx != self.hot:
                        self.hot = idx
                        self._set_hover_cursor()
                        self.dirty = True
        elif t == host.EV_MOUSE_DOWN:
            if Int(ev[7]) == 1:
                self._popup_mouse_down(Int(ev[1]), Int(ev[2]), Int(ev[3]))
            else:
                self._main_mouse_down(Int(ev[1]), Int(ev[2]), Int(ev[3]))
        elif t == host.EV_MOUSE_UP:
            if self.drag != 0:
                self.drag = 0
                self.dirty = True
            if self.tab_drag_active:
                self.tab_drag_active = False
                self.tab_drag_idx = -1
                self.dirty = True
        elif t == host.EV_MOUSE_LEAVE:
            if self.hot >= 0:
                self.hot = -1
                host.set_cursor(host.CURSOR_ARROW)
                self.dirty = True
        elif t == host.EV_KEY_DOWN:
            self._on_key(Int(ev[3]), Int(ev[4]))
        elif t == host.EV_CHAR:
            self._on_char(Int(ev[3]))
        elif t == host.EV_SCI:
            self._on_sci(Int(ev[3]), Int(ev[4]), Int(ev[5]), Int(ev[6]))
        elif t == host.EV_TICK:
            if self.job_active():
                self.dirty = True
        elif t == host.EV_RESIZE:
            var nd = Int(ev[5])
            if nd != self.dpi and nd > 0:
                self.dpi = nd
                self.reconfigure_editor()
            self.dirty = True
        elif t == host.EV_FOCUS_IN or t == host.EV_FOCUS_OUT:
            if t == host.EV_FOCUS_OUT and self.find_focus != 0:
                self.find_focus = 0
            self.dirty = True
        elif t == host.EV_DEACTIVATE:
            if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG:
                self.close_popup()
        elif t == host.EV_QUIT:
            self._request_quit()

    # ---------------------------------------------------------------- loop

    def loop(mut self) raises:
        var ev = List[Int32](length=8, fill=0)
        self.dirty = True
        while not self.quit_requested:
            _ = host.pump(16)
            while host.next_event(ev):
                self._on_event(ev)
            if self.job_active():
                var before_len = self.job.output.byte_length()
                var finished = poll_job(self.job)
                if self.job.output.byte_length() != before_len:
                    self.dirty = True
                if finished:
                    self._on_job_finished()
            if self.has_tab():
                var pl = self.tabs[self.active].line
                var pc = self.tabs[self.active].col
                var ppos = self.tabs[self.active].pos
                self._poll_caret()
                if self.tabs[self.active].line != pl or self.tabs[self.active].col != pc:
                    self.dirty = True
                if self.tabs[self.active].pos != ppos:
                    # caret moved: re-evaluate the bracket pair under it
                    self._update_braces()
            self._check_external_changes()
            self._autosave_recovery()
            self._term_poll()
            if self.dirty:
                self.dirty = False
                self.draw()

    # -------------------------------------------------------------- drawing

    def _btn(
        mut self,
        c: Canvas,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        action: Int,
        arg: Int,
        label: String,
        icon: Int,
        kind: Int,
        enabled: Bool,
    ) -> None:
        var th = self.theme.copy()
        var hov = (
            self.hot >= 0
            and self.mx >= x
            and self.mx < x + w
            and self.my >= y
            and self.my < y + h
        )
        if kind == 1:
            var bg = th.accent
            if not enabled:
                bg = th.surface
            c.rect(x, y, w, h, bg, 6)
            if enabled and hov:
                c.rect(x, y, w, h, 0x22FFFFFF, 6)
            var fg = th.accent_fg
            if not enabled:
                fg = th.text_dim
            var tx = x
            if icon > 0:
                icons.draw_icon(c, icon, x + 16, y + h // 2, 13, fg)
                tx = x + 28
            c.text(label, tx, y, w - (tx - x) - 8, h, 13.0, 600, fg, LEFT | VCENTER | ELLIPSIS)
        else:
            var bg = th.surface
            if enabled and hov:
                bg = th.hover
            c.rect(x, y, w, h, bg, 6)
            c.outline(x, y, w, h, th.border, 6)
            var fg = th.text
            if not enabled:
                fg = th.text_dim
            if hov and enabled and kind == 3:
                fg = th.error
            var tx = x
            if icon > 0:
                icons.draw_icon(c, icon, x + 16, y + h // 2, 13, fg)
                tx = x + 28
            c.text(label, tx, y, w - (tx - x) - 8, h, 12.5, 500, fg, LEFT | VCENTER | ELLIPSIS)
        if self.welcome_drawing:
            self.welcome_hits.append(Hit(x, y, w, h, action, arg))
        else:
            self.hits.append(Hit(x, y, w, h, action, arg))

    def _place_sci(mut self, x: Int, y: Int, w: Int, h: Int) -> None:
        host.sci_target(0)
        if self.has_tab() and w > 20 and h > 20:
            if not self.sci_visible:
                host.sci_show(True)
                self.sci_visible = True
            if x != self.sci_x or y != self.sci_y or w != self.sci_w or h != self.sci_h:
                host.sci_set_rect(x, y, w, h)
                self.sci_x = x
                self.sci_y = y
                self.sci_w = w
                self.sci_h = h
            if self.want_sci_focus:
                self.want_sci_focus = False
                host.sci_focus()
        else:
            if self.sci_visible:
                host.sci_show(False)
                self.sci_visible = False

    def _place_minimap(mut self, x: Int, y: Int, w: Int, h: Int) -> None:
        if not self.minimap_on or not self.has_tab() or w < 30 or h < 40:
            if self.minimap_visible:
                host.sci_target(2)
                host.sci_minimap_show(False)
                host.sci_target(0)
                self.minimap_visible = False
            return
        if not host.sci_minimap_exists():
            if not host.sci_minimap_create():
                return
            host.sci_target(2)
            # tiny font, no margins, no caret line, no wrap
            scintilla.configure_minimap(self.theme, self.settings.editor_font)
            host.sci_target(0)
        host.sci_target(2)
        if not self.minimap_visible:
            host.sci_minimap_show(True)
            self.minimap_visible = True
        if x != self.minimap_x or y != self.minimap_y or w != self.minimap_w or h != self.minimap_h:
            host.sci_minimap_rect(x, y, w, h)
            self.minimap_x = x
            self.minimap_y = y
            self.minimap_w = w
            self.minimap_h = h
        host.sci_target(0)

    def _place_split(mut self, x: Int, y: Int, w: Int, h: Int) -> None:
        if not self.split_on or not self.has_tab() or w < 40 or h < 40:
            if self.split_visible:
                host.sci_target(1)
                host.sci_split_show(False)
                host.sci_target(0)
                self.split_visible = False
            return
        if not host.sci_split_exists():
            if not host.sci_split_create():
                return
            # configure the new view with the same theme and font
            host.sci_target(1)
            scintilla.configure(self.theme, self.settings.editor_font, Float32(self.settings.font_size), host.get_dpi_scale())
            host.sci_target(0)
        host.sci_target(1)
        if not self.split_visible:
            host.sci_split_show(True)
            self.split_visible = True
        if x != self.split_x or y != self.split_y or w != self.split_w or h != self.split_h:
            host.sci_split_rect(x, y, w, h)
            self.split_x = x
            self.split_y = y
            self.split_w = w
            self.split_h = h
        host.sci_target(0)

    def _write_ui_dump(self) -> None:
        var out = String()
        if self.welcome_on and self.welcome_w > 0:
            # Welcome window is the active surface: dump its geometry and hits.
            out += "welcome " + String(self.welcome_w) + " " + String(self.welcome_h) + "\n"
            for k in range(len(self.welcome_hits)):
                var h = self.welcome_hits[k].copy()
                out += (
                    String(h.action) + " " + String(h.arg) + " " + String(h.x) + " "
                    + String(h.y) + " " + String(h.w) + " " + String(h.h) + "\n"
                )
            _ = host.fs_write(self.dump_path, out)
            return
        out += "window " + String(self.w) + " " + String(self.h) + "\n"
        if self.sci_visible:
            out += (
                "editor "
                + String(self.sci_x)
                + " "
                + String(self.sci_y)
                + " "
                + String(self.sci_w)
                + " "
                + String(self.sci_h)
                + "\n"
            )
        for k in range(len(self.hits)):
            var h = self.hits[k].copy()
            out += (
                String(h.action)
                + " "
                + String(h.arg)
                + " "
                + String(h.x)
                + " "
                + String(h.y)
                + " "
                + String(h.w)
                + " "
                + String(h.h)
                + "\n"
            )
        if self.popup_kind > 0:
            out += (
                "popup "
                + String(self.popup_kind)
                + " "
                + String(self.popup_x)
                + " "
                + String(self.popup_y)
                + " "
                + String(self.popup_w)
                + " "
                + String(self.popup_h)
                + "\n"
            )
            if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG:
                var yy = 6
                for k in range(len(self.popup_items)):
                    if self.popup_items[k].kind == 1:
                        yy += 9
                    else:
                        out += "m " + String(k) + " " + String(yy) + " 26\n"
                        yy += 26
            else:
                for k in range(len(self.popup_hits)):
                    var h = self.popup_hits[k].copy()
                    out += (
                        "p "
                        + String(h.action)
                        + " "
                        + String(h.arg)
                        + " "
                        + String(h.x)
                        + " "
                        + String(h.y)
                        + " "
                        + String(h.w)
                        + " "
                        + String(h.h)
                        + "\n"
                    )
        _ = host.fs_write(self.dump_path, out)

    def _find_field(
        mut self,
        c: Canvas,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        action: Int,
        text: String,
        focused: Bool,
        placeholder: String,
    ) -> None:
        var th = self.theme.copy()
        c.rect(x, y, w, h, th.editor_bg, 5)
        c.outline(x, y, w, h, th.accent if focused else th.border, 5)
        if text.byte_length() == 0:
            c.text(placeholder, x + 8, y, w - 16, h, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(text, x + 8, y, w - 16, h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if focused:
            var tw = c.text_w(text, 12.0, 400)
            var cx = x + 8 + tw + 1
            if cx > x + w - 10:
                cx = x + w - 10
            if (self.frame_no // 30) % 2 == 0:
                c.rect(cx, y + 5, 2, h - 10, th.accent, 1)
        self.hits.append(Hit(x, y, w, h, action, 0))

    def _draw_find_bar(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        c.rect(x, y, w, h, th.panel_alt)
        c.line(x, y + h - 1, x + w, y + h - 1, th.border_soft)
        var row_h = 26
        var fy = y + 4
        var fx = x + 10
        var fw = min(280, max(120, w - 330))
        self._find_field(c, fx, fy, fw, row_h, A_FIND_FIELD, self.find_text.copy(), self.find_focus == 1, "Find")
        fx += fw + 6
        # case toggle
        var case_w = 34
        var case_on = self.find_case
        var case_hov = self.hot >= 0 and self.mx >= fx and self.mx < fx + case_w and self.my >= fy and self.my < fy + row_h
        c.rect(fx, fy, case_w, row_h, th.accent_tint if case_on else (th.hover if case_hov else th.surface), 5)
        c.outline(fx, fy, case_w, row_h, th.accent if case_on else th.border, 5)
        c.text("Aa", fx, fy, case_w, row_h, 11.5, 600, th.accent if case_on else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(fx, fy, case_w, row_h, A_FIND_CASE, 0))
        fx += case_w + 6
        # regex toggle
        var rx_w = 34
        var rx_on = self.find_regex
        var rx_hov = self.hot >= 0 and self.mx >= fx and self.mx < fx + rx_w and self.my >= fy and self.my < fy + row_h
        c.rect(fx, fy, rx_w, row_h, th.accent_tint if rx_on else (th.hover if rx_hov else th.surface), 5)
        c.outline(fx, fy, rx_w, row_h, th.accent if rx_on else th.border, 5)
        c.text(".*", fx, fy, rx_w, row_h, 11.5, 600, th.accent if rx_on else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(fx, fy, rx_w, row_h, A_FIND_REGEX, 0))
        fx += rx_w + 6
        self._btn(c, fx, fy, 62, row_h, A_FIND_PREV, 0, "Prev", 0, 0, True)
        fx += 62 + 4
        self._btn(c, fx, fy, 62, row_h, A_FIND_NEXT, 0, "Next", 0, 0, True)
        fx += 62 + 8
        if self.find_msg.byte_length() > 0:
            var mw = max(40, x + w - 40 - fx)
            c.text(self.find_msg, fx, fy, mw, row_h, 11.5, 500, th.warning, LEFT | VCENTER | ELLIPSIS)
        # close X
        var cbx = x + w - 32
        var c_hov = self.hot >= 0 and self.mx >= cbx and self.mx < cbx + 24 and self.my >= fy and self.my < fy + row_h
        if c_hov:
            c.rect(cbx, fy, 24, row_h, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, cbx + 12, fy + row_h // 2, 11, th.text if c_hov else th.text_soft)
        self.hits.append(Hit(cbx, fy, 24, row_h, A_FIND_CLOSE, 0))
        if self.find_replace:
            var ry = fy + row_h + 4
            var rx = x + 10
            self._find_field(c, rx, ry, fw, row_h, A_REPL_FIELD, self.repl_text.copy(), self.find_focus == 2, "Replace")
            rx += fw + 6
            self._btn(c, rx, ry, 74, row_h, A_REPLACE_ONE, 0, "Replace", 0, 0, True)
            rx += 74 + 4
            self._btn(c, rx, ry, 74, row_h, A_REPLACE_ALL, 0, "All", 0, 0, True)

    def draw(mut self) -> None:
        var buf = List[Int32](length=2, fill=0)
        host.client_size(buf)
        self.w = Int(buf[0])
        self.h = Int(buf[1])
        if self.w <= 0 or self.h <= 0:
            return
        self.hits = List[Hit]()
        var th = self.theme.copy()
        host.frame_begin(0)
        host.set_surface_bg(0, th.bg)
        var c = Canvas(0, th)
        c.rect(0, 0, self.w, self.h, th.bg)

        var act_w = ACTBAR_W
        var body_top = BODY_TOP
        var body_bottom = self.h - SB_H
        if body_bottom < body_top + 60:
            body_bottom = body_top + 60
        var eff_sidebar = self.sidebar_open and self.w >= 760
        var side_w = self.sidebar_w if eff_sidebar else 0
        if side_w > self.w - act_w - 260:
            side_w = max(150, self.w - act_w - 260)
        var ed_x = act_w + side_w
        var ed_w = self.w - ed_x
        var ph = 0
        if self.panel_open:
            ph = self.panel_h
            var max_ph = max(80, body_bottom - body_top - 160)
            ph = clamp_int(ph, 80, max_ph)
            if ph > body_bottom - body_top:
                ph = body_bottom - body_top
        self.panel_h_cur = ph
        var panel_y = body_bottom - ph
        var ed_bottom = panel_y if self.panel_open else body_bottom
        var tabbar_y = body_top
        var find_h = 0
        if self.find_open and self.has_tab():
            find_h = 62 if self.find_replace else 34
        var ed_sci_y = tabbar_y + TABBAR_H + find_h
        var ed_sci_h = ed_bottom - ed_sci_y

        # --- menu bar
        c.rect(0, 0, self.w, MB_H, th.panel)
        c.line(0, MB_H - 1, self.w, MB_H - 1, th.border_soft)
        icons.logo(c, 20, 16, 15, th.accent, th.accent_fg)
        c.text("moJoJo", 34, 0, 72, MB_H, 13.0, 700, th.text, LEFT | VCENTER)
        var labels = List[String]()
        labels.append("File")
        labels.append("Edit")
        labels.append("View")
        labels.append("Run")
        labels.append("Help")
        var mx0 = 108
        for i in range(5):
            var lw = c.text_w(labels[i], 13.0, 500) + 22
            var hovered = (
                self.hot >= 0 and self.mx >= mx0 and self.mx < mx0 + lw and self.my >= 3 and self.my < MB_H - 3
            )
            if self.popup_kind == POPUP_MENU and self.menu_which == i:
                c.rect(mx0, 4, lw, MB_H - 8, th.active, 5)
            elif hovered:
                c.rect(mx0, 4, lw, MB_H - 8, th.hover, 5)
            c.text(labels[i], mx0, 0, lw, MB_H, 13.0, 500, th.text, CENTER | VCENTER)
            self.hits.append(Hit(mx0, 0, lw, MB_H, A_MENU_FILE + i, mx0))
            mx0 += lw + 2
        # right: SDK indicator
        var sdk_txt = "No SDK"
        var sdk_col = th.error
        if self.sdk.found and self.sdk.runtime_found:
            sdk_txt = "SDK ready"
            sdk_col = th.success
        elif self.sdk.found:
            sdk_txt = "SDK partial"
            sdk_col = th.warning
        var stw = c.text_w(sdk_txt, 11.5, 600)
        var sx = self.w - 14 - stw
        var sdot_x = sx - 10
        c.circle(sdot_x, 16, 3, sdk_col)
        c.text(sdk_txt, sx, 0, stw + 2, MB_H, 11.5, 600, sdk_col, LEFT | VCENTER)
        self.hits.append(Hit(sdot_x - 12, 4, stw + 34, MB_H - 8, A_SETTINGS, 0))

        # --- toolbar
        var tby = MB_H
        c.rect(0, tby, self.w, TB_H, th.bg)
        c.line(0, tby + TB_H - 1, self.w, tby + TB_H - 1, th.border_soft)
        var by = tby + 8
        var bh = 28
        var bx = 10
        var running = self.job_active()
        # Run button with shortcut chip
        var rw = 98
        var r_enabled = not running
        var r_bg = th.accent if r_enabled else th.surface
        c.rect(bx, by, rw, bh, r_bg, 6)
        var r_hov = self.hot >= 0 and self.mx >= bx and self.mx < bx + rw and self.my >= by and self.my < by + bh
        if r_enabled and r_hov:
            c.rect(bx, by, rw, bh, 0x22FFFFFF, 6)
        var r_fg = th.accent_fg if r_enabled else th.text_dim
        icons.draw_icon(c, icons.ICON_RUN, bx + 16, by + 14, 12, r_fg)
        c.text("Run", bx + 27, by, 36, bh, 13.0, 600, r_fg, LEFT | VCENTER)
        if r_enabled:
            c.rect(bx + 63, by + 6, 26, 16, 0x26000000, 4)
        c.text("F5", bx + 63, by + 6, 26, 16, 10.5, 600, r_fg, CENTER | VCENTER)
        self.hits.append(Hit(bx, by, rw, bh, A_RUN, 0))
        bx += rw + 8
        self._btn(c, bx, by, 90, bh, A_BUILD, 0, "Build", icons.ICON_BUILD, 0, not running)
        bx += 90 + 8
        self._btn(c, bx, by, 108, bh, A_RUN_EXE, 0, "Run EXE", icons.ICON_RUN, 0, not running)
        bx += 108 + 8
        self._btn(c, bx, by, 82, bh, A_STOP, 0, "Stop", icons.ICON_STOP, 3, running)
        bx += 82 + 12
        c.line(bx, by + 4, bx, by + bh - 4, th.border_soft)
        bx += 12
        # config pill
        var cfg_w = 124
        var cfg_txt = config_label(self.settings.config)
        c.rect(bx, by, cfg_w, bh, th.hover if (self.popup_kind == POPUP_CONFIG or (self.hot >= 0 and self.mx >= bx and self.mx < bx + cfg_w and self.my >= by and self.my < by + bh)) else th.surface, 6)
        c.outline(bx, by, cfg_w, bh, th.border, 6)
        c.text(cfg_txt, bx + 12, by, 72, bh, 12.5, 500, th.text, LEFT | VCENTER)
        icons.draw_icon(c, icons.ICON_CHEV_DOWN, bx + cfg_w - 16, by + 14, 10, th.text_soft)
        self.hits.append(Hit(bx, by, cfg_w, bh, A_CONFIG_COMBO, bx))
        # spinner + label
        if running:
            var spin = "Building " if self.job.kind == JOB_BUILD else "Running "
            var jl = self.job.label
            var lw = min(230, max(80, c.text_w(jl, 12.0, 500)))
            var lx = self.w - 16 - lw
            if lx > bx + cfg_w + 20:
                var ang = Float32((self.frame_no * 24) % 360)
                var rad = Float32(ang * 3.14159265 / 180.0)
                c.circle(lx - 16, by + 14, 6, with_alpha(th.accent, 55), 1)
                c.arc(lx - 16, by + 14, 6, rad, Float32(1.9), th.accent, 2)
                c.text(jl, lx, by, lw, bh, 12.0, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
                _ = spin

        # --- activity bar
        var ab_y = body_top
        var ab_h = body_bottom - body_top
        c.rect(0, ab_y, act_w, ab_h, th.panel)
        c.line(act_w - 1, ab_y, act_w - 1, body_bottom, th.border_soft)
        var act_items = List[Int]()
        var act_icons = List[Int]()
        var act_actions = List[Int]()
        var act_args = List[Int]()
        var act_cys = List[Int]()
        act_icons.append(icons.ICON_FILES)
        act_actions.append(A_ACT_FILES)
        act_args.append(0)
        act_cys.append(ab_y + 22)
        act_icons.append(icons.ICON_PANEL)
        act_actions.append(A_ACT_RUN)
        act_args.append(0)
        act_cys.append(ab_y + 64)
        act_icons.append(icons.ICON_SUN)
        act_actions.append(A_TOGGLE_THEME)
        act_args.append(0)
        act_cys.append(body_bottom - 70)
        act_icons.append(icons.ICON_GEAR)
        act_actions.append(A_ACT_SETTINGS)
        act_args.append(0)
        act_cys.append(body_bottom - 28)
        for i in range(len(act_icons)):
            var icon = act_icons[i]
            var act = act_actions[i]
            var arg = act_args[i]
            var cy = act_cys[i]
            var ix = 6
            var iy = cy - 17
            var iw = 32
            var ih = 34
            var hov = self.hot >= 0 and self.mx >= ix and self.mx < ix + iw and self.my >= iy and self.my < iy + ih
            var selected = False
            if act == A_ACT_FILES and eff_sidebar:
                selected = True
            elif act == A_ACT_RUN and self.panel_open:
                selected = True
            if selected:
                c.rect(ix + 3, iy, iw - 6, ih, th.active, 6)
                c.rect(0, cy - 11, 2, 22, th.accent, 1)
            elif hov:
                c.rect(ix + 3, iy, iw - 6, ih, th.hover, 6)
            var ic = th.text if selected else th.text_soft
            if act == A_ACT_SETTINGS and self.popup_kind == POPUP_SETTINGS:
                ic = th.accent
            icons.draw_icon(c, icon, 22, cy, 17, ic)
            self.hits.append(Hit(ix, iy, iw, ih, act, arg))

        # --- sidebar
        if eff_sidebar and side_w > 0:
            var sx0 = act_w
            c.rect(sx0, body_top, side_w, body_bottom - body_top, th.panel)
            c.line(sx0 + side_w - 1, body_top, sx0 + side_w - 1, body_bottom, th.border_soft)
            c.text("EXPLORER", sx0 + 14, body_top + 6, side_w - 90, 28, 10.5, 700, th.text_dim, LEFT | VCENTER)
            # header buttons
            var obx = sx0 + side_w - 60
            var ob_hov = self.hot >= 0 and self.mx >= obx and self.mx < obx + 24 and self.my >= body_top + 8 and self.my < body_top + 32
            if ob_hov:
                c.rect(obx, body_top + 8, 24, 24, th.hover, 5)
            icons.draw_icon(c, icons.ICON_OPEN, obx + 12, body_top + 20, 14, th.text_soft)
            self.hits.append(Hit(obx, body_top + 8, 24, 24, A_OPEN_FOLDER, 0))
            var rbx = sx0 + side_w - 32
            var rb_hov = self.hot >= 0 and self.mx >= rbx and self.mx < rbx + 24 and self.my >= body_top + 8 and self.my < body_top + 32
            if rb_hov:
                c.rect(rbx, body_top + 8, 24, 24, th.hover, 5)
            icons.draw_icon(c, icons.ICON_REFRESH, rbx + 12, body_top + 20, 13, th.text_soft)
            self.hits.append(Hit(rbx, body_top + 8, 24, 24, A_REFRESH_TREE, 0))
            # project header
            var proj_y = body_top + 38
            if self.project.root.byte_length() > 0:
                c.text(self.project.name().upper(), sx0 + 14, proj_y, side_w - 24, 24, 11.0, 600, th.text, LEFT | VCENTER | ELLIPSIS)
            else:
                c.text("NO FOLDER OPENED", sx0 + 14, proj_y, side_w - 24, 24, 11.0, 600, th.text_dim, LEFT | VCENTER | ELLIPSIS)
            c.clip(sx0, body_top + 64, side_w - 1, body_bottom - body_top - 64)
            if self.project.root.byte_length() == 0:
                c.text("Open a folder to browse project files.", sx0 + 16, proj_y + 34, side_w - 32, 22, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
                self._btn(c, side_w + sx0, proj_y + 66, min(160, side_w - 32), 30, A_OPEN_FOLDER, 0, "Open Folder", icons.ICON_FOLDER, 1, True)
            else:
                var rows_y = proj_y + 26
                var active_path = String()
                if self.has_tab():
                    active_path = self.tabs[self.active].path
                for k in range(len(self.project.rows)):
                    var ry = rows_y + k * TREE_ROW_H
                    if ry + TREE_ROW_H > body_bottom:
                        break
                    var row = self.project.rows[k].copy()
                    var sel = active_path.byte_length() > 0 and path_eq(active_path, row.path) and not row.is_dir
                    var hov = self.hot >= 0 and self.mx >= sx0 and self.mx < sx0 + side_w and self.my >= ry and self.my < ry + TREE_ROW_H
                    if sel:
                        c.rect(sx0, ry, side_w - 3, TREE_ROW_H, th.active, 0)
                        c.rect(sx0, ry, 2, TREE_ROW_H, th.accent, 0)
                    elif hov:
                        c.rect(sx0, ry, side_w - 3, TREE_ROW_H, th.hover, 0)
                    var ix0 = sx0 + 10 + row.depth * 12
                    if row.is_dir:
                        icons.draw_icon(c, icons.ICON_CHEV_DOWN if row.expanded else icons.ICON_CHEV_RIGHT, ix0 + 6, ry + 12, 10, th.text_soft)
                        icons.draw_icon(c, icons.ICON_FOLDER, ix0 + 22, ry + 12, 14, th.accent)
                    else:
                        var is_mojo = ext_lower(row.name) == ".mojo"
                        icons.draw_icon(c, icons.ICON_FILE, ix0 + 22, ry + 12, 14, th.accent if is_mojo else th.text_soft)
                    c.text(row.name, ix0 + 34, ry, max(20, side_w - (ix0 - sx0) - 42), TREE_ROW_H, 12.5, 500 if sel else 400, th.text if row.is_dir or sel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                    self.hits.append(Hit(sx0, ry, side_w - 3, TREE_ROW_H, A_TREE, k))
            c.unclip()
            # drag handle
            c.rect(sx0 + side_w - 2, body_top, 4, body_bottom - body_top, with_alpha(th.accent, 1), 0)
            self.hits.append(Hit(sx0 + side_w - 3, body_top, 6, body_bottom - body_top, A_DRAG_SIDEBAR, 0))
            self.hits.append(Hit(sx0 + side_w - 3, body_top, 6, body_bottom - body_top, A_DRAG_SIDEBAR, 0))
        else:
            # invisible drag handle when sidebar hidden? none
            _ = 0

        # --- editor region
        if ed_w < 120:
            ed_w = 120
            ed_x = self.w - ed_w
        if len(self.tabs) == 0:
            # No project open: the welcome window (surface 2) is the entry point.
            # The main window is hidden in that state.
            self._place_sci(ed_x, ed_sci_y, ed_w, ed_sci_h)
        else:
            # tab bar
            c.rect(ed_x, tabbar_y, ed_w, TABBAR_H, th.panel_alt)
            c.line(ed_x, tabbar_y + TABBAR_H - 1, ed_x + ed_w, tabbar_y + TABBAR_H - 1, th.border_soft)
            var nt = len(self.tabs)
            var tw = 190
            if nt > 1:
                tw = min(190, max(110, ed_w // nt))
            if tw > ed_w:
                tw = ed_w
            self.tab_drag_tw = tw
            self.tab_drag_ed_x = ed_x
            c.clip(ed_x, tabbar_y, ed_w, TABBAR_H)
            for i in range(nt):
                var tx = ed_x + i * tw
                if tx >= ed_x + ed_w:
                    break
                var tab = self.tabs[i].copy()
                var is_act = i == self.active
                var t_hov = self.hot >= 0 and self.mx >= tx and self.mx < tx + tw and self.my >= tabbar_y and self.my < tabbar_y + TABBAR_H
                if self.tab_drag_active and self.tab_drag_idx == i:
                    c.rect(tx, tabbar_y, tw, TABBAR_H, th.active, 0)
                    c.rect(tx, tabbar_y, tw, 2, th.accent, 0)
                elif is_act:
                    c.rect(tx, tabbar_y, tw, TABBAR_H, th.editor_bg, 0)
                    c.rect(tx, tabbar_y, tw, 2, th.accent, 0)
                elif t_hov:
                    c.rect(tx, tabbar_y, tw, TABBAR_H, th.hover, 0)
                c.line(tx + tw - 1, tabbar_y, tx + tw - 1, tabbar_y + TABBAR_H, th.border_soft)
                var is_mojo = ext_lower(tab.name) == ".mojo"
                icons.draw_icon(c, icons.ICON_FILE, tx + 16, tabbar_y + 17, 13, th.accent if is_mojo else th.text_soft)
                var name_col = th.text if is_act else th.text_soft
                c.text(tab.name, tx + 28, tabbar_y, tw - 28 - 30, TABBAR_H, 12.5, 500 if is_act else 400, name_col, LEFT | VCENTER | ELLIPSIS)
                if tab.dirty:
                    c.circle(tx + tw - 22, tabbar_y + 17, 3, th.accent)
                if t_hov or not tab.dirty:
                    icons.draw_icon(c, icons.ICON_CLOSE, tx + tw - 13, tabbar_y + 17, 10, th.text_soft if not t_hov else th.text)
                self.hits.append(Hit(tx, tabbar_y, max(1, tw - 28), TABBAR_H, A_TAB, i))
                self.hits.append(Hit(tx + tw - 28, tabbar_y + 6, 26, TABBAR_H - 12, A_TAB_CLOSE, i))
            c.unclip()
            # find / replace bar
            if find_h > 0:
                self._draw_find_bar(c, ed_x, tabbar_y + TABBAR_H, ed_w, find_h)
            # editor backdrop
            c.rect(ed_x, ed_sci_y, ed_w, ed_sci_h, th.editor_bg)
            var mm_w = 84 if (self.minimap_on and ed_w >= 520) else 0
            var main_w = ed_w - mm_w
            if self.split_on and main_w >= 520:
                var half = (main_w - 6) // 2
                self._place_sci(ed_x, ed_sci_y, half, ed_sci_h)
                c.rect(ed_x + half, ed_sci_y, 6, ed_sci_h, th.border_soft, 0)
                self._place_split(ed_x + half + 6, ed_sci_y, main_w - half - 6, ed_sci_h)
            else:
                self._place_sci(ed_x, ed_sci_y, main_w, ed_sci_h)
                self._place_split(0, 0, 0, 0)
            if mm_w > 0:
                c.rect(ed_x + main_w, ed_sci_y, 1, ed_sci_h, th.border_soft, 0)
                self._place_minimap(ed_x + main_w + 1, ed_sci_y, mm_w - 1, ed_sci_h)
            else:
                self._place_minimap(0, 0, 0, 0)

        # --- bottom panel
        if self.panel_open and ph > 0 and ed_w > 0:
            var py = panel_y
            c.rect(ed_x, py, ed_w, ph, th.panel_alt)
            c.line(ed_x, py, ed_x + ed_w, py, th.border)
            var p_tab_names = List[String]()
            p_tab_names.append("PROBLEMS")
            p_tab_names.append("OUTPUT")
            p_tab_names.append("TERMINAL")
            p_tab_names.append("SEARCH")
            var hx = ed_x + 8
            var all_d = self._all_diags()
            for i in range(4):
                var lw = c.text_w(p_tab_names[i], 11.5, 600)
                var item_w = lw + 20
                if i == 0 and len(all_d) > 0:
                    item_w += 20
                var hover = self.hot >= 0 and self.mx >= hx and self.mx < hx + item_w and self.my >= py + 4 and self.my < py + PANEL_HEAD_H - 2
                var is_act = self.bottom_tab == i
                var col = th.text if is_act else (th.text if hover else th.text_dim)
                c.text(p_tab_names[i], hx + 10, py + 2, lw + 2, PANEL_HEAD_H - 4, 11.5, 600, col, LEFT | VCENTER)
                if i == 0 and len(all_d) > 0:
                    var errs = count_errors(all_d)
                    var bad = errs if errs > 0 else len(all_d)
                    var badge = String(bad)
                    var bw = max(16, c.text_w(badge, 10.0, 700) + 8)
                    var bcol = th.error if errs > 0 else th.warning
                    c.rect(hx + 10 + lw + 4, py + 8, bw, 15, with_alpha(bcol, 40), 7)
                    c.text(badge, hx + 10 + lw + 4, py + 8, bw, 15, 10.0, 700, bcol, CENTER | VCENTER)
                if is_act:
                    c.rect(hx + 7, py + PANEL_HEAD_H - 3, item_w - 14, 2, th.accent, 1)
                self.hits.append(Hit(hx, py + 4, item_w, PANEL_HEAD_H - 8, A_PANEL_TAB, i))
                hx += item_w + 4
            # close X
            var cbx = ed_x + ed_w - 30
            var c_hov = self.hot >= 0 and self.mx >= cbx and self.mx < cbx + 22 and self.my >= py + 5 and self.my < py + 27
            if c_hov:
                c.rect(cbx, py + 5, 22, 22, th.hover, 5)
            icons.draw_icon(c, icons.ICON_CLOSE, cbx + 11, py + 16, 11, th.text if c_hov else th.text_soft)
            self.hits.append(Hit(cbx, py + 5, 22, 22, A_PANEL_CLOSE, 0))
            # content
            var cy_p = py + PANEL_HEAD_H
            var ch_p = ph - PANEL_HEAD_H - 2
            c.clip(ed_x, cy_p, ed_w, ch_p)
            if self.bottom_tab == 0:
                var all_p = self._all_diags()
                if len(all_p) == 0:
                    c.text("No problems detected in the open files.", ed_x + 18, cy_p + 12, ed_w - 36, 22, 12.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                else:
                    for i in range(len(all_p)):
                        var ry = cy_p + i * DIAG_ROW_H
                        if ry + DIAG_ROW_H > cy_p + ch_p:
                            break
                        var d = all_p[i].copy()
                        var hov = self.hot >= 0 and self.mx >= ed_x and self.mx < ed_x + ed_w and self.my >= ry and self.my < ry + DIAG_ROW_H
                        if hov:
                            c.rect(ed_x, ry, ed_w, DIAG_ROW_H, th.hover, 0)
                        var ic_col = th.error if d.severity == 0 else th.warning
                        icons.draw_icon(c, icons.ICON_ERROR if d.severity == 0 else icons.ICON_WARNING, ed_x + 18, ry + DIAG_ROW_H // 2, 13, ic_col)
                        var meta = file_name(d.path) + ":" + String(d.line) + ":" + String(d.col)
                        var mw = min(c.text_w(meta, 12.0, 500) + 16, max(80, ed_w // 2))
                        c.text(meta, ed_x + 34, ry, mw, DIAG_ROW_H, 12.0, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
                        c.text(d.message, ed_x + 34 + mw, ry, max(20, ed_w - 34 - mw - 12), DIAG_ROW_H, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
                        self.hits.append(Hit(ed_x, ry, ed_w, DIAG_ROW_H, A_DIAG, i))
            elif self.bottom_tab == 1:
                var disp = String()
                if self.job.kind != JOB_NONE:
                    disp = "$ " + self.job.cmdline + "\n\n" + self.job.output
                if disp.byte_length() == 0:
                    c.text("No output yet. Press F5 to run the current file or Ctrl+B to build an executable.", ed_x + 18, cy_p + 12, ed_w - 36, 22, 12.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                else:
                    var lines = split_lines(disp)
                    var nl = len(lines)
                    while nl > 0 and lines[nl - 1].byte_length() == 0:
                        nl -= 1
                    var line_h = 17
                    var rows = max(1, (ch_p - 12) // line_h)
                    var start = nl - rows
                    if start < 0:
                        start = 0
                    var ly = cy_p + 6
                    for i in range(start, nl):
                        var line = lines[i]
                        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
                            line = substr(line, 0, line.byte_length() - 1)
                        var col = th.text
                        if str_find(line, "error:") >= 0 or str_find(line, "error[") >= 0:
                            col = th.error
                        elif str_find(line, "warning:") >= 0:
                            col = th.warning
                        elif line.startswith("[moJoJo]"):
                            col = th.accent
                        elif line.startswith("$ "):
                            col = th.text_soft
                        c.text(line, ed_x + 14, ly, ed_w - 28, line_h, 12.0, 400, col, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                        ly += line_h
                        if ly > cy_p + ch_p:
                            break
            elif self.bottom_tab == 2:
                self._draw_terminal_panel(c, ed_x, cy_p, ed_w, ch_p)
            else:
                self._draw_search_panel(c, ed_x, cy_p, ed_w, ch_p)
            c.unclip()
            # panel drag handle (top edge)
            var phov = self.hot >= 0 and self.mx >= ed_x and self.mx < ed_x + ed_w and self.my >= py - 3 and self.my < py + 3
            if phov or self.drag == 2:
                c.rect(ed_x + ed_w // 2 - 18, py - 1, 36, 3, th.accent, 1)
            c.rect(ed_x, py - 3, ed_w, 6, with_alpha(th.accent, 1), 0)
            self.hits.append(Hit(ed_x, py - 3, ed_w, 6, A_DRAG_PANEL, 0))

        # --- status bar
        var sy = self.h - SB_H
        c.rect(0, sy, self.w, SB_H, th.panel)
        c.line(0, sy, self.w, sy, th.border)
        # right side items
        var right_items = List[String]()
        var right_cols = List[UInt32]()
        if self.has_tab():
            right_items.append("Ln " + String(self.tabs[self.active].line) + ", Col " + String(self.tabs[self.active].col))
            right_cols.append(th.text)
        right_items.append("UTF-8")
        right_cols.append(th.text_soft)
        if self.has_tab():
            right_items.append(eol_label(self.tabs[self.active].eol))
            right_cols.append(th.text_soft)
        right_items.append("Mojo")
        right_cols.append(th.text_soft)
        if self.sdk.found:
            right_items.append("SDK")
            right_cols.append(th.success if self.sdk.runtime_found else th.warning)
        else:
            right_items.append("No SDK")
            right_cols.append(th.error)
        var rx = self.w - 12
        for i in range(len(right_items)):
            var ri = len(right_items) - 1 - i
            var rw = c.text_w(right_items[ri], 11.5, 500)
            rx -= rw
            c.text(right_items[ri], rx, sy, rw + 2, SB_H, 11.5, 500, right_cols[ri], LEFT | VCENTER)
            if self.has_tab() and right_items[ri] == eol_label(self.tabs[self.active].eol):
                self.hits.append(Hit(rx - 4, sy, rw + 8, SB_H, A_EOL_TOGGLE, 0))
            rx -= 14
        # left side
        var lx = 10
        var cfg_s = config_label(self.settings.config)
        var cw = c.text_w(cfg_s, 11.5, 600)
        c.rect(lx, sy + 8, 6, 8, th.accent, 2)
        c.text(cfg_s, lx + 11, sy, cw + 2, SB_H, 11.5, 600, th.accent, LEFT | VCENTER)
        lx += 11 + cw + 10
        c.line(lx, sy + 6, lx, sy + SB_H - 6, th.border_soft)
        lx += 10
        var msg = self.status_msg
        var msg_col = th.text
        if msg.byte_length() == 0:
            if self.has_tab() and self.tabs[self.active].path.byte_length() > 0:
                msg = self.tabs[self.active].path
                msg_col = th.text_soft
            elif self.has_tab():
                msg = "New Mojo file (unsaved)"
                msg_col = th.text_soft
            else:
                msg = "Ready"
                msg_col = th.text_soft
        var avail = max(20, rx - lx - 8)
        c.text(msg, lx, sy, avail, SB_H, 11.5, 400, msg_col, LEFT | VCENTER | ELLIPSIS)
        # sdk warning banner line above status when missing
        if (not self.sdk.found or not self.sdk.runtime_found) and len(self.tabs) == 0 and ed_w > 0:
            # nothing extra; handled in start screen below
            _ = 0

        host.frame_end(0)
        self.frame_no += 1
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()

    # ------------------------------------------------------------ popup UI

    def _pbtn(
        mut self,
        c: Canvas,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        action: Int,
        arg: Int,
        label: String,
        kind: Int,
        selected: Bool,
    ) -> None:
        var th = self.theme.copy()
        var idx = len(self.popup_hits)
        var hov = self.popup_hot == idx
        if kind == 1 or selected:
            var bg = th.accent_tint if selected else th.accent
            c.rect(x, y, w, h, bg, 6)
            c.outline(x, y, w, h, th.accent, 6)
            if hov:
                c.rect(x, y, w, h, UInt32(0x22FFFFFF) if not selected else UInt32(0x18FFFFFF), 6)
            var fg = th.accent if selected else th.accent_fg
            c.text(label, x, y, w, h, 12.0, 600 if selected else 500, fg, CENTER | VCENTER | ELLIPSIS)
        else:
            c.rect(x, y, w, h, th.hover if hov else th.surface, 6)
            c.outline(x, y, w, h, th.border, 6)
            c.text(label, x, y, w, h, 12.0, 500, th.text, CENTER | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(x, y, w, h, action, arg))

    def _field(
        mut self,
        c: Canvas,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        action: Int,
        text: String,
        focused: Bool,
        focus_id: Int,
    ) -> None:
        var th = self.theme.copy()
        var idx = len(self.popup_hits)
        var hov = self.popup_hot == idx
        c.rect(x, y, w, h, th.editor_bg, 6)
        c.outline(x, y, w, h, th.accent if focused else (th.hover if hov else th.border), 6)
        c.text(text, x + 9, y, w - 18, h, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if focused and self.field_focus == focus_id:
            var tw = c.text_w(text, 12.5, 400)
            var cx = x + 9 + tw + 1
            if cx > x + w - 12:
                cx = x + w - 12
            if (self.frame_no // 30) % 2 == 0:
                c.rect(cx, y + 6, 2, h - 12, th.accent, 1)
        self.popup_hits.append(Hit(x, y, w, h, action, 0))

    def draw_popup(mut self) -> None:
        if self.popup_kind == 0:
            return
        var th = self.theme.copy()
        host.frame_begin(1)
        host.set_surface_bg(1, th.panel_alt)
        var c = Canvas(1, th)
        var pw = self.popup_w
        var ph = self.popup_h
        self.popup_hits = List[Hit]()
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG:
            c.rect(0, 0, pw, ph, th.panel_alt, 8)
            c.outline(0, 0, pw, ph, th.border, 8)
            var yy = 6
            for k in range(len(self.popup_items)):
                var it = self.popup_items[k].copy()
                if it.kind == 1:
                    c.line(10, yy + 4, pw - 10, yy + 4, th.border_soft)
                    yy += 9
                else:
                    var hov = self.popup_hot == k and it.enabled
                    if hov:
                        c.rect(4, yy, pw - 8, 26, th.active, 5)
                    if self.popup_kind == POPUP_CONFIG and it.kind == 2:
                        var checked = it.arg == self.settings.config
                        if checked:
                            icons.draw_icon(c, icons.ICON_CHECK, 18, yy + 13, 12, th.accent)
                        c.text(it.label, 32, yy, pw - 44, 26, 12.5, 600 if checked else 400, th.text if checked else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                    else:
                        var fg = th.text if it.enabled else th.text_dim
                        c.text(it.label, 14, yy, pw - 28 - 56, 26, 13.0, 400, fg, LEFT | VCENTER | ELLIPSIS)
                        if it.shortcut.byte_length() > 0:
                            c.text(it.shortcut, pw - 14 - 80, yy, 80, 26, 12.0, 400, th.text_dim, RIGHT | VCENTER)
                    yy += 26
        elif self.popup_kind == POPUP_SETTINGS:
            self._draw_settings(c, pw, ph)
        elif self.popup_kind == POPUP_ABOUT:
            self._draw_about(c, pw, ph)
        elif self.popup_kind == POPUP_GOTO:
            self._draw_goto(c, pw, ph)
        elif self.popup_kind == POPUP_CLONE:
            self._draw_clone(c, pw, ph)
        elif self.popup_kind == POPUP_COMPLETE:
            self._draw_complete(c, pw, ph)
        elif self.popup_kind == POPUP_HOVER:
            self._draw_hover(c, pw, ph)
        elif self.popup_kind == POPUP_RENAME:
            self._draw_rename(c, pw, ph)
        elif self.popup_kind == POPUP_SIG:
            self._draw_sig(c, pw, ph)
        host.frame_end(1)
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()

    def _section(mut self, c: Canvas, txt: String, x: Int, y: Int, w: Int) -> None:
        var th = self.theme.copy()
        c.text(txt, x, y, w, 16, 10.5, 700, th.text_dim, LEFT | VCENTER)

    def _draw_settings(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        icons.draw_icon(c, icons.ICON_GEAR, 28, 28, 17, th.accent)
        c.text("Settings", 46, 12, pw - 100, 32, 16.0, 700, th.text, LEFT | VCENTER)
        # close X
        var hovx = self.popup_hot == len(self.popup_hits)
        c.rect(pw - 40, 15, 26, 26, th.hover if hovx else th.panel_alt, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 27, 28, 12, th.text if hovx else th.text_soft)
        self.popup_hits.append(Hit(pw - 40, 15, 26, 26, A_DLG_CLOSE, 0))

        self._section(c, "APPEARANCE", 24, 52, pw - 48)
        # theme row: Dark, Light, Midnight, Nord, Solar (5 buttons, 84 px each)
        c.text("Theme", 24, 72, 110, 28, 12.5, 400, th.text_soft, LEFT | VCENTER)
        var tx = 150
        for ti in range(theme_count()):
            self._pbtn(c, tx, 72, 62, 28, A_DLG_THEME_NEXT, ti, theme_name(ti), 0, self.settings.theme == ti)
            tx += 66
        # custom accent colour row
        c.text("Accent", 24, 110, 110, 28, 12.5, 400, th.text_soft, LEFT | VCENTER)
        self._field(c, 150, 110, 110, 28, A_DLG_ACCENT_FIELD, self.edit_accent.copy(), self.field_focus == 3, 3)
        c.rect(268, 114, 20, 20, th.accent, 4)
        c.outline(268, 114, 20, 20, th.border, 4)
        self._pbtn(c, 296, 110, 62, 28, A_DLG_ACCENT_APPLY, 0, "Apply", 0, False)
        self._pbtn(c, 362, 110, 62, 28, A_DLG_ACCENT_RESET, 0, "Reset", 0, False)
        # editor font row
        c.text("Editor font", 24, 148, 118, 28, 12.5, 400, th.text_soft, LEFT | VCENTER)
        self._field(c, 150, 148, 198, 28, A_DLG_FIELD_FONT, self.edit_font.copy(), True, 2)
        self._pbtn(c, 356, 148, 100, 28, A_DLG_FONT_RESET, 0, "Default", 0, False)
        # font size row
        c.text("Font size", 24, 186, 118, 28, 12.5, 400, th.text_soft, LEFT | VCENTER)
        self._pbtn(c, 150, 186, 28, 28, A_DLG_FONT_MINUS, 0, "-", 0, False)
        var fs_txt = String(self.settings.font_size) + " px"
        c.text(fs_txt, 180, 186, 56, 28, 13.0, 600, th.text, CENTER | VCENTER)
        self._pbtn(c, 238, 186, 28, 28, A_DLG_FONT_PLUS, 0, "+", 0, False)
        c.line(24, 228, pw - 24, 228, th.border_soft)
        self._section(c, "BUILD", 24, 236, pw - 48)
        c.text("Configuration", 24, 254, 118, 28, 12.5, 400, th.text_soft, LEFT | VCENTER)
        self._pbtn(c, 150, 254, 72, 28, A_DLG_CONFIG_DEBUG, 0, "Debug", 0, self.settings.config == 0)
        self._pbtn(c, 228, 254, 78, 28, A_DLG_CONFIG_RELEASE, 0, "Release", 0, self.settings.config == 1)
        c.line(24, 296, pw - 24, 296, th.border_soft)
        self._section(c, "MOJO SDK", 24, 304, pw - 48)
        self._field(c, 24, 324, 340, 30, A_DLG_FIELD_SDK, self.edit_sdk.copy(), True, 1)
        self._pbtn(c, 372, 324, 84, 30, A_DLG_BROWSE_SDK, 0, "Browse...", 0, False)
        # status line
        var sdk_ok = self.sdk.found
        var status = "Mojo SDK not found. Set the path to mojo.cmd or use Auto-detect."
        var sc = th.error
        if sdk_ok:
            if self.sdk.runtime_found:
                status = "Detected: " + self.sdk.mojo_cmd
                sc = th.success
            else:
                status = "Found " + self.sdk.mojo_cmd + " (runtime DLLs missing)"
                sc = th.warning
        c.circle(28, 378, 3, sc)
        c.text(status, 38, 366, pw - 160, 24, 11.0, 400, sc, LEFT | VCENTER | ELLIPSIS)
        self._pbtn(c, 396, 366, 60, 24, A_DLG_AUTODETECT, 0, "Auto", 0, False)
        c.line(24, ph - 52, pw - 24, ph - 52, th.border_soft)
        self._pbtn(c, 268, ph - 44, 96, 30, A_DLG_APPLY, 0, "Apply", 1, False)
        self._pbtn(c, 372, ph - 44, 84, 30, A_DLG_CLOSE, 0, "Close", 0, False)

    def _draw_goto(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text("Go to Line", 20, 12, pw - 60, 26, 14.0, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        c.rect(pw - 38, 13, 24, 24, th.hover if hovx else th.panel_alt, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 26, 25, 11, th.text if hovx else th.text_soft)
        self.popup_hits.append(Hit(pw - 38, 13, 24, 24, A_GOTO_CLOSE, 0))
        # field
        var fx = 20
        var fy = 46
        var fw = pw - 40
        var fh = 30
        c.rect(fx, fy, fw, fh, th.editor_bg, 6)
        c.outline(fx, fy, fw, fh, th.accent, 6)
        if self.goto_text.byte_length() == 0:
            c.text("Line number", fx + 9, fy, fw - 18, fh, 12.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(self.goto_text, fx + 9, fy, fw - 18, fh, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        var tw = c.text_w(self.goto_text, 12.5, 400)
        var cx = fx + 9 + tw + 1
        if cx > fx + fw - 12:
            cx = fx + fw - 12
        if (self.frame_no // 30) % 2 == 0:
            c.rect(cx, fy + 6, 2, fh - 12, th.accent, 1)
        self.popup_hits.append(Hit(fx, fy, fw, fh, A_GOTO_FIELD, 0))
        var total = scintilla.get_line_count()
        var hint = "1 - " + String(total)
        var hc = th.text_dim
        if self.goto_msg.byte_length() > 0:
            hint = self.goto_msg
            hc = th.warning
        c.text(hint, 20, 82, pw - 40, 18, 11.0, 400, hc, LEFT | VCENTER | ELLIPSIS)
        self._pbtn(c, 20, ph - 38, 84, 26, A_GOTO_CLOSE, 0, "Cancel", 0, False)
        self._pbtn(c, pw - 104, ph - 38, 84, 26, A_GOTO_APPLY, 0, "Go", 1, False)

    # ------------------------------------------------------- welcome window

    def _show_welcome(mut self) -> None:
        # PyCharm-style: the welcome screen is its own window. It is shown when
        # no project/tab is open; the main IDE window stays hidden until one is.
        if not self.welcome_on:
            if not host.welcome_create("moJoJo", 820, 560):
                return
            self.welcome_on = True
        host.welcome_show(True)
        host.main_show(False)
        self._draw_welcome()
        self.dirty = True

    def _hide_welcome(mut self) -> None:
        if self.welcome_on:
            host.welcome_show(False)
        host.main_show(True)
        self.dirty = True

    def _draw_welcome(mut self) -> None:
        if not self.welcome_on:
            return
        var buf = List[Int32](length=2, fill=0)
        host.welcome_client_size(buf)
        self.welcome_w = Int(buf[0])
        self.welcome_h = Int(buf[1])
        if self.welcome_w <= 0 or self.welcome_h <= 0:
            return
        self.welcome_hits = List[Hit]()
        var th = self.theme.copy()
        host.frame_begin(2)
        host.set_surface_bg(2, th.bg)
        var c = Canvas(2, th)
        c.rect(0, 0, self.welcome_w, self.welcome_h, th.bg)
        # _draw_start_screen appends hit regions to self.hits; while the welcome
        # window is being drawn, collect them into welcome_hits instead.
        self.welcome_drawing = True
        self._draw_start_screen(c, 0, 0, self.welcome_w, self.welcome_h)
        self.welcome_drawing = False
        host.frame_end(2)
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()

    def _welcome_mouse_down(mut self, x: Int, y: Int, btn: Int) -> None:
        if btn != 0:
            return
        var idx = find_hit(self.welcome_hits, x, y)
        if idx < 0:
            return
        var h = self.welcome_hits[idx].copy()
        if h.action != A_NONE:
            self._dispatch(h.action, h.arg)

    def _draw_terminal_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        # TERMINAL tab: ConPTY shell output + a single input line at the bottom.
        var th = self.theme.copy()
        if not self.term_on:
            c.text("No terminal running. Press Enter or click here to start a shell.", x + 18, y + 12, w - 36, 22, 12.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self.hits.append(Hit(x, y, w, h, A_TERM_START, 0))
            return
        var line_h = 17
        var input_h = 24
        var out_h = h - input_h - 4
        # Output: last N lines that fit.
        var lines = split_lines(self.term_out)
        var nl = len(lines)
        while nl > 0 and lines[nl - 1].byte_length() == 0:
            nl -= 1
        var rows = max(1, (out_h - 6) // line_h)
        var start = nl - rows
        if start < 0:
            start = 0
        var ly = y + 4
        for i in range(start, nl):
            var line = lines[i]
            if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
                line = substr(line, 0, line.byte_length() - 1)
            c.text(line, x + 12, ly, w - 24, line_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            ly += line_h
        # Input line
        var iy = y + h - input_h - 2
        c.rect(x + 8, iy, w - 16, input_h, th.editor_bg, 5)
        c.outline(x + 8, iy, w - 16, input_h, th.accent if self.term_focus else th.border, 5)
        var prompt = "> " + self.term_input
        c.text(prompt, x + 14, iy, w - 28, input_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if self.term_focus:
            var tw = c.text_w(prompt, 12.0, 400)
            var cx = x + 14 + tw + 1
            if cx > x + w - 16:
                cx = x + w - 16
            if (self.frame_no // 30) % 2 == 0:
                c.rect(cx, iy + 5, 2, input_h - 10, th.accent, 1)
        self.hits.append(Hit(x + 8, iy, w - 16, input_h, A_TERM_FIELD, 0))

    def _term_poll(mut self) -> None:
        # Drain ConPTY output into term_out (called from the main loop).
        if not self.term_on:
            return
        var buf = List[Byte](length=16384, fill=0)
        var got = 0
        while True:
            var n = host.term_read(buf)
            if n <= 0:
                break
            got += n
            self.term_raw += String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr(), length=n))
            if got > 200000:
                break
        if got > 0:
            # Strip ANSI/VT control sequences and redraw the plain text view.
            self.term_out = strip_ansi(self.term_raw)
            if self.term_out.byte_length() > 200000:
                self.term_out = substr(self.term_out, self.term_out.byte_length() - 120000, self.term_out.byte_length())
            if self.term_raw.byte_length() > 400000:
                self.term_raw = substr(self.term_raw, self.term_raw.byte_length() - 200000, self.term_raw.byte_length())
            self.dirty = True
        if not host.term_running():
            self.term_on = False
            self.term_out += "\n[terminal exited]\n"
            self.dirty = True

    def _term_start(mut self) -> None:
        if self.term_on:
            return
        var cwd = self.project.root
        if cwd.byte_length() == 0:
            cwd = host.fs_config_dir()
        if host.term_start(cwd, 100, 24):
            self.term_on = True
            self.term_focus = True
            self.term_out = ""
            self.term_raw = ""
            self.term_input = ""
            host.focus_main()
            self.dirty = True
        else:
            self.term_out = "[moJoJo] could not start the terminal (ConPTY unavailable)\n"
            self.dirty = True

    def _term_send(mut self) -> None:
        if not self.term_on:
            self._term_start()
            return
        var line = self.term_input + "\r"
        _ = host.term_write(line)
        self.term_input = ""
        self.dirty = True

    def _draw_search_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        # SEARCH tab: a query field on top, matching lines below.
        var th = self.theme.copy()
        var fy = y + 6
        var fx = x + 12
        var row_h = 26
        var fw = min(300, max(120, w - 260))
        # query field
        c.rect(fx, fy, fw, row_h, th.editor_bg, 5)
        c.outline(fx, fy, fw, row_h, th.accent if self.search_focus else th.border, 5)
        if self.search_text.byte_length() == 0:
            c.text("Search in project", fx + 8, fy, fw - 16, row_h, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(self.search_text, fx + 8, fy, fw - 16, row_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if self.search_focus:
            var tw = c.text_w(self.search_text, 12.0, 400)
            var cx = fx + 8 + tw + 1
            if cx > fx + fw - 10:
                cx = fx + fw - 10
            if (self.frame_no // 30) % 2 == 0:
                c.rect(cx, fy + 5, 2, row_h - 10, th.accent, 1)
        self.hits.append(Hit(fx, fy, fw, row_h, A_SEARCH_FIELD, 0))
        # case toggle
        var bx = fx + fw + 6
        var case_w = 34
        var case_on = self.search_case
        var case_hov = self.hot >= 0 and self.mx >= bx and self.mx < bx + case_w and self.my >= fy and self.my < fy + row_h
        c.rect(bx, fy, case_w, row_h, th.accent_tint if case_on else (th.hover if case_hov else th.surface), 5)
        c.outline(bx, fy, case_w, row_h, th.accent if case_on else th.border, 5)
        c.text("Aa", bx, fy, case_w, row_h, 11.5, 600, th.accent if case_on else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(bx, fy, case_w, row_h, A_SEARCH_CASE, 0))
        bx += case_w + 6
        self._btn(c, bx, fy, 62, row_h, A_SEARCH_RUN, 0, "Search", 0, 0, True)
        bx += 62 + 6
        self._btn(c, bx, fy, 54, row_h, A_SEARCH_CLEAR, 0, "Clear", 0, 0, True)
        bx += 54 + 8
        if self.search_msg.byte_length() > 0:
            var mw = max(40, x + w - 14 - bx)
            c.text(self.search_msg, bx, fy, mw, row_h, 11.5, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
        # results
        var list_y = fy + row_h + 6
        var list_h = y + h - list_y - 4
        if list_h <= 0:
            return
        var line_h = 17
        var rows = max(1, list_h // line_h)
        var total = len(self.search_matches)
        if total > 0:
            var max_scroll = max(0, total - rows)
            if self.search_scroll > max_scroll:
                self.search_scroll = max_scroll
            var end = min(total, self.search_scroll + rows)
            var ly = list_y
            for i in range(self.search_scroll, end):
                var m = self.search_matches[i].copy()
                var ry = ly
                var hov = self.hot >= 0 and self.mx >= x and self.mx < x + w and self.my >= ry and self.my < ry + line_h
                if hov:
                    c.rect(x, ry, w, line_h, th.hover, 0)
                var meta = file_name(m.path) + ":" + String(m.line)
                var mw2 = min(c.text_w(meta, 11.5, 500) + 14, max(80, w // 3))
                c.text(meta, x + 14, ry, mw2, line_h, 11.5, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
                var snippet = str_strip(m.text)
                c.text(snippet, x + 14 + mw2, ry, max(20, w - 20 - mw2), line_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                self.hits.append(Hit(x, ry, w, line_h, A_SEARCH_HIT, i))
                ly += line_h

    def _draw_start_screen(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        c.rect(x, y, w, h, th.editor_bg)
        # Header: logo + title, centred near the top.
        var cx = x + w // 2
        var hy = y + 28
        icons.logo(c, cx, hy, 44, th.accent, th.accent_fg)
        c.text("moJoJo", x, hy + 26, w, 30, 22.0, 700, th.text, CENTER | VCENTER)
        c.text("A native Mojo IDE for Windows", x, hy + 56, w, 20, 12.5, 400, th.text_soft, CENTER | VCENTER)
        # Two columns: actions on the left, recent projects on the right.
        var col_gap = 28
        var col_w = min(360, (w - col_gap - 80) // 2)
        if col_w < 200:
            col_w = max(160, (w - 40) // 2)
        var left_x = cx - col_w - col_gap // 2
        var right_x = cx + col_gap // 2
        var top = hy + 92
        var row_h = 34
        var gap = 8
        # --- left column: actions
        var ly = top
        c.text("START", left_x, ly, col_w, 16, 10.5, 700, th.text_dim, LEFT | VCENTER)
        ly += 22
        self._btn(c, left_x, ly, col_w, row_h, A_START_NEW, 0, "New File", icons.ICON_NEW, 1, True)
        ly += row_h + gap
        self._btn(c, left_x, ly, col_w, row_h, A_START_OPEN, 0, "Open File...", icons.ICON_OPEN, 0, True)
        ly += row_h + gap
        self._btn(c, left_x, ly, col_w, row_h, A_START_FOLDER, 0, "Open Folder...", icons.ICON_FOLDER, 0, True)
        ly += row_h + gap
        self._btn(c, left_x, ly, col_w, row_h, A_START_CLONE, 0, "Clone Git Repository...", icons.ICON_TERMINAL, 0, True)
        ly += row_h + gap
        self._btn(c, left_x, ly, col_w, row_h, A_START_SDK, 0, "Configure Mojo SDK...", icons.ICON_GEAR, 0, True)
        ly += row_h + 16
        # --- templates
        c.text("NEW PROJECT FROM TEMPLATE", left_x, ly, col_w, 16, 10.5, 700, th.text_dim, LEFT | VCENTER)
        ly += 22
        self._btn(c, left_x, ly, col_w, row_h, A_START_TEMPLATE, 0, "Hello World", icons.ICON_FILE, 0, True)
        ly += row_h + gap
        self._btn(c, left_x, ly, col_w, row_h, A_START_TEMPLATE, 1, "Benchmark", icons.ICON_FILE, 0, True)
        ly += row_h + gap
        self._btn(c, left_x, ly, col_w, row_h, A_START_TEMPLATE, 2, "Package (lib + main)", icons.ICON_FOLDER, 0, True)
        # --- right column: recent projects
        var ry = top
        c.text("RECENT PROJECTS", right_x, ry, col_w, 16, 10.5, 700, th.text_dim, LEFT | VCENTER)
        ry += 22
        var rec = recent_list(self.settings)
        if len(rec) == 0:
            c.text("No recent projects yet.", right_x, ry, col_w, 22, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            var shown = 0
            for k in range(len(rec)):
                if shown >= 6 or ry + 30 > y + h - 40:
                    break
                var p = rec[k]
                var hov = self.hot >= 0 and self.mx >= right_x and self.mx < right_x + col_w and self.my >= ry and self.my < ry + 30
                c.rect(right_x, ry, col_w, 30, th.hover if hov else th.surface, 6)
                c.outline(right_x, ry, col_w, 30, th.border, 6)
                c.text(file_name(p), right_x + 10, ry, col_w - 20, 18, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
                c.text(p, right_x + 10, ry + 14, col_w - 20, 14, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                if self.welcome_drawing:
                    self.welcome_hits.append(Hit(right_x, ry, col_w, 30, A_START_RECENT, k))
                else:
                    self.hits.append(Hit(right_x, ry, col_w, 30, A_START_RECENT, k))
                ry += 36
                shown += 1
        # --- SDK status line at the bottom
        var sdk_txt = "Mojo SDK: not found"
        var sdk_col = th.error
        if self.sdk.found and self.sdk.runtime_found:
            sdk_txt = "Mojo SDK: " + self.sdk.mojo_cmd
            sdk_col = th.success
        elif self.sdk.found:
            sdk_txt = "Mojo SDK: " + self.sdk.mojo_cmd + " (runtime DLLs missing)"
            sdk_col = th.warning
        c.text(sdk_txt, x + 20, y + h - 28, w - 40, 20, 11.0, 400, sdk_col, CENTER | VCENTER | ELLIPSIS)

    def _draw_complete(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 8)
        c.outline(0, 0, pw, ph, th.border, 8)
        var yy = 6
        var n = len(self.complete_items)
        if n == 0:
            c.text("No completions", 12, yy, pw - 24, 24, 12.0, 400, th.text_dim, LEFT | VCENTER)
            return
        var rows = min(n, max(1, (ph - 12) // 24))
        for k in range(rows):
            var s = self.complete_items[k].copy()
            var hov = self.popup_hot == k
            if hov:
                c.rect(4, yy, pw - 8, 24, th.active, 4)
            var kind_s = "fn"
            var kind_c = th.syn_func
            if s.kind == 1:
                kind_s = "st"
                kind_c = th.syn_type
            elif s.kind == 2:
                kind_s = "var"
                kind_c = th.syn_self
            elif s.kind == 3:
                kind_s = "al"
                kind_c = th.syn_decorator
            c.text(kind_s, 10, yy, 26, 24, 10.0, 700, kind_c, LEFT | VCENTER)
            c.text(s.name, 40, yy, 150, 24, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            c.text(s.signature, 196, yy, pw - 204, 24, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            self.popup_hits.append(Hit(4, yy, pw - 8, 24, A_COMPLETE_PICK, k))
            yy += 24

    def _draw_rename(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text("Rename Symbol", 20, 12, pw - 60, 26, 14.0, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        c.rect(pw - 38, 13, 24, 24, th.hover if hovx else th.panel_alt, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 26, 25, 11, th.text if hovx else th.text_soft)
        self.popup_hits.append(Hit(pw - 38, 13, 24, 24, A_RENAME_CLOSE, 0))
        c.text("Old name: " + self.rename_old, 20, 42, pw - 40, 18, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        var fx = 20
        var fy = 64
        var fw = pw - 40
        var fh = 30
        c.rect(fx, fy, fw, fh, th.editor_bg, 6)
        c.outline(fx, fy, fw, fh, th.accent, 6)
        c.text(self.rename_text, fx + 9, fy, fw - 18, fh, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        var tw = c.text_w(self.rename_text, 12.5, 400)
        var cx = fx + 9 + tw + 1
        if cx > fx + fw - 12:
            cx = fx + fw - 12
        if (self.frame_no // 30) % 2 == 0:
            c.rect(cx, fy + 6, 2, fh - 12, th.accent, 1)
        self.popup_hits.append(Hit(fx, fy, fw, fh, A_RENAME_FIELD, 0))
        var hint = "Renames whole-word matches in the project folder."
        var hc = th.text_dim
        if self.rename_msg.byte_length() > 0:
            hint = self.rename_msg
            hc = th.warning
        c.text(hint, 20, 100, pw - 40, 18, 11.0, 400, hc, LEFT | VCENTER | ELLIPSIS)
        self._pbtn(c, 20, ph - 38, 84, 26, A_RENAME_CLOSE, 0, "Cancel", 0, False)
        self._pbtn(c, pw - 104, ph - 38, 84, 26, A_RENAME_APPLY, 0, "Rename", 1, False)

    def _draw_hover(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 8)
        c.outline(0, 0, pw, ph, th.border, 8)
        c.text(self.hover_sym.signature, 12, 8, pw - 24, 22, 12.0, 600, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        var where = file_name(self.hover_sym.path) + ":" + String(self.hover_sym.line)
        c.text(where, 12, 30, pw - 24, 16, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        if self.hover_sym.doc.byte_length() > 0:
            c.text(self.hover_sym.doc, 12, 50, pw - 24, 34, 12.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)

    def _draw_clone(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text("Clone Git Repository", 20, 12, pw - 60, 26, 14.0, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        c.rect(pw - 38, 13, 24, 24, th.hover if hovx else th.panel_alt, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 26, 25, 11, th.text if hovx else th.text_soft)
        self.popup_hits.append(Hit(pw - 38, 13, 24, 24, A_CLONE_CLOSE, 0))
        var fx = 20
        var fy = 46
        var fw = pw - 40
        var fh = 30
        c.rect(fx, fy, fw, fh, th.editor_bg, 6)
        c.outline(fx, fy, fw, fh, th.accent, 6)
        if self.clone_text.byte_length() == 0:
            c.text("https://github.com/user/repo.git", fx + 9, fy, fw - 18, fh, 12.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(self.clone_text, fx + 9, fy, fw - 18, fh, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if not self.clone_busy:
            var tw = c.text_w(self.clone_text, 12.5, 400)
            var cx = fx + 9 + tw + 1
            if cx > fx + fw - 12:
                cx = fx + fw - 12
            if (self.frame_no // 30) % 2 == 0:
                c.rect(cx, fy + 6, 2, fh - 12, th.accent, 1)
        self.popup_hits.append(Hit(fx, fy, fw, fh, A_CLONE_FIELD, 0))
        var hint = "Clones into the last project folder (or the config folder)."
        var hc = th.text_dim
        if self.clone_msg.byte_length() > 0:
            hint = self.clone_msg
            hc = th.accent if self.clone_busy else th.warning
        c.text(hint, 20, 82, pw - 40, 18, 11.0, 400, hc, LEFT | VCENTER | ELLIPSIS)
        self._pbtn(c, 20, ph - 38, 84, 26, A_CLONE_CLOSE, 0, "Cancel", 0, False)
        self._pbtn(c, pw - 104, ph - 38, 84, 26, A_CLONE_APPLY, 0, "Clone", 1, False)

    def _draw_about(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        icons.logo(c, 46, 46, 46, th.accent, th.accent_fg)
        c.text("moJoJo", 82, 22, pw - 100, 32, 22.0, 700, th.text, LEFT | VCENTER)
        c.text("Version 0.1.0", 82, 52, pw - 100, 20, 12.0, 400, th.text_soft, LEFT | VCENTER)
        c.line(24, 88, pw - 24, 88, th.border_soft)
        c.text("A native Mojo IDE for Windows.", 24, 98, pw - 48, 22, 12.5, 500, th.text, LEFT | VCENTER)
        c.text("UI and application logic written in Mojo.", 24, 120, pw - 48, 22, 12.5, 400, th.text_soft, LEFT | VCENTER)
        c.text("Platform layer: C++ with Direct2D, DirectWrite, Scintilla.", 24, 142, pw - 48, 22, 12.5, 400, th.text_soft, LEFT | VCENTER)
        c.text("Scintilla 5.7 (BSD)  |  Mojo 1.4", 24, 166, pw - 48, 20, 11.0, 400, th.text_dim, LEFT | VCENTER)
        self._pbtn(c, 24, ph - 46, 120, 30, A_GITHUB, 0, "GitHub", 0, False)
        self._pbtn(c, pw - 108, ph - 46, 84, 30, A_DLG_ABOUT_CLOSE, 0, "Close", 1, False)


def run_app() raises:
    if not host.init():
        print("moJoJo: host initialization failed")
        return
    var st = load_settings()
    var ww = 1220
    var wh = 780
    if st.window_w >= 640:
        ww = st.window_w
    if st.window_h >= 460:
        wh = st.window_h
    if not host.window_create("moJoJo", ww, wh):
        print("moJoJo: window creation failed")
        return
    host.set_min_size(720, 460)
    var app = App(st, detect_sdk(st.sdk_path))
    host.set_dark_title(app.theme.is_dark)
    _ = host.sci_create()
    host.sci_show(False)
    app.reconfigure_editor()
    app._restore_session()
    app._open_cli()
    # Crash recovery: the lock file survives only when the last run died hard.
    # Runs after CLI files are open so the recovery message is the one shown.
    if crashed_last_run():
        app._recover_after_crash()
    write_lock()
    # PyCharm-style: no project/tab open -> the separate welcome window is the
    # entry point; the IDE window stays hidden until something is opened.
    if len(app.tabs) == 0:
        app._show_welcome()
    else:
        host.main_show(True)
    app.loop()
