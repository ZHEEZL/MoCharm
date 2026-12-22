"""moJoJo v1.0.0 — native Mojo IDE redesigned after JetBrains PyCharm New UI (Islands)."""

from std.collections import List
from src.platform import host
from src.ui.theme import (
    Theme,
    THEME_ISLANDS_DARK,
    THEME_ISLANDS_LIGHT,
    make_theme,
    apply_accent,
    parse_hex_color,
    theme_count,
    theme_name,
)
from src.ui.model import (
    HEADER_H,
    STRIPE_W,
    RIGHT_STRIPE_W,
    ISLAND_GAP,
    ISLAND_R,
    TABBAR_H,
    BREADCRUMB_H,
    PANEL_HEAD_H,
    SB_H,
    TREE_ROW_H,
    DIAG_ROW_H,
    POPUP_MENU,
    POPUP_CONFIG,
    POPUP_SETTINGS,
    POPUP_ABOUT,
    POPUP_GOTO,
    POPUP_CLONE,
    POPUP_COMPLETE,
    POPUP_HOVER,
    POPUP_RENAME,
    POPUP_SIG,
    POPUP_PALETTE,
    POPUP_PROJECTS,
    POPUP_THEME,
    POPUP_GIT_BRANCHES,
    LEFT_PROJECT,
    LEFT_STRUCTURE,
    LEFT_GIT,
    BOT_PROBLEMS,
    BOT_RUN,
    BOT_TERMINAL,
    BOT_SEARCH,
    BOT_GIT,
    BOT_EMIT,
    A_NONE,
    A_MENU_FILE,
    A_MENU_EDIT,
    A_MENU_VIEW,
    A_MENU_NAVIGATE,
    A_MENU_CODE,
    A_MENU_REFACTOR,
    A_MENU_RUN,
    A_MENU_TOOLS,
    A_MENU_GIT,
    A_MENU_WINDOW,
    A_MENU_HELP,
    A_RUN,
    A_BUILD,
    A_STOP,
    A_RUN_EXE,
    A_CONFIG_COMBO,
    A_CONFIG_SET,
    A_ACT_SETTINGS,
    A_OPEN_FOLDER,
    A_REFRESH_TREE,
    A_LEFT_TAB,
    A_STRUCT_PICK,
    A_TAB,
    A_TAB_CLOSE,
    A_TAB_SCROLL_L,
    A_TAB_SCROLL_R,
    A_BREADCRUMB,
    A_TREE,
    A_PANEL_TAB,
    A_PANEL_CLOSE,
    A_DIAG,
    A_START_OPEN,
    A_START_NEW,
    A_START_FOLDER,
    A_START_RECENT,
    A_START_TEMPLATE,
    A_START_CLONE,
    A_START_SDK,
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
    A_TOGGLE_BREADCRUMB,
    A_FONT_UP,
    A_FONT_DOWN,
    A_FONT_RESET,
    A_ABOUT,
    A_GITHUB,
    A_SETTINGS,
    A_DLG_CLOSE,
    A_DLG_CANCEL,
    A_DLG_OK,
    A_DLG_THEME_NEXT,
    A_DLG_ACCENT_FIELD,
    A_DLG_ACCENT_APPLY,
    A_DLG_ACCENT_RESET,
    A_DLG_FONT_MINUS,
    A_DLG_FONT_PLUS,
    A_DLG_FONT_RESET,
    A_DLG_BROWSE_SDK,
    A_DLG_AUTODETECT,
    A_DLG_CONFIG_DEBUG,
    A_DLG_CONFIG_RELEASE,
    A_DLG_APPLY,
    A_DLG_FIELD_SDK,
    A_DLG_FIELD_FONT,
    A_DLG_ABOUT_CLOSE,
    A_SET_CAT,
    A_ACCENT_PRESET,
    A_DLG_SHELL,
    A_DRAG_SIDEBAR,
    A_DRAG_PANEL,
    A_VSCROLL_THUMB,
    A_VSCROLL_TRACK,
    A_HSCROLL_THUMB,
    A_HSCROLL_TRACK,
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
    A_CLONE_FIELD,
    A_CLONE_APPLY,
    A_CLONE_CLOSE,
    A_SEARCH_FIELD,
    A_SEARCH_RUN,
    A_SEARCH_CASE,
    A_SEARCH_HIT,
    A_SEARCH_CLEAR,
    A_TERM_START,
    A_TERM_FIELD,
    A_TERM_CLEAR,
    A_TERM_RESTART,
    A_TERM_SHELL,
    A_OUTPUT_CLEAR,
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
    A_WIN_MIN,
    A_WIN_MAX,
    A_WIN_CLOSE,
    A_HAMBURGER,
    A_PROJECT_POPUP,
    A_GIT_WIDGET,
    A_PALETTE_OPEN,
    A_PALETTE_FIELD,
    A_PALETTE_PICK,
    A_GIT_REFRESH,
    A_GIT_FILE,
    A_GIT_STAGE_ALL,
    A_GIT_COMMIT,
    A_GIT_MSG_FIELD,
    A_EMIT_LLVM,
    A_EMIT_ASM,
    A_EMIT_REFRESH,
    A_EMIT_OPEN,
    A_WEL_TAB,
    A_WEL_FILTER,
    A_WEL_RECENT_DEL,
    A_COMMENT_LINE,
    A_DUP_LINE,
    A_DEL_LINE,
    A_MOVE_UP,
    A_MOVE_DOWN,
    A_STATUS_PROBLEMS,
    A_RETURN_WELCOME,
    A_PROJ_PICK_RECENT,
    A_THEME_POPUP,
    A_NEXT_DIAG,
    A_PREV_DIAG,
    A_PROJECT_VIEW_POPUP,
    A_EXT_LIBS,
    A_TOGGLE_MENU_BAR,
    A_SET_SEARCH,
    A_PLUG_TAB,
    A_PLUG_SELECT,
    A_PLUG_INSTALL,
    A_PLUG_TOGGLE,
    A_PLUG_REMOVE,
    A_PLUG_RELOAD,
    A_PLUG_OPEN_DIR,
    A_PLUG_RUN,
    A_OPEN_PLUGINS,
    A_FOLD_ALL,
    A_UNFOLD_ALL,
    A_RELOAD_DISK,
    A_INSTALL_MOJO,
    A_GIT_CHECK,
    A_GIT_CHECK_ALL,
    A_GIT_AMEND,
    A_GIT_COMMIT_PUSH,
    A_GIT_PUSH,
    A_GIT_PULL,
    A_GIT_ROLLBACK,
    A_GIT_LOG_SELECT,
    A_GIT_LOG_FILTER,
    A_GIT_BRANCH_PICK,
    A_GIT_COMMIT_FILE,
    A_GIT_LOCAL_TOGGLE,
    A_GIT_REMOTE_TOGGLE,
    A_GIT_POPUP_OPEN,
    A_GIT_POPUP_SEARCH,
    A_GIT_POPUP_NEW_BRANCH,
    A_GIT_POPUP_CHECKOUT_REF,
    A_GIT_POPUP_LOCAL_TOGGLE,
    A_GIT_POPUP_REMOTE_TOGGLE,
    A_GIT_CHECKOUT_LOCAL,
    A_GIT_CHECKOUT_REMOTE,
    A_GIT_POPUP_SUBMIT,
    A_GIT_POPUP_BACK,
    A_GIT_FETCH,
    A_GIT_OPEN_COMMIT,
    Tab,
    Hit,
    PopupItem,
    PaletteItem,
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
    WRAP,
    ELLIPSIS,
)
from src.ui import icons
from src.editor import scintilla
from src.editor.lexer import lex, compute_fold_levels
from src.core.paths import dir_name, file_name, join, stem, ext_lower, path_eq
from src.core.util import (
    split_lines,
    substr,
    str_find,
    str_find_from,
    str_strip,
    str_ends_with,
    starts_with,
    utf8_append,
    utf8_pop,
    strip_bom,
    strip_ansi,
    trim_cr,
    with_alpha,
    spaces,
    project_initials,
    project_badge_colors,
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
)
from src.workspace.project import Project, TreeRow
from src.workspace.search import (
    Match,
    search_project,
    find_usages,
    count_rename_in_project,
    rename_in_project,
    collect_project_files,
)
from src.language.index import (
    Symbol,
    SYM_FUNC,
    SYM_STRUCT,
    SYM_VAR,
    SYM_ALIAS,
    SYM_MODULE,
    index_project,
    index_text,
    find_symbol,
    enclosing_symbol,
    completions,
    word_at,
)
from src.language.stdlib_db import smart_completions, resolve_hover_symbol
from src.language.format import format_mojo
from src.language.imports import import_diagnostics
from src.language.palette import build_palette
from src.plugins.manager import (
    PluginInfo,
    discover_plugins,
    install_plugin,
    set_plugin_enabled,
    uninstall_plugin,
    user_plugins_dir,
    decode_plugin_escapes,
)
from src.git.repo import (
    GitState,
    GitFile,
    GitCommit,
    empty_git,
    git_exe_path,
    win_quote_arg,
    refresh_git,
    refresh_git_preserving,
    git_local_upstream,
    git_commit_files,
    git_diff,
    git_stage_all,
    git_rollback_file,
    git_commit_checked,
    git_commit,
    git_checkout_branch,
    git_create_branch,
    git_checkout_remote,
    git_push,
    git_pull,
)
from src.compiler.sdk import Sdk, detect_sdk
from src.compiler.runner import (
    Job,
    empty_job,
    start_job,
    start_job_direct,
    poll_job,
    kill_job,
    run_file_command,
    build_command,
    emit_command,
    clone_command,
    install_sdk_command,
    copy_runtime_dlls,
    quote,
    JOB_NONE,
    JOB_RUN_FILE,
    JOB_BUILD,
    JOB_RUN_EXE,
    JOB_CLONE,
    JOB_EMIT,
    JOB_INSTALL_SDK,
    JOB_GIT_OP,
)
from src.compiler.diagnostics import (
    Diag,
    parse_diagnostics,
    count_errors,
    count_warnings,
)

comptime APP_VERSION = "1.0.1"
comptime VSCROLL_W = 14
comptime HSCROLL_H = 10


def find_hit(hits: List[Hit], x: Int, y: Int) -> Int:
    var i = len(hits) - 1
    while i >= 0:
        if x >= hits[i].x and x < hits[i].x + hits[i].w and y >= hits[i].y and y < hits[i].y + hits[i].h:
            return i
        i -= 1
    return -1


def detect_eol(text: String) -> Int:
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
    return "LF" if mode == 2 else "CRLF"


def clamp_int(v: Int, lo: Int, hi: Int) -> Int:
    if v < lo:
        return lo
    if v > hi:
        return hi
    return v


def config_label(cfg: Int) -> String:
    return "Release" if cfg != 0 else "Debug"


def _file_icon(name: String) -> Int:
    var ext = ext_lower(name)
    if ext == ".mojo":
        return icons.ICON_MOJO
    if ext == ".json":
        return icons.ICON_FILE_JSON
    if ext == ".md" or ext == ".txt":
        return icons.ICON_FILE_MD
    if ext == ".csv" or ext == ".tsv":
        return icons.ICON_FILE_CSV
    if ext == ".toml" or ext == ".cfg" or ext == ".ini" or ext == ".yaml" or ext == ".yml" or ext == ".lock":
        return icons.ICON_FILE_CFG
    if ext == ".ps1" or ext == ".sh" or ext == ".bat" or ext == ".cmd":
        return icons.ICON_FILE_SCRIPT
    if ext == ".cpp" or ext == ".c" or ext == ".h" or ext == ".hpp" or ext == ".py" or ext == ".js" or ext == ".ts" or ext == ".rs":
        return icons.ICON_FILE_CODE
    return icons.ICON_FILE


