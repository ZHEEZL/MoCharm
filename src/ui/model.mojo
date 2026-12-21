"""UI model types and action ids shared by the app and renderer."""

from std.collections import List

# --- layout metrics (logical px) -------------------------------------------
comptime MB_H = 32
comptime TB_H = 44
comptime SB_H = 24
comptime ACTBAR_W = 44
comptime TABBAR_H = 34
comptime PANEL_HEAD_H = 30
comptime BODY_TOP = 76
comptime TREE_ROW_H = 24
comptime DIAG_ROW_H = 28

# --- surface kinds ---------------------------------------------------------
comptime POPUP_MENU = 1
comptime POPUP_CONFIG = 2
comptime POPUP_SETTINGS = 3
comptime POPUP_ABOUT = 4
comptime POPUP_GOTO = 5

# --- actions ---------------------------------------------------------------
comptime A_NONE = 0
comptime A_MENU_FILE = 1
comptime A_MENU_EDIT = 2
comptime A_MENU_VIEW = 3
comptime A_MENU_RUN = 4
comptime A_MENU_HELP = 5
comptime A_MENU_SDK = 6

comptime A_RUN = 10
comptime A_BUILD = 11
comptime A_STOP = 12
comptime A_RUN_EXE = 13
comptime A_CONFIG_COMBO = 14
comptime A_CONFIG_SET = 15

comptime A_ACT_FILES = 20
comptime A_ACT_RUN = 21
comptime A_ACT_SETTINGS = 22
comptime A_OPEN_FOLDER = 23
comptime A_REFRESH_TREE = 24

comptime A_TAB = 30
comptime A_TAB_CLOSE = 31
comptime A_TREE = 32
comptime A_PANEL_TAB = 33
comptime A_PANEL_CLOSE = 34
comptime A_DIAG = 35

comptime A_START_OPEN = 40
comptime A_START_NEW = 41
comptime A_START_FOLDER = 42

comptime A_NEW = 50
comptime A_OPEN_FILE = 51
comptime A_SAVE = 52
comptime A_SAVE_AS = 53
comptime A_CLOSE_TAB = 54
comptime A_EXIT = 55
comptime A_UNDO = 56
comptime A_REDO = 57
comptime A_CUT = 58
comptime A_COPY = 59
comptime A_PASTE = 60
comptime A_SELECT_ALL = 61
comptime A_TOGGLE_SIDEBAR = 62
comptime A_TOGGLE_PANEL = 63
comptime A_TOGGLE_THEME = 64
comptime A_FONT_UP = 65
comptime A_FONT_DOWN = 66
comptime A_FONT_RESET = 67
comptime A_ABOUT = 68
comptime A_GITHUB = 69
comptime A_SETTINGS = 70

comptime A_DLG_CLOSE = 80
comptime A_DLG_THEME_DARK = 81
comptime A_DLG_THEME_LIGHT = 82
comptime A_DLG_FONT_MINUS = 83
comptime A_DLG_FONT_PLUS = 84
comptime A_DLG_BROWSE_SDK = 85
comptime A_DLG_AUTODETECT = 86
comptime A_DLG_CONFIG_DEBUG = 87
comptime A_DLG_CONFIG_RELEASE = 88
comptime A_DLG_APPLY = 89
comptime A_DLG_FIELD_SDK = 90
comptime A_DLG_FIELD_FONT = 91
comptime A_DLG_ABOUT_CLOSE = 92
comptime A_DLG_FONT_RESET = 93
comptime A_DLG_THEME_NEXT = 94
comptime A_DLG_ACCENT_FIELD = 95
comptime A_DLG_ACCENT_APPLY = 96
comptime A_DLG_ACCENT_RESET = 97

comptime A_DRAG_SIDEBAR = 100
comptime A_DRAG_PANEL = 101

comptime A_FIND_OPEN = 110
comptime A_FIND_REPLACE = 111
comptime A_FIND_NEXT = 112
comptime A_FIND_PREV = 113
comptime A_FIND_CLOSE = 114
comptime A_FIND_FIELD = 115
comptime A_REPL_FIELD = 116
comptime A_FIND_CASE = 117
comptime A_REPLACE_ONE = 118
comptime A_REPLACE_ALL = 119
comptime A_FIND_REGEX = 120
comptime A_GOTO_OPEN = 121
comptime A_GOTO_FIELD = 122
comptime A_GOTO_APPLY = 123
comptime A_GOTO_CLOSE = 124
comptime A_EOL_TOGGLE = 125
comptime A_TOGGLE_SPLIT = 126
comptime A_TOGGLE_MINIMAP = 127
comptime A_START_RECENT = 128
comptime A_START_TEMPLATE = 129
comptime A_START_CLONE = 130
comptime A_START_SDK = 131
comptime A_CLONE_FIELD = 132
comptime A_CLONE_APPLY = 133
comptime A_CLONE_CLOSE = 134
comptime POPUP_CLONE = 6
comptime POPUP_COMPLETE = 7
comptime POPUP_HOVER = 8
comptime A_SEARCH_FIELD = 135
comptime A_SEARCH_RUN = 136
comptime A_SEARCH_CASE = 137
comptime A_SEARCH_HIT = 138
comptime A_SEARCH_CLEAR = 139
comptime A_TERM_START = 140
comptime A_TERM_FIELD = 141
comptime A_COMPLETE_OPEN = 142
comptime A_COMPLETE_PICK = 143
comptime A_GOTO_DEF = 144
comptime A_HOVER_DOC = 145
comptime A_FIND_USAGES = 146
comptime A_RENAME_OPEN = 147
comptime A_RENAME_FIELD = 148
comptime A_RENAME_APPLY = 149
comptime A_RENAME_CLOSE = 150
comptime POPUP_RENAME = 9
comptime A_FORMAT_DOC = 151
comptime POPUP_SIG = 10
comptime A_QUICK_FIX = 152


@fieldwise_init
struct Tab(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var name: String
    var text: String
    var dirty: Bool
    var line: Int
    var col: Int
    var pos: Int
    var top_line: Int
    var untitled: Bool
    var eol: Int  # 0 = CRLF, 2 = LF (Scintilla SC_EOL_* values)
    var mtime: Int  # last-write FILETIME seen on disk, for external change detection


@fieldwise_init
struct Hit(Movable, Copyable, ImplicitlyCopyable):
    var x: Int
    var y: Int
    var w: Int
    var h: Int
    var action: Int
    var arg: Int


@fieldwise_init
struct PopupItem(Movable, Copyable, ImplicitlyCopyable):
    var label: String
    var shortcut: String
    var action: Int
    var arg: Int
    var enabled: Bool
    var kind: Int


def menu_item(label: String, shortcut: String, action: Int) -> PopupItem:
    return PopupItem(label, shortcut, action, 0, True, 0)


def menu_sep() -> PopupItem:
    return PopupItem("", "", A_NONE, 0, False, 1)