def _is_id_char(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _count_word_occurrences(text: String, word: String) -> Int:
    var wn = word.byte_length()
    var tn = text.byte_length()
    if wn == 0 or tn < wn:
        return 0
    var p = text.unsafe_ptr()
    var w = word.unsafe_ptr()
    var first = w[0]
    var hits = 0
    var i = 0
    var lim = tn - wn
    while i <= lim:
        if p[i] == first:
            var ok = True
            for j in range(1, wn):
                if p[i + j] != w[j]:
                    ok = False
                    break
            if ok:
                var lb = i == 0 or not _is_id_char(Int(p[i - 1]))
                var rb = (i + wn == tn) or not _is_id_char(Int(p[i + wn]))
                if lb and rb:
                    hits += 1
                    i += wn
                    continue
        i += 1
    return hits


def _accent_preset_hex(idx: Int) -> String:
    if idx == 1:
        return "FF7549"
    if idx == 2:
        return "2F9E5B"
    if idx == 3:
        return "8B5CF6"
    if idx == 4:
        return "E11D48"
    return "3574F0"


def _load_app_icon() -> None:
    var exe_dir = host.get_exe_dir()
    var c1 = join(exe_dir, "mojojo.ico")
    var c2 = join(exe_dir, "assets\\mojojo.ico")
    var c3 = "assets\\mojojo.ico"
    if host.fs_exists(c1):
        _ = host.load_icon(c1)
    elif host.fs_exists(c2):
        _ = host.load_icon(c2)
    elif host.fs_exists(c3):
        _ = host.load_icon(c3)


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
    var left_tab: Int
    var panel_open: Bool
    var panel_h: Int
    var panel_h_cur: Int
    var bottom_tab: Int
    var menu_strip_open: Bool
    var drag: Int        # 0 none, 1 sidebar, 2 panel, 3 vscroll, 4 hscroll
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
    var settings_cat: Int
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
    # Scroll state for lists & editor custom scrollbars
    var tree_scroll: Int
    var struct_scroll: Int
    var diag_scroll: Int
    var output_scroll: Int
    var output_stick: Bool
    var tab_scroll: Int
    var vscroll_first: Int
    var vscroll_on_scr: Int
    var vscroll_total: Int
    var hscroll_xoff: Int
    var hscroll_width: Int
    var hscroll_vw: Int
    var vthumb_y: Int
    var vthumb_h: Int
    var vtrack_y: Int
    var vtrack_h: Int
    var hthumb_x: Int
    var hthumb_w: Int
    var htrack_x: Int
    var htrack_w: Int
    # Find / replace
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
    # Tab drag
    var tab_drag_idx: Int
    var tab_drag_x: Int
    var tab_drag_active: Bool
    var tab_drag_tw: Int
    # Background polls
    var ext_check_ms: Int
    var recovery_ms: Int
    var git_check_ms: Int
    # Code intelligence
    var symbols: List[Symbol]
    var outline: List[Symbol]
    var project_files: List[String]
    var index_root: String
    var complete_items: List[Symbol]
    var complete_prefix: String
    var complete_start: Int
    var complete_ctx: Int
    var hover_sym: Symbol
    var hover_mod: String
    var last_hl_word: String
    var sig_sym: Symbol
    var sig_arg: Int
    var autoclose_busy: Bool
    var need_relex: Bool
    # Split & minimap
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
    # Welcome window
    var welcome_on: Bool
    var welcome_w: Int
    var welcome_h: Int
    var welcome_hits: List[Hit]
    var welcome_hot: Int
    var welcome_mx: Int
    var welcome_my: Int
    var welcome_drawing: Bool
    var welcome_tab: Int
    var welcome_filter: String
    var welcome_filter_focus: Bool
    # Search in project
    var search_text: String
    var search_case: Bool
    var search_focus: Bool
    var search_msg: String
    var search_matches: List[Match]
    var search_scroll: Int
    # Rename
    var rename_text: String
    var rename_old: String
    var rename_msg: String
    # Terminal
    var term_on: Bool
    var term_focus: Bool
    var term_out: String
    var term_raw: String
    var term_input: String
    var term_scroll: Int
    var term_stick: Bool
    var term_history: List[String]
    var term_hist_idx: Int
    var term_cols: Int
    var term_rows: Int
    # Search Everywhere palette
    var palette_query: String
    var palette_items: List[PaletteItem]
    # Git Commit sidebar & PyCharm Git Log panel
    var git: GitState
    var git_sel: Int
    var git_diff_text: String
    var git_msg_text: String
    var git_msg_focus: Bool
    var git_scroll: Int
    var git_diff_scroll: Int
    var git_amend: Bool
    var git_log_sel: Int
    var git_log_scroll: Int
    var git_log_filter: String
    var git_log_filter_focus: Bool
    var git_branch_filter: String
    var git_local_open: Bool
    var git_remote_open: Bool
    var git_commit_changed: List[GitFile]
    var git_commit_files_scroll: Int
    var git_popup_query: String
    var git_popup_mode: Int       # 0 = list/search, 1 = new branch, 2 = checkout tag/rev
    var git_popup_input: String
    var git_popup_msg: String
    var git_popup_scroll: Int
    var git_popup_local_open: Bool
    var git_popup_remote_open: Bool
    # LLVM IR / ASM viewer
    var emit_is_asm: Bool
    var emit_text: String
    var emit_path: String
    var emit_status: String
    var emit_scroll: Int
    # Plugin system & PyCharm Settings search
    var plugins: List[PluginInfo]
    var plugin_tab: Int     # 0 = Marketplace, 1 = Installed
    var plugin_sel: Int
    var settings_search: String

    def __init__(out self, st: Settings, sdk: Sdk):
        var tkind = clamp_int(st.theme, 0, theme_count() - 1)
        self.settings = st.copy()
        self.settings.theme = tkind
        self.theme = make_theme(tkind)
        if st.accent.byte_length() > 0:
            self.theme = apply_accent(self.theme, st.accent)
        self.sdk = sdk.copy()
        self.project = Project("", List[String](), List[TreeRow]())
        self.tabs = List[Tab]()
        self.active = -1
        self.diags = List[Diag]()
        self.import_diags = List[Diag]()
        self.job = empty_job()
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
        self.w = 1280
        self.h = 800
        self.dirty = True
        self.title = ""
        self.sidebar_open = st.sidebar_open
        self.sidebar_w = 248
        self.left_tab = LEFT_PROJECT
        self.panel_open = st.panel_open
        self.panel_h = 244
        self.panel_h_cur = 0
        self.bottom_tab = clamp_int(st.bottom_tab, 0, 5)
        self.menu_strip_open = st.menu_bar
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
        self.settings_cat = 0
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
        self.tree_scroll = 0
        self.struct_scroll = 0
        self.diag_scroll = 0
        self.output_scroll = 0
        self.output_stick = True
        self.tab_scroll = 0
        self.vscroll_first = 0
        self.vscroll_on_scr = 1
        self.vscroll_total = 1
        self.hscroll_xoff = 0
        self.hscroll_width = 1
        self.hscroll_vw = 1
        self.vthumb_y = 0
        self.vthumb_h = 20
        self.vtrack_y = 0
        self.vtrack_h = 100
        self.hthumb_x = 0
        self.hthumb_w = 20
        self.htrack_x = 0
        self.htrack_w = 100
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
        self.tab_drag_tw = 160
        self.ext_check_ms = 0
        self.recovery_ms = 0
        self.git_check_ms = 0
        self.symbols = List[Symbol]()
        self.outline = List[Symbol]()
        self.project_files = List[String]()
        self.index_root = ""
        self.complete_items = List[Symbol]()
        self.complete_prefix = ""
        self.complete_start = 0
        self.complete_ctx = 0
        self.hover_sym = Symbol("", 0, "", 0, "", "", 0)
        self.hover_mod = ""
        self.last_hl_word = ""
        self.sig_sym = Symbol("", 0, "", 0, "", "", 0)
        self.sig_arg = 0
        self.autoclose_busy = False
        self.need_relex = False
        self.split_on = False
        self.split_x = -1
        self.split_y = -1
        self.split_w = -1
        self.split_h = -1
        self.split_visible = False
        self.minimap_on = st.minimap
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
        self.welcome_tab = 0
        self.welcome_filter = ""
        self.welcome_filter_focus = False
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
        self.term_scroll = 0
        self.term_stick = True
        self.term_history = List[String]()
        self.term_hist_idx = -1
        self.term_cols = 100
        self.term_rows = 24
        self.palette_query = ""
        self.palette_items = List[PaletteItem]()
        self.git = empty_git()
        self.git_sel = -1
        self.git_diff_text = ""
        self.git_msg_text = ""
        self.git_msg_focus = False
        self.git_scroll = 0
        self.git_diff_scroll = 0
        self.git_amend = False
        self.git_log_sel = -1
        self.git_log_scroll = 0
        self.git_log_filter = ""
        self.git_log_filter_focus = False
        self.git_branch_filter = ""
        self.git_local_open = True
        self.git_remote_open = True
        self.git_commit_changed = List[GitFile]()
        self.git_commit_files_scroll = 0
        self.git_popup_query = ""
        self.git_popup_mode = 0
        self.git_popup_input = ""
        self.git_popup_msg = ""
        self.git_popup_scroll = 0
        self.git_popup_local_open = True
        self.git_popup_remote_open = True
        self.emit_is_asm = False
        self.emit_text = ""
        self.emit_path = ""
        self.emit_status = "Press LLVM IR or ASM to compile the active file."
        self.emit_scroll = 0
        self.plugins = discover_plugins("")
        self.plugin_tab = 0
        self.plugin_sel = 0
        self.settings_search = ""

    # ------------------------------------------------------------------ state

    def has_tab(self) -> Bool:
        return self.active >= 0 and self.active < len(self.tabs)

    def job_active(self) -> Bool:
        return self.job.kind != JOB_NONE and not self.job.done

    def _sync_frame_colors(self) -> None:
        host.set_dark_title(self.theme.is_dark)
        host.set_frame_colors(self.theme.bg, self.theme.border, self.theme.text)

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

    def _poll_scroll(mut self) -> Bool:
        if not self.sci_visible:
            return False
        host.sci_target(0)
        var s = List[Int32](length=6, fill=0)
        host.sci_scroll_info(s)
        var changed = (
            Int(s[0]) != self.vscroll_first
            or Int(s[1]) != self.vscroll_on_scr
            or Int(s[2]) != self.vscroll_total
            or Int(s[3]) != self.hscroll_xoff
            or Int(s[4]) != self.hscroll_width
            or Int(s[5]) != self.hscroll_vw
        )
        self.vscroll_first = Int(s[0])
        self.vscroll_on_scr = max(1, Int(s[1]))
        self.vscroll_total = max(1, Int(s[2]))
        self.hscroll_xoff = max(0, Int(s[3]))
        self.hscroll_width = max(1, Int(s[4]))
        self.hscroll_vw = max(1, Int(s[5]))
        return changed

    def _refresh_outline(mut self) -> None:
        if not self.has_tab():
            self.outline = List[Symbol]()
            return
        var txt = scintilla.get_text()
        self.outline = index_text(txt, self.tabs[self.active].path)

    def refresh_lex(mut self) -> None:
        if not self.has_tab():
            return
        host.sci_target(0)
        var txt = scintilla.get_text()
        var lx = lex(txt)
        scintilla.apply_lex(lx)
        var folds = compute_fold_levels(txt)
        scintilla.set_fold_levels(folds[0], folds[1], len(folds[0]))
        self.outline = index_text(txt, self.tabs[self.active].path)
        self._refresh_code_vision(txt)
        self._update_braces()
        if self.split_on and host.sci_split_exists():
            host.sci_target(1)
            scintilla.apply_lex(lx)
            scintilla.set_fold_levels(folds[0], folds[1], len(folds[0]))
            host.sci_target(0)
        if self.minimap_on and host.sci_minimap_exists():
            host.sci_target(2)
            scintilla.apply_lex(lx)
            host.sci_target(0)

    def _refresh_code_vision(mut self, txt: String) -> None:
        host.sci_target(0)
        scintilla.clear_run_markers()
        scintilla.clear_eol_annots()
        if not self.has_tab():
            return
        if ext_lower(self.tabs[self.active].path) != ".mojo":
            return
        var do_cv = len(self.outline) <= 100 and txt.byte_length() <= 60000
        for i in range(len(self.outline)):
            var sym = self.outline[i].copy()
            if sym.kind == SYM_FUNC and sym.name == "main" and sym.depth == 0:
                scintilla.add_run_marker(sym.line - 1)
            if do_cv and sym.depth == 0 and (sym.kind == SYM_FUNC or sym.kind == SYM_STRUCT):
                var occ = _count_word_occurrences(txt, sym.name) - 1
                if occ == 0:
                    scintilla.set_eol_annot(sym.line - 1, "  no usages")
                elif occ == 1:
                    scintilla.set_eol_annot(sym.line - 1, "  1 usage")
                elif occ > 1:
                    scintilla.set_eol_annot(sym.line - 1, "  " + String(occ) + " usages")

    def _jump_diag(mut self, delta: Int) -> None:
        var all_d = self._all_diags()
        if len(all_d) == 0:
            self.status_msg = "No problems"
            self.dirty = True
            return
        var cur_path = self.tabs[self.active].path if self.has_tab() else ""
        var cur_line = self.tabs[self.active].line if self.has_tab() else 0
        var chosen = -1
        if delta >= 0:
            for i in range(len(all_d)):
                var d = all_d[i].copy()
                if cur_path.byte_length() > 0 and path_eq(d.path, cur_path) and d.line > cur_line:
                    chosen = i
                    break
            if chosen < 0:
                for i in range(len(all_d)):
                    var d = all_d[i].copy()
                    if cur_path.byte_length() > 0 and path_eq(d.path, cur_path):
                        chosen = i
                        break
            if chosen < 0:
                chosen = 0
        else:
            for i in range(len(all_d) - 1, -1, -1):
                var d = all_d[i].copy()
                if cur_path.byte_length() > 0 and path_eq(d.path, cur_path) and d.line < cur_line:
                    chosen = i
                    break
            if chosen < 0:
                for i in range(len(all_d) - 1, -1, -1):
                    var d = all_d[i].copy()
                    if cur_path.byte_length() > 0 and path_eq(d.path, cur_path):
                        chosen = i
                        break
            if chosen < 0:
                chosen = len(all_d) - 1
        self._dispatch(A_DIAG, chosen)

    def _all_diags(self) -> List[Diag]:
        var out = List[Diag]()
        for i in range(len(self.diags)):
            out.append(self.diags[i].copy())
        for i in range(len(self.import_diags)):
            out.append(self.import_diags[i].copy())
        return out^

    def _refresh_import_diags(mut self) -> None:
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
        self.import_diags = import_diagnostics(root, path, scintilla.get_text())

    def _apply_diag_marks(mut self) -> None:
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
            if not path_eq(d.path, path) or d.line < 1 or d.line > lines:
                continue
            var start = scintilla.position_from_line(d.line - 1)
            var end = scintilla.line_end_position(d.line - 1)
            var s = start + max(0, d.col - 1)
            if s >= end:
                s = start
            var length = min(end - s, max(1, 24))
            if length > 0:
                scintilla.mark_diagnostic(s, length, d.severity)

    def reconfigure_editor(mut self) -> None:
        var scale = host.get_dpi_scale()
        host.sci_target(0)
        scintilla.configure(self.theme, self.settings.editor_font, Float32(self.settings.font_size), scale)
        scintilla.configure_diagnostics(self.theme)
        if host.sci_split_exists():
            host.sci_target(1)
            scintilla.configure(self.theme, self.settings.editor_font, Float32(self.settings.font_size), scale)
            scintilla.configure_diagnostics(self.theme)
        if host.sci_minimap_exists():
            host.sci_target(2)
            scintilla.configure_minimap(self.theme, self.settings.editor_font)
        host.sci_target(0)
        if self.has_tab():
            self.refresh_lex()
            self._apply_diag_marks()
        self.dirty = True

    def _apply_theme(mut self) -> None:
        self.settings.theme = clamp_int(self.settings.theme, 0, theme_count() - 1)
        self.theme = make_theme(self.settings.theme)
        if self.settings.accent.byte_length() > 0:
            self.theme = apply_accent(self.theme, self.settings.accent)
        self._sync_frame_colors()
        self.reconfigure_editor()
        if self.welcome_on:
            self._draw_welcome()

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
            if self.welcome_on:
                self._draw_welcome()

    # ------------------------------------------------- editor intelligence

    def _strip_line_comment(self, line: String) -> String:
        var n = line.byte_length()
        var in_q = 0
        var esc = False
        for i in range(n):
            var c = Int(line.unsafe_ptr()[i])
            if in_q != 0:
                if esc:
                    esc = False
                elif c == 92:
                    esc = True
                elif c == in_q:
                    in_q = 0
            else:
                if c == 34 or c == 39:
                    in_q = c
                elif c == 35:  # '#'
                    return str_strip(substr(line, 0, i))
        return str_strip(line)

    def _autoclose_after_char(mut self, pos: Int, typed_ch: Int) -> None:
        if not self.has_tab():
            return
        if typed_ch == 13:
            return
        var ch = typed_ch if typed_ch > 0 else scintilla.char_at(pos)
        var nxt = scintilla.char_at(pos + 1)
        var prev_ch = scintilla.char_at(pos - 1) if pos > 0 else 0

        # 1) PyCharm Smart Overtype: typing closing bracket/quote when already right before it
        if (ch == 41 or ch == 93 or ch == 125 or ch == 34 or ch == 39) and nxt == ch:
            if not ((ch == 34 or ch == 39) and prev_ch == ch):
                self.autoclose_busy = True
                scintilla.delete_range(pos + 1, 1)
                scintilla.set_sel(pos + 1, pos + 1)
                self.autoclose_busy = False
                return

        # 2) Auto-close brackets & quotes
        var close = ""
        if ch == 40:
            close = ")"
        elif ch == 91:
            close = "]"
        elif ch == 123:
            close = "}"
        elif ch == 34 or ch == 39:
            var prev_ok = not _is_id_char(prev_ch) and prev_ch != ch
            var nxt_ok = nxt == 0 or nxt == 10 or nxt == 13 or nxt == 32 or nxt == 9 or nxt == 41 or nxt == 93 or nxt == 125 or nxt == 44 or nxt == 58
            if prev_ok and nxt_ok:
                close = "\"" if ch == 34 else "'"
        if close.byte_length() > 0:
            self.autoclose_busy = True
            scintilla.set_sel(pos + 1, pos + 1)
            scintilla.insert_at_caret(close)
            scintilla.set_sel(pos + 1, pos + 1)
            self.autoclose_busy = False
            return

        # 3) PyCharm Smart Auto-Dedent when finishing `else:`, `elif ...:`, `except:`, `finally:`, `case ...:`
        if ch == 58:  # ':'
            var cur_ln = scintilla.line_from_position(pos)
            var cur_ind = scintilla.line_indent(cur_ln)
            if cur_ind >= 4:
                var cur_code = self._strip_line_comment(trim_cr(scintilla.get_line(cur_ln)))
                var is_dedent_kw = (
                    cur_code == "else:"
                    or cur_code == "except:"
                    or cur_code == "finally:"
                    or starts_with(cur_code, "elif ")
                    or starts_with(cur_code, "except ")
                    or starts_with(cur_code, "case ")
                )
                if is_dedent_kw:
                    var pl = cur_ln - 1
                    while pl >= 0 and str_strip(trim_cr(scintilla.get_line(pl))).byte_length() == 0:
                        pl -= 1
                    if pl >= 0 and scintilla.line_indent(pl) >= cur_ind:
                        var lstart = scintilla.position_from_line(cur_ln)
                        self.autoclose_busy = True
                        scintilla.delete_range(lstart, 4)
                        self.autoclose_busy = False
            return

        # 4) PyCharm Smart Auto-Indent on Enter (handles `def foo():` -> +4, normal -> keep, `return` -> -4, `()` split)
        if ch == 10:
            var after = scintilla.get_pos()
            var new_line = scintilla.line_from_position(after)
            var prev_line = new_line - 1
            if prev_line < 0:
                return
            var prev_raw = trim_cr(scintilla.get_line(prev_line))
            # Strip trailing LF if present
            if prev_raw.byte_length() > 0 and Int(prev_raw.unsafe_ptr()[prev_raw.byte_length() - 1]) == 10:
                prev_raw = substr(prev_raw, 0, prev_raw.byte_length() - 1)
            var ind = scintilla.line_indent(prev_line)
            var after_ch = scintilla.char_at(after)
            if after_ch == 41 or after_ch == 93 or after_ch == 125:
                var eol = "\r\n" if scintilla.get_eol_mode() == 0 else "\n"
                var outer = spaces(ind)
                var inner = spaces(ind + 4)
                self.autoclose_busy = True
                scintilla.set_sel(after, after)
                scintilla.insert_at_caret(eol + outer)
                scintilla.set_sel(after, after)
                scintilla.insert_at_caret(inner)
                self.autoclose_busy = False
                return
            var code_part = self._strip_line_comment(prev_raw)
            var target_ind = ind
            if code_part.byte_length() > 0:
                var last_c = Int(code_part.unsafe_ptr()[code_part.byte_length() - 1])
                if last_c == 58 or last_c == 40 or last_c == 91 or last_c == 123:
                    target_ind = ind + 4
                elif ind >= 4 and (
                    code_part == "return"
                    or starts_with(code_part, "return ")
                    or code_part == "break"
                    or code_part == "continue"
                    or code_part == "pass"
                    or code_part == "raise"
                    or starts_with(code_part, "raise ")
                ):
                    target_ind = ind - 4
            var cur_new_ind = scintilla.line_indent(new_line)
            if target_ind > cur_new_ind:
                self.autoclose_busy = True
                scintilla.set_sel(after, after)
                scintilla.insert_at_caret(spaces(target_ind - cur_new_ind))
                self.autoclose_busy = False

    def _update_braces(self) -> None:
        # FIXED: Scintilla SCI_BRACEHIGHLIGHT takes (pos1, pos2), and must be cleared off brackets!
        if not self.has_tab():
            return
        var pos = scintilla.get_pos()
        var n = scintilla.text_length()
        if n <= 0:
            scintilla.brace_clear()
            return
        var ch = scintilla.char_at(pos)
        if ch == 40 or ch == 41 or ch == 91 or ch == 93 or ch == 123 or ch == 125:
            var m = scintilla.brace_match(pos)
            if m >= 0:
                scintilla.brace_highlight(pos, m)
            else:
                scintilla.brace_bad_light(pos)
            return
        if pos > 0:
            var prev = scintilla.char_at(pos - 1)
            if prev == 40 or prev == 41 or prev == 91 or prev == 93 or prev == 123 or prev == 125:
                var m2 = scintilla.brace_match(pos - 1)
                if m2 >= 0:
                    scintilla.brace_highlight(pos - 1, m2)
                else:
                    scintilla.brace_bad_light(pos - 1)
                return
        scintilla.brace_clear()

    def _update_word_highlights(mut self) -> None:
        """PyCharm-style soft highlight of all occurrences of the identifier under caret."""
        if not self.has_tab():
            return
        var n = scintilla.text_length()
        if n <= 0 or n > 80000:
            if self.last_hl_word.byte_length() > 0:
                scintilla.clear_highlights(n)
                self.last_hl_word = ""
            return
        var pos = scintilla.get_pos()
        var text = scintilla.get_text()
        var word = word_at(text, pos)
        if word.byte_length() < 2:
            if self.last_hl_word.byte_length() > 0:
                scintilla.clear_highlights(n)
                self.last_hl_word = ""
            return
        if word == self.last_hl_word:
            return
        self.last_hl_word = word
        scintilla.clear_highlights(n)
        var wn = word.byte_length()
        var tn = text.byte_length()
        var p = text.unsafe_ptr()
        var w = word.unsafe_ptr()
        var first = w[0]
        var i = 0
        var lim = tn - wn
        var hits = 0
        while i <= lim and hits < 200:
            if p[i] == first:
                var ok = True
                for j in range(1, wn):
                    if p[i + j] != w[j]:
                        ok = False
                        break
                if ok:
                    var lb = i == 0 or not _is_id_char(Int(p[i - 1]))
                    var rb = (i + wn == tn) or not _is_id_char(Int(p[i + wn]))
                    if lb and rb:
                        scintilla.mark_highlight(i, wn)
                        hits += 1
                        i += wn
                        continue
            i += 1

    def _toggle_line_comment(mut self) -> None:
        if not self.has_tab():
            return
        var s = scintilla.get_sel_start()
        var e = scintilla.get_sel_end()
        var l0 = scintilla.line_from_position(s)
        var l1 = scintilla.line_from_position(max(s, e - (1 if e > s else 0)))
        var all_commented = True
        for ln in range(l0, l1 + 1):
            var txt = trim_cr(scintilla.get_line(ln))
            var st = str_strip(txt)
            if st.byte_length() > 0 and not starts_with(st, "#"):
                all_commented = False
                break
        scintilla.begin_undo()
        for ln in range(l0, l1 + 1):
            var line_start = scintilla.position_from_line(ln)
            var txt = trim_cr(scintilla.get_line(ln))
            if str_strip(txt).byte_length() == 0:
                continue
            if all_commented:
                var i = 0
                while i < txt.byte_length() and Int(txt.unsafe_ptr()[i]) == 32:
                    i += 1
                if i < txt.byte_length() and Int(txt.unsafe_ptr()[i]) == 35:
                    var del_len = 2 if (i + 1 < txt.byte_length() and Int(txt.unsafe_ptr()[i + 1]) == 32) else 1
                    scintilla.delete_range(line_start + i, del_len)
            else:
                scintilla.set_sel(line_start, line_start)
                scintilla.insert_at_caret("# ")
        scintilla.end_undo()
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self._update_title()
        self.dirty = True

    def _duplicate_line(mut self) -> None:
        if not self.has_tab():
            return
        var ln = scintilla.line_from_position(scintilla.get_pos())
        var txt = scintilla.get_line(ln)
        var clean = trim_cr(txt)
        while clean.byte_length() > 0 and Int(clean.unsafe_ptr()[clean.byte_length() - 1]) == 10:
            clean = substr(clean, 0, clean.byte_length() - 1)
        clean = trim_cr(clean)
        var eol = "\r\n" if scintilla.get_eol_mode() == 0 else "\n"
        var endp = scintilla.line_end_position(ln)
        scintilla.begin_undo()
        scintilla.set_sel(endp, endp)
        scintilla.replace_sel(eol + clean)
        scintilla.end_undo()
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self._update_title()
        self.dirty = True

    def _delete_line(mut self) -> None:
        if not self.has_tab():
            return
        var ln = scintilla.line_from_position(scintilla.get_pos())
        var start = scintilla.position_from_line(ln)
        var total = scintilla.get_line_count()
        var end = scintilla.position_from_line(ln + 1) if ln + 1 < total else scintilla.line_end_position(ln)
        if ln == total - 1 and ln > 0:
            start = scintilla.line_end_position(ln - 1)
        scintilla.begin_undo()
        scintilla.delete_range(start, end - start)
        scintilla.end_undo()
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self._update_title()
        self.dirty = True

    def _move_line(mut self, delta: Int) -> None:
        if not self.has_tab():
            return
        var ln = scintilla.line_from_position(scintilla.get_pos())
        var total = scintilla.get_line_count()
        var target = ln + delta
        if target < 0 or target >= total:
            return
        var a = min(ln, target)
        var b = max(ln, target)
        var la = trim_cr(scintilla.get_line(a))
        if la.byte_length() > 0 and Int(la.unsafe_ptr()[la.byte_length() - 1]) == 10:
            la = substr(la, 0, la.byte_length() - 1)
        var lb = trim_cr(scintilla.get_line(b))
        if lb.byte_length() > 0 and Int(lb.unsafe_ptr()[lb.byte_length() - 1]) == 10:
            lb = substr(lb, 0, lb.byte_length() - 1)
        var eol = "\r\n" if scintilla.get_eol_mode() == 0 else "\n"
        var sa = scintilla.position_from_line(a)
        var eb = scintilla.line_end_position(b)
        scintilla.begin_undo()
        scintilla.set_sel(sa, eb)
        scintilla.replace_sel(lb + eol + la)
        scintilla.end_undo()
        var new_start = scintilla.position_from_line(target)
        scintilla.goto_pos(new_start)
        self.tabs[self.active].dirty = True
        self.refresh_lex()
        self._update_title()
        self.dirty = True

    def _caret_popup_pos(self, pw: Int, ph: Int) -> Tuple[Int, Int]:
        var xy = List[Int32](length=2, fill=0)
        host.sci_target(0)
        host.sci_caret_xy(xy)
        var px = self.sci_x + Int(xy[0])
        var py = self.sci_y + Int(xy[1]) + max(18, self.settings.font_size + 7)
        if px + pw > self.w - 12:
            px = self.w - pw - 12
        if py + ph > self.h - SB_H - 8:
            py = self.sci_y + Int(xy[1]) - ph - 4
        if px < 8:
            px = 8
        if py < HEADER_H + 4:
            py = HEADER_H + 4
        return (px, py)

    # ------------------------------------------------------------ find/replace

    def _find_flags(self) -> Int:
        # FIXED: SCFIND_MATCHCASE = 0x4 (ON means match case!), SCFIND_REGEXP = 0x200000.
        var f = 0
        if self.find_case:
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
        var total = scintilla.text_length()
        var caret = List[Int32](length=4, fill=0)
        host.sci_get_caret(caret)
        var pos = Int(caret[2])
        var sel_s = scintilla.get_sel_start()
        var sel_e = scintilla.get_sel_end()
        var pair = List[Int32](length=2, fill=0)
        var flags = self._find_flags()
        var needle = self.find_text.copy()
        var found = False
        if forward:
            var start = max(pos, sel_e)
            found = host.sci_search(needle, flags, start, total, pair)
            if not found and start > 0:
                found = host.sci_search(needle, flags, 0, total, pair)
        else:
            var lim = min(pos, sel_s)
            if lim > 0:
                # Search backward by advancing to last match before `lim`
                var scan = 0
                var last_s = -1
                var last_e = -1
                while host.sci_search(needle, flags, scan, lim, pair):
                    last_s = Int(pair[0])
                    last_e = Int(pair[1])
                    if last_e <= scan:
                        break
                    scan = last_e
                if last_s >= 0:
                    pair[0] = Int32(last_s)
                    pair[1] = Int32(last_e)
                    found = True
            if not found:
                var scan = 0
                var last_s = -1
                var last_e = -1
                while host.sci_search(needle, flags, scan, total, pair):
                    last_s = Int(pair[0])
                    last_e = Int(pair[1])
                    if last_e <= scan:
                        break
                    scan = last_e
                if last_s >= 0:
                    pair[0] = Int32(last_s)
                    pair[1] = Int32(last_e)
                    found = True
        if found:
            host.sci_send(2160, Int(pair[0]), Int(pair[1]))
            host.sci_send(2169, 0, 0)
            self.find_msg = ""
        else:
            self.find_msg = "No matches"
        self.dirty = True

    def _find_incremental(mut self) -> None:
        if not self.has_tab():
            return
        if self.find_text.byte_length() == 0:
            self.find_msg = ""
            self.dirty = True
            return
        var total = scintilla.text_length()
        var caret = List[Int32](length=4, fill=0)
        host.sci_get_caret(caret)
        var start = min(Int(caret[2]), scintilla.get_sel_start())
        var pair = List[Int32](length=2, fill=0)
        var flags = self._find_flags()
        var needle = self.find_text.copy()
        var found = host.sci_search(needle, flags, start, total, pair)
        if not found and start > 0:
            found = host.sci_search(needle, flags, 0, total, pair)
        if found:
            host.sci_send(2160, Int(pair[0]), Int(pair[1]))
            host.sci_send(2169, 0, 0)
            self.find_msg = ""
        else:
            self.find_msg = "No matches"
        self.dirty = True

    def _replace_one(mut self) -> None:
        if not self.has_tab() or self.find_text.byte_length() == 0:
            return
        var pair = List[Int32](length=2, fill=0)
        var total = scintilla.text_length()
        var pos = scintilla.get_sel_start()
        var flags = self._find_flags()
        var hit = host.sci_replace_one(self.find_text, self.repl_text, flags, pos, total, pair)
        if not hit and pos > 0:
            hit = host.sci_replace_one(self.find_text, self.repl_text, flags, 0, pos, pair)
        if hit:
            host.sci_send(2160, Int(pair[1]), Int(pair[1]))
            self.find_msg = ""
            self.tabs[self.active].dirty = True
            self.refresh_lex()
            self._update_title()
        else:
            self.find_msg = "No matches"
        self.dirty = True

    def _replace_all(mut self) -> None:
        if not self.has_tab() or self.find_text.byte_length() == 0:
            return
        var cnt = List[Int32](length=1, fill=0)
        _ = host.sci_replace_all(self.find_text, self.repl_text, self._find_flags(), cnt)
        var n = Int(cnt[0])
        self.find_msg = "Replaced " + String(n)
        if n > 0:
            self.tabs[self.active].dirty = True
            self.refresh_lex()
            self._update_title()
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

    def _refresh_git_now(mut self) -> None:
        if self.project.root.byte_length() == 0:
            self.git = empty_git()
            self.git_commit_changed = List[GitFile]()
            return
        # Preserve user checkbox selections across refreshes.
        var fresh = refresh_git_preserving(self.project.root, self.git_branch_filter, self.git)
        self.git = fresh^
        self.git_check_ms = host.time_ms()
        if self.git_sel >= len(self.git.files):
            self.git_sel = len(self.git.files) - 1
        if self.git_sel >= 0:
            self.git_diff_text = git_diff(self.project.root, self.git.files[self.git_sel].path)
        else:
            self.git_diff_text = ""
        if self.git_log_sel < 0 and len(self.git.commits) > 0:
            self.git_log_sel = 0
        if self.git_log_sel >= len(self.git.commits):
            self.git_log_sel = len(self.git.commits) - 1
        if self.git_log_sel >= 0 and self.git_log_sel < len(self.git.commits):
            self.git_commit_changed = git_commit_files(self.project.root, self.git.commits[self.git_log_sel].hash)
        else:
            self.git_commit_changed = List[GitFile]()

    def _set_project(mut self, root: String) -> None:
        var r = self._abs_path(root)
        self.project = Project(r, List[String](), List[TreeRow]())
        self.project.refresh()
        self.tree_scroll = 0
        self.settings.last_project = r
        recent_add(self.settings, r)
        save_settings(self.settings)
        self.sidebar_open = True
        self.status_msg = "Opened " + self.project.name()
        self.dirty = True
        self._save_session_state()
        if self.welcome_on:
            self._hide_welcome()
        self._reindex()
        self._refresh_git_now()
        self.plugins = discover_plugins(r)

    def _reindex(mut self) -> None:
        var root = self.project.root
        if root.byte_length() == 0 and self.has_tab():
            root = dir_name(self.tabs[self.active].path)
        if root.byte_length() == 0:
            self.symbols = List[Symbol]()
            self.project_files = List[String]()
            self.index_root = ""
            return
        self.symbols = index_project(root)
        self.project_files = collect_project_files(root, 1200)
        self.index_root = root

    # ---------------------------------------------------- code intelligence

    def _complete_run(mut self, manual: Bool) -> None:
        if not self.has_tab():
            return
        if len(self.symbols) == 0:
            self._reindex()
        var text = scintilla.get_text()
        var pos = scintilla.get_pos()
        var caret_ln = scintilla.line_from_position(pos) + 1
        var res = smart_completions(
            text,
            pos,
            self.tabs[self.active].path,
            self.project.root,
            self.project_files,
            self.symbols,
            self.outline,
            caret_ln,
            12,
        )
        var items = res[0].copy()
        var rep_start = res[1]
        var ctx = res[2]
        if len(items) == 0:
            if self.popup_kind == POPUP_COMPLETE:
                self.close_popup()
            elif manual:
                self.status_msg = "No completions"
                self.dirty = True
            return
        # Avoid popping up redundantly when exact single match is already fully typed
        var pref = substr(text, rep_start, pos)
        if not manual and len(items) == 1 and items[0].name == pref:
            if self.popup_kind == POPUP_COMPLETE:
                self.close_popup()
            return
        var nitems = len(items)
        self.complete_items = items^
        self.complete_prefix = pref
        self.complete_start = rep_start
        self.complete_ctx = ctx
        self.popup_hot = 0
        self.popup_kind = POPUP_COMPLETE
        self.popup_w = 530
        var list_rows = min(nitems, 9)
        self.popup_h = 8 + list_rows * 24 + 86
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        # Mode 2: Scintilla keeps typing focus while Up/Down/Tab/Enter/Esc control the popup!
        host.popup_show_mode(self.popup_x, self.popup_y, self.popup_w, self.popup_h, 2)
        self.draw_popup()
        self.dirty = True

    def _complete_open(mut self) -> None:
        self._complete_run(True)

    def _complete_auto_after_char(mut self, pos: Int, typed_ch: Int) -> None:
        if not self.has_tab() or self.popup_kind == POPUP_SIG or typed_ch == 13:
            return
        var ch = typed_ch if typed_ch > 0 else scintilla.char_at(pos)
        var cur = scintilla.get_pos()
        var text = scintilla.get_text()
        var ls = cur
        while ls > 0 and Int(text.unsafe_ptr()[ls - 1]) != 10 and Int(text.unsafe_ptr()[ls - 1]) != 13:
            ls -= 1
        var before = substr(text, ls, cur)
        var li = 0
        while li < before.byte_length() and (Int(before.unsafe_ptr()[li]) == 32 or Int(before.unsafe_ptr()[li]) == 9):
            li += 1
        var trimmed = substr(before, li, before.byte_length())
        # 1) Space right after `from` / `import` / `from X import`
        if ch == 32:
            if trimmed == "from " or trimmed == "import " or (starts_with(trimmed, "from ") and trimmed.endswith(" import ")):
                self._complete_run(False)
                return
            if self.popup_kind == POPUP_COMPLETE:
                self.close_popup()
            return
        # 2) Comma inside `from X import a, `
        if ch == 44 and starts_with(trimmed, "from ") and str_find(trimmed, " import ") > 0:
            self._complete_run(False)
            return
        # 3) Dot completion (`std.`, `host.`, `self.`, `s.`, `theme.`)
        if ch == 46:
            if pos > 0 and _is_id_char(scintilla.char_at(pos - 1)):
                self._complete_run(False)
            return
        # 4) Typing identifier chars: live-filter if open, or auto-open at >= 2 chars (or 1 char inside import/dot)
        if _is_id_char(ch):
            if self.popup_kind == POPUP_COMPLETE:
                self._complete_run(False)
                return
            var id_s = cur
            while id_s > ls and _is_id_char(Int(text.unsafe_ptr()[id_s - 1])):
                id_s -= 1
            var typed_len = cur - id_s
            var in_imp = starts_with(trimmed, "from ") or starts_with(trimmed, "import ")
            var after_dot = id_s > ls and Int(text.unsafe_ptr()[id_s - 1]) == 46
            if typed_len >= 2 or in_imp or after_dot:
                self._complete_run(False)
            return
        if self.popup_kind == POPUP_COMPLETE:
            self.close_popup()

    def _complete_move(mut self, delta: Int) -> None:
        var n = len(self.complete_items)
        if n == 0:
            return
        var i = self.popup_hot + delta
        if i < 0:
            i = n - 1
        elif i >= n:
            i = 0
        self.popup_hot = i
        self.draw_popup()

    def _complete_pick(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.complete_items):
            self.close_popup()
            return
        var picked = self.complete_items[idx].copy()
        var nm = picked.name
        var pos = scintilla.get_pos()
        self.autoclose_busy = True
        scintilla.set_sel(self.complete_start, pos)
        scintilla.replace_sel(nm)
        self.autoclose_busy = False
        self.close_popup()
        self.refresh_lex()
        self.dirty = True

    def _goto_definition(mut self) -> None:
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var pos = scintilla.get_pos()
        if len(self.symbols) == 0:
            self._reindex()
        var caret_ln = scintilla.line_from_position(pos) + 1
        var resolved = resolve_hover_symbol(
            text, pos, self.tabs[self.active].path, self.project.root, self.symbols, self.outline, caret_ln
        )
        var sym = resolved[1].copy()
        if sym.name.byte_length() == 0 or sym.line <= 0 or not host.fs_exists(sym.path):
            var word = word_at(text, pos)
            self.status_msg = "Definition not found: " + word
            self.dirty = True
            return
        self.open_path(sym.path)
        host.sci_goto(max(0, sym.line - 1), 0)
        host.sci_focus()
        self.status_msg = "Definition: " + sym.name + " -> " + file_name(sym.path) + ":" + String(sym.line)
        self.dirty = True

    def _show_hover_at(mut self, pos: Int, screen_x: Int, screen_y: Int, from_mouse: Bool) -> None:
        if not self.has_tab():
            return
        if from_mouse and self.popup_kind != 0 and self.popup_kind != POPUP_HOVER:
            return
        var text = scintilla.get_text()
        if pos < 0 or pos >= text.byte_length():
            return
        if len(self.symbols) == 0:
            self._reindex()
        var ln1 = scintilla.line_from_position(pos) + 1
        var resolved = resolve_hover_symbol(
            text, pos, self.tabs[self.active].path, self.project.root, self.symbols, self.outline, ln1
        )
        var mod_lbl = resolved[0]
        var sym = resolved[1].copy()
        if sym.name.byte_length() == 0:
            if not from_mouse:
                var word = word_at(text, pos)
                self.status_msg = "No documentation for \"" + word + "\""
                self.dirty = True
            return
        self.hover_mod = mod_lbl
        self.hover_sym = sym.copy()
        self.popup_kind = POPUP_HOVER
        var sig_w = max(320, min(580, max(sym.signature.byte_length() * 8 + 96, 420)))
        var doc_len = self.hover_sym.doc.byte_length()
        var doc_lines = (doc_len + 54) // 55 if doc_len > 0 else 0
        if doc_lines > 4:
            doc_lines = 4
        self.popup_w = sig_w
        self.popup_h = (82 + doc_lines * 18) if doc_len > 0 else 76
        if from_mouse:
            var px = clamp_int(self.sci_x + screen_x - 16, 8, max(8, self.w - self.popup_w - 12))
            var py = self.sci_y + screen_y + 22
            if py + self.popup_h > self.h - SB_H - 8:
                py = max(HEADER_H + 4, self.sci_y + screen_y - self.popup_h - 10)
            self.popup_x = px
            self.popup_y = py
        else:
            var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
            self.popup_x = xy[0]
            self.popup_y = xy[1]
        host.popup_show_mode(self.popup_x, self.popup_y, self.popup_w, self.popup_h, 0)
        self.draw_popup()
        self.dirty = True

    def _hover_doc(mut self) -> None:
        if not self.has_tab():
            return
        self._show_hover_at(scintilla.get_pos(), 0, 0, False)

    def _quick_fix(mut self) -> None:
        if not self.has_tab():
            return
        var path = self.tabs[self.active].path
        if path.byte_length() == 0:
            return
        var caret_line = scintilla.line_from_position(scintilla.get_pos()) + 1
        var best = -1
        for i in range(len(self.diags)):
            var d = self.diags[i].copy()
            if not path_eq(d.path, path) or d.fix_text.byte_length() == 0 or d.fix_line <= 0:
                continue
            if d.line == caret_line or d.fix_line == caret_line:
                best = i
                break
        if best < 0:
            self.status_msg = "No quick fix available on line " + String(caret_line)
            self.dirty = True
            return
        var d = self.diags[best].copy()
        var text = scintilla.get_text()
        var lines = split_lines(text)
        if d.fix_line < 1 or d.fix_line > len(lines) or d.fix_end_line < d.fix_line:
            self.status_msg = "Quick fix out of range"
            self.dirty = True
            return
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
        scintilla.begin_undo()
        scintilla.set_sel(start, end)
        scintilla.replace_sel(d.fix_text)
        scintilla.end_undo()
        scintilla.goto_pos(start + d.fix_text.byte_length())
        self.tabs[self.active].dirty = True
        self.tabs[self.active].text = out
        self.refresh_lex()
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._update_title()
        self.status_msg = "Applied quick fix: " + d.fix_text
        self.dirty = True

    def _format_document(mut self) -> None:
        if not self.has_tab():
            return
        var text = scintilla.get_text()
        var fmt = format_mojo(text)
        if fmt == text:
            self.status_msg = "Code already formatted"
            self.dirty = True
            return
        var pos = scintilla.get_pos()
        var total = scintilla.text_length()
        scintilla.begin_undo()
        scintilla.set_sel(0, total)
        scintilla.replace_sel(fmt)
        scintilla.end_undo()
        scintilla.goto_pos(min(pos, fmt.byte_length()))
        self.tabs[self.active].dirty = True
        self.tabs[self.active].text = fmt
        self.refresh_lex()
        self._update_title()
        self.status_msg = "Formatted " + self.tabs[self.active].name
        self.dirty = True

    def _sig_arg_index(self, text: String, pos: Int) -> Int:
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
        var ch = scintilla.char_at(pos)
        if self.popup_kind == POPUP_SIG:
            if ch == 41 or ch == 10 or ch == 13:
                self.close_popup()
                return
            if ch == 44:
                self.sig_arg = self._sig_arg_index(scintilla.get_text(), scintilla.get_pos())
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
        var ln1 = scintilla.line_from_position(pos) + 1
        var resolved = resolve_hover_symbol(
            text, e - 1, self.tabs[self.active].path, self.project.root, self.symbols, self.outline, ln1
        )
        var sym = resolved[1].copy()
        if sym.name.byte_length() == 0 or sym.kind != SYM_FUNC:
            return
        self.sig_sym = sym.copy()
        self.sig_arg = 0
        self.popup_kind = POPUP_SIG
        self.popup_w = max(320, min(540, sym.signature.byte_length() * 8 + 48))
        self.popup_h = 54
        var xy = self._caret_popup_pos(self.popup_w, self.popup_h)
        self.popup_x = xy[0]
        self.popup_y = xy[1]
        # Mode 0: non-capturing popup so typing keeps flowing directly to Scintilla!
        host.popup_show_mode(self.popup_x, self.popup_y, self.popup_w, self.popup_h, 0)
        self.draw_popup()
        self.dirty = True

    def _project_root(self) -> String:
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
        if not self.has_tab():
            return
        var word = word_at(scintilla.get_text(), scintilla.get_pos())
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
        self.bottom_tab = BOT_SEARCH
        self.settings.panel_open = True
        self.settings.bottom_tab = BOT_SEARCH
        self.search_focus = False
        self.status_msg = self.search_msg
        self.dirty = True

    def _open_rename(mut self) -> None:
        if not self.has_tab():
            return
        var word = word_at(scintilla.get_text(), scintilla.get_pos())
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
        self.popup_w = 380
        self.popup_h = 158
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
        var preview = count_rename_in_project(root, self.rename_old)
        if preview[0] == 0:
            self.rename_msg = "No code occurrences of '" + self.rename_old + "' found"
            self.draw_popup()
            return
        var ok_ren = host.confirm(
            "Confirm Rename",
            "Replace "
            + String(preview[0])
            + " code occurrence(s) of '"
            + self.rename_old
            + "' with '"
            + new_word
            + "' across "
            + String(preview[1])
            + " .mojo file(s)?\n\n(String literals and # comments are skipped.)",
        )
        if ok_ren != 1:
            self.status_msg = "Rename cancelled"
            self.dirty = True
            return
        var n = rename_in_project(root, self.rename_old, new_word)
        self.close_popup()
        for k in range(len(self.tabs)):
            var p = self.tabs[k].path
            if p.byte_length() > 0 and ext_lower(p) == ".mojo" and not self.tabs[k].dirty and host.fs_exists(p):
                var fresh = host.fs_read(p)
                self.tabs[k].text = fresh
                self.tabs[k].mtime = host.fs_mtime(p)
                if k == self.active:
                    var pos = scintilla.get_pos()
                    scintilla.set_text(fresh)
                    scintilla.goto_pos(min(pos, fresh.byte_length()))
                    self.refresh_lex()
        self._reindex()
        self.status_msg = "Renamed " + self.rename_old + " -> " + new_word + " (" + String(n) + " occurrence(s))"
        self.dirty = True

    # ---------------------------------------------------- search everywhere

    def _open_palette(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        if len(self.project_files) == 0 and self.project.root.byte_length() > 0:
            self._reindex()
        self.palette_query = ""
        self._palette_refresh_data()
        self.popup_kind = POPUP_PALETTE
        self.popup_hot = 0
        self.popup_w = min(580, max(400, self.w - 80))
        self.popup_h = 412
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(HEADER_H + 14, (self.h - self.popup_h) // 3)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _palette_refresh_data(mut self) -> None:
        var items = build_palette(
            self.palette_query,
            self.tabs,
            self.project_files,
            self.symbols,
            self.has_tab(),
            self.job_active(),
            12,
        )
        var ql = self.palette_query.lower()
        for k in range(len(self.plugins)):
            var pl = self.plugins[k].copy()
            if not pl.installed or not pl.enabled or pl.action_label.byte_length() == 0:
                continue
            if ql.byte_length() == 0 or str_find(pl.action_label.lower(), ql) >= 0 or str_find(pl.name.lower(), ql) >= 0:
                if len(items) < 12:
                    items.append(PaletteItem(0, pl.action_label, "Plugin: " + pl.name, "", A_PLUG_RUN, k, "", 0, 400))
        self.palette_items = items^

    def _palette_refresh(mut self) -> None:
        self._palette_refresh_data()
        self.popup_hot = 0 if len(self.palette_items) > 0 else -1
        self.draw_popup()

    def _palette_pick(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.palette_items):
            self.close_popup()
            return
        var it = self.palette_items[idx].copy()
        self.close_popup()
        if it.kind == 0:
            self._dispatch(it.action, it.arg)
        elif it.kind == 3:
            self.activate(it.arg)
        elif it.path.byte_length() > 0:
            self.open_path(it.path)
            if it.line > 0:
                host.sci_goto_line(it.line)
                host.sci_focus()

    # ------------------------------------------------------------ emit IR/ASM

    def _start_emit(mut self, is_asm: Bool) -> None:
        if self.job_active():
            self.status_msg = "Wait for current task to finish (F9 to stop)"
            self.dirty = True
            return
        if not self._check_sdk():
            return
        if not self._ensure_saved():
            return
        self.emit_is_asm = is_asm
        var path = self.tabs[self.active].path
        var tmp = host.fs_temp_dir()
        var out_ext = ".s" if is_asm else ".ll"
        var out_path = join(tmp, "mojojo_emit_" + stem(file_name(path)) + out_ext)
        self.emit_path = out_path
        self.emit_status = "Compiling " + ("Assembly" if is_asm else "LLVM IR") + "..."
        self.emit_scroll = 0
        var cmd = emit_command(self.sdk.mojo_cmd, path, out_path, is_asm)
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(path)
        self.job = start_job(JOB_EMIT, "Emit " + ("ASM" if is_asm else "LLVM IR"), cmd, cwd)
        self.panel_open = True
        self.bottom_tab = BOT_EMIT
        self.settings.panel_open = True
        self.settings.bottom_tab = BOT_EMIT
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    # --------------------------------------------------------- project/files

    def _create_project(mut self, template: Int) -> None:
        var buf = List[Byte](length=4096, fill=0)
        var parent = host.dialog_pick_folder("Choose a parent folder for the new project", self.settings.last_project, buf)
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
        if len(self.tabs) == 0:
            var m = join(path, "main.mojo")
            if host.fs_exists(m):
                self.open_path(m)
            else:
                self.new_untitled()

    def _remove_recent(mut self, idx: Int) -> None:
        var rec = recent_list(self.settings)
        if idx < 0 or idx >= len(rec):
            return
        var joined = String()
        var first = True
        for k in range(len(rec)):
            if k == idx:
                continue
            if not first:
                joined += "|"
            joined += rec[k]
            first = False
        self.settings.recent = joined
        save_settings(self.settings)
        if self.welcome_on:
            self._draw_welcome()

    def _open_clone(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.clone_text = ""
        self.clone_msg = ""
        self.clone_busy = False
        self.popup_hot = -1
        self.popup_kind = POPUP_CLONE
        self.popup_w = 460
        self.popup_h = 166
        var sw = self.welcome_w if self.welcome_on else self.w
        var sh = self.welcome_h if self.welcome_on else self.h
        self.popup_x = max(0, (sw - self.popup_w) // 2)
        self.popup_y = max(0, (sh - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _apply_clone(mut self) -> None:
        var url = str_strip(self.clone_text)
        if url.byte_length() == 0:
            self.clone_msg = "Enter a repository URL"
            self.draw_popup()
            return
        if self.job_active():
            self.clone_msg = "A process is already running"
            self.draw_popup()
            return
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
        if base.byte_length() == 0 or not host.fs_is_dir(base):
            base = host.fs_config_dir()
        var target = join(base, tail)
        if host.fs_exists(target):
            self.clone_msg = "Folder already exists: " + target
            self.draw_popup()
            return
        var gexe = git_exe_path()
        if gexe.byte_length() == 0:
            self.clone_msg = "git.exe not found in PATH"
            self.draw_popup()
            return
        self.clone_target = target
        self.clone_busy = True
        self.clone_msg = "Cloning into " + target + "..."
        self.job = start_job_direct(
            JOB_CLONE,
            "Cloning " + tail,
            gexe,
            "clone -- " + win_quote_arg(url) + " " + win_quote_arg(target),
            base,
        )
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.draw_popup()
        if self.job.done:
            self._on_job_finished()

    def _open_sdk_setup(mut self) -> None:
        self.settings_cat = 5
        self.open_settings_dialog()
        self.field_focus = 1
        self.draw_popup()

    def _open_plugins_settings(mut self) -> None:
        self.plugins = discover_plugins(self.project.root)
        self.settings_cat = 4
        self.open_settings_dialog()
        self.draw_popup()

    def _run_plugin_action(mut self, idx: Int) -> None:
        if idx < 0 or idx >= len(self.plugins):
            return
        var pl = self.plugins[idx].copy()
        if not pl.installed or not pl.enabled:
            self.status_msg = "Plugin disabled: " + pl.name
            self.dirty = True
            return
        if pl.kind == "snippet":
            if not self.has_tab():
                self.new_untitled()
            var code = decode_plugin_escapes(pl.action_cmd)
            scintilla.begin_undo()
            scintilla.insert_at_caret(code)
            scintilla.end_undo()
            self.tabs[self.active].dirty = True
            self.refresh_lex()
            self._update_title()
            host.sci_focus()
            self.status_msg = "Plugin [" + pl.name + "]: inserted snippet"
            self.dirty = True
        elif pl.kind == "theme":
            var hx = str_strip(pl.action_cmd)
            if hx.byte_length() == 0:
                hx = pl.accent_hex
            if hx.byte_length() > 0 and parse_hex_color(hx) != 0:
                self.settings.accent = hx
                self.edit_accent = hx
                self._apply_theme()
                save_settings(self.settings)
                self.status_msg = "Plugin [" + pl.name + "]: applied accent #" + hx
                self.dirty = True
        else:
            if self.job_active():
                self.status_msg = "Wait for running process (F9 to stop)"
                self.dirty = True
                return
            var cmd = decode_plugin_escapes(pl.action_cmd)
            if cmd.byte_length() == 0:
                return
            if pl.from_project:
                var trust = host.confirm(
                    "Untrusted Project Plugin",
                    "This plugin comes from the project folder (.mojojo/plugins) and wants to run:\n\n"
                    + cmd
                    + "\n\nDo you trust this project and want to execute this command?",
                )
                if trust != 1:
                    self.status_msg = "Cancelled project plugin: " + pl.name
                    self.dirty = True
                    return
            var cwd = self.project.root if self.project.root.byte_length() > 0 else host.fs_config_dir()
            self.job = start_job(JOB_RUN_EXE, "Plugin: " + pl.name, "chcp 65001>nul & " + cmd, cwd)
            self._show_run_panel()
            self.animating = self.job_active()
            host.set_animating(self.animating)
            self.status_msg = "Plugin [" + pl.name + "] running..."
            self.dirty = True
            if self.job.done:
                self._on_job_finished()

    def _load_file_tab(mut self, path: String) -> Int:
        var full = self._abs_path(path)
        for k in range(len(self.tabs)):
            if path_eq(self.tabs[k].path, full):
                return k
        if not host.fs_exists(full):
            return -1
        var bin_kind = host.fs_is_binary(full)
        if bin_kind == 2:
            host.msgbox(
                "Unsupported file encoding",
                "Cannot open UTF-16 encoded file:\n"
                + full
                + "\n\nConvert the file to UTF-8 first to avoid truncation or data loss.",
            )
            return -1
        if bin_kind == 1:
            host.msgbox(
                "Binary file detected",
                "Cannot open file containing NUL bytes:\n"
                + full
                + "\n\nOpening binary files in the text editor is blocked to protect the file.",
            )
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
        self.status_msg = ""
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
        if self.has_tab():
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

    def save_active(mut self) -> Bool:
        if not self.has_tab():
            return True
        var idx = self.active
        if self.tabs[idx].path.byte_length() == 0:
            return self.save_as_active()
        var path = self.tabs[idx].path
        var disk_mt = host.fs_mtime(path)
        if disk_mt != 0 and self.tabs[idx].mtime != 0 and disk_mt != self.tabs[idx].mtime:
            var cr = host.confirm(
                "File changed on disk",
                "\""
                + self.tabs[idx].name
                + "\" was modified outside moJoJo.\n\n"
                + "Yes = Overwrite disk file with your changes\n"
                + "No = Reload from disk (discarding unsaved changes)\n"
                + "Cancel = Abort save",
            )
            if cr < 0:
                self.status_msg = "Save cancelled"
                self.dirty = True
                return False
            if cr == 0:
                var bin_kind = host.fs_is_binary(path)
                if bin_kind != 0:
                    host.msgbox("Cannot reload", "File on disk is now binary or UTF-16:\n" + path)
                    return False
                var fresh = strip_bom(host.fs_read(path))
                self.tabs[idx].text = fresh
                self.tabs[idx].mtime = disk_mt
                self.tabs[idx].dirty = False
                scintilla.set_text(fresh)
                self.refresh_lex()
                self._update_title()
                self.status_msg = "Reloaded " + self.tabs[idx].name + " from disk"
                self.dirty = True
                return False
        var text = scintilla.get_text()
        self.tabs[idx].eol = scintilla.get_eol_mode()
        if host.fs_write(self.tabs[idx].path, text):
            self.tabs[idx].mtime = host.fs_mtime(self.tabs[idx].path)
            self.tabs[idx].text = text
            self.tabs[idx].dirty = False
            self.status_msg = "Saved " + self.tabs[idx].name
            self._update_title()
            self._save_session_state()
            self._reindex()
            self._apply_diag_marks()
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
        self._reindex()
        self._apply_diag_marks()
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
        var p = host.dialog_pick_folder("Open Project Folder", self.project.root, buf)
        if p.byte_length() > 0:
            self._set_project(p)
            if len(self.tabs) == 0:
                var m = join(p, "main.mojo")
                if host.fs_exists(m):
                    self.open_path(m)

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
        var prev_act = self.active
        var closing_active = (idx == prev_act)
        var nt = List[Tab]()
        for k in range(len(self.tabs)):
            if k != idx:
                nt.append(self.tabs[k].copy())
        self.tabs = nt^
        if not closing_active and prev_act >= 0:
            # Active tab was NOT closed: keep its live Scintilla buffer and undo stack untouched!
            self.active = prev_act - 1 if idx < prev_act else prev_act
            self._update_title()
            self._save_session_state()
            self.dirty = True
            return
        self.active = -1
        if len(self.tabs) == 0:
            if self.sci_visible:
                host.sci_show(False)
                self.sci_visible = False
            if self.split_visible:
                host.sci_split_show(False)
                self.split_visible = False
            if self.minimap_visible:
                host.sci_minimap_show(False)
                self.minimap_visible = False
            self.want_sci_focus = False
            self._update_title()
            self._save_session_state()
            self._show_welcome()
            self.dirty = True
            return
        var na = idx
        if na >= len(self.tabs):
            na = len(self.tabs) - 1
        self.activate(na)
        self._update_title()
        self._save_session_state()
        self.dirty = True

    def _autosave_recovery(mut self) -> None:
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
            self.status_msg = "Recovered " + String(restored) + " unsaved buffer(s)"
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
            self._reindex()
            self._refresh_git_now()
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
            if a.byte_length() == 0 or a.startswith("--"):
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
                    "\n[moJoJo] Build succeeded -> " + self.last_exe
                    + " (runtime DLLs copied: " + String(copied) + ")\n"
                )
                self.status_msg = "Build succeeded: " + file_name(self.last_exe)
            else:
                self.job.output += "\n[moJoJo] Build failed (exit code " + String(code) + ")\n"
                self.status_msg = "Build failed"
            self.diags = parse_diagnostics(self.job.output, self.job.cwd)
            self._apply_diag_marks()
            self.output_stick = True
        elif kind == JOB_RUN_FILE:
            self.job.output += "\n[moJoJo] Process exited with code " + String(code) + "\n"
            self.diags = parse_diagnostics(self.job.output, self.job.cwd)
            self._apply_diag_marks()
            var errs = count_errors(self.diags)
            self.status_msg = (
                "Run failed with " + String(errs) + " error(s)" if errs > 0 else "Process exited (" + String(code) + ")"
            )
            self.output_stick = True
        elif kind == JOB_RUN_EXE:
            self.job.output += "\n[moJoJo] Built executable exited with code " + String(code) + "\n"
            self.status_msg = "Built executable exited (" + String(code) + ")"
            self.output_stick = True
        elif kind == JOB_CLONE:
            self.clone_busy = False
            if code == 0 and host.fs_is_dir(self.clone_target):
                var target = self.clone_target
                self.close_popup()
                self._set_project(target)
                self.status_msg = "Cloned " + file_name(target)
            else:
                self.clone_msg = "git clone failed (exit code " + String(code) + ")"
                self.status_msg = "Clone failed"
                if self.popup_kind == POPUP_CLONE:
                    self.draw_popup()
        elif kind == JOB_EMIT:
            if code == 0 and host.fs_exists(self.emit_path):
                self.emit_text = host.fs_read(self.emit_path)
                self.emit_status = ("Assembly" if self.emit_is_asm else "LLVM IR") + " ready — " + String(len(split_lines(self.emit_text))) + " lines"
                self.status_msg = self.emit_status
            else:
                self.emit_text = strip_ansi(self.job.output)
                self.emit_status = "Emit failed (exit code " + String(code) + ")"
                self.status_msg = self.emit_status
        elif kind == JOB_INSTALL_SDK:
            self.sdk = detect_sdk(self.settings.sdk_path)
            if code == 0 and self.sdk.found:
                self.edit_sdk = self.sdk.mojo_cmd
                self.job.output += "\n[moJoJo] Mojo SDK installed and detected: " + self.sdk.mojo_cmd + "\n"
                self.status_msg = "Mojo SDK installed and ready!"
            elif code == 0:
                self.job.output += "\n[moJoJo] Installer finished. Click Auto-detect in Settings if needed.\n"
                self.status_msg = "Mojo installer finished"
            else:
                self.job.output += "\n[moJoJo] Mojo installer exited with code " + String(code) + "\n"
                self.status_msg = "Mojo SDK install needs attention (see Run panel)"
            self.output_stick = True
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif kind == JOB_GIT_OP:
            if code == 0:
                self.job.output += "\n[moJoJo] " + self.job.label + " succeeded.\n"
                self.status_msg = self.job.label + " succeeded"
            else:
                self.job.output += "\n[moJoJo] " + self.job.label + " failed (exit code " + String(code) + ")\n"
                self.status_msg = self.job.label + " failed (see Run panel)"
            self.output_stick = True
            self._refresh_git_now()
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
            self.bottom_tab = BOT_RUN
            self.dirty = True
            return False
        if self.tabs[self.active].path.byte_length() == 0:
            if not self.save_as_active():
                return False
        elif self.tabs[self.active].dirty:
            if not self.save_active():
                return False
        return True

    def _start_git_op(mut self, label: String, args: String) -> None:
        if self.project.root.byte_length() == 0:
            self.status_msg = "No project open"
            self.dirty = True
            return
        if self.job_active():
            self.status_msg = "A process is already running (F9 to stop)"
            self.dirty = True
            return
        var gexe = git_exe_path()
        if gexe.byte_length() == 0:
            self.status_msg = "git.exe not found in PATH"
            self.dirty = True
            return
        var cwd = self.git.repo_root if self.git.repo_root.byte_length() > 0 else self.project.root
        self.job = start_job_direct(JOB_GIT_OP, label, gexe, args, cwd)
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = label + "..."
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def _start_install_mojo(mut self) -> None:
        if self.job_active():
            self.status_msg = "A process is already running (F9 to stop)"
            self.dirty = True
            return
        if self.popup_kind > 0:
            self.close_popup()
        if self.welcome_on:
            self._hide_welcome()
        var exe_dir = host.get_exe_dir()
        var s1 = join(exe_dir, "install_mojo.ps1")
        var s2 = join(join(exe_dir, "scripts"), "install_mojo.ps1")
        var s3 = join(self.project.root, "scripts\\install_mojo.ps1") if self.project.root.byte_length() > 0 else ""
        var s4 = "scripts\\install_mojo.ps1"
        var script = ""
        if host.fs_exists(s1):
            script = s1
        elif host.fs_exists(s2):
            script = s2
        elif s3.byte_length() > 0 and host.fs_exists(s3):
            script = s3
        elif host.fs_exists(s4):
            script = s4
        var cwd = self.project.root if self.project.root.byte_length() > 0 else host.fs_config_dir()
        self.job = start_job(JOB_INSTALL_SDK, "Installing Mojo SDK", install_sdk_command(script), cwd)
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = "Installing Mojo SDK... (see Run panel)"
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    def _check_sdk(mut self) -> Bool:
        if self.sdk.found and self.sdk.mojo_cmd.byte_length() > 0:
            return True
        self.status_msg = "Mojo SDK not found"
        var r = host.confirm(
            "Mojo SDK not found",
            "Mojo was not found on this PC.\n\nYes = Install Mojo SDK automatically now\nNo = Configure existing SDK path in Settings\nCancel = Dismiss",
        )
        if r == 1:
            self._start_install_mojo()
        elif r == 0:
            self._open_sdk_setup()
        return False

    def _show_run_panel(mut self) -> None:
        self.panel_open = True
        self.bottom_tab = BOT_RUN
        self.output_stick = True
        self.settings.panel_open = True
        self.settings.bottom_tab = BOT_RUN

    def run_current(mut self) -> None:
        if self.job_active():
            self.status_msg = "A process is already running (F9 to stop)"
            self.dirty = True
            return
        if not self._check_sdk() or not self._ensure_saved():
            return
        var path = self.tabs[self.active].path
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(path)
        if cwd.byte_length() == 0:
            cwd = host.fs_config_dir()
        self.job = start_job(JOB_RUN_FILE, "Running " + file_name(path), run_file_command(self.sdk.mojo_cmd, path), cwd)
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._show_run_panel()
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
        if not self._check_sdk() or not self._ensure_saved():
            return
        var path = self.tabs[self.active].path
        var out_dir = join(self.project.root, "build") if self.project.root.byte_length() > 0 else join(dir_name(path), "build")
        var exe = join(out_dir, stem(file_name(path)) + ".exe")
        _ = host.fs_mkdirs(out_dir)
        var release = self.settings.config != 0
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(path)
        if cwd.byte_length() == 0:
            cwd = out_dir
        self.pending_exe = exe
        self.job = start_job(JOB_BUILD, "Building " + file_name(path), build_command(self.sdk.mojo_cmd, path, exe, release), cwd)
        self.diags = List[Diag]()
        self._apply_diag_marks()
        self._show_run_panel()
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
            self.status_msg = "No built executable yet — press Ctrl+B first"
            self.dirty = True
            return
        var cwd = self.project.root if self.project.root.byte_length() > 0 else dir_name(exe)
        self.job = start_job(JOB_RUN_EXE, "Run " + file_name(exe), "chcp 65001>nul & " + quote(exe), cwd)
        self._show_run_panel()
        self.animating = self.job_active()
        host.set_animating(self.animating)
        self.status_msg = "Running " + file_name(exe)
        self.dirty = True
        if self.job.done:
            self._on_job_finished()

    # --------------------------------------------------------------- popups

    def open_settings_dialog(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.plugins = discover_plugins(self.project.root)
        self.edit_sdk = self.settings.sdk_path
        self.edit_font = self.settings.editor_font
        self.edit_accent = self.settings.accent
        self.settings_search = ""
        self.field_focus = 0
        self.popup_hot = -1
        self.popup_kind = POPUP_SETTINGS
        var sw = self.welcome_w if self.welcome_on else self.w
        var sh = self.welcome_h if self.welcome_on else self.h
        self.popup_w = clamp_int(780, 620, max(620, sw - 48))
        self.popup_h = clamp_int(540, 440, max(440, sh - 48))
        self.popup_x = max(0, (sw - self.popup_w) // 2)
        self.popup_y = max(0, (sh - self.popup_h) // 2)
        host.focus_main()
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        self.draw_popup()
        self.dirty = True

    def open_about(mut self) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        self.popup_hot = -1
        self.popup_kind = POPUP_ABOUT
        self.popup_w = 440
        self.popup_h = 264
        var sw = self.welcome_w if self.welcome_on else self.w
        var sh = self.welcome_h if self.welcome_on else self.h
        self.popup_x = max(0, (sw - self.popup_w) // 2)
        self.popup_y = max(0, (sh - self.popup_h) // 2)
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
        host.popup_hide()
        self.popup_kind = 0
        self.popup_hot = -1
        self.menu_which = -1
        self.popup_items = List[PopupItem]()
        self.popup_hits = List[Hit]()
        if not self.welcome_on and self.sci_visible:
            host.sci_focus()
        else:
            host.focus_main()
        self.dirty = True

    # ----------------------------------------------------------------- menus

    def _menu_items(self, which: Int) -> List[PopupItem]:
        var items = List[PopupItem]()
        var ed = self.has_tab()
        if which == 0:  # File
            items.append(menu_item("New File", "Ctrl+N", A_NEW))
            items.append(menu_item("Open File...", "Ctrl+O", A_OPEN_FILE))
            items.append(menu_item("Open Folder...", "", A_OPEN_FOLDER))
            items.append(menu_item("Clone Repository...", "", A_START_CLONE))
            items.append(menu_sep())
            items.append(PopupItem("Save All / Active", "Ctrl+S", A_SAVE, 0, ed, 0))
            items.append(PopupItem("Save As...", "Ctrl+Shift+S", A_SAVE_AS, 0, ed, 0))
            items.append(PopupItem("Reload from Disk", "", A_RELOAD_DISK, 0, ed, 0))
            items.append(menu_sep())
            items.append(menu_item("Settings...", "Ctrl+Alt+S", A_SETTINGS))
            items.append(menu_item("Plugins...", "", A_OPEN_PLUGINS))
            items.append(menu_sep())
            items.append(PopupItem("Close Tab", "Ctrl+W", A_CLOSE_TAB, 0, ed, 0))
            items.append(menu_item("Close Project (Welcome)", "", A_RETURN_WELCOME))
            items.append(menu_sep())
            items.append(menu_item("Exit", "Ctrl+Q", A_EXIT))
        elif which == 1:  # Edit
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
            items.append(PopupItem("Find in Files...", "Ctrl+Shift+F", A_SEARCH_FIELD, 0, True, 0))
            items.append(menu_sep())
            items.append(PopupItem("Duplicate Line", "Ctrl+D", A_DUP_LINE, 0, ed, 0))
            items.append(PopupItem("Delete Line", "Ctrl+Shift+K", A_DEL_LINE, 0, ed, 0))
        elif which == 2:  # View
            items.append(menu_item("Hide Main Menu Bar" if self.menu_strip_open else "Show Main Menu Bar", "", A_TOGGLE_MENU_BAR))
            items.append(menu_item("Hide Project Sidebar" if self.sidebar_open else "Show Project Sidebar", "", A_TOGGLE_SIDEBAR))
            items.append(menu_item("Hide Bottom Tool Window" if self.panel_open else "Show Bottom Tool Window", "Ctrl+J", A_TOGGLE_PANEL))
            items.append(menu_sep())
            items.append(menu_item("Split Editor Vertically", "", A_TOGGLE_SPLIT))
            items.append(menu_item("Hide Minimap" if self.minimap_on else "Show Minimap", "", A_TOGGLE_MINIMAP))
            items.append(menu_item("Hide Breadcrumbs" if self.settings.breadcrumbs else "Show Breadcrumbs", "", A_TOGGLE_BREADCRUMB))
            items.append(menu_sep())
            items.append(menu_item("Switch Theme (Dark / Light)", "", A_TOGGLE_THEME))
            items.append(menu_item("Increase Font Size", "Ctrl+=", A_FONT_UP))
            items.append(menu_item("Decrease Font Size", "Ctrl+-", A_FONT_DOWN))
            items.append(menu_item("Reset Font Size", "Ctrl+0", A_FONT_RESET))
        elif which == 3:  # Navigate
            items.append(menu_item("Search Everywhere...", "Ctrl+E", A_PALETTE_OPEN))
            items.append(PopupItem("Go to Line...", "Ctrl+G", A_GOTO_OPEN, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Declaration or Usages", "F12", A_GOTO_DEF, 0, ed, 0))
            items.append(PopupItem("Find Usages", "Shift+F12", A_FIND_USAGES, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Next Problem / Error", "", A_NEXT_DIAG, 0, ed, 0))
            items.append(PopupItem("Previous Problem / Error", "", A_PREV_DIAG, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("File Structure", "", A_LEFT_TAB, LEFT_STRUCTURE, True, 0))
        elif which == 4:  # Code
            items.append(PopupItem("Code Completion", "Ctrl+Space", A_COMPLETE_OPEN, 0, ed, 0))
            items.append(PopupItem("Quick Documentation", "Ctrl+K", A_HOVER_DOC, 0, ed, 0))
            items.append(PopupItem("Show Context Actions", "Alt+Enter", A_QUICK_FIX, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Reformat Code", "Ctrl+Alt+L", A_FORMAT_DOC, 0, ed, 0))
            items.append(PopupItem("Comment with Line Comment", "Ctrl+/", A_COMMENT_LINE, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Move Line Up", "Alt+Up", A_MOVE_UP, 0, ed, 0))
            items.append(PopupItem("Move Line Down", "Alt+Down", A_MOVE_DOWN, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Collapse All Folds", "", A_FOLD_ALL, 0, ed, 0))
            items.append(PopupItem("Expand All Folds", "", A_UNFOLD_ALL, 0, ed, 0))
        elif which == 5:  # Refactor
            items.append(PopupItem("Rename...", "F2", A_RENAME_OPEN, 0, ed, 0))
            items.append(PopupItem("Reformat File", "Ctrl+Alt+L", A_FORMAT_DOC, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Find Usages before Refactor", "Shift+F12", A_FIND_USAGES, 0, ed, 0))
        elif which == 6:  # Run
            items.append(PopupItem("Run Current File", "F5", A_RUN, 0, not self.job_active(), 0))
            items.append(PopupItem("Build Executable", "Ctrl+B", A_BUILD, 0, not self.job_active(), 0))
            items.append(PopupItem("Run Built Executable", "F6", A_RUN_EXE, 0, not self.job_active(), 0))
            items.append(menu_sep())
            items.append(PopupItem("Emit LLVM IR", "", A_EMIT_LLVM, 0, ed and not self.job_active(), 0))
            items.append(PopupItem("Emit Assembly (ASM)", "", A_EMIT_ASM, 0, ed and not self.job_active(), 0))
            items.append(menu_sep())
            items.append(PopupItem("Stop", "F9", A_STOP, 0, self.job_active(), 0))
        elif which == 7:  # Tools (includes live installed Plugins!)
            items.append(menu_item("Plugins (Marketplace & Installed)...", "", A_OPEN_PLUGINS))
            items.append(menu_item("Open Plugins Folder", "", A_PLUG_OPEN_DIR))
            items.append(menu_item("Reload Plugins", "", A_PLUG_RELOAD))
            items.append(menu_sep())
            items.append(menu_item("Open Integrated Terminal", "", A_TERM_START))
            items.append(menu_item("Configure Mojo SDK...", "", A_EXT_LIBS))
            items.append(menu_item("Install Mojo SDK Automatically...", "", A_INSTALL_MOJO))
            var any_pl = False
            for k in range(len(self.plugins)):
                var pl = self.plugins[k].copy()
                if pl.installed and pl.enabled and pl.action_label.byte_length() > 0:
                    if not any_pl:
                        items.append(menu_sep())
                        items.append(PopupItem("Installed Plugins", "", A_NONE, -1, False, 3))
                        any_pl = True
                    items.append(PopupItem(pl.action_label, pl.kind, A_PLUG_RUN, k, True, 0))
        elif which == 8:  # Git
            items.append(PopupItem("Branches...", "", A_GIT_POPUP_OPEN, 180, self.git.is_repo, 0))
            items.append(PopupItem("Commit...", "", A_GIT_OPEN_COMMIT, 0, self.git.is_repo, 0))
            items.append(menu_item("Open Git Log", "", A_GIT_WIDGET))
            items.append(menu_sep())
            items.append(PopupItem("Update Project (Pull)", "Ctrl+T", A_GIT_PULL, 0, self.git.is_repo, 0))
            items.append(PopupItem("Push...", "", A_GIT_PUSH, 0, self.git.is_repo, 0))
            items.append(PopupItem("Fetch", "", A_GIT_FETCH, 0, self.git.is_repo, 0))
            items.append(menu_sep())
            items.append(menu_item("Refresh Git Status", "", A_GIT_REFRESH))
            items.append(PopupItem("Stage All Changes", "", A_GIT_STAGE_ALL, 0, self.git.is_repo and len(self.git.files) > 0, 0))
            items.append(menu_item("Clone Repository...", "", A_START_CLONE))
        elif which == 9:  # Window
            items.append(menu_item("Split Vertically", "", A_TOGGLE_SPLIT))
            items.append(menu_item("Toggle Project / Commit Sidebar", "", A_TOGGLE_SIDEBAR))
            items.append(menu_item("Toggle Bottom Tool Window", "Ctrl+J", A_TOGGLE_PANEL))
            items.append(menu_sep())
            items.append(menu_item("Close Active Tab", "Ctrl+W", A_CLOSE_TAB))
            items.append(menu_item("Return to Welcome Screen", "", A_RETURN_WELCOME))
        elif which == 20:  # PyCharm Dark Editor Right-Click Context Menu!
            var fname = self.tabs[self.active].name if ed else "File"
            items.append(PopupItem("Show Context Actions", "Alt+Enter", A_QUICK_FIX, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Cut", "Ctrl+X", A_CUT, 0, ed, 0))
            items.append(PopupItem("Copy", "Ctrl+C", A_COPY, 0, ed, 0))
            items.append(PopupItem("Paste", "Ctrl+V", A_PASTE, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Find Usages", "Shift+F12", A_FIND_USAGES, 0, ed, 0))
            items.append(PopupItem("Go to Declaration", "F12", A_GOTO_DEF, 0, ed, 0))
            items.append(PopupItem("Quick Documentation", "Ctrl+K", A_HOVER_DOC, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Collapse All Folds", "", A_FOLD_ALL, 0, ed, 0))
            items.append(PopupItem("Expand All Folds", "", A_UNFOLD_ALL, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Rename...", "F2", A_RENAME_OPEN, 0, ed, 0))
            items.append(PopupItem("Reformat Code", "Ctrl+Alt+L", A_FORMAT_DOC, 0, ed, 0))
            items.append(PopupItem("Comment with Line Comment", "Ctrl+/", A_COMMENT_LINE, 0, ed, 0))
            items.append(menu_sep())
            items.append(PopupItem("Run '" + fname + "'", "F5", A_RUN, 0, not self.job_active(), 0))
            items.append(PopupItem("Build Executable", "Ctrl+B", A_BUILD, 0, not self.job_active(), 0))
            items.append(PopupItem("Emit LLVM IR", "", A_EMIT_LLVM, 0, ed and not self.job_active(), 0))
            items.append(PopupItem("Emit Assembly (ASM)", "", A_EMIT_ASM, 0, ed and not self.job_active(), 0))
            items.append(menu_sep())
            items.append(PopupItem("Git: Open Log", "", A_GIT_WIDGET, 0, True, 0))
            items.append(PopupItem("Git: Commit Changes", "", A_LEFT_TAB, LEFT_GIT, True, 0))
        else:  # Help (10)
            items.append(menu_item("Search Everywhere / Actions", "Ctrl+E", A_PALETTE_OPEN))
            items.append(menu_item("Settings / Keymap...", "Ctrl+Alt+S", A_SETTINGS))
            items.append(menu_sep())
            items.append(menu_item("moJoJo on GitHub", "", A_GITHUB))
            items.append(menu_item("About moJoJo", "F1", A_ABOUT))
        return items^

    def open_editor_context_menu(mut self, x_in: Int, y_in: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = self._menu_items(20)
        var w = 276
        var h = 12
        var c = Canvas(0, self.theme)
        for k in range(len(items)):
            if items[k].kind == 1:
                h += 9
            else:
                h += 26
                var tw = c.text_w(items[k].label, 12.5, 400) + c.text_w(items[k].shortcut, 11.5, 400)
                if tw + 60 > w:
                    w = tw + 60
        w = clamp_int(w, 220, max(220, self.w - 16))
        var x = clamp_int(x_in, 8, max(8, self.w - 8 - w))
        var y = y_in
        if y + h > self.h - 8:
            y = max(8, self.h - 8 - h)
        self.popup_items = items^
        self.popup_kind = POPUP_MENU
        self.menu_which = 20
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        self.draw_popup()
        self.dirty = True

    def open_menu(mut self, which: Int, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = self._menu_items(which)
        var w = 250
        var h = 12
        var c = Canvas(0, self.theme)
        for k in range(len(items)):
            if items[k].kind == 1:
                h += 9
            elif items[k].kind == 3:
                h += 22
            else:
                h += 26
                var tw = c.text_w(items[k].label, 12.5, 400) + c.text_w(items[k].shortcut, 11.5, 400)
                if tw + 64 > w:
                    w = tw + 64
        w = clamp_int(w, 180, max(180, self.w - 16))
        var x = clamp_int(anchor_x, 8, max(8, self.w - 8 - w))
        var y = HEADER_H + 1
        if y + h > self.h - 8:
            y = max(8, self.h - 8 - h)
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

    def open_projects_popup(mut self, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = List[PopupItem]()
        items.append(PopupItem("Open Folder...", "", A_OPEN_FOLDER, 0, True, 0))
        items.append(PopupItem("New File", "Ctrl+N", A_NEW, 0, True, 0))
        items.append(PopupItem("Welcome Screen", "", A_RETURN_WELCOME, 0, True, 0))
        var rec = recent_list(self.settings)
        if len(rec) > 0:
            items.append(menu_sep())
            for k in range(min(len(rec), 6)):
                items.append(PopupItem(file_name(rec[k]), "", A_PROJ_PICK_RECENT, k, True, 0))
        var w = 264
        var h = 12
        for k in range(len(items)):
            h += 9 if items[k].kind == 1 else 26
        var x = clamp_int(anchor_x, 8, max(8, self.w - 8 - w))
        var y = HEADER_H + 2
        self.popup_items = items^
        self.popup_kind = POPUP_PROJECTS
        self.menu_which = -1
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        self.draw_popup()
        self.dirty = True

    def open_theme_popup(mut self, anchor_x: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = List[PopupItem]()
        items.append(PopupItem("Dark Themes", "", A_NONE, -1, False, 3))
        for ti in range(theme_count()):
            var t = make_theme(ti)
            if t.is_dark:
                items.append(PopupItem(t.name, "", A_DLG_THEME_NEXT, ti, True, 2))
        items.append(menu_sep())
        items.append(PopupItem("Light Themes", "", A_NONE, -1, False, 3))
        for ti in range(theme_count()):
            var t = make_theme(ti)
            if not t.is_dark:
                items.append(PopupItem(t.name, "", A_DLG_THEME_NEXT, ti, True, 2))
        var w = 236
        var h = 14
        for k in range(len(items)):
            if items[k].kind == 1:
                h += 9
            elif items[k].kind == 3:
                h += 22
            else:
                h += 26
        var x = clamp_int(anchor_x - w // 2, 8, max(8, self.w - 8 - w))
        var y = max(HEADER_H + 4, self.h - SB_H - h - 4)
        self.popup_items = items^
        self.popup_kind = POPUP_THEME
        self.menu_which = -1
        self.popup_x = x
        self.popup_y = y
        self.popup_w = w
        self.popup_h = h
        self.popup_hot = -1
        host.popup_show(x, y, w, h)
        self.draw_popup()
        self.dirty = True

    def open_project_view_popup(mut self, anchor_x: Int, anchor_y: Int) -> None:
        if self.popup_kind > 0:
            host.popup_hide()
        var items = List[PopupItem]()
        items.append(PopupItem("Project Files", "", A_LEFT_TAB, LEFT_PROJECT, True, 2))
        items.append(PopupItem("Commit", "", A_LEFT_TAB, LEFT_GIT, True, 2))
        items.append(PopupItem("Structure Outline", "", A_LEFT_TAB, LEFT_STRUCTURE, True, 2))
        items.append(menu_sep())
        items.append(PopupItem("Open Folder...", "", A_OPEN_FOLDER, 0, True, 0))
        items.append(PopupItem("Refresh Tree", "", A_REFRESH_TREE, 0, True, 0))
        var w = 196
        var h = 12 + 5 * 26 + 9
        var x = clamp_int(anchor_x, 8, max(8, self.w - 8 - w))
        var y = clamp_int(anchor_y, HEADER_H + 4, max(HEADER_H + 4, self.h - h - 8))
        self.popup_items = items^
        self.popup_kind = POPUP_PROJECTS
        self.menu_which = -1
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
        items.append(PopupItem("Debug  (-O0 -g1, fast builds)", "", A_CONFIG_SET, 0, True, 2))
        items.append(PopupItem("Release  (-O3, optimized)", "", A_CONFIG_SET, 1, True, 2))
        var w = 264
        var h = 12 + 2 * 26
        var x = clamp_int(anchor_x, 8, max(8, self.w - 8 - w))
        var y = HEADER_H + 2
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
            elif self.popup_items[k].kind == 3:
                yy += 22
            else:
                if y >= yy and y < yy + 26:
                    return k
                yy += 26
        return -1

    def _menu_move_sel(mut self, delta: Int) -> None:
        var n = len(self.popup_items)
        if n == 0:
            return
        var i = self.popup_hot
        for _ in range(n):
            i += delta
            if i < 0:
                i = n - 1
            if i >= n:
                i = 0
            if self.popup_items[i].kind != 1 and self.popup_items[i].kind != 3 and self.popup_items[i].enabled:
                self.popup_hot = i
                self.draw_popup()
                return

    # ------------------------------------------------------------ dispatch

    def _dispatch(mut self, action: Int, arg: Int) -> None:
        if action >= A_MENU_FILE and action <= A_MENU_HELP:
            self.open_menu(action - A_MENU_FILE, arg)
            return
        if action == A_HAMBURGER or action == A_TOGGLE_MENU_BAR:
            self.menu_strip_open = not self.menu_strip_open
            self.settings.menu_bar = self.menu_strip_open
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_OPEN_PLUGINS:
            self._open_plugins_settings()
        elif action == A_SET_SEARCH:
            self.field_focus = 4
            self.draw_popup()
        elif action == A_PLUG_TAB:
            self.plugin_tab = clamp_int(arg, 0, 1)
            self.plugin_sel = 0
            self.draw_popup()
        elif action == A_PLUG_SELECT:
            self.plugin_sel = arg
            self.draw_popup()
        elif action == A_PLUG_INSTALL:
            if arg >= 0 and arg < len(self.plugins):
                var pl = self.plugins[arg].copy()
                if install_plugin(pl):
                    self.plugins[arg] = pl.copy()
                    self.status_msg = "Installed plugin: " + pl.name
                else:
                    self.status_msg = "Failed to install plugin: " + pl.name
                self.draw_popup()
                self.dirty = True
        elif action == A_PLUG_TOGGLE:
            if arg >= 0 and arg < len(self.plugins):
                var pl = self.plugins[arg].copy()
                var nxt = not pl.enabled
                if set_plugin_enabled(pl, nxt):
                    self.plugins[arg] = pl.copy()
                    self.status_msg = ("Enabled plugin: " if nxt else "Disabled plugin: ") + pl.name
                self.draw_popup()
                self.dirty = True
        elif action == A_PLUG_REMOVE:
            if arg >= 0 and arg < len(self.plugins):
                var pl = self.plugins[arg].copy()
                if uninstall_plugin(pl):
                    self.plugins = discover_plugins(self.project.root)
                    self.status_msg = "Uninstalled plugin: " + pl.name
                self.draw_popup()
                self.dirty = True
        elif action == A_PLUG_RELOAD:
            self.plugins = discover_plugins(self.project.root)
            self.status_msg = "Plugins reloaded (" + String(len(self.plugins)) + " available)"
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_PLUG_OPEN_DIR:
            var pdir = user_plugins_dir()
            _ = host.fs_mkdirs(pdir)
            host.open_url(pdir)
        elif action == A_PLUG_RUN:
            if self.popup_kind == POPUP_SETTINGS:
                self.close_popup()
            self._run_plugin_action(arg)
        elif action == A_FOLD_ALL:
            if self.has_tab():
                scintilla.fold_all(False)
                self.dirty = True
        elif action == A_UNFOLD_ALL:
            if self.has_tab():
                scintilla.fold_all(True)
                self.dirty = True
        elif action == A_RELOAD_DISK:
            if self.has_tab() and self.tabs[self.active].path.byte_length() > 0:
                var p = self.tabs[self.active].path
                if host.fs_exists(p):
                    var fresh = strip_bom(host.fs_read(p))
                    self.tabs[self.active].text = fresh
                    self.tabs[self.active].dirty = False
                    self.tabs[self.active].mtime = host.fs_mtime(p)
                    scintilla.set_text(fresh)
                    self.refresh_lex()
                    self._update_title()
                    self.status_msg = "Reloaded " + self.tabs[self.active].name
                    self.dirty = True
        elif action == A_INSTALL_MOJO:
            self._start_install_mojo()
        elif action == A_WIN_MIN:
            host.minimize()
        elif action == A_WIN_MAX:
            if host.window_is_maximized():
                host.restore()
            else:
                host.maximize()
            self.dirty = True
        elif action == A_WIN_CLOSE:
            self._request_quit()
        elif action == A_PROJECT_POPUP:
            self.open_projects_popup(arg)
        elif action == A_THEME_POPUP:
            self.open_theme_popup(arg)
        elif action == A_PROJECT_VIEW_POPUP:
            self.open_project_view_popup(arg, HEADER_H + 38)
        elif action == A_NEXT_DIAG:
            self._jump_diag(1)
        elif action == A_PREV_DIAG:
            self._jump_diag(-1)
        elif action == A_EXT_LIBS:
            self.settings_cat = 5
            self.open_settings_dialog()
        elif action == A_PROJ_PICK_RECENT:
            var rec = recent_list(self.settings)
            if arg >= 0 and arg < len(rec):
                self._open_recent(rec[arg])
        elif action == A_GIT_WIDGET:
            self.panel_open = True
            self.bottom_tab = BOT_GIT
            self.settings.panel_open = True
            self.settings.bottom_tab = BOT_GIT
            self._refresh_git_now()
            self.dirty = True
        elif action == A_PALETTE_OPEN:
            self._open_palette()
        elif action == A_PALETTE_PICK:
            self._palette_pick(arg)
        elif action == A_RETURN_WELCOME:
            self._show_welcome()
        elif action == A_RUN:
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
        elif action == A_LEFT_TAB:
            if self.sidebar_open and self.left_tab == arg:
                self.sidebar_open = False
            else:
                self.sidebar_open = True
                self.left_tab = arg
                if arg == LEFT_STRUCTURE:
                    self._refresh_outline()
                elif arg == LEFT_GIT:
                    self._refresh_git_now()
            self.settings.sidebar_open = self.sidebar_open
            save_settings(self.settings)
            self.dirty = True
        elif action == A_STRUCT_PICK:
            if arg >= 0 and arg < len(self.outline):
                host.sci_goto_line(self.outline[arg].line)
                host.sci_focus()
                self._poll_caret()
                self.dirty = True
        elif action == A_BREADCRUMB:
            if arg >= 0 and arg < len(self.outline):
                host.sci_goto_line(self.outline[arg].line)
                host.sci_focus()
                self._poll_caret()
                self.dirty = True
        elif action == A_ACT_SETTINGS:
            self.open_settings_dialog()
        elif action == A_OPEN_FOLDER:
            self.open_folder_dialog()
        elif action == A_REFRESH_TREE:
            self.project.refresh()
            self._reindex()
            self.status_msg = "Project refreshed"
            self.dirty = True
        elif action == A_TAB:
            self.activate(arg)
        elif action == A_TAB_CLOSE:
            self.close_tab(arg)
        elif action == A_TAB_SCROLL_L:
            self.tab_scroll = max(0, self.tab_scroll - 1)
            self.dirty = True
        elif action == A_TAB_SCROLL_R:
            self.tab_scroll = min(max(0, len(self.tabs) - 1), self.tab_scroll + 1)
            self.dirty = True
        elif action == A_TREE:
            if arg >= 0 and arg < len(self.project.rows):
                var row = self.project.rows[arg].copy()
                if row.is_dir:
                    _ = self.project.toggle(row.path, True)
                    self.dirty = True
                else:
                    self.open_path(row.path)
        elif action == A_PANEL_TAB:
            if self.panel_open and self.bottom_tab == arg:
                self.panel_open = False
            else:
                self.panel_open = True
                self.bottom_tab = clamp_int(arg, 0, 5)
                if self.bottom_tab == BOT_GIT:
                    self._refresh_git_now()
                elif self.bottom_tab == BOT_TERMINAL and not self.term_on:
                    self._term_start()
            self.settings.panel_open = self.panel_open
            self.settings.bottom_tab = self.bottom_tab
            save_settings(self.settings)
            self.dirty = True
        elif action == A_PANEL_CLOSE:
            self.panel_open = False
            self.settings.panel_open = False
            save_settings(self.settings)
            self.dirty = True
        elif action == A_STATUS_PROBLEMS:
            self.panel_open = True
            self.bottom_tab = BOT_PROBLEMS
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
        elif action == A_OUTPUT_CLEAR:
            self.job.output = ""
            self.output_scroll = 0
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
                host.sci_target(0)
                scintilla.undo()
                self.refresh_lex()
                self._update_title()
                host.sci_focus()
                self.dirty = True
        elif action == A_REDO:
            if self.has_tab():
                host.sci_target(0)
                scintilla.redo()
                self.refresh_lex()
                self._update_title()
                host.sci_focus()
                self.dirty = True
        elif action == A_CUT:
            if self.has_tab():
                host.sci_target(0)
                scintilla.cut()
                self.refresh_lex()
                self._update_title()
                host.sci_focus()
                self.dirty = True
        elif action == A_COPY:
            if self.has_tab():
                host.sci_target(0)
                scintilla.copy()
                host.sci_focus()
                self.dirty = True
        elif action == A_PASTE:
            if self.has_tab():
                host.sci_target(0)
                scintilla.paste()
                self.refresh_lex()
                self._update_title()
                host.sci_focus()
                self.dirty = True
        elif action == A_SELECT_ALL:
            if self.has_tab():
                scintilla.select_all()
                host.sci_focus()
                self.dirty = True
        elif action == A_COMMENT_LINE:
            self._toggle_line_comment()
        elif action == A_DUP_LINE:
            self._duplicate_line()
        elif action == A_DEL_LINE:
            self._delete_line()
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
        elif action == A_TOGGLE_BREADCRUMB:
            self.settings.breadcrumbs = not self.settings.breadcrumbs
            save_settings(self.settings)
            self.dirty = True
        elif action == A_TOGGLE_THEME:
            # FIXED: safe toggle between Islands Dark (0) and Islands Light (1)
            self.settings.theme = THEME_ISLANDS_LIGHT if self.theme.is_dark else THEME_ISLANDS_DARK
            self._apply_theme()
            save_settings(self.settings)
            self.status_msg = "Theme: " + self.theme.name
            self.dirty = True
        elif action == A_FONT_UP:
            self._change_font(1)
        elif action == A_FONT_DOWN:
            self._change_font(-1)
        elif action == A_FONT_RESET:
            self._change_font(13 - self.settings.font_size)
        elif action == A_ABOUT:
            self.open_about()
        elif action == A_GITHUB:
            host.open_url("https://github.com/ZHEEZL/moJoJo")
        elif action == A_SETTINGS:
            self.open_settings_dialog()
        elif action == A_DLG_CLOSE or action == A_DLG_CANCEL:
            self.close_popup()
        elif action == A_DLG_OK:
            self._apply_fields()
            self.close_popup()
        elif action == A_SET_CAT:
            self.settings_cat = clamp_int(arg, 0, 7)
            self.field_focus = 0
            if self.settings_cat == 4:
                self.plugins = discover_plugins(self.project.root)
            self.draw_popup()
        elif action == A_DLG_THEME_NEXT:
            if arg >= 0 and arg < theme_count():
                self.settings.theme = arg
                self._apply_theme()
                save_settings(self.settings)
                self.status_msg = "Theme: " + theme_name(arg)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_ACCENT_PRESET:
            var hx = _accent_preset_hex(arg)
            self.edit_accent = "" if arg == 0 else hx
            self.settings.accent = "" if arg == 0 else hx
            self._apply_theme()
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_DLG_ACCENT_FIELD:
            self.field_focus = 3
            self.draw_popup()
        elif action == A_DLG_ACCENT_APPLY:
            var acc = str_strip(self.edit_accent)
            if acc.byte_length() == 0 or parse_hex_color(acc) != 0:
                self.settings.accent = acc
                self._apply_theme()
                save_settings(self.settings)
                self.status_msg = "Accent updated"
            else:
                self.status_msg = "Accent must be RRGGBB hex"
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_ACCENT_RESET:
            self.edit_accent = ""
            self.settings.accent = ""
            self._apply_theme()
            save_settings(self.settings)
            self.status_msg = "Accent reset"
            self.dirty = True
            self.draw_popup()
        elif action == A_DLG_FONT_MINUS:
            self._change_font(-1)
        elif action == A_DLG_FONT_PLUS:
            self._change_font(1)
        elif action == A_DLG_FONT_RESET:
            self.edit_font = "JetBrains Mono"
            self.settings.editor_font = "JetBrains Mono"
            self.reconfigure_editor()
            save_settings(self.settings)
            self.draw_popup()
        elif action == A_DLG_SHELL:
            self.settings.shell = 1 if arg != 0 else 0
            save_settings(self.settings)
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_DLG_BROWSE_SDK:
            host.popup_hide()
            var init_dir = self.project.root if self.edit_sdk.byte_length() == 0 else dir_name(self.edit_sdk)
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
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif action == A_DLG_CONFIG_RELEASE:
            self.settings.config = 1
            save_settings(self.settings)
            self.dirty = True
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
        elif action == A_DLG_APPLY:
            self._apply_fields()
            self.status_msg = "Settings saved"
            self.draw_popup()
        elif action == A_DLG_FIELD_SDK:
            self.field_focus = 1
            self.draw_popup()
        elif action == A_DLG_FIELD_FONT:
            self.field_focus = 2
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
            self._find_incremental()
        elif action == A_REPLACE_ONE:
            self._replace_one()
        elif action == A_REPLACE_ALL:
            self._replace_all()
        elif action == A_FIND_REGEX:
            self.find_regex = not self.find_regex
            self._find_incremental()
        elif action == A_GOTO_OPEN:
            self._open_goto()
        elif action == A_GOTO_FIELD:
            self.goto_msg = ""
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
            self.settings.minimap = self.minimap_on
            save_settings(self.settings)
            self.status_msg = "Minimap: on" if self.minimap_on else "Minimap: off"
            if self.popup_kind == POPUP_SETTINGS:
                self.draw_popup()
            self.dirty = True
        elif action == A_START_RECENT:
            var rec = recent_list(self.settings)
            if arg >= 0 and arg < len(rec):
                self._open_recent(rec[arg])
        elif action == A_WEL_RECENT_DEL:
            self._remove_recent(arg)
        elif action == A_WEL_TAB:
            self.welcome_tab = clamp_int(arg, 0, 3)
            self.welcome_filter_focus = False
            self._draw_welcome()
        elif action == A_WEL_FILTER:
            self.welcome_filter_focus = True
            self._draw_welcome()
        elif action == A_START_TEMPLATE:
            self._create_project(arg)
        elif action == A_START_CLONE:
            self._open_clone()
        elif action == A_START_SDK:
            self._open_sdk_setup()
        elif action == A_CLONE_FIELD:
            self.draw_popup()
        elif action == A_CLONE_APPLY:
            self._apply_clone()
        elif action == A_CLONE_CLOSE:
            self.close_popup()
        elif action == A_SEARCH_FIELD:
            # FIXED: open bottom panel & switch to Search tab!
            self.panel_open = True
            self.bottom_tab = BOT_SEARCH
            self.settings.panel_open = True
            self.settings.bottom_tab = BOT_SEARCH
            self.search_focus = True
            self.term_focus = False
            self.git_msg_focus = False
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
        elif action == A_SEARCH_HIT:
            if arg >= 0 and arg < len(self.search_matches):
                var m = self.search_matches[arg].copy()
                self.open_path(m.path)
                host.sci_goto(max(0, m.line - 1), max(0, m.col - 1))
                host.sci_focus()
                self.search_focus = False
                self.status_msg = file_name(m.path) + ":" + String(m.line)
                self.dirty = True
        elif action == A_TERM_START:
            self._term_start()
        elif action == A_TERM_FIELD:
            self.term_focus = True
            self.search_focus = False
            self.git_msg_focus = False
            host.focus_main()
            self.dirty = True
        elif action == A_TERM_CLEAR:
            self.term_out = ""
            self.term_raw = ""
            self.term_scroll = 0
            self.term_stick = True
            self.dirty = True
        elif action == A_TERM_RESTART:
            host.term_stop()
            self.term_on = False
            self._term_start()
        elif action == A_TERM_SHELL:
            self.settings.shell = 0 if self.settings.shell == 1 else 1
            save_settings(self.settings)
            if self.term_on:
                host.term_stop()
                self.term_on = False
            self._term_start()
        elif action == A_GIT_REFRESH:
            self._refresh_git_now()
            self.status_msg = "Git refreshed"
            self.dirty = True
        elif action == A_GIT_FILE:
            if arg >= 0 and arg < len(self.git.files):
                self.git_sel = arg
                self.git_diff_scroll = 0
                self.git_diff_text = git_diff(self.project.root, self.git.files[arg].path)
                var base_dir = self.git.repo_root if self.git.repo_root.byte_length() > 0 else self.project.root
                var fp = join(base_dir, self.git.files[arg].path)
                if host.fs_exists(fp):
                    self.open_path(fp)
                self.dirty = True
        elif action == A_GIT_CHECK:
            if arg >= 0 and arg < len(self.git.files):
                self.git.files[arg].checked = not self.git.files[arg].checked
                self.dirty = True
        elif action == A_GIT_CHECK_ALL:
            var all_on = True
            for k in range(len(self.git.files)):
                if not self.git.files[k].checked:
                    all_on = False
                    break
            for k in range(len(self.git.files)):
                self.git.files[k].checked = not all_on
            self.dirty = True
        elif action == A_GIT_AMEND:
            self.git_amend = not self.git_amend
            self.dirty = True
        elif action == A_GIT_STAGE_ALL:
            var r = git_stage_all(self.project.root)
            self.status_msg = r[1]
            self._refresh_git_now()
            self.dirty = True
        elif action == A_GIT_ROLLBACK:
            if self.git_sel >= 0 and self.git_sel < len(self.git.files):
                var rp = self.git.files[self.git_sel].path
                var okc = host.confirm("Rollback Changes", "Discard local changes to:\n" + rp + "?")
                if okc == 1:
                    var r = git_rollback_file(self.project.root, rp)
                    self.status_msg = r[1]
                    self._refresh_git_now()
                    self.dirty = True
            else:
                self.status_msg = "Select a modified file first"
                self.dirty = True
        elif action == A_GIT_COMMIT:
            var r = git_commit_checked(self.project.root, self.git.files, self.git_msg_text, self.git_amend)
            self.status_msg = r[1]
            if r[0]:
                self.git_msg_text = ""
                self.git_msg_focus = False
                self.git_amend = False
            self._refresh_git_now()
            self.dirty = True
        elif action == A_GIT_COMMIT_PUSH:
            var r = git_commit_checked(self.project.root, self.git.files, self.git_msg_text, self.git_amend)
            self.status_msg = r[1]
            if r[0]:
                self.git_msg_text = ""
                self.git_msg_focus = False
                self.git_amend = False
                self._refresh_git_now()
                self._start_git_op("Git Push", "push")
            else:
                self._refresh_git_now()
            self.dirty = True
        elif action == A_GIT_PUSH:
            self._start_git_op("Git Push", "push")
        elif action == A_GIT_PULL:
            self._start_git_op("Git Pull", "pull")
        elif action == A_GIT_MSG_FIELD:
            self.git_msg_focus = True
            self.git_log_filter_focus = False
            self.search_focus = False
            self.term_focus = False
            host.focus_main()
            self.dirty = True
        elif action == A_GIT_LOG_FILTER:
            self.git_log_filter_focus = True
            self.git_msg_focus = False
            self.search_focus = False
            self.term_focus = False
            host.focus_main()
            self.dirty = True
        elif action == A_GIT_LOG_SELECT:
            if arg >= 0 and arg < len(self.git.commits):
                self.git_log_sel = arg
                self.git_commit_files_scroll = 0
                self.git_commit_changed = git_commit_files(self.project.root, self.git.commits[arg].hash)
                self.dirty = True
        elif action == A_GIT_COMMIT_FILE:
            if arg >= 0 and arg < len(self.git_commit_changed):
                var base_dir = self.git.repo_root if self.git.repo_root.byte_length() > 0 else self.project.root
                var fp = join(base_dir, self.git_commit_changed[arg].path)
                if host.fs_exists(fp):
                    self.open_path(fp)
        elif action == A_GIT_POPUP_OPEN:
            self._open_git_branches_popup(arg, 0)
        elif action == A_GIT_POPUP_SEARCH:
            self.dirty = True
        elif action == A_GIT_POPUP_NEW_BRANCH:
            self.git_popup_mode = 1
            self.git_popup_input = ""
            self.git_popup_msg = ""
            self.draw_popup()
        elif action == A_GIT_POPUP_CHECKOUT_REF:
            self.git_popup_mode = 2
            self.git_popup_input = ""
            self.git_popup_msg = ""
            self.draw_popup()
        elif action == A_GIT_POPUP_BACK:
            self.git_popup_mode = 0
            self.git_popup_msg = ""
            self.draw_popup()
        elif action == A_GIT_POPUP_SUBMIT:
            self._git_popup_submit()
        elif action == A_GIT_POPUP_LOCAL_TOGGLE:
            self.git_popup_local_open = not self.git_popup_local_open
            self.draw_popup()
        elif action == A_GIT_POPUP_REMOTE_TOGGLE:
            self.git_popup_remote_open = not self.git_popup_remote_open
            self.draw_popup()
        elif action == A_GIT_CHECKOUT_LOCAL:
            if arg >= 0 and arg < len(self.git.local_branches):
                var bn = self.git.local_branches[arg]
                var r = git_checkout_branch(self.project.root, bn)
                self.status_msg = r[1]
                self.close_popup()
                self._refresh_git_now()
                self.project.refresh()
                self._reload_clean_tabs_after_git()
                self.dirty = True
        elif action == A_GIT_CHECKOUT_REMOTE:
            if arg >= 0 and arg < len(self.git.remote_branches):
                var rbn = self.git.remote_branches[arg]
                var r = git_checkout_remote(self.project.root, rbn)
                self.status_msg = r[1]
                self.close_popup()
                self._refresh_git_now()
                self.project.refresh()
                self._reload_clean_tabs_after_git()
                self.dirty = True
        elif action == A_GIT_FETCH:
            self.close_popup()
            self._start_git_op("Git Fetch", "fetch --all --prune")
        elif action == A_GIT_OPEN_COMMIT:
            self.close_popup()
            self.sidebar_open = True
            self.left_tab = LEFT_GIT
            self.settings.sidebar_open = True
            self.git_msg_focus = True
            self._refresh_git_now()
            host.focus_main()
            self.dirty = True
        elif action == A_GIT_BRANCH_PICK:
            if arg < 0:
                self.git_branch_filter = ""
            elif arg < len(self.git.local_branches):
                self.git_branch_filter = self.git.local_branches[arg]
            else:
                var ri = arg - len(self.git.local_branches)
                if ri >= 0 and ri < len(self.git.remote_branches):
                    self.git_branch_filter = self.git.remote_branches[ri]
            self.git_log_sel = -1
            self.git_log_scroll = 0
            self._refresh_git_now()
            self.dirty = True
        elif action == A_GIT_LOCAL_TOGGLE:
            self.git_local_open = not self.git_local_open
            self.dirty = True
        elif action == A_GIT_REMOTE_TOGGLE:
            self.git_remote_open = not self.git_remote_open
            self.dirty = True
        elif action == A_EMIT_LLVM:
            self._start_emit(False)
        elif action == A_EMIT_ASM:
            self._start_emit(True)
        elif action == A_EMIT_REFRESH:
            self._start_emit(self.emit_is_asm)
        elif action == A_EMIT_OPEN:
            if self.emit_path.byte_length() > 0 and host.fs_exists(self.emit_path):
                var ep = self.emit_path.copy()
                self.open_path(ep)
        elif action == A_COMPLETE_OPEN:
            self._complete_open()
        elif action == A_COMPLETE_PICK:
            self._complete_pick(arg)
        elif action == A_GOTO_DEF:
            self.close_popup()
            self._goto_definition()
        elif action == A_HOVER_DOC:
            self._hover_doc()
        elif action == A_MOVE_UP:
            self._move_line(-1)
        elif action == A_MOVE_DOWN:
            self._move_line(1)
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

    def _run_search(mut self) -> None:
        var q = str_strip(self.search_text)
        if q.byte_length() == 0:
            self.search_matches = List[Match]()
            self.search_msg = ""
            self.dirty = True
            return
        if self.project.root.byte_length() == 0:
            self.search_matches = List[Match]()
            self.search_msg = "Open a folder to search"
            self.dirty = True
            return
        self.search_matches = search_project(self.project.root, q, self.search_case)
        self.search_scroll = 0
        self.search_msg = (
            "No matches for \"" + q + "\""
            if len(self.search_matches) == 0
            else String(len(self.search_matches)) + " match(es) in " + self.project.name()
        )
        self.dirty = True

    def _toggle_eol(mut self) -> None:
        if not self.has_tab():
            return
        var nxt = 2 if self.tabs[self.active].eol == 0 else 0
        _ = host.sci_send(2029, nxt, 0)
        _ = host.sci_send(2031, nxt, 0)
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
        self.popup_w = 340
        self.popup_h = 138
        self.popup_x = max(0, (self.w - self.popup_w) // 2)
        self.popup_y = max(0, (self.h - self.popup_h) // 2)
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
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
            self.goto_msg = "Enter a valid line number"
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
                "You have unsaved changes.\n\nYes = save all and exit\nNo = discard and exit\nCancel = keep working",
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
        if self.term_on:
            host.term_stop()
            self.term_on = False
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
        elif a == A_VSCROLL_THUMB or a == A_HSCROLL_THUMB or a == A_VSCROLL_TRACK or a == A_HSCROLL_TRACK:
            host.set_cursor(host.CURSOR_ARROW)
        else:
            host.set_cursor(host.CURSOR_HAND)

    def _check_external_changes(mut self) -> None:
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
        if self.tabs[idx].dirty:
            self.status_msg = self.tabs[idx].name + " changed on disk (unsaved edits kept — Ctrl+S to resolve)"
            self.dirty = True
            return
        self.tabs[idx].mtime = mt
        if host.fs_is_binary(path) != 0:
            self.status_msg = "Skipped reload of " + self.tabs[idx].name + " (binary or UTF-16)"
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
        var shift = (self.mx - self.tab_drag_x) // max(1, self.tab_drag_tw)
        if shift == 0:
            return
        var target = clamp_int(self.tab_drag_idx + shift, 0, nt - 1)
        if target == self.tab_drag_idx:
            return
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
            var nw = clamp_int(self.drag_val + (self.mx - self.drag_x), 170, max(190, self.w - STRIPE_W - RIGHT_STRIPE_W - 360))
            if nw != self.sidebar_w:
                self.sidebar_w = nw
                self.dirty = True
        elif self.drag == 2:
            var body = self.h - SB_H - HEADER_H - ISLAND_GAP * 2
            var maxh = max(90, body - 160)
            var nh = clamp_int(self.drag_val - (self.my - self.drag_y), 90, maxh)
            if nh != self.panel_h:
                self.panel_h = nh
                self.dirty = True
        elif self.drag == 3:
            # Custom vertical scrollbar thumb drag
            var avail = max(1, self.vtrack_h - self.vthumb_h)
            var max_first = max(0, self.vscroll_total - 1)
            var dy = self.my - self.drag_y
            var nl = clamp_int(self.drag_val + (dy * max_first) // avail, 0, max_first)
            host.sci_target(0)
            host.sci_set_scroll(nl, -1)
            self.vscroll_first = nl
            self.dirty = True
        elif self.drag == 4:
            # Custom horizontal scrollbar thumb drag
            var avail = max(1, self.htrack_w - self.hthumb_w)
            var max_off = max(0, self.hscroll_width - self.hscroll_vw)
            var dx = self.mx - self.drag_x
            var nx = clamp_int(self.drag_val + (dx * max_off) // avail, 0, max_off)
            host.sci_target(0)
            host.sci_set_scroll(-1, nx)
            self.hscroll_xoff = nx
            self.dirty = True

    def _on_wheel(mut self, x: Int, y: Int, delta: Int) -> None:
        var step = -3 if delta > 0 else 3
        var body_top = HEADER_H
        var body_bottom = self.h - SB_H
        var ed_x = STRIPE_W + (self.sidebar_w if (self.sidebar_open and self.w >= 760) else 0)
        # Left tool window scroll
        if self.sidebar_open and x >= STRIPE_W and x < ed_x and y >= body_top and y < body_bottom:
            if self.left_tab == LEFT_PROJECT:
                self.tree_scroll = max(0, self.tree_scroll + step)
            elif self.left_tab == LEFT_GIT:
                self.git_scroll = max(0, self.git_scroll + step)
            else:
                self.struct_scroll = max(0, self.struct_scroll + step)
            self.dirty = True
            return
        # Bottom tool window scroll
        var panel_y = body_bottom - self.panel_h_cur
        if self.panel_open and x >= STRIPE_W and y >= panel_y and y < body_bottom:
            if self.bottom_tab == BOT_PROBLEMS:
                self.diag_scroll = max(0, self.diag_scroll + step)
            elif self.bottom_tab == BOT_RUN:
                self.output_stick = False
                self.output_scroll = max(0, self.output_scroll + step)
            elif self.bottom_tab == BOT_TERMINAL:
                self.term_stick = False
                self.term_scroll = max(0, self.term_scroll + step)
            elif self.bottom_tab == BOT_SEARCH:
                self.search_scroll = max(0, self.search_scroll + step)
            elif self.bottom_tab == BOT_GIT:
                var ws_w = max(200, self.w - STRIPE_W - RIGHT_STRIPE_W)
                if x > STRIPE_W + ws_w - 280:
                    self.git_commit_files_scroll = max(0, self.git_commit_files_scroll + step)
                else:
                    self.git_log_scroll = max(0, self.git_log_scroll + step)
            elif self.bottom_tab == BOT_EMIT:
                self.emit_scroll = max(0, self.emit_scroll + step)
            self.dirty = True

    def _main_mouse_down(mut self, x: Int, y: Int, btn: Int) -> None:
        self.mx = x
        self.my = y
        if self.popup_kind == POPUP_COMPLETE or self.popup_kind == POPUP_HOVER or self.popup_kind == POPUP_SIG:
            self.close_popup()
        if btn == 1:
            if self.has_tab() and x >= self.sci_x and x < self.sci_x + self.sci_w + VSCROLL_W and y >= self.sci_y and y < self.sci_y + self.sci_h:
                self.open_editor_context_menu(x, y)
            return
        if btn != 0:
            return
        var idx = find_hit(self.hits, x, y)
        if idx < 0:
            if self.find_focus != 0 or self.search_focus or self.term_focus or self.git_msg_focus or self.git_log_filter_focus:
                self.find_focus = 0
                self.search_focus = False
                self.term_focus = False
                self.git_msg_focus = False
                self.git_log_filter_focus = False
                self.dirty = True
            return
        var h = self.hits[idx].copy()
        if h.action != A_SEARCH_FIELD and h.action != A_SEARCH_CASE and h.action != A_SEARCH_RUN and h.action != A_SEARCH_CLEAR and h.action != A_SEARCH_HIT:
            self.search_focus = False
        if h.action != A_TERM_FIELD and h.action != A_TERM_CLEAR and h.action != A_TERM_RESTART:
            self.term_focus = False
        if h.action != A_GIT_MSG_FIELD and h.action != A_GIT_COMMIT and h.action != A_GIT_COMMIT_PUSH and h.action != A_GIT_AMEND and h.action != A_GIT_STAGE_ALL:
            self.git_msg_focus = False
        if h.action != A_GIT_LOG_FILTER:
            self.git_log_filter_focus = False
        if h.action != A_FIND_FIELD and h.action != A_REPL_FIELD and h.action != A_FIND_CASE and h.action != A_FIND_REGEX and h.action != A_FIND_NEXT and h.action != A_FIND_PREV and h.action != A_FIND_CLOSE and h.action != A_REPLACE_ONE and h.action != A_REPLACE_ALL:
            self.find_focus = 0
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
        if h.action == A_VSCROLL_THUMB:
            self.drag = 3
            self.drag_y = y
            self.drag_val = self.vscroll_first
            return
        if h.action == A_VSCROLL_TRACK:
            var frac = Float32(clamp_int(y - self.vtrack_y, 0, max(1, self.vtrack_h))) / Float32(max(1, self.vtrack_h))
            var nl = Int(frac * Float32(max(0, self.vscroll_total - 1)))
            host.sci_target(0)
            host.sci_set_scroll(nl, -1)
            self.vscroll_first = nl
            self.dirty = True
            return
        if h.action == A_HSCROLL_THUMB:
            self.drag = 4
            self.drag_x = x
            self.drag_val = self.hscroll_xoff
            return
        if h.action == A_HSCROLL_TRACK:
            var frac = Float32(clamp_int(x - self.htrack_x, 0, max(1, self.htrack_w))) / Float32(max(1, self.htrack_w))
            var nx = Int(frac * Float32(max(0, self.hscroll_width - self.hscroll_vw)))
            host.sci_target(0)
            host.sci_set_scroll(-1, nx)
            self.hscroll_xoff = nx
            self.dirty = True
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
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS or self.popup_kind == POPUP_THEME:
            if self.popup_kind == POPUP_MENU and self.menu_strip_open and y < 0:
                var main_x = self.popup_x + x
                var main_y = self.popup_y + y
                var hi = find_hit(self.hits, main_x, main_y)
                if hi >= 0:
                    var act = self.hits[hi].action
                    if act >= A_MENU_FILE and act <= A_MENU_HELP:
                        var mw = act - A_MENU_FILE
                        if mw != self.menu_which:
                            self.open_menu(mw, self.hits[hi].arg)
                            return
            var idx = self._menu_item_at(y)
            if idx >= 0 and (self.popup_items[idx].kind == 1 or self.popup_items[idx].kind == 3 or not self.popup_items[idx].enabled):
                idx = -1
            if idx != self.popup_hot:
                self.popup_hot = idx
                self.draw_popup()
        elif self.popup_kind == POPUP_COMPLETE or self.popup_kind == POPUP_PALETTE:
            var idx = find_hit(self.popup_hits, x, y)
            if idx >= 0:
                var h = self.popup_hits[idx].copy()
                if (h.action == A_COMPLETE_PICK or h.action == A_PALETTE_PICK) and h.arg != self.popup_hot:
                    self.popup_hot = h.arg
                    self.draw_popup()
        elif self.popup_kind == POPUP_HOVER or self.popup_kind == POPUP_SIG:
            return
        elif self.popup_kind >= POPUP_SETTINGS:
            var idx = find_hit(self.popup_hits, x, y)
            if idx != self.popup_hot:
                self.popup_hot = idx
                self.draw_popup()

    def _popup_mouse_down(mut self, x: Int, y: Int, btn: Int) -> None:
        if btn != 0 or self.popup_kind == 0:
            return
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS or self.popup_kind == POPUP_THEME:
            if x < 0 or y < 0 or x >= self.popup_w or y >= self.popup_h:
                self.close_popup()
                return
            var idx = self._menu_item_at(y)
            if idx >= 0 and self.popup_items[idx].enabled and self.popup_items[idx].kind != 1 and self.popup_items[idx].kind != 3:
                var act = self.popup_items[idx].action
                var arg = self.popup_items[idx].arg
                if self.popup_kind == POPUP_MENU and self.menu_which < 20 and self.menu_strip_open:
                    self.menu_strip_open = False
                self.close_popup()
                self._dispatch(act, arg)
            return
        if x < 0 or y < 0 or x >= self.popup_w or y >= self.popup_h:
            self.close_popup()
            return
        var idx = find_hit(self.popup_hits, x, y)
        if idx >= 0:
            var h = self.popup_hits[idx].copy()
            if h.action != A_NONE:
                self._dispatch(h.action, h.arg)

    def _dialog_key(mut self, vk: Int, mods: Int) -> None:
        if self.popup_kind == POPUP_GIT_BRANCHES:
            if vk == host.VK_ESCAPE:
                if self.git_popup_mode != 0:
                    self.git_popup_mode = 0
                    self.git_popup_msg = ""
                    self.draw_popup()
                else:
                    self.close_popup()
            elif vk == host.VK_RETURN:
                if self.git_popup_mode != 0:
                    self._git_popup_submit()
                else:
                    # Pick first matching branch or action on Enter if query is non-empty
                    var q = str_strip(self.git_popup_query).lower()
                    if q.byte_length() > 0:
                        for i in range(len(self.git.local_branches)):
                            if str_find(self.git.local_branches[i].lower(), q) >= 0:
                                self._dispatch(A_GIT_CHECKOUT_LOCAL, i)
                                return
                        for i in range(len(self.git.remote_branches)):
                            if str_find(self.git.remote_branches[i].lower(), q) >= 0:
                                self._dispatch(A_GIT_CHECKOUT_REMOTE, i)
                                return
            elif vk == host.VK_BACK:
                if self.git_popup_mode != 0:
                    self.git_popup_input = utf8_pop(self.git_popup_input)
                    self.git_popup_msg = ""
                else:
                    self.git_popup_query = utf8_pop(self.git_popup_query)
                    self.git_popup_scroll = 0
                self.draw_popup()
            return
        if self.popup_kind == POPUP_ABOUT:
            if vk == host.VK_ESCAPE or vk == host.VK_RETURN or vk == host.VK_SPACE:
                self.close_popup()
            return
        if self.popup_kind == POPUP_PALETTE:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_UP:
                if len(self.palette_items) > 0:
                    self.popup_hot = (self.popup_hot - 1 + len(self.palette_items)) % len(self.palette_items)
                    self.draw_popup()
            elif vk == host.VK_DOWN:
                if len(self.palette_items) > 0:
                    self.popup_hot = (self.popup_hot + 1) % len(self.palette_items)
                    self.draw_popup()
            elif vk == host.VK_RETURN:
                self._palette_pick(self.popup_hot)
            elif vk == host.VK_BACK:
                self.palette_query = utf8_pop(self.palette_query)
                self._palette_refresh()
            return
        if self.popup_kind == POPUP_GOTO:
            if vk == host.VK_ESCAPE:
                self.close_popup()
            elif vk == host.VK_RETURN:
                self._apply_goto()
            elif vk == host.VK_BACK:
                self.goto_text = utf8_pop(self.goto_text)
                self.goto_msg = ""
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
                self.draw_popup()
            return
        if vk == host.VK_ESCAPE:
            self.close_popup()
        elif vk == host.VK_RETURN:
            self._apply_fields()
            self.close_popup()
        elif vk == host.VK_TAB:
            var step = 4 if (mods & host.MOD_SHIFT) != 0 else 1
            self.field_focus = (self.field_focus + step) % 5
            self.draw_popup()
        elif vk == host.VK_BACK:
            if self.field_focus == 1:
                self.edit_sdk = utf8_pop(self.edit_sdk)
                self.draw_popup()
            elif self.field_focus == 2:
                self.edit_font = utf8_pop(self.edit_font)
                self.draw_popup()
            elif self.field_focus == 3:
                self.edit_accent = utf8_pop(self.edit_accent)
                self.draw_popup()
            elif self.field_focus == 4:
                self.settings_search = utf8_pop(self.settings_search)
                self.draw_popup()

    def _on_char(mut self, cp: Int) -> None:
        if self.welcome_on and self.popup_kind == 0 and self.welcome_filter_focus:
            if cp >= 32 and cp != 127:
                self.welcome_filter = utf8_append(self.welcome_filter, cp)
                self._draw_welcome()
            return
        if self.popup_kind == POPUP_GIT_BRANCHES:
            if cp >= 32 and cp != 127:
                if self.git_popup_mode != 0:
                    self.git_popup_input = utf8_append(self.git_popup_input, cp)
                    self.git_popup_msg = ""
                else:
                    self.git_popup_query = utf8_append(self.git_popup_query, cp)
                    self.git_popup_scroll = 0
                self.draw_popup()
            return
        if self.popup_kind == POPUP_PALETTE:
            if cp >= 32 and cp != 127:
                self.palette_query = utf8_append(self.palette_query, cp)
                self._palette_refresh()
            return
        if self.popup_kind == 0 and self.term_focus and self.bottom_tab == BOT_TERMINAL:
            if cp >= 32 and cp != 127:
                self.term_input = utf8_append(self.term_input, cp)
                self.dirty = True
            return
        if self.popup_kind == 0 and self.git_msg_focus and (self.left_tab == LEFT_GIT or self.bottom_tab == BOT_GIT):
            if cp >= 32 and cp != 127:
                self.git_msg_text = utf8_append(self.git_msg_text, cp)
                self.dirty = True
            return
        if self.popup_kind == 0 and self.git_log_filter_focus and self.bottom_tab == BOT_GIT:
            if cp >= 32 and cp != 127:
                self.git_log_filter = utf8_append(self.git_log_filter, cp)
                self.git_log_scroll = 0
                self.dirty = True
            return
        if self.popup_kind == 0 and self.search_focus and self.bottom_tab == BOT_SEARCH:
            if cp >= 32 and cp != 127:
                self.search_text = utf8_append(self.search_text, cp)
                self.search_msg = ""
                self.dirty = True
            return
        if self.popup_kind == POPUP_CLONE:
            if cp >= 32 and cp != 127:
                self.clone_text = utf8_append(self.clone_text, cp)
                self.clone_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_GOTO:
            if cp >= 48 and cp <= 57:
                self.goto_text = utf8_append(self.goto_text, cp)
                self.goto_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_RENAME:
            if cp >= 32 and cp != 127:
                self.rename_text = utf8_append(self.rename_text, cp)
                self.rename_msg = ""
                self.draw_popup()
            return
        if self.popup_kind == POPUP_SETTINGS and self.field_focus != 0:
            if cp >= 32 and cp != 127:
                if self.field_focus == 1:
                    self.edit_sdk = utf8_append(self.edit_sdk, cp)
                elif self.field_focus == 2:
                    self.edit_font = utf8_append(self.edit_font, cp)
                elif self.field_focus == 3:
                    self.edit_accent = utf8_append(self.edit_accent, cp)
                elif self.field_focus == 4:
                    self.settings_search = utf8_append(self.settings_search, cp)
                self.draw_popup()
        elif self.popup_kind == 0 and self.find_open and self.find_focus != 0:
            if cp >= 32 and cp != 127:
                if self.find_focus == 1:
                    self.find_text = utf8_append(self.find_text, cp)
                    self._find_incremental()
                else:
                    self.repl_text = utf8_append(self.repl_text, cp)
                    self.find_msg = ""
                    self.dirty = True

    def _find_key(mut self, vk: Int, mods: Int) -> Bool:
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
                self._find_incremental()
            elif self.find_focus == 2:
                self.repl_text = utf8_pop(self.repl_text)
                self.find_msg = ""
                self.dirty = True
            return True
        if vk == host.VK_TAB:
            if self.find_replace:
                self.find_focus = 2 if self.find_focus == 1 else 1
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
            self.close_popup()
            if vk == host.VK_ESCAPE:
                return
        if self.popup_kind >= POPUP_SETTINGS:
            self._dialog_key(vk, mods)
            return
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS:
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
        var alt = (mods & host.MOD_ALT) != 0
        if self.welcome_on and self.welcome_filter_focus:
            if vk == host.VK_ESCAPE:
                self.welcome_filter = ""
                self.welcome_filter_focus = False
                self._draw_welcome()
                return
            if vk == host.VK_BACK:
                self.welcome_filter = utf8_pop(self.welcome_filter)
                self._draw_welcome()
                return
        if self.term_focus and self.bottom_tab == BOT_TERMINAL:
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
            if vk == host.VK_UP:
                if len(self.term_history) > 0:
                    if self.term_hist_idx < 0:
                        self.term_hist_idx = len(self.term_history) - 1
                    elif self.term_hist_idx > 0:
                        self.term_hist_idx -= 1
                    self.term_input = self.term_history[self.term_hist_idx]
                    self.dirty = True
                return
            if vk == host.VK_DOWN:
                if self.term_hist_idx >= 0:
                    self.term_hist_idx += 1
                    if self.term_hist_idx >= len(self.term_history):
                        self.term_hist_idx = -1
                        self.term_input = ""
                    else:
                        self.term_input = self.term_history[self.term_hist_idx]
                    self.dirty = True
                return
            if ctrl and vk == 67:  # Ctrl+C interrupt
                if self.term_on:
                    _ = host.term_write("\x03")
                return
            if not ctrl:
                return
        if self.git_msg_focus and (self.left_tab == LEFT_GIT or self.bottom_tab == BOT_GIT):
            if vk == host.VK_ESCAPE:
                self.git_msg_focus = False
                self.dirty = True
                return
            if vk == host.VK_RETURN:
                self._dispatch(A_GIT_COMMIT, 0)
                return
            if vk == host.VK_BACK:
                self.git_msg_text = utf8_pop(self.git_msg_text)
                self.dirty = True
                return
            if not ctrl:
                return
        if self.git_log_filter_focus and self.bottom_tab == BOT_GIT:
            if vk == host.VK_ESCAPE:
                self.git_log_filter = ""
                self.git_log_filter_focus = False
                self.dirty = True
                return
            if vk == host.VK_BACK:
                self.git_log_filter = utf8_pop(self.git_log_filter)
                self.git_log_scroll = 0
                self.dirty = True
                return
            if not ctrl:
                return
        if vk == host.VK_ESCAPE and self.menu_strip_open:
            self.menu_strip_open = False
            self.dirty = True
            return
        if self.search_focus and self.bottom_tab == BOT_SEARCH:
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
            if not ctrl:
                return
        if self.find_open:
            if self.find_focus != 0:
                if self._find_key(vk, mods):
                    return
                if not ctrl:
                    return
            elif vk == host.VK_ESCAPE:
                self._find_close_bar()
                return
            elif vk == host.VK_F3:
                self._find_next(not shift)
                return

        if vk == host.VK_F5:
            self._dispatch(A_RUN, 0)
        elif vk == host.VK_F6:
            self._dispatch(A_RUN_EXE, 0)
        elif vk == host.VK_F9:
            self._dispatch(A_STOP, 0)
        elif vk == host.VK_F1:
            self._dispatch(A_ABOUT, 0)
        elif vk == 123:  # F12
            self._dispatch(A_FIND_USAGES if shift else A_GOTO_DEF, 0)
        elif vk == 113:  # F2
            self._dispatch(A_RENAME_OPEN, 0)
        elif alt and vk == host.VK_RETURN:
            self._dispatch(A_QUICK_FIX, 0)
        elif alt and vk == host.VK_UP:
            self._dispatch(A_MOVE_UP, 0)
        elif alt and vk == host.VK_DOWN:
            self._dispatch(A_MOVE_DOWN, 0)
        elif ctrl and alt and vk == 76:  # Ctrl+Alt+L
            self._dispatch(A_FORMAT_DOC, 0)
        elif ctrl and alt and vk == 83:  # Ctrl+Alt+S (PyCharm Settings shortcut!)
            self._dispatch(A_SETTINGS, 0)
        elif ctrl and shift and (vk == 65 or vk == 73):  # Ctrl+Shift+A / I
            if vk == 65:
                self._dispatch(A_PALETTE_OPEN, 0)
            else:
                self._dispatch(A_FORMAT_DOC, 0)
        elif ctrl and vk == 69:  # Ctrl+E
            self._dispatch(A_PALETTE_OPEN, 0)
        elif ctrl and vk == 80:  # Ctrl+P
            self._dispatch(A_PALETTE_OPEN, 0)
        elif ctrl and vk == host.VK_OEM_2:  # Ctrl+/
            self._dispatch(A_COMMENT_LINE, 0)
        elif ctrl and vk == 90:  # Ctrl+Z (Undo) / Ctrl+Shift+Z (Redo)
            self._dispatch(A_REDO if shift else A_UNDO, 0)
        elif ctrl and vk == 89:  # Ctrl+Y (Redo)
            self._dispatch(A_REDO, 0)
        elif ctrl and vk == 68:  # Ctrl+D
            self._dispatch(A_DUP_LINE, 0)
        elif ctrl and shift and vk == 75:  # Ctrl+Shift+K
            self._dispatch(A_DEL_LINE, 0)
        elif ctrl and vk == host.VK_SPACE:
            self._dispatch(A_COMPLETE_OPEN, 0)
        elif ctrl and vk == 75:
            self._dispatch(A_HOVER_DOC, 0)
        elif ctrl and alt and vk == 78:  # Ctrl+Alt+N -> New Git Branch
            if self.git.is_repo:
                self._open_git_branches_popup(180, 1)
        elif ctrl and vk == 84:  # Ctrl+T -> Update Project (Git Pull)
            if self.git.is_repo:
                self._dispatch(A_GIT_PULL, 0)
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
        elif ctrl and shift and vk == 70:
            self._dispatch(A_SEARCH_FIELD, 0)
        elif ctrl and vk == 70:
            self._dispatch(A_FIND_OPEN, 0)
        elif ctrl and vk == 72:
            self._dispatch(A_FIND_REPLACE, 0)
        elif ctrl and vk == 71:
            self._dispatch(A_GOTO_OPEN, 0)
        elif vk == host.VK_F3:
            self._dispatch(A_FIND_NEXT, 0)
        elif ctrl and vk == 74:
            self._dispatch(A_TOGGLE_PANEL, 0)
        elif ctrl and vk == 81:
            self._dispatch(A_EXIT, 0)
        elif ctrl and vk == host.VK_OEM_COMMA:
            self._dispatch(A_SETTINGS, 0)
        elif ctrl and vk == host.VK_OEM_PERIOD:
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
                self.activate((self.active + (n - 1 if shift else 1)) % n)
        elif ctrl and (vk == host.VK_PRIOR or vk == host.VK_NEXT):
            if len(self.tabs) > 1:
                var n = len(self.tabs)
                self.activate((self.active + (n - 1 if vk == host.VK_PRIOR else 1)) % n)

    def _on_sci(mut self, code: Int, b: Int, c: Int, d: Int, sx: Int, sy: Int) -> None:
        if not self.has_tab():
            return
        if code == host.SCIN_CHARADDED:
            self.tabs[self.active].dirty = True
            if not self.autoclose_busy:
                self._autoclose_after_char(b, c)
                self._sig_after_char(b)
                self._complete_auto_after_char(b, c)
            self.refresh_lex()
            self._update_title()
            self.dirty = True
        elif code == host.SCIN_DWELLSTART:
            if b >= 0:
                self._show_hover_at(b, sx, sy, True)
        elif code == host.SCIN_DWELLEND:
            if self.popup_kind == POPUP_HOVER:
                self.close_popup()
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
                self.need_relex = True
                if (c & 0x2) != 0 and self.popup_kind == POPUP_COMPLETE:
                    if scintilla.get_pos() < self.complete_start:
                        self.close_popup()
                    else:
                        self._complete_run(False)
                self._update_title()
                self.dirty = True
        elif code == host.SCIN_UPDATEUI:
            if self._poll_scroll():
                self.dirty = True
        elif code == host.SCIN_MARGINCLICK:
            if c == 2:
                scintilla.toggle_fold(scintilla.line_from_position(b))
                self.dirty = True
            elif c == 1:
                self.run_current()

    def _on_event(mut self, ev: List[Int32]) -> None:
        var t = Int(ev[0])
        if Int(ev[7]) == 2:
            if t == host.EV_MOUSE_MOVE:
                self.welcome_mx = Int(ev[1])
                self.welcome_my = Int(ev[2])
                var wi = find_hit(self.welcome_hits, self.welcome_mx, self.welcome_my)
                if wi != self.welcome_hot:
                    self.welcome_hot = wi
                    host.set_cursor(host.CURSOR_HAND if wi >= 0 else host.CURSOR_ARROW)
                    self._draw_welcome()
            elif t == host.EV_MOUSE_DOWN:
                self._welcome_mouse_down(Int(ev[1]), Int(ev[2]), Int(ev[3]))
            elif t == host.EV_MOUSE_LEAVE:
                if self.welcome_hot >= 0:
                    self.welcome_hot = -1
                    host.set_cursor(host.CURSOR_ARROW)
                    self._draw_welcome()
            elif t == host.EV_KEY_DOWN:
                self._on_key(Int(ev[3]), Int(ev[4]))
            elif t == host.EV_CHAR:
                self._on_char(Int(ev[3]))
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
        elif t == host.EV_MOUSE_WHEEL:
            if Int(ev[7]) == 0:
                self._on_wheel(Int(ev[1]), Int(ev[2]), Int(ev[3]))
            elif Int(ev[7]) == 1 and self.popup_kind == POPUP_GIT_BRANCHES and self.git_popup_mode == 0:
                var delta = Int(ev[3])
                self.git_popup_scroll = max(0, self.git_popup_scroll + (-2 if delta > 0 else 2))
                self.draw_popup()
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
            self._on_sci(Int(ev[3]), Int(ev[4]), Int(ev[5]), Int(ev[6]), Int(ev[1]), Int(ev[2]))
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
            if (
                self.popup_kind == POPUP_MENU
                or self.popup_kind == POPUP_CONFIG
                or self.popup_kind == POPUP_PROJECTS
                or self.popup_kind == POPUP_THEME
                or self.popup_kind == POPUP_GIT_BRANCHES
                or self.popup_kind == POPUP_COMPLETE
                or self.popup_kind == POPUP_HOVER
                or self.popup_kind == POPUP_SIG
            ):
                self.close_popup()
        elif t == host.EV_QUIT:
            self._request_quit()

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
            if self.has_tab() and not self.welcome_on:
                if self.need_relex:
                    self.need_relex = False
                    self.refresh_lex()
                var pl = self.tabs[self.active].line
                var pc = self.tabs[self.active].col
                var ppos = self.tabs[self.active].pos
                self._poll_caret()
                if self.tabs[self.active].line != pl or self.tabs[self.active].col != pc:
                    self.dirty = True
                if self.tabs[self.active].pos != ppos:
                    self._update_braces()
                    self._update_word_highlights()
                if self._poll_scroll():
                    self.dirty = True
            self._check_external_changes()
            self._autosave_recovery()
            self._term_poll()
            if self.dirty and not self.welcome_on:
                self.dirty = False
                self.draw()

    # -------------------------------------------------------- draw helpers

    def _cur_hov(self, x: Int, y: Int, w: Int, h: Int) -> Bool:
        if self.welcome_drawing:
            return self.welcome_mx >= x and self.welcome_mx < x + w and self.welcome_my >= y and self.welcome_my < y + h
        return self.mx >= x and self.mx < x + w and self.my >= y and self.my < y + h

    def _add_hit(mut self, x: Int, y: Int, w: Int, h: Int, action: Int, arg: Int) -> None:
        if self.welcome_drawing:
            self.welcome_hits.append(Hit(x, y, w, h, action, arg))
        else:
            self.hits.append(Hit(x, y, w, h, action, arg))

    def _island(self, c: Canvas, x: Int, y: Int, w: Int, h: Int, bg: UInt32) -> None:
        if w <= 0 or h <= 0:
            return
        c.rect(x, y, w, h, bg, ISLAND_R)
        c.outline(x, y, w, h, self.theme.border, ISLAND_R)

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
        var hov = self._cur_hov(x, y, w, h)
        if kind == 1:
            c.rect(x, y, w, h, th.accent if enabled else th.surface, 6)
            if enabled and hov:
                c.rect(x, y, w, h, 0x22FFFFFF, 6)
            var fg = th.accent_fg if enabled else th.text_dim
            if icon > 0:
                icons.draw_icon(c, icon, x + 15, y + h // 2, 13, fg)
                c.text(label, x + 28, y, w - 34, h, 12.5, 600, fg, LEFT | VCENTER | ELLIPSIS)
            else:
                c.text(label, x + 6, y, w - 12, h, 12.5, 600, fg, CENTER | VCENTER | ELLIPSIS)
        else:
            c.rect(x, y, w, h, th.hover if (enabled and hov) else th.surface, 6)
            c.outline(x, y, w, h, th.border, 6)
            var fg = th.text if enabled else th.text_dim
            if hov and enabled and kind == 3:
                fg = th.stop_red
            if icon > 0:
                icons.draw_icon(c, icon, x + 15, y + h // 2, 13, fg)
                c.text(label, x + 28, y, w - 34, h, 12.5, 500, fg, LEFT | VCENTER | ELLIPSIS)
            else:
                c.text(label, x + 6, y, w - 12, h, 12.5, 500, fg, CENTER | VCENTER | ELLIPSIS)
        self._add_hit(x, y, w, h, action, arg)

    def _hdr_icon_btn(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, icon: Int, color: UInt32, action: Int, arg: Int, active: Bool = False
    ) -> None:
        var hov = self._cur_hov(x, y, w, h)
        if active:
            c.rect(x, y, w, h, self.theme.accent_tint, 6)
        elif hov:
            c.rect(x, y, w, h, self.theme.hover, 6)
        icons.draw_icon(c, icon, x + w // 2, y + h // 2, 14, color)
        self.hits.append(Hit(x, y, w, h, action, arg))
        host.header_exclude(x, y, w, h)

    def _place_sci(mut self, x: Int, y: Int, w: Int, h: Int) -> None:
        host.sci_target(0)
        if self.has_tab() and w > 24 and h > 24:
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
            out += "welcome " + String(self.welcome_w) + " " + String(self.welcome_h) + "\n"
            for k in range(len(self.welcome_hits)):
                var h = self.welcome_hits[k].copy()
                out += String(h.action) + " " + String(h.arg) + " " + String(h.x) + " " + String(h.y) + " " + String(h.w) + " " + String(h.h) + "\n"
            _ = host.fs_write(self.dump_path, out)
            return
        out += "window " + String(self.w) + " " + String(self.h) + "\n"
        if self.sci_visible:
            out += "editor " + String(self.sci_x) + " " + String(self.sci_y) + " " + String(self.sci_w) + " " + String(self.sci_h) + "\n"
        for k in range(len(self.hits)):
            var h = self.hits[k].copy()
            out += String(h.action) + " " + String(h.arg) + " " + String(h.x) + " " + String(h.y) + " " + String(h.w) + " " + String(h.h) + "\n"
        if self.popup_kind > 0:
            out += "popup " + String(self.popup_kind) + " " + String(self.popup_x) + " " + String(self.popup_y) + " " + String(self.popup_w) + " " + String(self.popup_h) + "\n"
            for k in range(len(self.popup_hits)):
                var h = self.popup_hits[k].copy()
                out += "p " + String(h.action) + " " + String(h.arg) + " " + String(h.x) + " " + String(h.y) + " " + String(h.w) + " " + String(h.h) + "\n"
        _ = host.fs_write(self.dump_path, out)

    def _find_field(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, action: Int, text: String, focused: Bool, placeholder: String
    ) -> None:
        var th = self.theme.copy()
        c.rect(x, y, w, h, th.editor_bg, 6)
        c.outline(x, y, w, h, th.accent if focused else th.border, 6)
        if text.byte_length() == 0:
            c.text(placeholder, x + 9, y, w - 18, h, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(text, x + 9, y, w - 18, h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if focused and (self.frame_no // 30) % 2 == 0:
            var cx = min(x + w - 10, x + 9 + c.text_w(text, 12.0, 400) + 1)
            c.rect(cx, y + 5, 2, h - 10, th.accent, 1)
        self.hits.append(Hit(x, y, w, h, action, 0))

    def _draw_find_bar(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        c.rect(x, y, w, h, th.panel_alt)
        c.line(x, y + h - 1, x + w, y + h - 1, th.border_soft)
        var row_h = 26
        var fy = y + 7
        var fx = x + 10
        var fw = min(280, max(120, w - 340))
        self._find_field(c, fx, fy, fw, row_h, A_FIND_FIELD, self.find_text.copy(), self.find_focus == 1, "Find in file")
        fx += fw + 6
        var case_hov = self._cur_hov(fx, fy, 30, row_h)
        c.rect(fx, fy, 30, row_h, th.accent_tint if self.find_case else (th.hover if case_hov else th.surface), 5)
        c.outline(fx, fy, 30, row_h, th.accent if self.find_case else th.border, 5)
        c.text("Aa", fx, fy, 30, row_h, 11.5, 600, th.accent if self.find_case else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(fx, fy, 30, row_h, A_FIND_CASE, 0))
        fx += 36
        var rx_hov = self._cur_hov(fx, fy, 30, row_h)
        c.rect(fx, fy, 30, row_h, th.accent_tint if self.find_regex else (th.hover if rx_hov else th.surface), 5)
        c.outline(fx, fy, 30, row_h, th.accent if self.find_regex else th.border, 5)
        c.text(".*", fx, fy, 30, row_h, 11.5, 600, th.accent if self.find_regex else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(fx, fy, 30, row_h, A_FIND_REGEX, 0))
        fx += 36
        self._btn(c, fx, fy, 56, row_h, A_FIND_PREV, 0, "Prev", 0, 0, True)
        fx += 60
        self._btn(c, fx, fy, 56, row_h, A_FIND_NEXT, 0, "Next", 0, 0, True)
        fx += 64
        if self.find_msg.byte_length() > 0:
            c.text(self.find_msg, fx, fy, max(40, x + w - 40 - fx), row_h, 11.5, 500, th.warning, LEFT | VCENTER | ELLIPSIS)
        var cbx = x + w - 32
        if self._cur_hov(cbx, fy, 24, row_h):
            c.rect(cbx, fy, 24, row_h, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, cbx + 12, fy + row_h // 2, 11, th.text_soft)
        self.hits.append(Hit(cbx, fy, 24, row_h, A_FIND_CLOSE, 0))
        if self.find_replace:
            var ry = fy + row_h + 4
            var rx = x + 10
            self._find_field(c, rx, ry, fw, row_h, A_REPL_FIELD, self.repl_text.copy(), self.find_focus == 2, "Replace with")
            rx += fw + 6
            self._btn(c, rx, ry, 72, row_h, A_REPLACE_ONE, 0, "Replace", 0, 0, True)
            rx += 76
            self._btn(c, rx, ry, 58, row_h, A_REPLACE_ALL, 0, "All", 0, 0, True)

    def _draw_custom_scrollbars(mut self, c: Canvas, sx: Int, sy: Int, sw: Int, sh: Int) -> None:
        _ = self._poll_scroll()
        var th = self.theme.copy()
        # PyCharm-style 14px Vertical Scrollbar + Error Stripe rail flush against right stripe
        var tx = sx + sw
        var ty = sy + 4
        var track_h = max(24, sh - HSCROLL_H - 8)
        self.vtrack_y = ty
        self.vtrack_h = track_h
        c.rect(tx, ty - 4, VSCROLL_W, sh, th.editor_bg)
        if self.vscroll_total > self.vscroll_on_scr:
            var vis_ratio = Float32(self.vscroll_on_scr) / Float32(max(1, self.vscroll_total))
            var thumb_h = max(28, Int(vis_ratio * Float32(track_h)))
            var max_first = max(1, self.vscroll_total - 1)
            var pos_ratio = Float32(min(self.vscroll_first, max_first)) / Float32(max_first)
            var thumb_y = ty + Int(pos_ratio * Float32(max(0, track_h - thumb_h)))
            self.vthumb_y = thumb_y
            self.vthumb_h = thumb_h
            var hov = self._cur_hov(tx, thumb_y, VSCROLL_W, thumb_h) or self.drag == 3
            var tcol = with_alpha(th.accent if hov else th.text_soft, 180 if hov else 95)
            c.rect(tx + 4, thumb_y, 6, thumb_h, tcol, 3)
            self.hits.append(Hit(tx, ty, VSCROLL_W, track_h, A_VSCROLL_TRACK, 0))
            self.hits.append(Hit(tx, thumb_y, VSCROLL_W, thumb_h, A_VSCROLL_THUMB, 0))
        # Error stripe markers drawn on top of track (matching PyCharm!)
        if self.has_tab() and self.vscroll_total > 0:
            var path = self.tabs[self.active].path
            var all_d = self._all_diags()
            for i in range(len(all_d)):
                var d = all_d[i].copy()
                if path_eq(d.path, path) and d.line >= 1:
                    var frac = Float32(min(d.line - 1, self.vscroll_total - 1)) / Float32(max(1, self.vscroll_total))
                    var dy = ty + Int(frac * Float32(track_h - 4))
                    var dcol = th.error if d.severity == 0 else th.warning
                    c.rect(tx + 1, dy, VSCROLL_W - 2, 2, dcol, 1)

        # Horizontal scrollbar (only when text overflows viewport)
        var hy = sy + sh - HSCROLL_H
        var htrack_w = max(24, sw - 8)
        self.htrack_x = sx + 4
        self.htrack_w = htrack_w
        if self.hscroll_width > self.hscroll_vw + 8:
            var h_ratio = Float32(self.hscroll_vw) / Float32(max(1, self.hscroll_width))
            var hw = max(28, Int(h_ratio * Float32(htrack_w)))
            var max_off = max(1, self.hscroll_width - self.hscroll_vw)
            var hp = Float32(min(self.hscroll_xoff, max_off)) / Float32(max_off)
            var hx = sx + 4 + Int(hp * Float32(max(0, htrack_w - hw)))
            self.hthumb_x = hx
            self.hthumb_w = hw
            var hhov = self._cur_hov(hx, hy, hw, HSCROLL_H) or self.drag == 4
            var hcol = with_alpha(th.text_soft, 160 if hhov else 92)
            c.rect(hx, hy + (2 if hhov else 3), hw, (6 if hhov else 5), hcol, 3)
            self.hits.append(Hit(sx + 4, hy, htrack_w, HSCROLL_H, A_HSCROLL_TRACK, 0))
            self.hits.append(Hit(hx, hy, hw, HSCROLL_H, A_HSCROLL_THUMB, 0))

    # ------------------------------------------------------------ main draw

    def draw(mut self) -> None:
        var buf = List[Int32](length=2, fill=0)
        host.client_size(buf)
        self.w = Int(buf[0])
        self.h = Int(buf[1])
        if self.w <= 0 or self.h <= 0:
            return
        self.hits = List[Hit]()
        host.header_reset()
        host.set_header_bar(HEADER_H)
        var th = self.theme.copy()
        host.frame_begin(0)
        host.set_surface_bg(0, th.bg)
        var c = Canvas(0, th)
        c.rect(0, 0, self.w, self.h, th.bg)

        # --- 1) PyCharm 2025.2.4 Integrated Main Header (38px, crisp 1px bottom hairline)
        # Clicking Hamburger (≡) expands the Menu Bar INLINE inside this same 38px header!
        var hdr_cy = HEADER_H // 2
        var hx = 9
        icons.logo(c, hx + 11, hdr_cy, 22)
        if self.menu_strip_open:
            self.hits.append(Hit(hx, 4, 24, 30, A_HAMBURGER, 0))
            host.header_exclude(hx, 4, 24, 30)
        hx += 32

        # Right cluster: Native Win11 Caption buttons (46x38 flush right)
        var cap_w = 46
        var win_x = self.w - cap_w * 3
        var min_hov = self._cur_hov(win_x, 0, cap_w, HEADER_H)
        if min_hov:
            c.rect(win_x, 0, cap_w, HEADER_H, th.hover, 0)
        icons.draw_icon(c, icons.ICON_MIN, win_x + cap_w // 2, hdr_cy, 11, th.text_soft)
        self.hits.append(Hit(win_x, 0, cap_w, HEADER_H, A_WIN_MIN, 0))
        host.header_exclude(win_x, 0, cap_w, HEADER_H)

        var max_hov = self._cur_hov(win_x + cap_w, 0, cap_w, HEADER_H)
        if max_hov:
            c.rect(win_x + cap_w, 0, cap_w, HEADER_H, th.hover, 0)
        icons.draw_icon(
            c, icons.ICON_RESTORE if host.window_is_maximized() else icons.ICON_MAX,
            win_x + cap_w + cap_w // 2, hdr_cy, 11, th.text_soft
        )
        self.hits.append(Hit(win_x + cap_w, 0, cap_w, HEADER_H, A_WIN_MAX, 0))
        host.header_exclude(win_x + cap_w, 0, cap_w, HEADER_H)

        var cls_hov = self._cur_hov(win_x + cap_w * 2, 0, cap_w, HEADER_H)
        if cls_hov:
            c.rect(win_x + cap_w * 2, 0, cap_w, HEADER_H, 0xFFC42B1C, 0)
        icons.draw_icon(c, icons.ICON_CLOSE, win_x + cap_w * 2 + cap_w // 2, hdr_cy, 11, 0xFFFFFFFF if cls_hov else th.text_soft)
        self.hits.append(Hit(win_x + cap_w * 2, 0, cap_w, HEADER_H, A_WIN_CLOSE, 0))
        host.header_exclude(win_x + cap_w * 2, 0, cap_w, HEADER_H)

        # Header utility icons: Settings gear, Search Everywhere magnifying glass
        var rx = win_x - 36
        self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_GEAR, th.accent if self.popup_kind == POPUP_SETTINGS else th.text_soft, A_ACT_SETTINGS, 0, self.popup_kind == POPUP_SETTINGS)
        rx -= 34
        self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_SEARCH, th.accent if self.popup_kind == POPUP_PALETTE else th.text_soft, A_PALETTE_OPEN, 0, self.popup_kind == POPUP_PALETTE)
        rx -= 18

        if self.menu_strip_open:
            # PyCharm Inline Expanded Menu Bar (replaces Project/Branch/Run inside the 38px header!)
            var mlabels = List[String]()
            mlabels.append("File")
            mlabels.append("Edit")
            mlabels.append("View")
            mlabels.append("Navigate")
            mlabels.append("Code")
            mlabels.append("Refactor")
            mlabels.append("Run")
            mlabels.append("Tools")
            mlabels.append("Git")
            mlabels.append("Window")
            mlabels.append("Help")
            var mx0 = hx + 2
            var max_mx = rx - 8
            for mi in range(len(mlabels)):
                var lw = c.text_w(mlabels[mi], 12.5, 400) + 18
                if mx0 + lw > max_mx:
                    break
                var is_open = self.popup_kind == POPUP_MENU and self.menu_which == mi
                var mhov = self._cur_hov(mx0, 5, lw, 28)
                if is_open:
                    c.rect(mx0, 5, lw, 28, th.active, 6)
                elif mhov:
                    c.rect(mx0, 5, lw, 28, th.hover, 6)
                c.text(mlabels[mi], mx0, 5, lw, 28, 12.5, 500 if is_open else 400, th.text if (is_open or mhov) else th.text_soft, CENTER | VCENTER)
                self.hits.append(Hit(mx0, 5, lw, 28, A_MENU_FILE + mi, mx0))
                host.header_exclude(mx0, 5, lw, 28)
                mx0 += lw + 2
        else:
            # Compact PyCharm New UI Header: Hamburger -> Project Switcher -> Git Branch -> Run Cluster
            self._hdr_icon_btn(c, hx, 5, 28, 28, icons.ICON_MENU, th.text_soft, A_HAMBURGER, 0, False)
            hx += 34
            var pname = self.project.name() if self.project.root.byte_length() > 0 else "No Project"
            var ptw = min(180, c.text_w(pname, 12.5, 500))
            var pw = 30 + ptw + 20
            var phov = self._cur_hov(hx, 5, pw, 28)
            if phov or self.popup_kind == POPUP_PROJECTS:
                c.rect(hx, 5, pw, 28, th.hover, 6)
            var bcols = project_badge_colors(pname)
            icons.project_badge(c, hx + 6, 9, 20, project_initials(pname), bcols[0], bcols[1])
            c.text(pname, hx + 31, 5, ptw + 4, 28, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN, hx + pw - 10, hdr_cy, 9, th.text_soft)
            self.hits.append(Hit(hx, 5, pw, 28, A_PROJECT_POPUP, hx))
            host.header_exclude(hx, 5, pw, 28)
            hx += pw + 4

            if self.git.is_repo:
                var bname = self.git.branch
                var btw = min(130, c.text_w(bname, 12.0, 400))
                var gw = 24 + btw + (12 if len(self.git.files) > 0 else 0) + 16
                if hx + gw < self.w - 360:
                    var ghov = self._cur_hov(hx, 5, gw, 28)
                    var gopen = self.popup_kind == POPUP_GIT_BRANCHES
                    if gopen:
                        c.rect(hx, 5, gw, 28, with_alpha(th.accent, 42), 6)
                        c.outline(hx, 5, gw, 28, with_alpha(th.accent, 110), 6)
                    elif ghov:
                        c.rect(hx, 5, gw, 28, th.hover, 6)
                    icons.draw_icon(c, icons.ICON_GIT, hx + 12, hdr_cy, 13, th.accent if gopen else th.text_soft)
                    c.text(bname, hx + 23, 5, btw + 2, 28, 12.0, 500 if gopen else 400, th.text, LEFT | VCENTER | ELLIPSIS)
                    if len(self.git.files) > 0:
                        c.circle(hx + 23 + btw + 6, hdr_cy, 2, th.accent)
                    icons.draw_icon(c, icons.ICON_CHEV_DOWN, hx + gw - 9, hdr_cy, 9, th.text_soft)
                    self.hits.append(Hit(hx, 5, gw, 28, A_GIT_POPUP_OPEN, hx))
                    host.header_exclude(hx, 5, gw, 28)

            # PyCharm 2025 Run Widget Cluster
            var running = self.job_active()
            rx -= 26
            self._hdr_icon_btn(c, rx, 5, 26, 28, icons.ICON_MORE_VERT, th.text_soft, A_MENU_RUN, rx - 180, False)
            if running:
                rx -= 28
                self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_STOP, th.stop_red, A_STOP, 0, False)
            rx -= 30
            self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_BUILD, th.text_soft if not running else th.text_dim, A_BUILD, 0, False)
            rx -= 30
            self._hdr_icon_btn(c, rx, 5, 28, 28, icons.ICON_RUN_HOLLOW, th.run_green if not running else th.text_dim, A_RUN, 0, False)
            rx -= 6
            var cfg_txt = "Current File" if self.settings.config == 0 else "Release"
            var cfg_tw = c.text_w(cfg_txt, 12.0, 500)
            var cfg_w = cfg_tw + 26
            var cfg_x = rx - cfg_w
            var chov = self._cur_hov(cfg_x, 5, cfg_w, 28)
            if chov or self.popup_kind == POPUP_CONFIG:
                c.rect(cfg_x, 5, cfg_w, 28, th.hover, 6)
            c.text(cfg_txt, cfg_x + 8, 5, cfg_tw + 2, 28, 12.0, 500, th.text, LEFT | VCENTER)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN, cfg_x + cfg_w - 10, hdr_cy, 9, th.text_soft)
            self.hits.append(Hit(cfg_x, 5, cfg_w, 28, A_CONFIG_COMBO, cfg_x))
            host.header_exclude(cfg_x, 5, cfg_w, 28)

            if running:
                var sp_x = cfg_x - 20
                var ang = Float32((self.frame_no * 18) % 360)
                c.circle_f(Float32(sp_x), Float32(hdr_cy), Float32(6.0), with_alpha(th.accent, 65), Float32(1.8))
                c.arc(sp_x, hdr_cy, 6, ang, Float32(250.0), th.accent, 2)

        # Crisp 1px header bottom divider across entire window
        c.line(0, HEADER_H - 1, self.w, HEADER_H - 1, th.border)
        var top_y = HEADER_H

        # --- Seamless edge-to-edge workspace geometry (ZERO gaps / floating cards!)
        var body_top = top_y
        var body_bottom = self.h - SB_H
        if body_bottom < body_top + 80:
            body_bottom = body_top + 80
        var body_h = body_bottom - body_top

        # --- 2) Left Tool Window Stripe (40px wide, 1px right hairline)
        c.rect(0, body_top, STRIPE_W, body_h, th.bg)
        c.line(STRIPE_W - 1, body_top, STRIPE_W - 1, body_bottom, th.border)

        var eff_sidebar = self.sidebar_open and self.w >= 760
        var side_w = self.sidebar_w if eff_sidebar else 0
        if side_w > self.w - STRIPE_W - RIGHT_STRIPE_W - 280:
            side_w = max(150, self.w - STRIPE_W - RIGHT_STRIPE_W - 280)

        var all_top_d = self._all_diags()
        var err_cnt = count_errors(all_top_d)
        var warn_cnt = count_warnings(all_top_d)

        # Left Stripe TOP group (exact PyCharm 2025 order: Project, Commit, Git, Structure, More)
        var lt_icons = List[Int]()
        lt_icons.append(icons.ICON_FOLDER)
        lt_icons.append(icons.ICON_COMMIT)
        lt_icons.append(icons.ICON_GIT)
        lt_icons.append(icons.ICON_STRUCTURE)
        lt_icons.append(icons.ICON_MORE_HORIZ)
        for i in range(len(lt_icons)):
            var iy = body_top + 6 + i * 38
            var sel = (
                (i == 0 and eff_sidebar and self.left_tab == LEFT_PROJECT)
                or (i == 1 and eff_sidebar and self.left_tab == LEFT_GIT)
                or (i == 3 and eff_sidebar and self.left_tab == LEFT_STRUCTURE)
                or (i == 2 and self.panel_open and self.bottom_tab == BOT_GIT)
            )
            var hov = self._cur_hov(4, iy, 32, 32)
            if sel:
                c.rect(4, iy, 32, 32, th.active, 6)
            elif hov:
                c.rect(4, iy, 32, 32, th.hover, 6)
            icons.draw_icon(c, lt_icons[i], 20, iy + 16, 16, th.text if sel else th.text_soft)
            if (i == 1 or i == 2) and len(self.git.files) > 0:
                c.circle(31, iy + 7, 2, th.accent)
            if i == 0:
                self.hits.append(Hit(4, iy, 32, 32, A_LEFT_TAB, LEFT_PROJECT))
            elif i == 1:
                self.hits.append(Hit(4, iy, 32, 32, A_LEFT_TAB, LEFT_GIT))
            elif i == 2:
                self.hits.append(Hit(4, iy, 32, 32, A_PANEL_TAB, BOT_GIT))
            elif i == 3:
                self.hits.append(Hit(4, iy, 32, 32, A_LEFT_TAB, LEFT_STRUCTURE))
            else:
                self.hits.append(Hit(4, iy, 32, 32, A_MENU_VIEW, STRIPE_W + 4))

        # Left Stripe BOTTOM group (exact PyCharm 2025 order: LLVM/ASM, Run, Terminal, Problems, Find)
        var lb_icons = List[Int]()
        lb_icons.append(icons.ICON_LLVM)
        lb_icons.append(icons.ICON_RUN_EXE)
        lb_icons.append(icons.ICON_TERMINAL)
        lb_icons.append(icons.ICON_PROBLEMS)
        lb_icons.append(icons.ICON_SEARCH)
        var lb_tabs = List[Int]()
        lb_tabs.append(BOT_EMIT)
        lb_tabs.append(BOT_RUN)
        lb_tabs.append(BOT_TERMINAL)
        lb_tabs.append(BOT_PROBLEMS)
        lb_tabs.append(BOT_SEARCH)
        for i in range(len(lb_icons)):
            var iy = body_bottom - 38 - (len(lb_icons) - 1 - i) * 38
            if iy < body_top + 206:
                continue
            var bt = lb_tabs[i]
            var sel = self.panel_open and self.bottom_tab == bt
            var hov = self._cur_hov(4, iy, 32, 32)
            if sel:
                c.rect(4, iy, 32, 32, th.active, 6)
            elif hov:
                c.rect(4, iy, 32, 32, th.hover, 6)
            icons.draw_icon(c, lb_icons[i], 20, iy + 16, 16, th.text if sel else th.text_soft)
            if bt == BOT_PROBLEMS and (err_cnt > 0 or warn_cnt > 0):
                c.circle(31, iy + 7, 3, th.error if err_cnt > 0 else th.warning)
            self.hits.append(Hit(4, iy, 32, 32, A_PANEL_TAB, bt))

        # --- 3) Right Tool Window Stripe (40px wide, 1px left hairline)
        var rs_x = self.w - RIGHT_STRIPE_W
        c.rect(rs_x, body_top, RIGHT_STRIPE_W, body_h, th.bg)
        c.line(rs_x, body_top, rs_x, body_bottom, th.border)
        var r_icons = List[Int]()
        r_icons.append(icons.ICON_BELL)
        r_icons.append(icons.ICON_SPLIT)
        r_icons.append(icons.ICON_MINIMAP)
        r_icons.append(icons.ICON_FORMAT)
        var r_acts = List[Int]()
        r_acts.append(A_STATUS_PROBLEMS)
        r_acts.append(A_TOGGLE_SPLIT)
        r_acts.append(A_TOGGLE_MINIMAP)
        r_acts.append(A_FORMAT_DOC)
        for i in range(len(r_icons)):
            var iy = body_top + 6 + i * 38
            var sel = (i == 1 and self.split_on) or (i == 2 and self.minimap_on)
            var hov = self._cur_hov(rs_x + 4, iy, 32, 32)
            if sel:
                c.rect(rs_x + 4, iy, 32, 32, th.active, 6)
            elif hov:
                c.rect(rs_x + 4, iy, 32, 32, th.hover, 6)
            icons.draw_icon(c, r_icons[i], rs_x + 20, iy + 16, 16, th.text if sel else th.text_soft)
            self.hits.append(Hit(rs_x + 4, iy, 32, 32, r_acts[i], 0))

        # --- 4) Bottom Tool Window height (full width between stripes like PyCharm!)
        var ws_x = STRIPE_W
        var ws_w = max(160, rs_x - STRIPE_W)
        var ph = 0
        if self.panel_open:
            ph = clamp_int(self.panel_h, 90, max(90, body_h - 150))
        self.panel_h_cur = ph
        var panel_y = body_bottom - ph
        var upper_bottom = panel_y if self.panel_open else body_bottom
        var upper_h = max(60, upper_bottom - body_top)

        # --- 5) Left Tool Window: Project / Structure (flush, 38px header aligned with tabs!)
        var ed_x = STRIPE_W + (side_w if eff_sidebar else 0)
        var ed_right = rs_x
        var ed_w = max(160, ed_right - ed_x)

        if eff_sidebar and side_w > 0:
            var sx0 = STRIPE_W
            c.rect(sx0, body_top, side_w, upper_h, th.panel)
            c.line(sx0 + side_w - 1, body_top, sx0 + side_w - 1, upper_bottom, th.border)
            # 38px Header — aligns TO THE PIXEL with Editor Tab Bar!
            var stitle = "Project" if self.left_tab == LEFT_PROJECT else ("Commit" if self.left_tab == LEFT_GIT else "Structure")
            var stw = c.text_w(stitle, 12.5, 600)
            var v_hov = self._cur_hov(sx0 + 10, body_top + 6, stw + 24, 26)
            if v_hov:
                c.rect(sx0 + 10, body_top + 6, stw + 24, 26, th.hover, 5)
            c.text(stitle, sx0 + 16, body_top, stw + 4, TABBAR_H, 12.5, 600, th.text, LEFT | VCENTER)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN, sx0 + 16 + stw + 9, body_top + TABBAR_H // 2, 9, th.text_soft)
            self.hits.append(Hit(sx0 + 10, body_top + 6, stw + 24, 26, A_PROJECT_VIEW_POPUP, sx0 + 10))
            if self.left_tab == LEFT_PROJECT:
                var obx = sx0 + side_w - 76
                if self._cur_hov(obx, body_top + 8, 22, 22):
                    c.rect(obx, body_top + 8, 22, 22, th.hover, 5)
                icons.draw_icon(c, icons.ICON_OPEN, obx + 11, body_top + 19, 13, th.text_soft)
                self.hits.append(Hit(obx, body_top + 8, 22, 22, A_OPEN_FOLDER, 0))
                var rbx = sx0 + side_w - 52
                if self._cur_hov(rbx, body_top + 8, 22, 22):
                    c.rect(rbx, body_top + 8, 22, 22, th.hover, 5)
                icons.draw_icon(c, icons.ICON_REFRESH, rbx + 11, body_top + 19, 13, th.text_soft)
                self.hits.append(Hit(rbx, body_top + 8, 22, 22, A_REFRESH_TREE, 0))
            elif self.left_tab == LEFT_GIT:
                var rbx = sx0 + side_w - 52
                if self._cur_hov(rbx, body_top + 8, 22, 22):
                    c.rect(rbx, body_top + 8, 22, 22, th.hover, 5)
                icons.draw_icon(c, icons.ICON_REFRESH, rbx + 11, body_top + 19, 13, th.text_soft)
                self.hits.append(Hit(rbx, body_top + 8, 22, 22, A_GIT_REFRESH, 0))
            var mbx = sx0 + side_w - 28
            if self._cur_hov(mbx, body_top + 8, 22, 22):
                c.rect(mbx, body_top + 8, 22, 22, th.hover, 5)
            icons.draw_icon(c, icons.ICON_MIN, mbx + 11, body_top + 19, 10, th.text_soft)
            self.hits.append(Hit(mbx, body_top + 8, 22, 22, A_TOGGLE_SIDEBAR, 0))
            c.line(sx0, body_top + TABBAR_H - 1, sx0 + side_w - 1, body_top + TABBAR_H - 1, th.border)

            c.clip(sx0, body_top + TABBAR_H, side_w - 1, upper_h - TABBAR_H)
            if self.left_tab == LEFT_PROJECT:
                if self.project.root.byte_length() == 0:
                    c.text("No folder opened", sx0 + 16, body_top + TABBAR_H + 14, side_w - 32, 20, 12.0, 500, th.text_soft, LEFT | VCENTER)
                    self._btn(c, sx0 + 16, body_top + TABBAR_H + 42, min(160, side_w - 32), 30, A_OPEN_FOLDER, 0, "Open Folder", icons.ICON_FOLDER, 1, True)
                else:
                    # Exact PyCharm root row: full-width subtle highlight + 3px left accent indicator
                    var root_y = body_top + TABBAR_H + 4
                    c.rect(sx0, root_y, side_w - 1, TREE_ROW_H, with_alpha(th.active, 85), 0)
                    c.rect(sx0, root_y, 3, TREE_ROW_H, th.accent, 0)
                    icons.draw_icon(c, icons.ICON_CHEV_DOWN, sx0 + 14, root_y + TREE_ROW_H // 2, 9, th.text_soft)
                    icons.draw_icon(c, icons.ICON_FOLDER_OPEN, sx0 + 29, root_y + TREE_ROW_H // 2, 14, th.text_soft)
                    var rname = self.project.name()
                    var rnw = c.text_w(rname, 12.5, 600)
                    c.text(rname, sx0 + 42, root_y, rnw + 4, TREE_ROW_H, 12.5, 600, th.text, LEFT | VCENTER)
                    var rpx = sx0 + 42 + rnw + 6
                    if rpx < sx0 + side_w - 20:
                        c.text(self.project.root, rpx, root_y, sx0 + side_w - 10 - rpx, TREE_ROW_H, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                    var active_path = self.tabs[self.active].path if self.has_tab() else ""
                    var rows_y = root_y + TREE_ROW_H + 2
                    var vis = max(1, (upper_bottom - rows_y - 30) // TREE_ROW_H)
                    var total = len(self.project.rows)
                    self.tree_scroll = clamp_int(self.tree_scroll, 0, max(0, total - vis))
                    var last_ry = rows_y
                    for k in range(self.tree_scroll, min(total, self.tree_scroll + vis + 1)):
                        var ry = rows_y + (k - self.tree_scroll) * TREE_ROW_H
                        if ry + TREE_ROW_H > upper_bottom - 28:
                            break
                        last_ry = ry + TREE_ROW_H
                        var row = self.project.rows[k].copy()
                        var sel = active_path.byte_length() > 0 and path_eq(active_path, row.path) and not row.is_dir
                        var hov = self._cur_hov(sx0, ry, side_w - 1, TREE_ROW_H)
                        if sel:
                            c.rect(sx0, ry, side_w - 1, TREE_ROW_H, th.active, 0)
                        elif hov:
                            c.rect(sx0, ry, side_w - 1, TREE_ROW_H, th.hover, 0)
                        var ix0 = sx0 + 22 + row.depth * 18
                        if row.is_dir:
                            icons.draw_icon(c, icons.ICON_CHEV_DOWN if row.expanded else icons.ICON_CHEV_RIGHT, ix0 + 3, ry + TREE_ROW_H // 2, 9, th.text_dim)
                            icons.draw_icon(c, icons.ICON_FOLDER_OPEN if row.expanded else icons.ICON_FOLDER, ix0 + 18, ry + TREE_ROW_H // 2, 14, th.text_soft)
                        else:
                            icons.draw_icon(c, _file_icon(row.name), ix0 + 18, ry + TREE_ROW_H // 2, 14, th.text_soft)
                        c.text(row.name, ix0 + 31, ry, max(20, side_w - (ix0 - sx0) - 38), TREE_ROW_H, 12.5, 500 if sel else 400, th.text if (row.is_dir or sel) else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                        self.hits.append(Hit(sx0, ry, side_w - 1, TREE_ROW_H, A_TREE, k))
                    # PyCharm-style External Libraries footer row
                    var ext_y = min(last_ry + 4, upper_bottom - 26)
                    if ext_y >= rows_y:
                        var ehov = self._cur_hov(sx0, ext_y, side_w - 1, TREE_ROW_H)
                        if ehov:
                            c.rect(sx0, ext_y, side_w - 1, TREE_ROW_H, th.hover, 0)
                        icons.draw_icon(c, icons.ICON_CHEV_RIGHT, sx0 + 14, ext_y + TREE_ROW_H // 2, 9, th.text_dim)
                        icons.draw_icon(c, icons.ICON_FOLDER, sx0 + 29, ext_y + TREE_ROW_H // 2, 13, th.text_dim)
                        c.text("External Libraries", sx0 + 42, ext_y, max(20, side_w - 50), TREE_ROW_H, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                        self.hits.append(Hit(sx0, ext_y, side_w - 1, TREE_ROW_H, A_EXT_LIBS, 0))
            elif self.left_tab == LEFT_GIT:
                self._draw_commit_sidebar(c, sx0, body_top + TABBAR_H, side_w - 1, upper_h - TABBAR_H)
            else:
                # Structure outline
                if len(self.outline) == 0:
                    c.text("No symbols in active file", sx0 + 16, body_top + TABBAR_H + 14, side_w - 32, 22, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                else:
                    var rows_y = body_top + TABBAR_H + 4
                    var vis = max(1, (upper_bottom - rows_y - 6) // TREE_ROW_H)
                    var total = len(self.outline)
                    self.struct_scroll = clamp_int(self.struct_scroll, 0, max(0, total - vis))
                    for k in range(self.struct_scroll, min(total, self.struct_scroll + vis + 1)):
                        var ry = rows_y + (k - self.struct_scroll) * TREE_ROW_H
                        if ry + TREE_ROW_H > upper_bottom - 4:
                            break
                        var sym = self.outline[k].copy()
                        var hov = self._cur_hov(sx0, ry, side_w - 1, TREE_ROW_H)
                        if hov:
                            c.rect(sx0, ry, side_w - 1, TREE_ROW_H, th.hover, 0)
                        var ix0 = sx0 + 14 + sym.depth * 16
                        var badge_s = "f"
                        var badge_c = th.syn_func
                        if sym.kind == SYM_STRUCT:
                            badge_s = "S"
                            badge_c = th.syn_type
                        elif sym.kind == SYM_VAR:
                            badge_s = "v"
                            badge_c = th.syn_self
                        elif sym.kind == SYM_ALIAS:
                            badge_s = "c"
                            badge_c = th.syn_decorator
                        c.rect(ix0, ry + 5, 14, 14, with_alpha(badge_c, 42), 4)
                        c.text(badge_s, ix0, ry + 5, 14, 14, 10.0, 700, badge_c, CENTER | VCENTER)
                        c.text(sym.name, ix0 + 20, ry, max(20, side_w - (ix0 - sx0) - 30), TREE_ROW_H, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
                        self.hits.append(Hit(sx0, ry, side_w - 1, TREE_ROW_H, A_STRUCT_PICK, k))
            c.unclip()
            self.hits.append(Hit(sx0 + side_w - 3, body_top, 6, upper_h, A_DRAG_SIDEBAR, 0))

        # --- 6) Editor Pane (seamless edge-to-edge, auto-sized flat PyCharm tabs!)
        c.rect(ed_x, body_top, ed_w, upper_h, th.editor_bg)
        var tabbar_y = body_top
        var find_h = (70 if self.find_replace else 40) if (self.find_open and self.has_tab()) else 0
        var ed_sci_y = tabbar_y + TABBAR_H + find_h + (2 if find_h > 0 else 0)
        var ed_sci_h = max(0, upper_bottom - ed_sci_y)

        if len(self.tabs) == 0:
            self._place_sci(ed_x, ed_sci_y, ed_w, ed_sci_h)
            self._place_split(0, 0, 0, 0)
            self._place_minimap(0, 0, 0, 0)
        else:
            # Flush PyCharm 2025 Tab Strip (auto-sized flat tabs + 3px bottom accent bar!)
            c.rect(ed_x, tabbar_y, ed_w, TABBAR_H, th.bg)
            c.line(ed_x, tabbar_y + TABBAR_H - 1, ed_x + ed_w, tabbar_y + TABBAR_H - 1, th.border)
            var insp_w = 104 if (err_cnt + warn_cnt > 0) else 28
            var right_tools_w = insp_w + 10
            var tab_area_w = max(80, ed_w - right_tools_w - 44)
            var nt = len(self.tabs)
            var twidths = List[Int]()
            var total_tw = 0
            for ti in range(nt):
                var nw = c.text_w(self.tabs[ti].name, 12.0, 500)
                var extra_w = 68 if self.tabs[ti].dirty else 56
                var cw_t = clamp_int(nw + extra_w, 96, 212)
                twidths.append(cw_t)
                total_tw += cw_t
            self.tab_scroll = clamp_int(self.tab_scroll, 0, max(0, nt - 1))
            self.tab_drag_tw = max(96, total_tw // max(1, nt))
            c.clip(ed_x, tabbar_y, tab_area_w, TABBAR_H)
            var tx = ed_x
            var overflow = total_tw > tab_area_w
            for i in range(self.tab_scroll, nt):
                var tw = twidths[i]
                if tx >= ed_x + tab_area_w:
                    break
                var tab = self.tabs[i].copy()
                var is_act = i == self.active
                var t_hov = self._cur_hov(tx, tabbar_y, tw, TABBAR_H - 1)
                var x_hov = self._cur_hov(tx + tw - 24, tabbar_y + 8, 20, 22)
                if is_act:
                    c.rect(tx, tabbar_y, tw, TABBAR_H - 1, th.editor_bg, 0)
                    c.rect(tx, tabbar_y + TABBAR_H - 3, tw, 3, th.accent, 0)
                elif t_hov:
                    c.rect(tx, tabbar_y, tw, TABBAR_H - 1, th.hover, 0)
                icons.draw_icon(c, _file_icon(tab.name), tx + 16, tabbar_y + TABBAR_H // 2, 14, th.text_soft)
                var name_col = th.text if is_act else th.text_soft
                if tab.dirty:
                    name_col = th.accent
                var name_max_w = max(24, tw - (66 if tab.dirty else 54))
                c.text(tab.name, tx + 29, tabbar_y, name_max_w, TABBAR_H, 12.0, 500 if is_act else 400, name_col, LEFT | VCENTER | ELLIPSIS)
                if tab.dirty:
                    var dot_x = tx + 29 + min(c.text_w(tab.name, 12.0, 500 if is_act else 400) + 7, name_max_w + 5)
                    c.circle(dot_x, tabbar_y + TABBAR_H // 2, 3, th.accent)
                if is_act or t_hov or tab.dirty:
                    if x_hov:
                        c.rect(tx + tw - 23, tabbar_y + 10, 18, 18, th.hover, 4)
                    icons.draw_icon(c, icons.ICON_CLOSE, tx + tw - 14, tabbar_y + TABBAR_H // 2, 10, th.text if x_hov else th.text_soft)
                self.hits.append(Hit(tx, tabbar_y, max(1, tw - 25), TABBAR_H, A_TAB, i))
                self.hits.append(Hit(tx + tw - 25, tabbar_y + 6, 23, TABBAR_H - 12, A_TAB_CLOSE, i))
                tx += tw
            c.unclip()

            # Far right of Tab Bar: overflow arrows (when needed) + PyCharm Inspection Widget (✓ / ⚠ N ∧ ∨)
            var ix_w = ed_x + ed_w - insp_w - 8
            if overflow:
                self._hdr_tab_icon(c, ix_w - 46, tabbar_y + 8, 20, 22, icons.ICON_CHEV_LEFT, th.text_soft, A_TAB_SCROLL_L, 0, False)
                self._hdr_tab_icon(c, ix_w - 24, tabbar_y + 8, 20, 22, icons.ICON_CHEV_RIGHT, th.text_soft, A_TAB_SCROLL_R, 0, False)
            if err_cnt + warn_cnt > 0:
                var ipx = ix_w + 6
                if err_cnt > 0:
                    icons.draw_icon(c, icons.ICON_ERROR, ipx + 5, tabbar_y + TABBAR_H // 2, 11, th.error)
                    c.text(String(err_cnt), ipx + 13, tabbar_y, 16, TABBAR_H, 11.0, 600, th.error, LEFT | VCENTER)
                    ipx += 28
                if warn_cnt > 0:
                    icons.draw_icon(c, icons.ICON_WARNING, ipx + 5, tabbar_y + TABBAR_H // 2, 11, th.warning)
                    c.text(String(warn_cnt), ipx + 13, tabbar_y, 16, TABBAR_H, 11.0, 600, th.warning, LEFT | VCENTER)
                self.hits.append(Hit(ix_w, tabbar_y + 6, insp_w - 40, 26, A_STATUS_PROBLEMS, 0))
                self._hdr_tab_icon(c, ix_w + insp_w - 38, tabbar_y + 8, 18, 22, icons.ICON_CHEV_UP, th.text_soft, A_PREV_DIAG, 0, False)
                self._hdr_tab_icon(c, ix_w + insp_w - 19, tabbar_y + 8, 18, 22, icons.ICON_CHEV_DOWN, th.text_soft, A_NEXT_DIAG, 0, False)
            else:
                self._hdr_tab_icon(c, ix_w + 2, tabbar_y + 8, 22, 22, icons.ICON_CHECK, th.success, A_STATUS_PROBLEMS, 0, False)

            # Find/replace bar
            if find_h > 0:
                self._draw_find_bar(c, ed_x, tabbar_y + TABBAR_H, ed_w, find_h)

            # Editor Scintilla + custom 14px PyCharm overlay scrollbar & Error Stripe
            var inner_x = ed_x
            var inner_w = max(40, ed_w)
            var mm_w = 82 if (self.minimap_on and inner_w >= 540) else 0
            var main_pane_w = inner_w - mm_w - VSCROLL_W
            var sb_h_pad = HSCROLL_H if (self.hscroll_width > self.hscroll_vw + 8) else 0
            var sci_draw_h = max(20, ed_sci_h - sb_h_pad)
            if self.split_on and main_pane_w >= 480:
                var half = (main_pane_w - 1) // 2
                self._place_sci(inner_x, ed_sci_y, half, sci_draw_h)
                c.line(inner_x + half, ed_sci_y, inner_x + half, ed_sci_y + ed_sci_h, th.border)
                self._place_split(inner_x + half + 1, ed_sci_y, main_pane_w - half - 1, sci_draw_h)
            else:
                self._place_sci(inner_x, ed_sci_y, main_pane_w, sci_draw_h)
                self._place_split(0, 0, 0, 0)
            self._draw_custom_scrollbars(c, inner_x, ed_sci_y, main_pane_w, ed_sci_h)
            if mm_w > 0:
                c.line(inner_x + main_pane_w + VSCROLL_W, ed_sci_y, inner_x + main_pane_w + VSCROLL_W, ed_sci_y + ed_sci_h, th.border)
                self._place_minimap(inner_x + main_pane_w + VSCROLL_W + 1, ed_sci_y, mm_w - 1, ed_sci_h)
            else:
                self._place_minimap(0, 0, 0, 0)

        # --- 7) Bottom Tool Window (flush edge-to-edge full width between stripes!)
        if self.panel_open and ph > 0 and ws_w > 0:
            c.rect(ws_x, panel_y, ws_w, ph, th.panel)
            c.line(ws_x, panel_y, ws_x + ws_w, panel_y, th.border)
            c.line(ws_x, panel_y + PANEL_HEAD_H - 1, ws_x + ws_w, panel_y + PANEL_HEAD_H - 1, th.border)
            var pnames = List[String]()
            pnames.append("Problems")
            pnames.append("Run")
            pnames.append("Terminal")
            pnames.append("Find")
            pnames.append("Git")
            pnames.append("LLVM / ASM")
            var px0 = ws_x + 10
            for i in range(len(pnames)):
                var lw = c.text_w(pnames[i], 12.0, 500)
                var badge_extra = 0
                if i == BOT_PROBLEMS and len(all_top_d) > 0:
                    badge_extra = 22
                elif i == BOT_GIT and len(self.git.files) > 0:
                    badge_extra = 22
                var item_w = lw + 18 + badge_extra
                var hov = self._cur_hov(px0, panel_y + 1, item_w, PANEL_HEAD_H - 2)
                var is_act = self.bottom_tab == i
                var col = th.text if (is_act or hov) else th.text_soft
                c.text(pnames[i], px0 + 9, panel_y, lw + 2, PANEL_HEAD_H, 12.0, 600 if is_act else 400, col, LEFT | VCENTER)
                if i == BOT_PROBLEMS and len(all_top_d) > 0:
                    var bcol = th.error if err_cnt > 0 else th.warning
                    var badge = String(len(all_top_d))
                    var bw = max(16, c.text_w(badge, 10.0, 700) + 7)
                    c.rect(px0 + 9 + lw + 4, panel_y + 9, bw, 15, with_alpha(bcol, 48), 7)
                    c.text(badge, px0 + 9 + lw + 4, panel_y + 9, bw, 15, 10.0, 700, bcol, CENTER | VCENTER)
                elif i == BOT_GIT and len(self.git.files) > 0:
                    var gbadge = String(len(self.git.files))
                    var gbw = max(16, c.text_w(gbadge, 10.0, 700) + 7)
                    c.rect(px0 + 9 + lw + 4, panel_y + 9, gbw, 15, with_alpha(th.accent, 48), 7)
                    c.text(gbadge, px0 + 9 + lw + 4, panel_y + 9, gbw, 15, 10.0, 700, th.accent, CENTER | VCENTER)
                if is_act:
                    c.rect(px0 + 4, panel_y + PANEL_HEAD_H - 3, item_w - 8, 3, th.accent, 0)
                self.hits.append(Hit(px0, panel_y + 1, item_w, PANEL_HEAD_H - 2, A_PANEL_TAB, i))
                px0 += item_w + 4

            var pbx = ws_x + ws_w - 30
            if self._cur_hov(pbx, panel_y + 6, 22, 22):
                c.rect(pbx, panel_y + 6, 22, 22, th.hover, 5)
            icons.draw_icon(c, icons.ICON_MIN, pbx + 11, panel_y + 17, 10, th.text_soft)
            self.hits.append(Hit(pbx, panel_y + 6, 22, 22, A_PANEL_CLOSE, 0))
            if self.bottom_tab == BOT_RUN:
                self._hdr_tab_icon(c, pbx - 28, panel_y + 6, 22, 22, icons.ICON_TRASH, th.text_soft, A_OUTPUT_CLEAR, 0, False)

            var cy_p = panel_y + PANEL_HEAD_H
            var ch_p = max(10, ph - PANEL_HEAD_H)
            c.clip(ws_x, cy_p, ws_w, ch_p)
            if self.bottom_tab == BOT_PROBLEMS:
                self._draw_problems_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_RUN:
                self._draw_output_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_TERMINAL:
                self._draw_terminal_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_SEARCH:
                self._draw_search_panel(c, ws_x, cy_p, ws_w, ch_p)
            elif self.bottom_tab == BOT_GIT:
                self._draw_git_panel(c, ws_x, cy_p, ws_w, ch_p)
            else:
                self._draw_emit_panel(c, ws_x, cy_p, ws_w, ch_p)
            c.unclip()

            # Generous invisible splitter hit zone centered on top 1px divider
            self.hits.append(Hit(ws_x, panel_y - 3, ws_w, 6, A_DRAG_PANEL, 0))

        # --- 8) PyCharm 2025.2.4 Status Bar (28px, 1px top hairline)
        var sy = self.h - SB_H
        c.rect(0, sy, self.w, SB_H, th.bg)
        c.line(0, sy, self.w, sy, th.border)
        var sb_cy = sy + SB_H // 2
        var sb_rx = self.w - 10

        # Far-right Problems '!' circle icon (exact match to PyCharm status bar!)
        sb_rx -= 22
        if self._cur_hov(sb_rx, sy + 3, 22, SB_H - 6):
            c.rect(sb_rx, sy + 3, 22, SB_H - 6, th.hover, 5)
        var sb_pcol = th.error if err_cnt > 0 else (th.warning if warn_cnt > 0 else th.text_soft)
        icons.draw_icon(c, icons.ICON_PROBLEMS, sb_rx + 11, sb_cy, 13, sb_pcol)
        self.hits.append(Hit(sb_rx, sy, 22, SB_H, A_STATUS_PROBLEMS, 0))
        sb_rx -= 10

        # SDK pill ("Mojo 1.4" / "Mojo SDK")
        var sdk_txt = ("Mojo 1.4" if self.sdk.runtime_found else "Mojo SDK") if self.sdk.found else "No SDK"
        var sdk_col = (th.text_soft if self.sdk.runtime_found else th.warning) if self.sdk.found else th.error
        var sdk_w = c.text_w(sdk_txt, 11.5, 400)
        sb_rx -= sdk_w
        if self._cur_hov(sb_rx - 6, sy + 3, sdk_w + 12, SB_H - 6):
            c.rect(sb_rx - 6, sy + 3, sdk_w + 12, SB_H - 6, th.hover, 5)
        c.text(sdk_txt, sb_rx, sy, sdk_w + 2, SB_H, 11.5, 400, sdk_col, LEFT | VCENTER)
        self.hits.append(Hit(sb_rx - 6, sy, sdk_w + 12, SB_H, A_EXT_LIBS, 0))
        sb_rx -= 18

        var ind_txt = "4 spaces"
        var ind_w = c.text_w(ind_txt, 11.5, 400)
        sb_rx -= ind_w
        c.text(ind_txt, sb_rx, sy, ind_w + 2, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
        sb_rx -= 18

        # Quick Theme Chooser widget (accent dot + theme name — exact PyCharm Material bar match!)
        var t_txt = th.name
        var t_w = c.text_w(t_txt, 11.5, 400)
        sb_rx -= (t_w + 22)
        if self._cur_hov(sb_rx - 4, sy + 3, t_w + 26, SB_H - 6) or self.popup_kind == POPUP_THEME:
            c.rect(sb_rx - 4, sy + 3, t_w + 26, SB_H - 6, th.hover, 5)
        c.text(t_txt, sb_rx, sy, t_w + 2, SB_H, 11.5, 400, th.text, LEFT | VCENTER)
        c.circle(sb_rx + t_w + 12, sb_cy, 5, th.accent)
        self.hits.append(Hit(sb_rx - 4, sy, t_w + 26, SB_H, A_THEME_POPUP, sb_rx + t_w // 2))
        sb_rx -= 16

        if self.project.root.byte_length() > 0:
            var bpname = self.project.name()
            var bpw = min(96, c.text_w(bpname, 11.5, 400))
            sb_rx -= (bpw + 22)
            var bcols_sb = project_badge_colors(bpname)
            icons.project_badge(c, sb_rx, sy + 6, 16, project_initials(bpname), bcols_sb[0], bcols_sb[1])
            c.text(bpname, sb_rx + 21, sy, bpw + 2, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            sb_rx -= 16

        var enc_w = c.text_w("UTF-8", 11.5, 400)
        sb_rx -= enc_w
        c.text("UTF-8", sb_rx, sy, enc_w + 2, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
        sb_rx -= 16

        if self.has_tab():
            var eol_txt = eol_label(self.tabs[self.active].eol)
            var eol_w = c.text_w(eol_txt, 11.5, 400)
            sb_rx -= eol_w
            if self._cur_hov(sb_rx - 5, sy + 3, eol_w + 10, SB_H - 6):
                c.rect(sb_rx - 5, sy + 3, eol_w + 10, SB_H - 6, th.hover, 5)
            c.text(eol_txt, sb_rx, sy, eol_w + 2, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
            self.hits.append(Hit(sb_rx - 5, sy, eol_w + 10, SB_H, A_EOL_TOGGLE, 0))
            sb_rx -= 16

            var pos_txt = String(self.tabs[self.active].line) + ":" + String(self.tabs[self.active].col)
            var pos_w = c.text_w(pos_txt, 11.5, 400)
            sb_rx -= pos_w
            if self._cur_hov(sb_rx - 5, sy + 3, pos_w + 10, SB_H - 6):
                c.rect(sb_rx - 5, sy + 3, pos_w + 10, SB_H - 6, th.hover, 5)
            c.text(pos_txt, sb_rx, sy, pos_w + 2, SB_H, 11.5, 400, th.text, LEFT | VCENTER)
            self.hits.append(Hit(sb_rx - 5, sy, pos_w + 10, SB_H, A_GOTO_OPEN, 0))
            sb_rx -= 18

        # Left status bar: exact PyCharm 2025 breadcrumbs (project › file › struct › fn)
        var lx = 12
        var max_lx = sb_rx - 8
        if self.has_tab() and self.settings.breadcrumbs:
            var pname_bc = self.project.name() if self.project.root.byte_length() > 0 else "Files"
            icons.draw_icon(c, icons.ICON_FOLDER, lx + 6, sb_cy, 12, th.text_soft)
            lx += 16
            var btw1 = c.text_w(pname_bc, 11.5, 400)
            if lx + btw1 < max_lx:
                c.text(pname_bc, lx, sy, btw1 + 4, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
                lx += btw1 + 6
            var fname = self.tabs[self.active].name
            var btw2 = c.text_w(fname, 11.5, 400)
            if lx + btw2 + 28 < max_lx:
                icons.draw_icon(c, icons.ICON_CHEV_RIGHT, lx + 2, sb_cy, 8, th.text_dim)
                lx += 10
                icons.draw_icon(c, _file_icon(fname), lx + 6, sb_cy, 12, th.text_soft)
                lx += 16
                c.text(fname, lx, sy, btw2 + 4, SB_H, 11.5, 400, th.text, LEFT | VCENTER)
                lx += btw2 + 6
            var enc = enclosing_symbol(self.outline, self.tabs[self.active].line)
            if enc[0].byte_length() > 0:
                var sw_b = c.text_w(enc[0], 11.5, 400)
                if lx + sw_b + 14 < max_lx:
                    icons.draw_icon(c, icons.ICON_CHEV_RIGHT, lx + 2, sb_cy, 8, th.text_dim)
                    lx += 10
                    c.text(enc[0], lx, sy, sw_b + 4, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
                    lx += sw_b + 6
            if enc[1].byte_length() > 0:
                var fw_b = c.text_w(enc[1] + "()", 11.5, 400)
                if lx + fw_b + 14 < max_lx:
                    icons.draw_icon(c, icons.ICON_CHEV_RIGHT, lx + 2, sb_cy, 8, th.text_dim)
                    lx += 10
                    c.text(enc[1] + "()", lx, sy, fw_b + 4, SB_H, 11.5, 400, th.text_soft, LEFT | VCENTER)
                    lx += fw_b + 10
        if self.status_msg.byte_length() > 0 and lx + 60 < max_lx:
            c.text(self.status_msg, lx + 12, sy, max_lx - lx - 12, SB_H, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

        host.frame_end(0)
        self.frame_no += 1
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()

    def _hdr_tab_icon(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, icon: Int, color: UInt32, action: Int, arg: Int, active: Bool
    ) -> None:
        if active:
            c.rect(x, y, w, h, self.theme.accent_tint, 5)
        elif self._cur_hov(x, y, w, h):
            c.rect(x, y, w, h, self.theme.hover, 5)
        icons.draw_icon(c, icon, x + w // 2, y + h // 2, 13, color)
        self.hits.append(Hit(x, y, w, h, action, arg))

    # ------------------------------------------------------- bottom panels

    def _draw_problems_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var all_p = self._all_diags()
        if len(all_p) == 0:
            c.text("No problems detected in open files.", x + 16, y + 12, w - 32, 22, 12.0, 400, th.text_dim, LEFT | VCENTER)
            return
        var vis = max(1, h // DIAG_ROW_H)
        self.diag_scroll = clamp_int(self.diag_scroll, 0, max(0, len(all_p) - vis))
        for i in range(self.diag_scroll, min(len(all_p), self.diag_scroll + vis + 1)):
            var ry = y + (i - self.diag_scroll) * DIAG_ROW_H
            if ry + DIAG_ROW_H > y + h:
                break
            var d = all_p[i].copy()
            if self._cur_hov(x, ry, w, DIAG_ROW_H):
                c.rect(x + 6, ry + 1, w - 12, DIAG_ROW_H - 2, th.hover, 5)
            var ic_col = th.error if d.severity == 0 else th.warning
            icons.draw_icon(c, icons.ICON_ERROR if d.severity == 0 else icons.ICON_WARNING, x + 18, ry + DIAG_ROW_H // 2, 12, ic_col)
            var meta = file_name(d.path) + ":" + String(d.line) + ":" + String(d.col)
            var mw = min(c.text_w(meta, 11.5, 500) + 16, max(80, w // 3))
            c.text(meta, x + 34, ry, mw, DIAG_ROW_H, 11.5, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            var fix_tag = " [Quick Fix]" if d.fix_text.byte_length() > 0 else ""
            c.text(d.message + fix_tag, x + 34 + mw, ry, max(20, w - 46 - mw), DIAG_ROW_H, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
            self.hits.append(Hit(x + 6, ry, w - 12, DIAG_ROW_H, A_DIAG, i))

    def _draw_output_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var disp = String()
        if self.job.kind != JOB_NONE:
            disp = "$ " + self.job.cmdline + "\n\n" + strip_ansi(self.job.output)
        if disp.byte_length() == 0:
            c.text("No output yet. Press F5 to run or Ctrl+B to build.", x + 16, y + 12, w - 32, 22, 12.0, 400, th.text_dim, LEFT | VCENTER)
            return
        var lines = split_lines(disp)
        var nl = len(lines)
        while nl > 0 and lines[nl - 1].byte_length() == 0:
            nl -= 1
        var line_h = 17
        var rows = max(1, (h - 10) // line_h)
        var max_scroll = max(0, nl - rows)
        if self.output_stick:
            self.output_scroll = max_scroll
        else:
            self.output_scroll = clamp_int(self.output_scroll, 0, max_scroll)
        var ly = y + 6
        for i in range(self.output_scroll, min(nl, self.output_scroll + rows + 1)):
            var line = trim_cr(lines[i])
            var col = th.text
            if str_find(line, "error:") >= 0 or str_find(line, "error[") >= 0:
                col = th.error
            elif str_find(line, "warning:") >= 0:
                col = th.warning
            elif line.startswith("[moJoJo]"):
                col = th.accent
            elif line.startswith("$ "):
                col = th.text_dim
            c.text(line, x + 14, ly, w - 28, line_h, 12.0, 400, col, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            ly += line_h
            if ly > y + h:
                break

    def _draw_terminal_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var bar_h = 26
        var sh_lbl = "PowerShell" if self.settings.shell == 1 else "cmd.exe"
        c.text(sh_lbl, x + 12, y + 2, 86, bar_h, 11.0, 600, th.text_soft, LEFT | VCENTER)
        self._btn(c, x + 100, y + 3, 74, 20, A_TERM_SHELL, 0, "Switch", 0, 0, True)
        self._btn(c, x + 180, y + 3, 60, 20, A_TERM_CLEAR, 0, "Clear", 0, 0, True)
        self._btn(c, x + 246, y + 3, 68, 20, A_TERM_RESTART, 0, "Restart", 0, 0, True)
        c.line(x + 8, y + bar_h, x + w - 8, y + bar_h, th.border_soft)

        var ty = y + bar_h + 2
        var th_h = max(24, h - bar_h - 4)
        if not self.term_on:
            c.text("Click here to start " + sh_lbl + " in project folder.", x + 16, ty + 10, w - 32, 22, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self.hits.append(Hit(x, ty, w, th_h, A_TERM_START, 0))
            return
        var line_h = 17
        var input_h = 26
        var out_h = max(16, th_h - input_h - 4)
        var approx_cols = max(30, (w - 28) // 7)
        var approx_rows = max(6, out_h // line_h)
        if approx_cols != self.term_cols or approx_rows != self.term_rows:
            self.term_cols = approx_cols
            self.term_rows = approx_rows
            host.term_resize(approx_cols, approx_rows)
        var lines = split_lines(self.term_out)
        var nl = len(lines)
        while nl > 0 and lines[nl - 1].byte_length() == 0:
            nl -= 1
        var rows = max(1, (out_h - 4) // line_h)
        var max_scroll = max(0, nl - rows)
        if self.term_stick:
            self.term_scroll = max_scroll
        else:
            self.term_scroll = clamp_int(self.term_scroll, 0, max_scroll)
        var ly = ty + 2
        for i in range(self.term_scroll, min(nl, self.term_scroll + rows)):
            c.text(trim_cr(lines[i]), x + 12, ly, w - 24, line_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            ly += line_h
        var iy = y + h - input_h - 2
        c.rect(x + 8, iy, w - 16, input_h, th.editor_bg, 6)
        c.outline(x + 8, iy, w - 16, input_h, th.accent if self.term_focus else th.border, 6)
        var prompt = "> " + self.term_input
        c.text(prompt, x + 14, iy, w - 28, input_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if self.term_focus and (self.frame_no // 30) % 2 == 0:
            var cx = min(x + w - 16, x + 14 + c.text_w(prompt, 12.0, 400, FONT_MONO) + 1)
            c.rect(cx, iy + 6, 2, input_h - 12, th.accent, 1)
        self.hits.append(Hit(x + 8, iy, w - 16, input_h, A_TERM_FIELD, 0))

    def _term_poll(mut self) -> None:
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
            self.term_out = strip_ansi(self.term_raw)
            if self.term_out.byte_length() > 160000:
                self.term_out = substr(self.term_out, self.term_out.byte_length() - 100000, self.term_out.byte_length())
            if self.term_raw.byte_length() > 260000:
                self.term_raw = substr(self.term_raw, self.term_raw.byte_length() - 140000, self.term_raw.byte_length())
            self.term_stick = True
            self.dirty = True
        if not host.term_running():
            self.term_on = False
            self.term_out += "\n[terminal exited]\n"
            self.dirty = True

    def _term_start(mut self) -> None:
        if self.term_on:
            return
        var cwd = self.project.root if self.project.root.byte_length() > 0 else host.fs_config_dir()
        if host.term_start_ex(cwd, self.term_cols, self.term_rows, self.settings.shell):
            self.term_on = True
            self.term_focus = True
            self.term_out = ""
            self.term_raw = ""
            self.term_input = ""
            self.term_stick = True
            host.focus_main()
            self.dirty = True
        else:
            self.term_out = "[moJoJo] ConPTY unavailable.\n"
            self.dirty = True

    def _term_send(mut self) -> None:
        if not self.term_on:
            self._term_start()
            return
        if self.term_input.byte_length() > 0:
            self.term_history.append(self.term_input)
            if len(self.term_history) > 100:
                var keep = List[String]()
                for k in range(1, len(self.term_history)):
                    keep.append(self.term_history[k])
                self.term_history = keep^
        self.term_hist_idx = -1
        _ = host.term_write(self.term_input + "\r")
        self.term_input = ""
        self.term_stick = True
        self.dirty = True

    def _draw_search_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        var fy = y + 6
        var fx = x + 12
        var row_h = 26
        var fw = min(300, max(120, w - 260))
        self._find_field(c, fx, fy, fw, row_h, A_SEARCH_FIELD, self.search_text.copy(), self.search_focus, "Find in project...")
        var bx = fx + fw + 6
        var case_hov = self._cur_hov(bx, fy, 30, row_h)
        c.rect(bx, fy, 30, row_h, th.accent_tint if self.search_case else (th.hover if case_hov else th.surface), 5)
        c.outline(bx, fy, 30, row_h, th.accent if self.search_case else th.border, 5)
        c.text("Aa", bx, fy, 30, row_h, 11.5, 600, th.accent if self.search_case else th.text_soft, CENTER | VCENTER)
        self.hits.append(Hit(bx, fy, 30, row_h, A_SEARCH_CASE, 0))
        bx += 36
        self._btn(c, bx, fy, 62, row_h, A_SEARCH_RUN, 0, "Search", 0, 1, True)
        bx += 68
        self._btn(c, bx, fy, 54, row_h, A_SEARCH_CLEAR, 0, "Clear", 0, 0, True)
        bx += 62
        if self.search_msg.byte_length() > 0:
            c.text(self.search_msg, bx, fy, max(40, x + w - 14 - bx), row_h, 11.5, 500, th.text_soft, LEFT | VCENTER | ELLIPSIS)
        var list_y = fy + row_h + 6
        var list_h = y + h - list_y - 4
        if list_h <= 0:
            return
        var line_h = 19
        var rows = max(1, list_h // line_h)
        var total = len(self.search_matches)
        if total > 0:
            self.search_scroll = clamp_int(self.search_scroll, 0, max(0, total - rows))
            var ly = list_y
            for i in range(self.search_scroll, min(total, self.search_scroll + rows)):
                var m = self.search_matches[i].copy()
                if self._cur_hov(x + 6, ly, w - 12, line_h):
                    c.rect(x + 6, ly, w - 12, line_h, th.hover, 4)
                var meta = file_name(m.path) + ":" + String(m.line)
                var mw2 = min(c.text_w(meta, 11.5, 500) + 14, max(80, w // 3))
                c.text(meta, x + 14, ly, mw2, line_h, 11.5, 500, th.accent, LEFT | VCENTER | ELLIPSIS)
                c.text(str_strip(m.text), x + 14 + mw2, ly, max(20, w - 24 - mw2), line_h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                self.hits.append(Hit(x + 6, ly, w - 12, line_h, A_SEARCH_HIT, i))
                ly += line_h

    def _draw_checkbox(mut self, c: Canvas, x: Int, y: Int, checked: Bool, action: Int, arg: Int) -> None:
        var th = self.theme.copy()
        c.rect(x, y, 14, 14, th.accent if checked else th.editor_bg, 3)
        c.outline(x, y, 14, 14, th.accent if checked else th.border, 3)
        if checked:
            icons.draw_icon(c, icons.ICON_CHECK, x + 7, y + 7, 9, th.accent_fg)
        self.hits.append(Hit(x - 2, y - 2, 18, 18, action, arg))

    def _draw_commit_sidebar(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        """PyCharm-identical Commit Left Tool Window (toolbar, Changes tree, Amend, Commit & Push)."""
        var th = self.theme.copy()
        if not self.git.is_repo:
            c.text("Not a Git repository", x + 14, y + 14, w - 28, 22, 12.0, 500, th.text_soft, LEFT | VCENTER)
            self._btn(c, x + 14, y + 42, min(140, w - 28), 26, A_GIT_REFRESH, 0, "Refresh", icons.ICON_REFRESH, 0, True)
            return

        # Mini toolbar row (Refresh, Rollback, Pull, Push)
        var tb_h = 30
        self._hdr_tab_icon(c, x + 8, y + 4, 24, 22, icons.ICON_REFRESH, th.text_soft, A_GIT_REFRESH, 0, False)
        self._hdr_tab_icon(c, x + 36, y + 4, 24, 22, icons.ICON_TRASH, th.text_soft, A_GIT_ROLLBACK, 0, False)
        self._btn(c, x + 66, y + 4, 46, 22, A_GIT_PULL, 0, "Pull", 0, 0, True)
        self._btn(c, x + 116, y + 4, 48, 22, A_GIT_PUSH, 0, "Push", 0, 0, True)
        c.line(x, y + tb_h, x + w, y + tb_h, th.border_soft)

        # Changes group header with select-all checkbox
        var grp_y = y + tb_h + 4
        var all_chk = len(self.git.files) > 0
        for k in range(len(self.git.files)):
            if not self.git.files[k].checked:
                all_chk = False
                break
        c.rect(x, grp_y, w, 24, with_alpha(th.active, 65), 0)
        c.rect(x, grp_y, 3, 24, th.accent, 0)
        icons.draw_icon(c, icons.ICON_CHEV_DOWN, x + 13, grp_y + 12, 8, th.text_soft)
        self._draw_checkbox(c, x + 22, grp_y + 5, all_chk, A_GIT_CHECK_ALL, 0)
        c.text("Changes", x + 42, grp_y, 62, 24, 12.0, 600, th.text, LEFT | VCENTER)
        c.text(String(len(self.git.files)) + " files", x + 104, grp_y, max(20, w - 112), 24, 11.0, 400, th.text_dim, LEFT | VCENTER)

        # Bottom commit box geometry (~166px)
        var box_h = 166
        var box_y = y + h - box_h
        var list_y = grp_y + 26
        var list_h = max(24, box_y - list_y - 4)
        if len(self.git.files) == 0:
            c.text("Working tree clean", x + 18, list_y + 8, w - 32, 20, 12.0, 400, th.success, LEFT | VCENTER)
        else:
            var row_h = 24
            var vis = max(1, list_h // row_h)
            self.git_scroll = clamp_int(self.git_scroll, 0, max(0, len(self.git.files) - vis))
            for i in range(self.git_scroll, min(len(self.git.files), self.git_scroll + vis)):
                var ry = list_y + (i - self.git_scroll) * row_h
                var gf = self.git.files[i].copy()
                var sel = i == self.git_sel
                if sel:
                    c.rect(x, ry, w, row_h, th.active, 0)
                elif self._cur_hov(x, ry, w, row_h):
                    c.rect(x, ry, w, row_h, th.hover, 0)
                self._draw_checkbox(c, x + 22, ry + 5, gf.checked, A_GIT_CHECK, i)
                var fnm = file_name(gf.path)
                var fdir = dir_name(gf.path)
                icons.draw_icon(c, _file_icon(fnm), x + 48, ry + 12, 13, th.text_soft)
                var fc = th.accent
                if gf.code == "A" or gf.code == "?":
                    fc = th.success
                elif gf.code == "D":
                    fc = th.error
                var fnw = min(c.text_w(fnm, 12.0, 500), max(40, w - 70))
                c.text(fnm, x + 59, ry, fnw + 4, row_h, 12.0, 500, fc, LEFT | VCENTER | ELLIPSIS)
                if fdir.byte_length() > 0 and x + 65 + fnw < x + w - 12:
                    c.text(fdir, x + 65 + fnw, ry, max(10, x + w - (x + 65 + fnw) - 8), row_h, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                self.hits.append(Hit(x + 40, ry, max(20, w - 42), row_h, A_GIT_FILE, i))

        # Lower Commit section (Amend checkbox + Commit message textarea + Commit / Commit and Push)
        c.line(x, box_y, x + w, box_y, th.border)
        self._draw_checkbox(c, x + 12, box_y + 10, self.git_amend, A_GIT_AMEND, 0)
        c.text("Amend", x + 32, box_y + 7, 80, 20, 12.0, 400, th.text, LEFT | VCENTER)
        self.hits.append(Hit(x + 30, box_y + 7, 64, 20, A_GIT_AMEND, 0))

        # Multi-line style Commit Message box
        var my = box_y + 34
        var mh = 82
        c.rect(x + 10, my, w - 20, mh, th.editor_bg, 6)
        c.outline(x + 10, my, w - 20, mh, th.accent if self.git_msg_focus else th.border, 6)
        if self.git_msg_text.byte_length() == 0:
            c.text("Commit message...", x + 18, my + 8, w - 36, mh - 16, 12.0, 400, th.text_dim, LEFT | WRAP)
        else:
            c.text(self.git_msg_text, x + 18, my + 8, w - 36, mh - 16, 12.0, 400, th.text, LEFT | WRAP)
        if self.git_msg_focus and (self.frame_no // 30) % 2 == 0:
            var cx = min(x + w - 18, x + 18 + c.text_w(self.git_msg_text, 12.0, 400) + 1)
            c.rect(cx, my + 10, 2, 16, th.accent, 1)
        self.hits.append(Hit(x + 10, my, w - 20, mh, A_GIT_MSG_FIELD, 0))

        # Commit & Commit and Push buttons (exact PyCharm Commit bar!)
        var by = my + mh + 10
        var has_chg = len(self.git.files) > 0 or self.git_amend
        var bw1 = max(68, (w - 28) * 38 // 100)
        var bw2 = max(84, w - 28 - bw1)
        self._btn(c, x + 10, by, bw1, 28, A_GIT_COMMIT, 0, "Commit", 0, 1, has_chg)
        self._btn(c, x + 18 + bw1, by, bw2, 28, A_GIT_COMMIT_PUSH, 0, "Commit & Push", 0, 0, has_chg)

    def _reload_clean_tabs_after_git(mut self) -> None:
        for k in range(len(self.tabs)):
            var p = self.tabs[k].path
            if p.byte_length() > 0 and not self.tabs[k].dirty and host.fs_exists(p):
                if host.fs_is_binary(p) != 0:
                    continue
                var fresh = strip_bom(host.fs_read(p))
                self.tabs[k].text = fresh
                self.tabs[k].mtime = host.fs_mtime(p)
                if k == self.active:
                    scintilla.set_text(fresh)
                    self.refresh_lex()

    def _open_git_branches_popup(mut self, anchor_x: Int, mode: Int = 0) -> None:
        if not self.git.is_repo:
            self._refresh_git_now()
            if not self.git.is_repo:
                self.status_msg = "Not a Git repository"
                self.dirty = True
                return
        if self.popup_kind == POPUP_GIT_BRANCHES and mode == 0:
            self.close_popup()
            return
        if self.popup_kind > 0:
            host.popup_hide()
        self._refresh_git_now()
        self.git_popup_query = ""
        self.git_popup_mode = mode
        self.git_popup_input = ""
        self.git_popup_msg = ""
        self.git_popup_scroll = 0
        self.popup_kind = POPUP_GIT_BRANCHES
        self.popup_hot = -1
        self.popup_w = 348
        self.popup_h = min(468, max(320, self.h - HEADER_H - 44))
        var px = anchor_x if anchor_x > 0 else 180
        self.popup_x = clamp_int(px, 8, max(8, self.w - self.popup_w - 8))
        self.popup_y = HEADER_H + 2
        host.popup_show(self.popup_x, self.popup_y, self.popup_w, self.popup_h)
        host.focus_main()
        self.draw_popup()
        self.dirty = True

    def _git_popup_submit(mut self) -> None:
        var val = str_strip(self.git_popup_input)
        if val.byte_length() == 0:
            self.git_popup_msg = "Enter a name first"
            self.draw_popup()
            return
        if self.git_popup_mode == 1:
            var r = git_create_branch(self.project.root, val)
            if r[0]:
                self.status_msg = r[1]
                self.close_popup()
                self._refresh_git_now()
                self.project.refresh()
                self._reload_clean_tabs_after_git()
                self.dirty = True
            else:
                self.git_popup_msg = r[1]
                self.draw_popup()
        elif self.git_popup_mode == 2:
            var r = git_checkout_branch(self.project.root, val)
            if r[0]:
                self.status_msg = r[1]
                self.close_popup()
                self._refresh_git_now()
                self.project.refresh()
                self._reload_clean_tabs_after_git()
                self.dirty = True
            else:
                self.git_popup_msg = r[1]
                self.draw_popup()

    def _draw_git_branches_popup(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)

        # Inline New Branch / Checkout Tag or Revision mode
        if self.git_popup_mode != 0:
            var back_hov = self.popup_mx >= 8 and self.popup_mx < 96 and self.popup_my >= 8 and self.popup_my < 32
            if back_hov:
                c.rect(8, 8, 86, 24, th.hover, 5)
            icons.draw_icon(c, icons.ICON_CHEV_RIGHT, 18, 20, 9, th.text_soft)
            c.text("Branches", 28, 8, 64, 24, 12.0, 500, th.text_soft, LEFT | VCENTER)
            self.popup_hits.append(Hit(8, 8, 86, 24, A_GIT_POPUP_BACK, 0))
            c.line(0, 38, pw, 38, th.border_soft)

            var heading = "New Branch" if self.git_popup_mode == 1 else "Checkout Tag or Revision"
            var ph_txt = "feature/my-branch" if self.git_popup_mode == 1 else "v1.0.0 or commit hash"
            var btn_txt = "Create" if self.git_popup_mode == 1 else "Checkout"
            c.text(heading, 16, 50, pw - 32, 22, 13.5, 600, th.text, LEFT | VCENTER)
            c.text("From current HEAD (" + self.git.branch + ")", 16, 72, pw - 32, 18, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

            # Input box
            c.rect(16, 100, pw - 32, 32, th.surface, 6)
            c.outline(16, 100, pw - 32, 32, th.accent, 6)
            if self.git_popup_input.byte_length() > 0:
                c.text(self.git_popup_input, 26, 100, pw - 54, 32, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                var tw = min(pw - 60, c.text_w(self.git_popup_input, 12.5, 400, FONT_MONO))
                c.line(27 + tw, 107, 27 + tw, 125, th.accent, 2)
            else:
                c.text(ph_txt, 26, 100, pw - 54, 32, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                c.line(26, 107, 26, 125, th.accent, 2)

            if self.git_popup_msg.byte_length() > 0:
                c.text(self.git_popup_msg, 16, 140, pw - 32, 36, 11.5, 400, th.error, LEFT | WRAP)

            # Action buttons
            var bx1 = pw - 16 - 92
            var bx0 = bx1 - 76
            var by = 186
            var h_ok = self.popup_mx >= bx1 and self.popup_mx < bx1 + 92 and self.popup_my >= by and self.popup_my < by + 28
            c.rect(bx1, by, 92, 28, with_alpha(th.accent, 220) if h_ok else th.accent, 6)
            c.text(btn_txt, bx1, by, 92, 28, 12.0, 600, 0xFFFFFFFF, CENTER | VCENTER)
            self.popup_hits.append(Hit(bx1, by, 92, 28, A_GIT_POPUP_SUBMIT, 0))

            var h_can = self.popup_mx >= bx0 and self.popup_mx < bx0 + 68 and self.popup_my >= by and self.popup_my < by + 28
            c.rect(bx0, by, 68, 28, th.hover if h_can else th.surface, 6)
            c.outline(bx0, by, 68, 28, th.border, 6)
            c.text("Cancel", bx0, by, 68, 28, 12.0, 400, th.text_soft, CENTER | VCENTER)
            self.popup_hits.append(Hit(bx0, by, 68, 28, A_GIT_POPUP_BACK, 0))
            return

        # --- Top Search Bar (PyCharm Git Branches Popup) ---
        var sbar_h = 38
        icons.draw_icon(c, icons.ICON_SEARCH, 19, 19, 13, th.text_dim)
        if self.git_popup_query.byte_length() > 0:
            c.text(self.git_popup_query, 34, 4, pw - 102, 30, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
            var qw = min(pw - 108, c.text_w(self.git_popup_query, 12.5, 400))
            c.line(35 + qw, 10, 35 + qw, 28, th.accent, 2)
        else:
            c.text("Search branches and actions", 34, 4, pw - 102, 30, 12.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(8, 4, pw - 74, 30, A_GIT_POPUP_SEARCH, 0))

        # Top-right Fetch & Settings icon buttons
        var fx = pw - 62
        if self.popup_mx >= fx and self.popup_mx < fx + 26 and self.popup_my >= 6 and self.popup_my < 32:
            c.rect(fx, 6, 26, 26, th.hover, 5)
        icons.draw_icon(c, icons.ICON_REFRESH, fx + 13, 19, 13, th.text_soft)
        self.popup_hits.append(Hit(fx, 6, 26, 26, A_GIT_FETCH, 0))

        var sx = pw - 33
        if self.popup_mx >= sx and self.popup_mx < sx + 26 and self.popup_my >= 6 and self.popup_my < 32:
            c.rect(sx, 6, 26, 26, th.hover, 5)
        icons.draw_icon(c, icons.ICON_GEAR, sx + 13, 19, 13, th.text_soft)
        self.popup_hits.append(Hit(sx, 6, 26, 26, A_SETTINGS, 0))
        c.line(0, sbar_h, pw, sbar_h, th.border_soft)

        # Build flat virtual rows for smooth scrolling
        var r_kind = List[Int]()
        var r_label = List[String]()
        var r_right = List[String]()
        var r_act = List[Int]()
        var r_arg = List[Int]()
        var r_icon = List[Int]()  # 1=pull, 2=commit, 3=push, 4=plus, 5=none, 6=head_tag, 7=branch

        var q = str_strip(self.git_popup_query).lower()
        var acts_added = 0
        if q.byte_length() == 0 or str_find("update project pull", q) >= 0:
            r_kind.append(0)
            r_label.append("Update Project...")
            r_right.append("Ctrl+T")
            r_act.append(A_GIT_PULL)
            r_arg.append(0)
            r_icon.append(1)
            acts_added += 1
        if q.byte_length() == 0 or str_find("commit", q) >= 0:
            r_kind.append(0)
            r_label.append("Commit...")
            r_right.append("")
            r_act.append(A_GIT_OPEN_COMMIT)
            r_arg.append(0)
            r_icon.append(2)
            acts_added += 1
        if q.byte_length() == 0 or str_find("push", q) >= 0:
            r_kind.append(0)
            r_label.append("Push...")
            r_right.append("")
            r_act.append(A_GIT_PUSH)
            r_arg.append(0)
            r_icon.append(3)
            acts_added += 1
        if acts_added > 0 and q.byte_length() == 0:
            r_kind.append(1)
            r_label.append("")
            r_right.append("")
            r_act.append(A_NONE)
            r_arg.append(0)
            r_icon.append(0)
        if q.byte_length() == 0 or str_find("new branch create", q) >= 0:
            r_kind.append(0)
            r_label.append("New Branch...")
            r_right.append("Ctrl+Alt+N")
            r_act.append(A_GIT_POPUP_NEW_BRANCH)
            r_arg.append(0)
            r_icon.append(4)
        if q.byte_length() == 0 or str_find("checkout tag revision", q) >= 0:
            r_kind.append(0)
            r_label.append("Checkout Tag or Revision...")
            r_right.append("")
            r_act.append(A_GIT_POPUP_CHECKOUT_REF)
            r_arg.append(0)
            r_icon.append(5)
        if q.byte_length() == 0:
            r_kind.append(1)
            r_label.append("")
            r_right.append("")
            r_act.append(A_NONE)
            r_arg.append(0)
            r_icon.append(0)

        # Local branches section
        r_kind.append(2)
        r_label.append("Local")
        r_right.append("1" if self.git_popup_local_open else "0")
        r_act.append(A_GIT_POPUP_LOCAL_TOGGLE)
        r_arg.append(0)
        r_icon.append(0)
        if self.git_popup_local_open or q.byte_length() > 0:
            for i in range(len(self.git.local_branches)):
                var bn = self.git.local_branches[i]
                if q.byte_length() > 0 and str_find(bn.lower(), q) < 0:
                    continue
                var is_cur = bn == self.git.branch
                r_kind.append(3)
                r_label.append(bn)
                r_right.append(git_local_upstream(bn, self.git.remote_branches))
                r_act.append(A_GIT_CHECKOUT_LOCAL)
                r_arg.append(i)
                r_icon.append(6 if is_cur else 7)

        # Remote branches section
        if len(self.git.remote_branches) > 0:
            r_kind.append(2)
            r_label.append("Remote")
            r_right.append("1" if self.git_popup_remote_open else "0")
            r_act.append(A_GIT_POPUP_REMOTE_TOGGLE)
            r_arg.append(0)
            r_icon.append(0)
            if self.git_popup_remote_open or q.byte_length() > 0:
                for i in range(len(self.git.remote_branches)):
                    var rbn = self.git.remote_branches[i]
                    if q.byte_length() > 0 and str_find(rbn.lower(), q) < 0:
                        continue
                    r_kind.append(4)
                    r_label.append(rbn)
                    r_right.append("")
                    r_act.append(A_GIT_CHECKOUT_REMOTE)
                    r_arg.append(i)
                    r_icon.append(7)

        # Render visible rows
        var list_y0 = sbar_h + 6
        var list_h = ph - list_y0 - 8
        var row_h = 28
        var max_vis = max(1, list_h // row_h)
        var total = len(r_kind)
        self.git_popup_scroll = clamp_int(self.git_popup_scroll, 0, max(0, total - max_vis))
        var yy = list_y0
        var end_i = min(total, self.git_popup_scroll + max_vis + 2)
        for ri in range(self.git_popup_scroll, end_i):
            var rk = r_kind[ri]
            var rh = 9 if rk == 1 else (24 if rk == 2 else row_h)
            if yy + rh > ph - 6:
                break
            if rk == 1:
                c.line(12, yy + 4, pw - 12, yy + 4, th.border_soft)
                yy += rh
                continue
            var hov = self.popup_mx >= 6 and self.popup_mx < pw - 10 and self.popup_my >= yy and self.popup_my < yy + rh
            if rk == 2:
                if hov:
                    c.rect(6, yy, pw - 16, rh, th.hover, 5)
                var is_open = r_right[ri] == "1"
                icons.draw_icon(c, icons.ICON_CHEV_DOWN if is_open else icons.ICON_CHEV_RIGHT, 18, yy + rh // 2, 8, th.text_dim)
                c.text(r_label[ri], 28, yy, pw - 44, rh, 11.5, 600, th.text_dim, LEFT | VCENTER)
                self.popup_hits.append(Hit(6, yy, pw - 16, rh, r_act[ri], r_arg[ri]))
            else:
                var is_cur_branch = r_icon[ri] == 6
                if hov:
                    c.rect(6, yy, pw - 16, rh, th.active, 6)
                elif is_cur_branch:
                    c.rect(6, yy, pw - 16, rh, with_alpha(th.accent, 22), 6)
                if is_cur_branch:
                    c.rect(10, yy + 5, 3, rh - 10, th.accent, 1)
                var ic = r_icon[ri]
                var icx = 26 if (rk == 3 or rk == 4) else 22
                var icy = yy + rh // 2
                if ic == 1:  # Update Project (↙ arrow)
                    c.line(icx + 4, icy - 4, icx - 4, icy + 4, th.text_soft, 1)
                    c.line(icx - 4, icy + 4, icx + 1, icy + 4, th.text_soft, 1)
                    c.line(icx - 4, icy + 4, icx - 4, icy - 1, th.text_soft, 1)
                elif ic == 2:  # Commit (○─ node)
                    c.line(icx - 6, icy, icx - 3, icy, th.text_soft, 1)
                    c.circle(icx, icy, 3, th.text_soft, 1)
                    c.line(icx + 3, icy, icx + 6, icy, th.text_soft, 1)
                elif ic == 3:  # Push (↗ arrow)
                    c.line(icx - 4, icy + 4, icx + 4, icy - 4, th.text_soft, 1)
                    c.line(icx + 4, icy - 4, icx - 1, icy - 4, th.text_soft, 1)
                    c.line(icx + 4, icy - 4, icx + 4, icy + 1, th.text_soft, 1)
                elif ic == 4:  # New Branch (+)
                    c.line(icx - 4, icy, icx + 4, icy, th.text_soft, 1)
                    c.line(icx, icy - 4, icx, icy + 4, th.text_soft, 1)
                elif ic == 6:  # Active branch golden tag icon
                    var gold: UInt32 = 0xFFE5A93C
                    c.rect(icx - 4, icy - 4, 8, 8, gold, 2)
                    c.circle(icx - 1, icy, 1, th.panel_alt)
                elif ic == 7:  # Branch icon
                    icons.draw_icon(c, icons.ICON_GIT, icx, icy, 12, th.text_soft)

                var tx = 40 if (rk == 3 or rk == 4) else 36
                var rt = r_right[ri]
                var rw_txt = 0
                if rt.byte_length() > 0:
                    rw_txt = min(132, c.text_w(rt, 11.5, 400) + 18)
                    var rx_txt = pw - 16 - rw_txt
                    c.text(rt, rx_txt, yy, rw_txt - (14 if rk == 3 else 4), rh, 11.5, 400, th.text_dim, RIGHT | VCENTER | ELLIPSIS)
                if rk == 3 or (rk == 4 and hov):
                    icons.draw_icon(c, icons.ICON_CHEV_RIGHT, pw - 18, icy, 8, th.text_dim)
                c.text(
                    r_label[ri],
                    tx,
                    yy,
                    max(40, pw - tx - rw_txt - 22),
                    rh,
                    12.5,
                    600 if is_cur_branch else 400,
                    th.text,
                    LEFT | VCENTER | ELLIPSIS,
                )
                self.popup_hits.append(Hit(6, yy, pw - 16, rh, r_act[ri], r_arg[ri]))
            yy += rh

        # Scrollbar thumb when list overflows
        if total > max_vis:
            var track_h = ph - list_y0 - 10
            var thumb_h = max(24, (track_h * max_vis) // max(1, total))
            var thumb_y = list_y0 + ((track_h - thumb_h) * self.git_popup_scroll) // max(1, total - max_vis)
            c.rect(pw - 7, thumb_y, 4, thumb_h, with_alpha(th.text_dim, 110), 2)

    def _draw_git_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        """Exact 3-pane PyCharm Git Log: Branches | Searchable Commit Graph | Commit Changes & Details."""
        var th = self.theme.copy()
        if not self.git.is_repo:
            c.text("Open a Git repository folder to inspect branches, commit graph, and history.", x + 16, y + 14, w - 32, 22, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self._btn(c, x + 16, y + 44, 88, 26, A_GIT_REFRESH, 0, "Refresh", icons.ICON_REFRESH, 0, True)
            return

        # --- Pane 1: Branches Tree (Left, 196px)
        var bw = 196 if w >= 720 else 150
        c.rect(x, y, bw, h, th.bg)
        c.line(x + bw, y, x + bw, y + h, th.border)
        var by = y + 8
        var head_sel = self.git_branch_filter.byte_length() == 0
        if head_sel:
            c.rect(x + 6, by, bw - 12, 22, th.active, 4)
        elif self._cur_hov(x + 6, by, bw - 12, 22):
            c.rect(x + 6, by, bw - 12, 22, th.hover, 4)
        c.text("HEAD (" + self.git.branch + ")", x + 14, by, bw - 24, 22, 11.5, 600 if head_sel else 400, th.text if head_sel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
        self.hits.append(Hit(x + 6, by, bw - 12, 22, A_GIT_BRANCH_PICK, -1))
        by += 26

        # Local branches group
        if self._cur_hov(x + 6, by, bw - 12, 22):
            c.rect(x + 6, by, bw - 12, 22, th.hover, 4)
        icons.draw_icon(c, icons.ICON_CHEV_DOWN if self.git_local_open else icons.ICON_CHEV_RIGHT, x + 14, by + 11, 8, th.text_dim)
        c.text("Local", x + 24, by, bw - 34, 22, 11.5, 600, th.text_soft, LEFT | VCENTER)
        self.hits.append(Hit(x + 6, by, bw - 12, 22, A_GIT_LOCAL_TOGGLE, 0))
        by += 23
        if self.git_local_open:
            for i in range(len(self.git.local_branches)):
                if by + 22 > y + h - 28:
                    break
                var bn = self.git.local_branches[i]
                var bsel = self.git_branch_filter == bn
                if bsel:
                    c.rect(x + 12, by, bw - 18, 22, th.active, 4)
                elif self._cur_hov(x + 12, by, bw - 18, 22):
                    c.rect(x + 12, by, bw - 18, 22, th.hover, 4)
                icons.draw_icon(c, icons.ICON_GIT, x + 22, by + 11, 11, th.accent if bn == self.git.branch else th.text_dim)
                c.text(bn, x + 32, by, bw - 40, 22, 11.5, 500 if bsel else 400, th.text if bsel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                self.hits.append(Hit(x + 12, by, bw - 18, 22, A_GIT_BRANCH_PICK, i))
                by += 22

        # Remote branches group
        if by + 24 < y + h:
            by += 4
            if self._cur_hov(x + 6, by, bw - 12, 22):
                c.rect(x + 6, by, bw - 12, 22, th.hover, 4)
            icons.draw_icon(c, icons.ICON_CHEV_DOWN if self.git_remote_open else icons.ICON_CHEV_RIGHT, x + 14, by + 11, 8, th.text_dim)
            c.text("Remote", x + 24, by, bw - 34, 22, 11.5, 600, th.text_soft, LEFT | VCENTER)
            self.hits.append(Hit(x + 6, by, bw - 12, 22, A_GIT_REMOTE_TOGGLE, 0))
            by += 23
            if self.git_remote_open:
                var base_i = len(self.git.local_branches)
                for i in range(len(self.git.remote_branches)):
                    if by + 22 > y + h - 4:
                        break
                    var bn = self.git.remote_branches[i]
                    var bsel = self.git_branch_filter == bn
                    if bsel:
                        c.rect(x + 12, by, bw - 18, 22, th.active, 4)
                    elif self._cur_hov(x + 12, by, bw - 18, 22):
                        c.rect(x + 12, by, bw - 18, 22, th.hover, 4)
                    icons.draw_icon(c, icons.ICON_GIT, x + 22, by + 11, 11, th.text_dim)
                    c.text(bn, x + 32, by, bw - 40, 22, 11.5, 500 if bsel else 400, th.text if bsel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                    self.hits.append(Hit(x + 12, by, bw - 18, 22, A_GIT_BRANCH_PICK, base_i + i))
                    by += 22

        # --- Pane 3 width (Right: Commit Changes + Details)
        var rw = 270 if w >= 780 else (210 if w >= 620 else 0)
        var cx = x + bw + 1
        var cw = max(160, w - bw - rw - 2)

        # --- Pane 2: Center Searchable Commit Graph Table
        var bar_h = 32
        c.rect(cx, y, cw, bar_h, th.panel)
        c.line(cx, y + bar_h, cx + cw, y + bar_h, th.border_soft)
        var fw = min(220, max(90, cw - 204))
        self._find_field(c, cx + 8, y + 4, fw, 24, A_GIT_LOG_FILTER, self.git_log_filter.copy(), self.git_log_filter_focus, "Text or hash...")
        var bx = cx + 14 + fw
        self._btn(c, bx, y + 4, 62, 24, A_GIT_REFRESH, 0, "Refresh", 0, 0, True)
        self._btn(c, bx + 66, y + 4, 48, 24, A_GIT_PULL, 0, "Pull", 0, 0, True)
        self._btn(c, bx + 118, y + 4, 48, 24, A_GIT_PUSH, 0, "Push", 0, 0, True)

        # Filter commits by search text
        var fidxs = List[Int]()
        var fl = str_strip(self.git_log_filter).lower()
        for k in range(len(self.git.commits)):
            var cm = self.git.commits[k].copy()
            if fl.byte_length() > 0:
                if str_find(cm.subject.lower(), fl) < 0 and str_find(cm.hash.lower(), fl) < 0 and str_find(cm.author.lower(), fl) < 0 and str_find(cm.refs.lower(), fl) < 0:
                    continue
            fidxs.append(k)

        # Compute clean multi-lane topology for filtered commits (up to 4 lanes)
        var lane_of = List[Int]()
        var merge_to = List[Int]()
        var active_mask = List[Int]()
        var lane_tips = List[String]()
        for _ in range(4):
            lane_tips.append("")
        var max_lane = 0
        for fi in range(len(fidxs)):
            var cm = self.git.commits[fidxs[fi]].copy()
            var my_lane = -1
            for l in range(4):
                if lane_tips[l] == cm.hash:
                    my_lane = l
                    break
            if my_lane < 0:
                for l in range(4):
                    if lane_tips[l].byte_length() == 0:
                        my_lane = l
                        break
            if my_lane < 0:
                my_lane = 0
            for l in range(4):
                if l != my_lane and lane_tips[l] == cm.hash:
                    lane_tips[l] = ""
            var mask = 1 << my_lane
            for l in range(4):
                if lane_tips[l].byte_length() > 0:
                    mask = mask | (1 << l)
            var p1 = String()
            var p2 = String()
            var sp = str_find(cm.parents, " ")
            if sp > 0:
                p1 = substr(cm.parents, 0, sp)
                var rest_p = str_strip(substr(cm.parents, sp + 1, cm.parents.byte_length()))
                var sp2 = str_find(rest_p, " ")
                p2 = substr(rest_p, 0, sp2) if sp2 > 0 else rest_p
            else:
                p1 = str_strip(cm.parents)
            lane_tips[my_lane] = p1
            var m_lane = -1
            if p2.byte_length() > 0:
                for l in range(4):
                    if lane_tips[l] == p2:
                        m_lane = l
                        break
                if m_lane < 0:
                    for l in range(4):
                        if lane_tips[l].byte_length() == 0:
                            lane_tips[l] = p2
                            m_lane = l
                            break
                if m_lane >= 0:
                    mask = mask | (1 << m_lane)
                    if m_lane > max_lane:
                        max_lane = m_lane
            if my_lane > max_lane:
                max_lane = my_lane
            lane_of.append(my_lane)
            merge_to.append(m_lane)
            active_mask.append(mask)

        var ly0 = y + bar_h + 2
        var lh_area = max(20, h - bar_h - 4)
        var row_h = 24
        var vis = max(1, lh_area // row_h)
        self.git_log_scroll = clamp_int(self.git_log_scroll, 0, max(0, len(fidxs) - vis))
        var author_w = 92 if cw >= 460 else 0
        var date_w = 112 if cw >= 380 else 0
        var lane_step = 13
        var graph_w = 22 + max_lane * lane_step

        var lcols = List[UInt32]()
        lcols.append(0xFFE5A93C)  # Lane 0: PyCharm Gold
        lcols.append(0xFF4B9BFF)  # Lane 1: PyCharm Blue
        lcols.append(0xFF4CC38A)  # Lane 2: PyCharm Green
        lcols.append(0xFFA87FFB)  # Lane 3: PyCharm Purple

        for vi in range(self.git_log_scroll, min(len(fidxs), self.git_log_scroll + vis)):
            var ci = fidxs[vi]
            var cm = self.git.commits[ci].copy()
            var ry = ly0 + (vi - self.git_log_scroll) * row_h
            var is_sel = ci == self.git_log_sel
            if is_sel:
                c.rect(cx + 2, ry, cw - 4, row_h, th.active, 4)
            elif self._cur_hov(cx + 2, ry, cw - 4, row_h):
                c.rect(cx + 2, ry, cw - 4, row_h, th.hover, 4)

            # Multi-lane Commit Graph
            var gy_mid = ry + row_h // 2
            var my_l = lane_of[vi]
            var mask = active_mask[vi]
            var prev_mask = active_mask[vi - 1] if vi > 0 else 0
            var next_mask = active_mask[vi + 1] if vi + 1 < len(fidxs) else 0
            for l in range(max_lane + 1):
                var lx = cx + 12 + l * lane_step
                var lcol = lcols[l % 4]
                if l == my_l:
                    if vi > self.git_log_scroll and (prev_mask & (1 << l)) != 0:
                        c.line(lx, ry, lx, gy_mid, lcol, 2)
                    if vi + 1 < len(fidxs) and (next_mask & (1 << l)) != 0:
                        c.line(lx, gy_mid, lx, ry + row_h, lcol, 2)
                else:
                    if (mask & (1 << l)) != 0:
                        var top_ok = vi > self.git_log_scroll and (prev_mask & (1 << l)) != 0
                        var bot_ok = vi + 1 < len(fidxs) and (next_mask & (1 << l)) != 0
                        if top_ok and bot_ok:
                            c.line(lx, ry, lx, ry + row_h, lcol, 2)
                        elif bot_ok:
                            c.line(lx, gy_mid, lx, ry + row_h, lcol, 2)
                        elif top_ok:
                            c.line(lx, ry, lx, gy_mid, lcol, 2)
            var ml = merge_to[vi]
            if ml >= 0 and ml != my_l and vi + 1 < len(fidxs):
                var x0 = cx + 12 + my_l * lane_step
                var x1 = cx + 12 + ml * lane_step
                c.line(x0, gy_mid, x1, ry + row_h, lcols[ml % 4], 2)
            var gx = cx + 12 + my_l * lane_step
            c.circle(gx, gy_mid, 3, th.accent if is_sel else lcols[my_l % 4])

            # PyCharm-style Left Ref Pills (individual colored badges BEFORE subject!)
            var cur_x = cx + graph_w + 4
            var right_cols = author_w + date_w + 14
            var max_subj_end = cx + cw - right_cols
            if cm.refs.byte_length() > 0 and max_subj_end - cur_x > 120:
                var rs = cm.refs
                var pos = 0
                var pills_drawn = 0
                while pos < rs.byte_length() and pills_drawn < 3:
                    var comma = str_find_from(rs, ",", pos)
                    var raw_tok = substr(rs, pos, comma) if comma >= 0 else substr(rs, pos, rs.byte_length())
                    pos = (comma + 1) if comma >= 0 else rs.byte_length()
                    var tok = str_strip(raw_tok)
                    if tok.byte_length() == 0 or str_find(tok, "/HEAD") >= 0:
                        continue
                    var is_head = starts_with(tok, "HEAD -> ")
                    var is_tag = starts_with(tok, "tag: ")
                    var is_rem = (not is_head) and (not is_tag) and str_find(tok, "/") > 0
                    var lbl = tok
                    if is_head:
                        lbl = substr(tok, 8, tok.byte_length())
                    elif is_tag:
                        lbl = substr(tok, 5, tok.byte_length())
                    if lbl.byte_length() > 18:
                        lbl = substr(lbl, 0, 17) + "…"
                    var pw_pill = c.text_w(lbl, 10.5, 600) + (20 if is_head else 12)
                    if cur_x + pw_pill > max_subj_end - 80:
                        break
                    var p_bg = with_alpha(th.accent, 36)
                    var p_bd = with_alpha(th.accent, 130)
                    var p_fg = th.text
                    if is_head:
                        p_bg = with_alpha(0xFFE5A93C, 42)
                        p_bd = with_alpha(0xFFE5A93C, 170)
                    elif is_rem:
                        p_bg = with_alpha(0xFF7C8CFF, 34)
                        p_bd = with_alpha(0xFF7C8CFF, 130)
                    elif is_tag:
                        p_bg = with_alpha(0xFF4CC38A, 34)
                        p_bd = with_alpha(0xFF4CC38A, 140)
                    c.rect(cur_x, ry + 4, pw_pill, 16, p_bg, 4)
                    c.outline(cur_x, ry + 4, pw_pill, 16, p_bd, 4)
                    if is_head:
                        c.rect(cur_x + 5, ry + 9, 6, 6, 0xFFE5A93C, 1)
                        c.text(lbl, cur_x + 14, ry + 4, pw_pill - 16, 16, 10.5, 600, p_fg, LEFT | VCENTER)
                    else:
                        c.text(lbl, cur_x + 5, ry + 4, pw_pill - 10, 16, 10.5, 600, p_fg, CENTER | VCENTER)
                    cur_x += pw_pill + 5
                    pills_drawn += 1

            c.text(cm.subject, cur_x, ry, max(24, max_subj_end - cur_x - 6), row_h, 12.0, 500 if is_sel else 400, th.text, LEFT | VCENTER | ELLIPSIS)
            if author_w > 0:
                c.text(cm.author, cx + cw - date_w - author_w - 8, ry, author_w, row_h, 11.0, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            if date_w > 0:
                c.text(cm.date, cx + cw - date_w - 6, ry, date_w, row_h, 11.0, 400, th.text_dim, RIGHT | VCENTER)
            self.hits.append(Hit(cx + 2, ry, cw - 4, row_h, A_GIT_LOG_SELECT, ci))

        # --- Pane 3: Right Changed Files + Commit Details
        if rw > 0:
            var rx = cx + cw + 1
            c.rect(rx, y, rw, h, th.panel)
            c.line(rx, y, rx, y + h, th.border)
            var top_h = (h * 58) // 100
            c.line(rx, y + top_h, rx + rw, y + top_h, th.border)
            if self.git_log_sel < 0 or self.git_log_sel >= len(self.git.commits):
                c.text("Select a commit to view changes", rx + 12, y, rw - 24, top_h, 12.0, 400, th.text_dim, CENTER | VCENTER | ELLIPSIS)
                c.text("Commit details", rx + 12, y + top_h, rw - 24, h - top_h, 12.0, 400, th.text_dim, CENTER | VCENTER)
            else:
                var sc = self.git.commits[self.git_log_sel].copy()
                # Top right: changed files in selected commit
                var ncf = len(self.git_commit_changed)
                c.text("Changed files (" + String(ncf) + ")", rx + 12, y + 6, rw - 24, 20, 11.5, 600, th.text_soft, LEFT | VCENTER)
                var cf_y = y + 28
                var cf_h = max(16, top_h - 32)
                var cf_vis = max(1, cf_h // 22)
                self.git_commit_files_scroll = clamp_int(self.git_commit_files_scroll, 0, max(0, ncf - cf_vis))
                for fi in range(self.git_commit_files_scroll, min(ncf, self.git_commit_files_scroll + cf_vis)):
                    var cf = self.git_commit_changed[fi].copy()
                    var fry = cf_y + (fi - self.git_commit_files_scroll) * 22
                    if self._cur_hov(rx + 4, fry, rw - 8, 22):
                        c.rect(rx + 4, fry, rw - 8, 22, th.hover, 4)
                    var ccol = th.accent
                    if cf.code == "A":
                        ccol = th.success
                    elif cf.code == "D":
                        ccol = th.error
                    c.text(cf.code, rx + 12, fry, 14, 22, 11.0, 700, ccol, LEFT | VCENTER)
                    var fnm = file_name(cf.path)
                    c.text(fnm, rx + 28, fry, rw - 38, 22, 11.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
                    self.hits.append(Hit(rx + 4, fry, rw - 8, 22, A_GIT_COMMIT_FILE, fi))
                # Bottom right: Commit metadata & subject
                var dy = y + top_h + 8
                c.text(sc.subject, rx + 12, dy, rw - 24, 34, 12.0, 600, th.text, LEFT | WRAP)
                c.text(sc.short_hash + "  •  " + sc.author, rx + 12, dy + 38, rw - 24, 18, 11.0, 400, th.accent, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                c.text(sc.date, rx + 12, dy + 56, rw - 24, 18, 11.0, 400, th.text_dim, LEFT | VCENTER)

    def _draw_emit_panel(mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int) -> None:
        var th = self.theme.copy()
        self._btn(c, x + 12, y + 5, 80, 24, A_EMIT_LLVM, 0, "LLVM IR", 0, 1 if not self.emit_is_asm else 0, self.has_tab() and not self.job_active())
        self._btn(c, x + 98, y + 5, 70, 24, A_EMIT_ASM, 0, "ASM", 0, 1 if self.emit_is_asm else 0, self.has_tab() and not self.job_active())
        self._btn(c, x + 174, y + 5, 110, 24, A_EMIT_OPEN, 0, "Open in Editor", 0, 0, self.emit_path.byte_length() > 0)
        c.text(self.emit_status, x + 296, y + 5, max(40, w - 310), 24, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
        c.line(x + 8, y + 34, x + w - 8, y + 34, th.border_soft)
        if self.emit_text.byte_length() == 0:
            return
        var lines = split_lines(self.emit_text)
        var lh = 16
        var rows = max(1, (h - 40) // lh)
        self.emit_scroll = clamp_int(self.emit_scroll, 0, max(0, len(lines) - rows))
        var ly = y + 38
        for i in range(self.emit_scroll, min(len(lines), self.emit_scroll + rows)):
            var ln = trim_cr(lines[i])
            c.text(String(i + 1), x + 10, ly, 38, lh, 11.0, 400, th.text_dim, RIGHT | VCENTER, FONT_MONO)
            var col = th.text
            if starts_with(str_strip(ln), ";") or starts_with(str_strip(ln), "#"):
                col = th.syn_comment
            elif starts_with(ln, "define ") or starts_with(ln, "declare "):
                col = th.syn_func
            c.text(ln, x + 56, ly, w - 68, lh, 11.5, 400, col, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            ly += lh

    # ------------------------------------------------------------ popup UI

    def _pbtn(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, action: Int, arg: Int, label: String, kind: Int, selected: Bool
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
            c.text(label, x, y, w, h, 12.0, 600 if selected else 500, th.accent if selected else th.accent_fg, CENTER | VCENTER | ELLIPSIS)
        else:
            c.rect(x, y, w, h, th.hover if hov else th.surface, 6)
            c.outline(x, y, w, h, th.border, 6)
            c.text(label, x, y, w, h, 12.0, 500, th.text, CENTER | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(x, y, w, h, action, arg))

    def _field(
        mut self, c: Canvas, x: Int, y: Int, w: Int, h: Int, action: Int, text: String, focus_id: Int
    ) -> None:
        # FIXED: only show accent border on the ACTUALLY focused field!
        var th = self.theme.copy()
        var idx = len(self.popup_hits)
        var hov = self.popup_hot == idx
        var focused = self.field_focus == focus_id
        c.rect(x, y, w, h, th.editor_bg, 6)
        c.outline(x, y, w, h, th.accent if focused else (th.text_dim if hov else th.border), 6)
        c.text(text, x + 9, y, w - 18, h, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if focused and (self.frame_no // 30) % 2 == 0:
            var cx = min(x + w - 12, x + 9 + c.text_w(text, 12.0, 400) + 1)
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
        if self.popup_kind == POPUP_MENU or self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS or self.popup_kind == POPUP_THEME:
            c.rect(0, 0, pw, ph, th.panel_alt, 8)
            c.outline(0, 0, pw, ph, th.border, 8)
            var yy = 6
            for k in range(len(self.popup_items)):
                var it = self.popup_items[k].copy()
                if it.kind == 1:
                    c.line(10, yy + 4, pw - 10, yy + 4, th.border_soft)
                    yy += 9
                elif it.kind == 3:
                    c.text(it.label, 14, yy + 2, pw - 24, 18, 10.5, 600, th.text_dim, LEFT | VCENTER)
                    yy += 22
                else:
                    if self.popup_hot == k and it.enabled:
                        c.rect(4, yy, pw - 8, 26, th.active, 5)
                    if self.popup_kind == POPUP_THEME:
                        var tprev = make_theme(it.arg)
                        var checked = it.arg == self.settings.theme
                        c.rect(12, yy + 6, 14, 14, tprev.panel, 4)
                        c.outline(12, yy + 6, 14, 14, tprev.accent, 4)
                        c.rect(16, yy + 10, 6, 6, tprev.accent, 2)
                        c.text(it.label, 34, yy, pw - 58, 26, 12.0, 600 if checked else 400, th.text if checked else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                        if checked:
                            icons.draw_icon(c, icons.ICON_CHECK, pw - 16, yy + 13, 11, th.accent)
                    elif (self.popup_kind == POPUP_CONFIG or self.popup_kind == POPUP_PROJECTS) and it.kind == 2:
                        var checked = (it.arg == self.settings.config) if self.popup_kind == POPUP_CONFIG else (it.arg == self.left_tab)
                        if checked:
                            icons.draw_icon(c, icons.ICON_CHECK, 18, yy + 13, 12, th.accent)
                        c.text(it.label, 32, yy, pw - 44, 26, 12.0, 600 if checked else 400, th.text if checked else th.text_soft, LEFT | VCENTER | ELLIPSIS)
                    else:
                        var lbl_w = (pw - 96) if it.shortcut.byte_length() > 0 else (pw - 28)
                        c.text(it.label, 14, yy, lbl_w, 26, 12.5, 400, th.text if it.enabled else th.text_dim, LEFT | VCENTER | ELLIPSIS)
                        if it.shortcut.byte_length() > 0:
                            c.text(it.shortcut, pw - 90, yy, 76, 26, 11.5, 400, th.text_dim, RIGHT | VCENTER)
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
        elif self.popup_kind == POPUP_PALETTE:
            self._draw_palette(c, pw, ph)
        elif self.popup_kind == POPUP_GIT_BRANCHES:
            self._draw_git_branches_popup(c, pw, ph)
        host.frame_end(1)
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()

    def _draw_settings_tree_row(
        mut self,
        c: Canvas,
        y: Int,
        nav_w: Int,
        label: String,
        cat_id: Int,
        indent: Int,
        is_group: Bool,
    ) -> Int:
        var th = self.theme.copy()
        var q = str_strip(self.settings_search).lower()
        if q.byte_length() > 0 and not is_group and str_find(label.lower(), q) < 0:
            return y
        var row_h = 26
        var sel = (not is_group) and (self.settings_cat == cat_id)
        var ix = 12 + indent * 14
        if not is_group:
            var hov = self.popup_hot == len(self.popup_hits)
            if sel:
                c.rect(8, y, nav_w - 16, row_h, th.active, 5)
            elif hov:
                c.rect(8, y, nav_w - 16, row_h, th.hover, 5)
            c.text(label, ix, y, nav_w - ix - 14, row_h, 12.0, 600 if sel else 400, th.text if sel else th.text_soft, LEFT | VCENTER | ELLIPSIS)
            self.popup_hits.append(Hit(8, y, nav_w - 16, row_h, A_SET_CAT, cat_id))
        else:
            icons.draw_icon(c, icons.ICON_CHEV_DOWN, ix + 3, y + row_h // 2, 8, th.text_dim)
            c.text(label, ix + 13, y, nav_w - ix - 22, row_h, 11.5, 600, th.text, LEFT | VCENTER | ELLIPSIS)
        return y + row_h

    def _draw_settings(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        # Exact PyCharm 2025 Settings Dialog (searchable tree + breadcrumb + Plugins Marketplace!)
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)

        var hdr_h = 38
        var foot_h = 50
        var nav_w = 228
        # Top window title bar
        c.rect(1, 1, pw - 2, hdr_h, th.bg, 9)
        c.rect(1, hdr_h - 8, pw - 2, 9, th.bg, 0)
        c.line(1, hdr_h, pw - 1, hdr_h, th.border)
        c.text("Settings", 16, 1, 200, hdr_h, 13.5, 600, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 34, 7, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 22, 19, 11, th.text if hovx else th.text_soft)
        self.popup_hits.append(Hit(pw - 34, 7, 24, 24, A_DLG_CANCEL, 0))

        # Left navigation rail (PyCharm searchable tree)
        var body_y = hdr_h + 1
        var body_h = ph - hdr_h - foot_h - 1
        c.rect(1, body_y, nav_w - 1, body_h, th.bg, 0)
        c.line(nav_w, body_y, nav_w, body_y + body_h, th.border)

        # PyCharm Search Settings box
        var sx = 10
        var sy = body_y + 10
        var sw = nav_w - 20
        var s_foc = self.field_focus == 4
        c.rect(sx, sy, sw, 28, th.editor_bg, 6)
        c.outline(sx, sy, sw, 28, th.accent if s_foc else th.border, 6)
        icons.draw_icon(c, icons.ICON_SEARCH, sx + 13, sy + 14, 12, th.text_dim)
        if self.settings_search.byte_length() == 0:
            c.text("Search settings...", sx + 26, sy, sw - 34, 28, 12.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        else:
            c.text(self.settings_search, sx + 26, sy, sw - 34, 28, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if s_foc and (self.frame_no // 30) % 2 == 0:
            var cx = min(sx + sw - 10, sx + 26 + c.text_w(self.settings_search, 12.0, 400) + 1)
            c.rect(cx, sy + 6, 2, 16, th.accent, 1)
        self.popup_hits.append(Hit(sx, sy, sw, 28, A_SET_SEARCH, 0))

        # Count installed plugins for badge
        var inst_cnt = 0
        for pi in range(len(self.plugins)):
            if self.plugins[pi].installed:
                inst_cnt += 1

        var ty = sy + 38
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Appearance & Behavior", -1, 0, True)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Appearance", 0, 1, False)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Keymap", 1, 0, False)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Editor", -1, 0, True)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "General", 2, 1, False)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Font", 3, 1, False)
        var pl_lbl = "Plugins (" + String(inst_cnt) + ")" if inst_cnt > 0 else "Plugins"
        ty = self._draw_settings_tree_row(c, ty, nav_w, pl_lbl, 4, 0, False)
        var proj_lbl = "Project: " + (self.project.name() if self.project.root.byte_length() > 0 else "moJoJo")
        ty = self._draw_settings_tree_row(c, ty, nav_w, proj_lbl, -1, 0, True)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Mojo Interpreter", 5, 1, False)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Tools", -1, 0, True)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Terminal", 6, 1, False)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Version Control", -1, 0, True)
        ty = self._draw_settings_tree_row(c, ty, nav_w, "Git", 7, 1, False)

        # Right pane breadcrumb header (PyCharm style: Group > Page)
        var rx = nav_w + 22
        var rw = pw - rx - 22
        var crumb = "Appearance & Behavior  ›  Appearance"
        if self.settings_cat == 1:
            crumb = "Keymap"
        elif self.settings_cat == 2:
            crumb = "Editor  ›  General"
        elif self.settings_cat == 3:
            crumb = "Editor  ›  Font"
        elif self.settings_cat == 4:
            crumb = "Plugins"
        elif self.settings_cat == 5:
            crumb = proj_lbl + "  ›  Mojo Interpreter"
        elif self.settings_cat == 6:
            crumb = "Tools  ›  Terminal"
        elif self.settings_cat == 7:
            crumb = "Version Control  ›  Git"
        c.text(crumb, rx, body_y + 8, rw, 26, 13.5, 600, th.text, LEFT | VCENTER | ELLIPSIS)
        c.line(rx, body_y + 38, pw - 22, body_y + 38, th.border_soft)
        var cy0 = body_y + 48

        if self.settings_cat == 0:
            # Appearance & Behavior > Appearance
            c.text("Theme", rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var tx = rx
            var tty = cy0 + 24
            for ti in range(theme_count()):
                var bw = 156
                if tx + bw > pw - 20:
                    tx = rx
                    tty += 32
                self._pbtn(c, tx, tty, bw, 26, A_DLG_THEME_NEXT, ti, theme_name(ti), 0, self.settings.theme == ti)
                tx += bw + 8
            var ay = tty + 42
            c.text("Accent Color (RRGGBB)", rx, ay, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var asy = ay + 24
            for pi in range(5):
                var px = rx + pi * 30
                var pc = parse_hex_color(_accent_preset_hex(pi))
                c.rect(px, asy + 2, 22, 22, pc, 6)
                c.outline(px, asy + 2, 22, 22, th.text if th.accent == pc else th.border, 6)
                self.popup_hits.append(Hit(px, asy + 2, 22, 22, A_ACCENT_PRESET, pi))
            self._field(c, rx + 162, asy, 108, 26, A_DLG_ACCENT_FIELD, self.edit_accent.copy(), 3)
            self._pbtn(c, rx + 278, asy, 64, 26, A_DLG_ACCENT_APPLY, 0, "Apply", 0, False)
            self._pbtn(c, rx + 348, asy, 64, 26, A_DLG_ACCENT_RESET, 0, "Reset", 0, False)
            var uy = asy + 44
            c.text("UI Options", rx, uy, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            c.text("Main Menu Bar (File, Edit, View, ...)", rx, uy + 28, 250, 26, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx + 260, uy + 28, 104, 26, A_TOGGLE_MENU_BAR, 0, "Shown" if self.menu_strip_open else "Hidden", 0, self.menu_strip_open)
            c.text("Status Bar Breadcrumbs", rx, uy + 62, 250, 26, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx + 260, uy + 62, 104, 26, A_TOGGLE_BREADCRUMB, 0, "Shown" if self.settings.breadcrumbs else "Hidden", 0, self.settings.breadcrumbs)

        elif self.settings_cat == 1:
            # Keymap (PyCharm pill keycaps table)
            c.text("Windows Keymap  (PyCharm / JetBrains Compatible)", rx, cy0, rw, 20, 11.5, 500, th.text_soft, LEFT | VCENTER)
            var kacts = List[String]()
            var kkeys = List[String]()
            kacts.append("Search Everywhere")
            kkeys.append("Ctrl+E / Ctrl+Shift+A")
            kacts.append("Settings")
            kkeys.append("Ctrl+Alt+S / Ctrl+,")
            kacts.append("Run Current File / Stop")
            kkeys.append("F5 / F9")
            kacts.append("Build Executable / Run Built")
            kkeys.append("Ctrl+B / F6")
            kacts.append("Code Completion")
            kkeys.append("Ctrl+Space")
            kacts.append("Quick Documentation")
            kkeys.append("Ctrl+K")
            kacts.append("Go to Declaration / Find Usages")
            kkeys.append("F12 / Shift+F12")
            kacts.append("Rename Symbol (Refactor)")
            kkeys.append("F2")
            kacts.append("Reformat Code")
            kkeys.append("Ctrl+Alt+L")
            kacts.append("Show Context Actions (Quick Fix)")
            kkeys.append("Alt+Enter")
            kacts.append("Toggle Line Comment")
            kkeys.append("Ctrl+/")
            kacts.append("Move Line Up / Down")
            kkeys.append("Alt+Up / Alt+Down")
            kacts.append("Undo / Redo")
            kkeys.append("Ctrl+Z / Ctrl+Y (Ctrl+Shift+Z)")
            kacts.append("Duplicate / Delete Line")
            kkeys.append("Ctrl+D / Ctrl+Shift+K")
            kacts.append("Find / Replace / Find in Files")
            kkeys.append("Ctrl+F / Ctrl+H / Ctrl+Shift+F")
            var ky = cy0 + 28
            for i in range(len(kacts)):
                if ky + 24 > ph - foot_h - 8:
                    break
                if i % 2 == 0:
                    c.rect(rx, ky, rw, 24, with_alpha(th.bg, 110), 4)
                c.text(kacts[i], rx + 8, ky, rw - 220, 24, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
                var kw = c.text_w(kkeys[i], 11.0, 500, FONT_MONO) + 14
                c.rect(rx + rw - kw - 6, ky + 3, kw, 18, th.surface, 4)
                c.outline(rx + rw - kw - 6, ky + 3, kw, 18, th.border, 4)
                c.text(kkeys[i], rx + rw - kw - 6, ky + 3, kw, 18, 11.0, 500, th.text_soft, CENTER | VCENTER, FONT_MONO)
                ky += 25

        elif self.settings_cat == 2:
            # Editor > General
            c.text("Appearance & Navigation", rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            c.text("Show Editor Minimap", rx, cy0 + 30, 230, 26, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx + 240, cy0 + 30, 100, 26, A_TOGGLE_MINIMAP, 0, "Enabled" if self.minimap_on else "Disabled", 0, self.minimap_on)
            c.text("Show Breadcrumbs in Status Bar", rx, cy0 + 64, 230, 26, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx + 240, cy0 + 64, 100, 26, A_TOGGLE_BREADCRUMB, 0, "Enabled" if self.settings.breadcrumbs else "Disabled", 0, self.settings.breadcrumbs)
            c.text("Split Editor Vertically", rx, cy0 + 98, 230, 26, 12.0, 400, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx + 240, cy0 + 98, 100, 26, A_TOGGLE_SPLIT, 0, "On" if self.split_on else "Off", 0, self.split_on)
            c.line(rx, cy0 + 140, rx + rw, cy0 + 140, th.border_soft)
            c.text("Smart Keys & Code Intelligence (Active)", rx, cy0 + 152, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            c.text("• Smart Enter auto-indent after `:`, `(`, `[`, `{` and auto-dedent on `else:` / `return`", rx + 6, cy0 + 180, rw - 12, 22, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            c.text("• Smart quote/bracket pairing and overtype (`\"\"`, `''`, `()`, `[]`, `{}`)", rx + 6, cy0 + 204, rw - 12, 22, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            c.text("• Live stdlib & project autocomplete (`from`, `import`, `std.os.`, `self.`, type methods)", rx + 6, cy0 + 228, rw - 12, 22, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)
            c.text("• Mouse-hover Quick-Doc cards, Code Vision usage counts, and symbol highlighting", rx + 6, cy0 + 252, rw - 12, 22, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS)

        elif self.settings_cat == 3:
            # Editor > Font (with live syntax-colored Mojo preview!)
            c.text("Font", rx, cy0 + 2, 110, 26, 12.0, 500, th.text_soft, LEFT | VCENTER)
            self._field(c, rx + 116, cy0 + 2, rw - 204, 26, A_DLG_FIELD_FONT, self.edit_font.copy(), 2)
            self._pbtn(c, pw - 102, cy0 + 2, 80, 26, A_DLG_FONT_RESET, 0, "Default", 0, False)
            c.text("Size", rx, cy0 + 40, 110, 26, 12.0, 500, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx + 116, cy0 + 40, 30, 26, A_DLG_FONT_MINUS, 0, "-", 0, False)
            c.text(String(self.settings.font_size) + " px", rx + 150, cy0 + 40, 58, 26, 12.5, 600, th.text, CENTER | VCENTER)
            self._pbtn(c, rx + 212, cy0 + 40, 30, 26, A_DLG_FONT_PLUS, 0, "+", 0, False)
            # Live PyCharm-style Editor Preview Box
            var pvy = cy0 + 84
            var pvh = max(140, ph - foot_h - pvy - 18)
            c.text("Live Preview", rx, pvy, rw, 18, 11.5, 600, th.text_soft, LEFT | VCENTER)
            c.rect(rx, pvy + 24, rw, pvh - 24, th.editor_bg, 8)
            c.outline(rx, pvy + 24, rw, pvh - 24, th.border, 8)
            var fs = Float32(clamp_int(self.settings.font_size, 10, 18))
            var lh = Int(fs) + 8
            var plines = List[String]()
            plines.append("from std.collections import List")
            plines.append("import std.os")
            plines.append("")
            plines.append("def greet(name: String, count: Int) -> String:")
            plines.append("    var items = List[String]()")
            plines.append("    return name + ' #' + String(count)")
            var ly = pvy + 36
            for li in range(len(plines)):
                if ly + lh > pvy + pvh - 6:
                    break
                c.text(String(li + 1), rx + 10, ly, 24, lh, fs - 1.0, 400, th.gutter_fg, RIGHT | VCENTER, FONT_MONO)
                if plines[li].byte_length() > 0:
                    self._draw_colored_sig(c, plines[li], rx + 46, ly, rw - 58, lh, fs)
                ly += lh

        elif self.settings_cat == 4:
            # Plugins (Exact PyCharm Marketplace | Installed split manager!)
            var tab_y = cy0 - 2
            self._pbtn(c, rx, tab_y, 112, 28, A_PLUG_TAB, 0, "Marketplace", 0, self.plugin_tab == 0)
            var inst_tab_lbl = "Installed (" + String(inst_cnt) + ")"
            self._pbtn(c, rx + 118, tab_y, 116, 28, A_PLUG_TAB, 1, inst_tab_lbl, 0, self.plugin_tab == 1)
            self._pbtn(c, rx + rw - 178, tab_y, 74, 28, A_PLUG_RELOAD, 0, "Reload", 0, False)
            self._pbtn(c, rx + rw - 98, tab_y, 98, 28, A_PLUG_OPEN_DIR, 0, "Open Folder", 0, False)

            var split_y = tab_y + 38
            var split_h = max(120, ph - foot_h - split_y - 12)
            var list_w = 214
            c.rect(rx, split_y, list_w, split_h, th.bg, 7)
            c.outline(rx, split_y, list_w, split_h, th.border, 7)

            # Build filtered plugin indices
            var idxs = List[Int]()
            var ql = str_strip(self.settings_search).lower()
            for k in range(len(self.plugins)):
                var pl = self.plugins[k].copy()
                if self.plugin_tab == 1 and not pl.installed:
                    continue
                if ql.byte_length() > 0 and str_find(pl.name.lower(), ql) < 0 and str_find(pl.category.lower(), ql) < 0 and str_find(pl.description.lower(), ql) < 0:
                    continue
                idxs.append(k)

            if len(idxs) == 0:
                var msg = "No installed plugins yet." if self.plugin_tab == 1 else "No matching plugins."
                c.text(msg, rx + 12, split_y + 18, list_w - 24, 24, 12.0, 400, th.text_dim, LEFT | VCENTER)
                c.text("Switch to Marketplace to install one.", rx + 12, split_y + 42, list_w - 24, 36, 11.0, 400, th.text_dim, LEFT | WRAP)
            else:
                if self.plugin_sel < 0 or self.plugin_sel >= len(idxs):
                    self.plugin_sel = 0
                var ry = split_y + 4
                for li in range(len(idxs)):
                    if ry + 48 > split_y + split_h - 2:
                        break
                    var pk = idxs[li]
                    var pl = self.plugins[pk].copy()
                    var is_sel = li == self.plugin_sel
                    var rhov = self.popup_hot == len(self.popup_hits)
                    if is_sel:
                        c.rect(rx + 4, ry, list_w - 8, 46, th.active, 6)
                    elif rhov:
                        c.rect(rx + 4, ry, list_w - 8, 46, th.hover, 6)
                    var ac = parse_hex_color(pl.accent_hex)
                    if ac == 0:
                        ac = th.accent
                    icons.project_badge(c, rx + 10, ry + 10, 26, project_initials(pl.name), ac, th.surface)
                    c.text(pl.name, rx + 42, ry + 5, list_w - 52, 18, 12.0, 600 if is_sel else 500, th.text, LEFT | VCENTER | ELLIPSIS)
                    var sub_lbl = pl.category + ("  •  Installed" if (pl.installed and pl.enabled) else ("  •  Disabled" if pl.installed else ""))
                    var sub_col = th.success if (pl.installed and pl.enabled) else (th.warning if pl.installed else th.text_dim)
                    c.text(sub_lbl, rx + 42, ry + 24, list_w - 52, 16, 10.5, 400, sub_col, LEFT | VCENTER | ELLIPSIS)
                    self.popup_hits.append(Hit(rx + 4, ry, list_w - 8, 46, A_PLUG_SELECT, li))
                    ry += 48

                # Right plugin details card (PyCharm Marketplace detail view)
                var dx = rx + list_w + 12
                var dw = max(140, rw - list_w - 12)
                c.rect(dx, split_y, dw, split_h, th.bg, 7)
                c.outline(dx, split_y, dw, split_h, th.border, 7)
                var sel_k = idxs[self.plugin_sel]
                var sp = self.plugins[sel_k].copy()
                var sac = parse_hex_color(sp.accent_hex)
                if sac == 0:
                    sac = th.accent
                icons.project_badge(c, dx + 14, split_y + 14, 38, project_initials(sp.name), sac, th.surface)
                c.text(sp.name, dx + 62, split_y + 12, dw - 76, 22, 14.5, 700, th.text, LEFT | VCENTER | ELLIPSIS)
                c.text("v" + sp.version + "  •  " + sp.author + "  •  " + sp.category, dx + 62, split_y + 34, dw - 76, 18, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

                # Action buttons row (Install / Disable / Enable / Run / Uninstall)
                var by = split_y + 62
                if not sp.installed:
                    self._pbtn(c, dx + 14, by, 104, 28, A_PLUG_INSTALL, sel_k, "Install", 1, False)
                else:
                    self._pbtn(c, dx + 14, by, 84, 28, A_PLUG_TOGGLE, sel_k, "Disable" if sp.enabled else "Enable", 0, False)
                    if sp.enabled:
                        self._pbtn(c, dx + 104, by, 76, 28, A_PLUG_RUN, sel_k, "Run", 1, False)
                        self._pbtn(c, dx + 186, by, 86, 28, A_PLUG_REMOVE, sel_k, "Uninstall", 0, False)
                    else:
                        self._pbtn(c, dx + 104, by, 86, 28, A_PLUG_REMOVE, sel_k, "Uninstall", 0, False)

                c.line(dx + 14, by + 40, dx + dw - 14, by + 40, th.border_soft)
                c.text("Overview", dx + 14, by + 48, dw - 28, 20, 12.0, 600, th.text, LEFT | VCENTER)
                c.text(sp.description, dx + 14, by + 70, dw - 28, 66, 11.5, 400, th.text_soft, LEFT | WRAP)

                # Command / Action info box
                var box_y = by + 142
                var box_h = max(56, split_y + split_h - box_y - 12)
                c.rect(dx + 14, box_y, dw - 28, box_h, th.editor_bg, 6)
                c.outline(dx + 14, box_y, dw - 28, box_h, th.border_soft, 6)
                c.text("Action: " + sp.action_label + "  [" + sp.kind + "]", dx + 22, box_y + 8, dw - 44, 18, 11.0, 600, th.accent, LEFT | VCENTER | ELLIPSIS)
                var loc = sp.dir_path if sp.installed else "Will install to %APPDATA%\\moJoJo\\plugins\\" + sp.id
                c.text(loc, dx + 22, box_y + 28, dw - 44, max(20, box_h - 34), 10.5, 400, th.text_dim, LEFT | WRAP, FONT_MONO)

        elif self.settings_cat == 5:
            # Project > Mojo Interpreter
            c.text("Build Configuration", rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            self._pbtn(c, rx, cy0 + 26, 150, 28, A_DLG_CONFIG_DEBUG, 0, "Debug (-O0 -g1)", 0, self.settings.config == 0)
            self._pbtn(c, rx + 158, cy0 + 26, 150, 28, A_DLG_CONFIG_RELEASE, 0, "Release (-O3)", 0, self.settings.config == 1)
            c.text("Mojo SDK Path (mojo.cmd)", rx, cy0 + 72, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            self._field(c, rx, cy0 + 98, rw - 92, 28, A_DLG_FIELD_SDK, self.edit_sdk.copy(), 1)
            self._pbtn(c, pw - 106, cy0 + 98, 84, 28, A_DLG_BROWSE_SDK, 0, "Browse...", 0, False)
            var sc = th.success if (self.sdk.found and self.sdk.runtime_found) else (th.warning if self.sdk.found else th.error)
            var stxt = "Detected: " + self.sdk.mojo_cmd if self.sdk.found else "Not found — set path or add to PATH"
            c.circle(rx + 5, cy0 + 146, 4, sc)
            c.text(stxt, rx + 16, cy0 + 136, rw - 120, 20, 11.5, 400, sc, LEFT | VCENTER | ELLIPSIS)
            self._pbtn(c, pw - 120, cy0 + 134, 98, 26, A_DLG_AUTODETECT, 0, "Auto-detect", 0, False)
            c.line(rx, cy0 + 178, rx + rw, cy0 + 178, th.border_soft)
            c.text("Automatic Mojo Installation", rx, cy0 + 190, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            c.text("Don't have Mojo installed on this PC? Install Pixi + official Modular Mojo automatically and wire mojo.cmd into moJoJo.", rx, cy0 + 214, rw, 36, 11.5, 400, th.text_soft, LEFT | WRAP)
            self._pbtn(c, rx, cy0 + 258, 174, 30, A_INSTALL_MOJO, 0, "Install Mojo SDK", 1, False)

        elif self.settings_cat == 6:
            # Tools > Terminal
            c.text("Application Settings", rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            c.text("Shell path", rx, cy0 + 30, 110, 28, 12.0, 500, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx + 116, cy0 + 30, 116, 28, A_DLG_SHELL, 1, "PowerShell", 0, self.settings.shell == 1)
            self._pbtn(c, rx + 240, cy0 + 30, 100, 28, A_DLG_SHELL, 0, "cmd.exe", 0, self.settings.shell == 0)
            c.text("Integrated terminal runs via Windows ConPTY in the active project root.", rx, cy0 + 74, rw, 22, 11.5, 400, th.text_dim, LEFT | VCENTER)

        else:
            # Version Control > Git
            c.text("Git Integration", rx, cy0, rw, 20, 12.0, 600, th.text, LEFT | VCENTER)
            var gstatus = ("Repository active — branch: " + self.git.branch) if self.git.is_repo else "Current project is not a Git repository."
            c.text(gstatus, rx, cy0 + 28, rw, 22, 12.0, 500, th.success if self.git.is_repo else th.text_dim, LEFT | VCENTER)
            if self.git.is_repo:
                c.text("Modified / untracked files: " + String(len(self.git.files)), rx, cy0 + 54, rw, 20, 11.5, 400, th.text_soft, LEFT | VCENTER)
            self._pbtn(c, rx, cy0 + 86, 126, 28, A_GIT_REFRESH, 0, "Refresh Status", 0, False)

        # PyCharm Footer (Cancel / Apply / OK)
        c.line(1, ph - foot_h, pw - 1, ph - foot_h, th.border)
        self._pbtn(c, pw - 278, ph - 39, 82, 28, A_DLG_CANCEL, 0, "Cancel", 0, False)
        self._pbtn(c, pw - 188, ph - 39, 82, 28, A_DLG_APPLY, 0, "Apply", 0, False)
        self._pbtn(c, pw - 98, ph - 39, 80, 28, A_DLG_OK, 0, "OK", 1, False)

    def _draw_palette(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        # Search header
        icons.draw_icon(c, icons.ICON_SEARCH, 24, 26, 15, th.text_soft)
        if self.palette_query.byte_length() == 0:
            c.text("Search files, symbols, and actions...", 44, 10, pw - 60, 32, 13.5, 400, th.text_dim, LEFT | VCENTER)
        else:
            c.text(self.palette_query, 44, 10, pw - 60, 32, 13.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if (self.frame_no // 30) % 2 == 0 and self.palette_query.byte_length() > 0:
            var cx = min(pw - 20, 44 + c.text_w(self.palette_query, 13.5, 400) + 1)
            c.rect(cx, 17, 2, 18, th.accent, 1)
        elif (self.frame_no // 30) % 2 == 0:
            c.rect(40, 17, 2, 18, th.accent, 1)
        c.line(0, 48, pw, 48, th.border_soft)
        var yy = 54
        if len(self.palette_items) == 0:
            c.text("No matching results", 20, yy + 10, pw - 40, 24, 12.5, 400, th.text_dim, CENTER | VCENTER)
            return
        for k in range(min(len(self.palette_items), 12)):
            var it = self.palette_items[k].copy()
            var sel = k == self.popup_hot
            if sel:
                c.rect(8, yy, pw - 16, 28, th.active, 6)
            var ic = icons.ICON_RUN
            var ic_col = th.accent
            if it.kind == 1 or it.kind == 3:
                ic = _file_icon(it.title)
                ic_col = th.text_soft
            elif it.kind == 2:
                ic = icons.ICON_STRUCTURE
                ic_col = th.syn_func
            icons.draw_icon(c, ic, 24, yy + 14, 13, ic_col)
            var tw = c.text_w(it.title, 12.5, 500)
            c.text(it.title, 40, yy, min(tw + 6, pw - 150), 28, 12.5, 500, th.text, LEFT | VCENTER | ELLIPSIS)
            if it.subtitle.byte_length() > 0:
                var sx = 40 + min(tw + 14, pw - 150)
                c.text(it.subtitle, sx, yy, max(20, pw - sx - 96), 28, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
            if it.shortcut.byte_length() > 0:
                c.text(it.shortcut, pw - 96, yy, 80, 28, 11.0, 400, th.text_dim, RIGHT | VCENTER)
            self.popup_hits.append(Hit(8, yy, pw - 16, 28, A_PALETTE_PICK, k))
            yy += 29

    def _draw_goto(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text("Go to Line", 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_GOTO_CLOSE, 0))
        c.rect(20, 46, pw - 40, 30, th.editor_bg, 6)
        c.outline(20, 46, pw - 40, 30, th.accent, 6)
        if self.goto_text.byte_length() == 0:
            c.text("Line number", 29, 46, pw - 58, 30, 12.5, 400, th.text_dim, LEFT | VCENTER)
        else:
            c.text(self.goto_text, 29, 46, pw - 58, 30, 12.5, 400, th.text, LEFT | VCENTER)
        if (self.frame_no // 30) % 2 == 0:
            var cx = min(pw - 28, 29 + c.text_w(self.goto_text, 12.5, 400) + 1)
            c.rect(cx, 52, 2, 18, th.accent, 1)
        self.popup_hits.append(Hit(20, 46, pw - 40, 30, A_GOTO_FIELD, 0))
        var hint = self.goto_msg if self.goto_msg.byte_length() > 0 else ("Lines 1 – " + String(scintilla.get_line_count()))
        c.text(hint, 20, 82, pw - 40, 18, 11.0, 400, th.warning if self.goto_msg.byte_length() > 0 else th.text_dim, LEFT | VCENTER)
        self._pbtn(c, 20, ph - 38, 84, 26, A_GOTO_CLOSE, 0, "Cancel", 0, False)
        self._pbtn(c, pw - 104, ph - 38, 84, 26, A_GOTO_APPLY, 0, "Go", 1, False)

    def _draw_complete(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 8)
        c.outline(0, 0, pw, ph, th.border, 8)
        var yy = 6
        var doc_h = 84
        var max_rows = max(1, (ph - doc_h - 8) // 24)
        for k in range(min(len(self.complete_items), max_rows)):
            var s = self.complete_items[k].copy()
            if self.popup_hot == k:
                c.rect(4, yy, pw - 8, 24, th.active, 5)
            var ks = "f"
            var kc = th.syn_func
            if s.kind == SYM_STRUCT:
                ks = "S"
                kc = th.syn_type
            elif s.kind == SYM_VAR:
                ks = "v"
                kc = th.syn_self
            elif s.kind == SYM_ALIAS:
                ks = "c"
                kc = th.syn_decorator
            elif s.kind == SYM_MODULE:
                ks = "m"
                kc = th.warning
            c.rect(10, yy + 5, 14, 14, with_alpha(kc, 48), 4)
            c.text(ks, 10, yy + 5, 14, 14, 10.0, 700, kc, CENTER | VCENTER)
            c.text(s.name, 30, yy, 180, 24, 12.0, 600 if self.popup_hot == k else 500, th.text, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            var detail = s.signature if s.signature.byte_length() > 0 else s.path
            c.text(detail, 214, yy, pw - 224, 24, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            self.popup_hits.append(Hit(4, yy, pw - 8, 24, A_COMPLETE_PICK, k))
            yy += 24
        # PyCharm Quick-Documentation preview for the highlighted package/function!
        var dy = ph - doc_h
        c.rect(1, dy, pw - 2, doc_h - 1, th.bg, 7)
        c.rect(1, dy, pw - 2, 8, th.bg, 0)
        c.line(1, dy, pw - 1, dy, th.border)
        if self.popup_hot >= 0 and self.popup_hot < len(self.complete_items):
            var sel = self.complete_items[self.popup_hot].copy()
            var ssig = sel.signature if sel.signature.byte_length() > 0 else sel.name
            self._draw_colored_sig(c, ssig, 12, dy + 6, pw - 24, 18, 11.0)
            var dtxt = sel.doc if sel.doc.byte_length() > 0 else ("Defined in " + sel.path)
            c.text(dtxt, 12, dy + 25, pw - 24, 36, 11.0, 400, th.text_soft, LEFT | WRAP)
        c.line(10, ph - 21, pw - 10, ph - 21, th.border_soft)
        var ctx_lbl = "Tab / Enter to insert  •  Up/Down to browse docs  •  Esc to close"
        if self.complete_ctx == 1:
            ctx_lbl = "Mojo packages & modules  •  Tab / Enter to insert"
        elif self.complete_ctx == 2:
            ctx_lbl = "Package exports  •  Tab / Enter to insert"
        elif self.complete_ctx == 3:
            ctx_lbl = "Members & methods  •  Tab / Enter to insert"
        c.text(ctx_lbl, 12, ph - 19, pw - 24, 16, 10.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

    def _draw_sig(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 8)
        c.outline(0, 0, pw, ph, th.border, 8)
        self._draw_colored_sig(c, self.sig_sym.signature, 12, 8, pw - 24, 22, 12.0)
        c.text("arg " + String(self.sig_arg + 1) + "  •  " + file_name(self.sig_sym.path) + ":" + String(self.sig_sym.line), 12, 30, pw - 24, 18, 10.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)

    def _draw_colored_sig(self, c: Canvas, sig: String, x0: Int, y: Int, max_w: Int, h: Int, size: Float32) -> None:
        """Render a Mojo signature with PyCharm-style syntax coloring (keywords, func, types)."""
        var th = self.theme.copy()
        var x = x0
        var lim = x0 + max_w
        var n = sig.byte_length()
        var i = 0
        var expect_name = 0  # 1 = func, 2 = struct/type
        while i < n and x < lim:
            var ch = Int(sig.unsafe_ptr()[i])
            if _is_id_char(ch):
                var j = i + 1
                while j < n and _is_id_char(Int(sig.unsafe_ptr()[j])):
                    j += 1
                var tok = substr(sig, i, j)
                var col = th.text
                var weight = 400
                if tok == "def" or tok == "fn" or tok == "struct" or tok == "trait" or tok == "enum" or tok == "comptime" or tok == "alias" or tok == "mut" or tok == "var" or tok == "let" or tok == "raises" or tok == "None" or tok == "package" or tok == "module":
                    col = th.syn_keyword
                    weight = 600
                    if tok == "def" or tok == "fn":
                        expect_name = 1
                    elif tok == "struct" or tok == "trait" or tok == "enum":
                        expect_name = 2
                elif expect_name == 1:
                    col = th.syn_func
                    weight = 600
                    expect_name = 0
                elif expect_name == 2:
                    col = th.syn_type
                    weight = 600
                    expect_name = 0
                elif tok == "self":
                    col = th.syn_self
                elif ch >= 65 and ch <= 90:
                    col = th.syn_type
                var tw = c.text_w(tok, size, weight, FONT_MONO)
                c.text(tok, x, y, min(tw + 2, lim - x), h, size, weight, col, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                x += tw
                i = j
            else:
                var j = i + 1
                while j < n and not _is_id_char(Int(sig.unsafe_ptr()[j])):
                    j += 1
                var tok = substr(sig, i, j)
                var tw = c.text_w(tok, size, 400, FONT_MONO)
                c.text(tok, x, y, min(tw + 2, lim - x), h, size, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
                x += tw
                i = j

    def _draw_hover(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        # Exact PyCharm Hover Quick-Doc Card: module row + syntax-colored signature + docstring!
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        var mod_lbl = self.hover_mod if self.hover_mod.byte_length() > 0 else file_name(self.hover_sym.path)
        if mod_lbl.byte_length() == 0:
            mod_lbl = "mojo"
        icons.draw_icon(c, icons.ICON_FOLDER, 22, 22, 13, th.text_soft)
        c.text(mod_lbl, 34, 11, pw - 96, 22, 12.0, 600, th.accent, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
        if self.hover_sym.line > 0 and host.fs_exists(self.hover_sym.path):
            var ltxt = ":" + String(self.hover_sym.line)
            var lw = c.text_w(ltxt, 11.0, 400, FONT_MONO)
            c.text(ltxt, pw - lw - 52, 11, lw + 4, 22, 11.0, 400, th.text_dim, LEFT | VCENTER, FONT_MONO)
        # Syntax-colored signature line (exact PyCharm style!)
        var sig = self.hover_sym.signature if self.hover_sym.signature.byte_length() > 0 else self.hover_sym.name
        self._draw_colored_sig(c, sig, 16, 40, pw - 68, 24, 12.5)
        # Quick jump-to-def button on right of card
        if self.hover_sym.line > 0 and host.fs_exists(self.hover_sym.path):
            var jhov = self.popup_hot == len(self.popup_hits)
            if jhov:
                c.rect(pw - 38, 38, 26, 26, th.hover, 6)
            icons.draw_icon(c, icons.ICON_CHEV_RIGHT, pw - 25, 51, 11, th.text_soft)
            self.popup_hits.append(Hit(pw - 38, 38, 26, 26, A_GOTO_DEF, 0))
        if self.hover_sym.doc.byte_length() > 0:
            c.line(14, 70, pw - 14, 70, th.border_soft)
            c.text(self.hover_sym.doc, 16, 76, pw - 32, ph - 84, 11.5, 400, th.text_soft, LEFT | WRAP)

    def _draw_rename(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text("Rename Symbol", 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_RENAME_CLOSE, 0))
        c.text("Rename \"" + self.rename_old + "\" in .mojo files:", 20, 42, pw - 40, 18, 11.0, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
        c.rect(20, 66, pw - 40, 30, th.editor_bg, 6)
        c.outline(20, 66, pw - 40, 30, th.accent, 6)
        c.text(self.rename_text, 29, 66, pw - 58, 30, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        if (self.frame_no // 30) % 2 == 0:
            var cx = min(pw - 28, 29 + c.text_w(self.rename_text, 12.5, 400) + 1)
            c.rect(cx, 72, 2, 18, th.accent, 1)
        self.popup_hits.append(Hit(20, 66, pw - 40, 30, A_RENAME_FIELD, 0))
        if self.rename_msg.byte_length() > 0:
            c.text(self.rename_msg, 20, 102, pw - 40, 18, 11.0, 400, th.warning, LEFT | VCENTER)
        self._pbtn(c, 20, ph - 38, 84, 26, A_RENAME_CLOSE, 0, "Cancel", 0, False)
        self._pbtn(c, pw - 104, ph - 38, 84, 26, A_RENAME_APPLY, 0, "Refactor", 1, False)

    def _draw_clone(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        c.text("Clone Git Repository", 20, 12, pw - 60, 26, 13.5, 700, th.text, LEFT | VCENTER)
        var hovx = self.popup_hot == len(self.popup_hits)
        if hovx:
            c.rect(pw - 36, 13, 24, 24, th.hover, 5)
        icons.draw_icon(c, icons.ICON_CLOSE, pw - 24, 25, 11, th.text_soft)
        self.popup_hits.append(Hit(pw - 36, 13, 24, 24, A_CLONE_CLOSE, 0))
        c.rect(20, 48, pw - 40, 30, th.editor_bg, 6)
        c.outline(20, 48, pw - 40, 30, th.accent, 6)
        if self.clone_text.byte_length() == 0:
            c.text("https://github.com/user/repo.git", 29, 48, pw - 58, 30, 12.5, 400, th.text_dim, LEFT | VCENTER)
        else:
            c.text(self.clone_text, 29, 48, pw - 58, 30, 12.5, 400, th.text, LEFT | VCENTER | ELLIPSIS)
        self.popup_hits.append(Hit(20, 48, pw - 40, 30, A_CLONE_FIELD, 0))
        var hint = self.clone_msg if self.clone_msg.byte_length() > 0 else "Clones into the last project folder."
        c.text(hint, 20, 84, pw - 40, 18, 11.0, 400, th.accent if self.clone_busy else th.text_dim, LEFT | VCENTER | ELLIPSIS)
        self._pbtn(c, 20, ph - 38, 84, 26, A_CLONE_CLOSE, 0, "Cancel", 0, False)
        self._pbtn(c, pw - 104, ph - 38, 84, 26, A_CLONE_APPLY, 0, "Clone", 1, False)

    def _draw_about(mut self, c: Canvas, pw: Int, ph: Int) -> None:
        var th = self.theme.copy()
        c.rect(0, 0, pw, ph, th.panel_alt, 10)
        c.outline(0, 0, pw, ph, th.border, 10)
        icons.logo(c, 48, 48, 48)
        c.text("moJoJo", 86, 22, pw - 110, 30, 22.0, 700, th.text, LEFT | VCENTER)
        c.text("Version " + APP_VERSION + "  (Release)", 86, 52, pw - 110, 20, 12.0, 500, th.accent, LEFT | VCENTER)
        c.line(24, 92, pw - 24, 92, th.border_soft)
        c.text("Native Mojo IDE for Windows x64.", 24, 106, pw - 48, 22, 12.5, 600, th.text, LEFT | VCENTER)
        c.text("UI, editor glue, index, Git & palette written in Mojo.", 24, 130, pw - 48, 20, 12.0, 400, th.text_soft, LEFT | VCENTER)
        c.text("Host: C++ Direct2D / DirectWrite / ConPTY / Scintilla 5.7", 24, 152, pw - 48, 20, 11.5, 400, th.text_soft, LEFT | VCENTER)
        c.text("Mojo 1.4  •  Scintilla BSD License", 24, 178, pw - 48, 18, 11.0, 400, th.text_dim, LEFT | VCENTER)
        self._pbtn(c, 24, ph - 46, 116, 30, A_GITHUB, 0, "GitHub", 0, False)
        self._pbtn(c, pw - 108, ph - 46, 84, 30, A_DLG_ABOUT_CLOSE, 0, "Close", 1, False)

    # ------------------------------------------------------- welcome window

    def _show_welcome(mut self) -> None:
        if not self.welcome_on:
            if not host.welcome_create("Welcome to moJoJo", 860, 560):
                return
            _load_app_icon()
            self.welcome_on = True
        self._sync_frame_colors()
        host.welcome_show(True)
        host.main_show(False)
        self._draw_welcome()
        self.dirty = True

    def _hide_welcome(mut self) -> None:
        if self.welcome_on:
            host.welcome_show(False)
        self.welcome_on = False
        host.main_show(True)
        self.dirty = True

    def _welcome_mouse_down(mut self, x: Int, y: Int, btn: Int) -> None:
        if btn != 0:
            return
        var idx = find_hit(self.welcome_hits, x, y)
        if idx < 0:
            self.welcome_filter_focus = False
            self._draw_welcome()
            return
        var h = self.welcome_hits[idx].copy()
        if h.action != A_WEL_FILTER:
            self.welcome_filter_focus = False
        if h.action != A_NONE:
            self._dispatch(h.action, h.arg)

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
        self.welcome_drawing = True
        var th = self.theme.copy()
        host.frame_begin(2)
        host.set_surface_bg(2, th.bg)
        var c = Canvas(2, th)
        var ww = self.welcome_w
        var wh = self.welcome_h
        c.rect(0, 0, ww, wh, th.panel)

        # Left sidebar (PyCharm Welcome Screen style!)
        var nav_w = 220
        c.rect(0, 0, nav_w, wh, th.bg)
        c.line(nav_w - 1, 0, nav_w - 1, wh, th.border_soft)
        icons.logo(c, 42, 42, 40)
        c.text("moJoJo", 72, 22, 130, 24, 17.0, 700, th.text, LEFT | VCENTER)
        c.text("v" + APP_VERSION, 72, 46, 130, 16, 11.5, 400, th.text_dim, LEFT | VCENTER)

        var ntabs = List[String]()
        ntabs.append("Projects")
        ntabs.append("New Project")
        ntabs.append("Customize")
        ntabs.append("About")
        for i in range(len(ntabs)):
            var ny = 92 + i * 36
            var sel = self.welcome_tab == i
            var hov = self._cur_hov(12, ny, nav_w - 24, 30)
            if sel:
                c.rect(12, ny, nav_w - 24, 30, th.active, 7)
            elif hov:
                c.rect(12, ny, nav_w - 24, 30, th.hover, 7)
            c.text(ntabs[i], 24, ny, nav_w - 48, 30, 13.0, 600 if sel else 400, th.text if sel else th.text_soft, LEFT | VCENTER)
            self._add_hit(12, ny, nav_w - 24, 30, A_WEL_TAB, i)

        # Bottom SDK pill on welcome sidebar
        var sc = th.success if (self.sdk.found and self.sdk.runtime_found) else (th.warning if self.sdk.found else th.error)
        c.circle(24, wh - 24, 4, sc)
        c.text("Mojo SDK ready" if self.sdk.found else "Mojo SDK missing", 36, wh - 34, nav_w - 48, 20, 11.5, 500, sc, LEFT | VCENTER)
        self._add_hit(12, wh - 38, nav_w - 24, 28, A_START_SDK, 0)

        # Right content area
        var cx = nav_w + 28
        var cw = ww - cx - 28
        if self.welcome_tab == 0:
            # Top action row + filter box
            c.rect(cx, 26, max(120, cw - 294), 30, th.bg, 7)
            c.outline(cx, 26, max(120, cw - 294), 30, th.accent if self.welcome_filter_focus else th.border, 7)
            icons.draw_icon(c, icons.ICON_SEARCH, cx + 15, 41, 13, th.text_dim)
            if self.welcome_filter.byte_length() == 0:
                c.text("Search projects", cx + 30, 26, max(60, cw - 332), 30, 12.0, 400, th.text_dim, LEFT | VCENTER)
            else:
                c.text(self.welcome_filter, cx + 30, 26, max(60, cw - 332), 30, 12.0, 400, th.text, LEFT | VCENTER | ELLIPSIS)
            self._add_hit(cx, 26, max(120, cw - 294), 30, A_WEL_FILTER, 0)

            var bx = ww - 28 - 282
            self._btn(c, bx, 26, 98, 30, A_START_NEW, 0, "New File", 0, 1, True)
            self._btn(c, bx + 104, 26, 84, 30, A_START_FOLDER, 0, "Open", 0, 0, True)
            self._btn(c, bx + 194, 26, 88, 30, A_START_CLONE, 0, "Clone", 0, 0, True)

            c.line(cx, 72, ww - 28, 72, th.border_soft)
            var rec = recent_list(self.settings)
            var ry = 88
            var shown = 0
            var fl = self.welcome_filter.lower()
            for k in range(len(rec)):
                var p = rec[k]
                if fl.byte_length() > 0 and str_find(p.lower(), fl) < 0:
                    continue
                if ry + 54 > wh - 24:
                    break
                var hov = self._cur_hov(cx, ry, cw, 52)
                if hov:
                    c.rect(cx, ry, cw, 52, th.hover, 8)
                var nm = file_name(p)
                var bcols = project_badge_colors(nm)
                icons.project_badge(c, cx + 10, ry + 10, 32, project_initials(nm), bcols[0], bcols[1])
                c.text(nm, cx + 54, ry + 6, cw - 104, 22, 13.5, 600, th.text, LEFT | VCENTER | ELLIPSIS)
                c.text(p, cx + 54, ry + 26, cw - 104, 18, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                if hov:
                    icons.draw_icon(c, icons.ICON_CLOSE, cx + cw - 20, ry + 26, 11, th.text_soft)
                    self._add_hit(cx + cw - 34, ry + 12, 28, 28, A_WEL_RECENT_DEL, k)
                self._add_hit(cx, ry, cw - 36, 52, A_START_RECENT, k)
                ry += 56
                shown += 1
            if shown == 0:
                c.text("No recent projects yet.", cx, 140, cw, 28, 14.0, 500, th.text_soft, CENTER | VCENTER)
                c.text("Create a file, open a folder, or clone a Git repository to start.", cx, 168, cw, 22, 12.0, 400, th.text_dim, CENTER | VCENTER)
        elif self.welcome_tab == 1:
            c.text("New Mojo Project", cx, 26, cw, 30, 18.0, 700, th.text, LEFT | VCENTER)
            c.line(cx, 66, ww - 28, 66, th.border_soft)
            var tnames = List[String]()
            tnames.append("Hello World")
            tnames.append("Benchmark")
            tnames.append("Package (lib + main)")
            var tdescs = List[String]()
            tdescs.append("Minimal Mojo executable entry point (main.mojo).")
            tdescs.append("High-resolution perf_counter_ns timing template.")
            tdescs.append("Multi-file project demonstrating relative imports.")
            var ty = 86
            for i in range(3):
                var hov = self._cur_hov(cx, ty, cw, 68)
                c.rect(cx, ty, cw, 68, th.hover if hov else th.bg, 10)
                c.outline(cx, ty, cw, 68, th.accent if hov else th.border, 10)
                icons.project_badge(c, cx + 16, ty + 18, 32, "M", 0xFFFF7234, 0xFF3574F0)
                c.text(tnames[i], cx + 60, ty + 14, cw - 160, 22, 14.0, 600, th.text, LEFT | VCENTER)
                c.text(tdescs[i], cx + 60, ty + 36, cw - 160, 18, 11.5, 400, th.text_dim, LEFT | VCENTER | ELLIPSIS)
                self._add_hit(cx, ty, cw, 68, A_START_TEMPLATE, i)
                ty += 80
            self._btn(c, cx, ty + 8, 180, 34, A_START_OPEN, 0, "Open Existing File...", icons.ICON_OPEN, 0, True)
        elif self.welcome_tab == 2:
            c.text("Customize", cx, 26, cw, 30, 18.0, 700, th.text, LEFT | VCENTER)
            c.line(cx, 66, ww - 28, 66, th.border_soft)
            c.text("Color Theme", cx, 88, cw, 20, 13.0, 600, th.text, LEFT | VCENTER)
            var tx = cx
            var ty = 116
            for ti in range(theme_count()):
                if tx + 136 > ww - 20:
                    tx = cx
                    ty += 38
                self._btn(c, tx, ty, 128, 30, A_DLG_THEME_NEXT, ti, theme_name(ti), 0, 1 if self.settings.theme == ti else 0, True)
                tx += 136
            var fy = ty + 54
            c.text("Editor Font Size", cx, fy, 160, 28, 13.0, 600, th.text, LEFT | VCENTER)
            self._btn(c, cx + 168, fy, 32, 28, A_DLG_FONT_MINUS, 0, "-", 0, 0, True)
            c.text(String(self.settings.font_size) + " px", cx + 206, fy, 64, 28, 13.0, 600, th.text, CENTER | VCENTER)
            self._btn(c, cx + 276, fy, 32, 28, A_DLG_FONT_PLUS, 0, "+", 0, 0, True)
            c.text("Mojo SDK", cx, fy + 54, cw, 20, 13.0, 600, th.text, LEFT | VCENTER)
            c.text(self.sdk.mojo_cmd if self.sdk.found else "Not configured", cx, fy + 76, cw - 120, 22, 11.5, 400, th.text_soft, LEFT | VCENTER | ELLIPSIS, FONT_MONO)
            self._btn(c, cx, fy + 108, 164, 30, A_START_SDK, 0, "Configure SDK...", icons.ICON_GEAR, 0, True)
            self._btn(c, cx + 174, fy + 108, 164, 30, A_INSTALL_MOJO, 0, "Install Mojo SDK", icons.ICON_RUN, 1, True)
        else:
            c.text("About moJoJo", cx, 26, cw, 30, 18.0, 700, th.text, LEFT | VCENTER)
            c.line(cx, 66, ww - 28, 66, th.border_soft)
            c.text("moJoJo v" + APP_VERSION, cx, 92, cw, 26, 16.0, 700, th.text, LEFT | VCENTER)
            c.text("A native Mojo IDE for Windows x64 inspired by PyCharm New UI.", cx, 122, cw, 22, 12.5, 400, th.text_soft, LEFT | VCENTER)
            c.text("Built with Mojo 1.4, Direct2D, DirectWrite, ConPTY & Scintilla 5.7.", cx, 148, cw, 22, 12.0, 400, th.text_dim, LEFT | VCENTER)
            self._btn(c, cx, 194, 150, 32, A_GITHUB, 0, "Open on GitHub", 0, 0, True)

        self.welcome_drawing = False
        host.frame_end(2)
        if self.dump_path.byte_length() > 0:
            self._write_ui_dump()


def run_app() raises:
    if not host.init():
        print("moJoJo: host initialization failed")
        return
    var st = load_settings()
    var ww = max(1280, st.window_w) if st.window_w >= 640 else 1320
    var wh = max(780, st.window_h) if st.window_h >= 460 else 840
    if not host.window_create("moJoJo", ww, wh):
        print("moJoJo: window creation failed")
        return
    host.set_min_size(760, 500)
    _load_app_icon()
    var app = App(st, detect_sdk(st.sdk_path))
    app._sync_frame_colors()
    _ = host.sci_create()
    host.sci_show(False)
    app.reconfigure_editor()
    app._restore_session()
    app._open_cli()
    if crashed_last_run():
        app._recover_after_crash()
    write_lock()
    if len(app.tabs) == 0:
        app._show_welcome()
    else:
        host.main_show(True)
    app.loop()
