"""moJoJo color themes (dark and light) and palette helpers."""

comptime THEME_DARK = 0
comptime THEME_LIGHT = 1


@fieldwise_init
struct Theme(Copyable, Movable, ImplicitlyCopyable):
    var name: String
    var is_dark: Bool
    var bg: UInt32
    var panel: UInt32
    var panel_alt: UInt32
    var surface: UInt32
    var active: UInt32
    var hover: UInt32
    var border: UInt32
    var border_soft: UInt32
    var text: UInt32
    var text_soft: UInt32
    var text_dim: UInt32
    var accent: UInt32
    var accent_fg: UInt32
    var accent_tint: UInt32
    var success: UInt32
    var warning: UInt32
    var error: UInt32
    var editor_bg: UInt32
    var editor_fg: UInt32
    var gutter_bg: UInt32
    var gutter_fg: UInt32
    var cur_line: UInt32
    var select_bg: UInt32
    var caret: UInt32
    var syn_keyword: UInt32
    var syn_type: UInt32
    var syn_string: UInt32
    var syn_comment: UInt32
    var syn_number: UInt32
    var syn_func: UInt32
    var syn_decorator: UInt32
    var syn_operator: UInt32
    var syn_self: UInt32


def dark_theme() -> Theme:
    return Theme(
        name="moJoJo Dark",
        is_dark=True,
        bg=0xFF181A1F,
        panel=0xFF17191E,
        panel_alt=0xFF1B1E24,
        surface=0xFF20242B,
        active=0xFF2A2E37,
        hover=0xFF242830,
        border=0xFF30343D,
        border_soft=0xFF262A32,
        text=0xFFD7DAE0,
        text_soft=0xFF9299A8,
        text_dim=0xFF6B7280,
        accent=0xFFFF7549,
        accent_fg=0xFF14161A,
        accent_tint=0xFF3A2620,
        success=0xFF72C58B,
        warning=0xFFE5B567,
        error=0xFFF06A74,
        editor_bg=0xFF1E2127,
        editor_fg=0xFFD7DAE0,
        gutter_bg=0xFF1A1D22,
        gutter_fg=0xFF5F6673,
        cur_line=0xFF242830,
        select_bg=0xFF36415A,
        caret=0xFFFF7549,
        syn_keyword=0xFFC678DD,
        syn_type=0xFFE5C07B,
        syn_string=0xFF98C379,
        syn_comment=0xFF68707E,
        syn_number=0xFFD19A66,
        syn_func=0xFF61AFEF,
        syn_decorator=0xFFE5B567,
        syn_operator=0xFF56B6C2,
        syn_self=0xFFE06C75,
    )


def light_theme() -> Theme:
    return Theme(
        name="moJoJo Light",
        is_dark=False,
        bg=0xFFF3F4F7,
        panel=0xFFECEEF2,
        panel_alt=0xFFF7F8FA,
        surface=0xFFE8EBF0,
        active=0xFFDDE2EA,
        hover=0xFFE2E6EC,
        border=0xFFC6CCD8,
        border_soft=0xFFDCE0E8,
        text=0xFF1E232B,
        text_soft=0xFF5B6472,
        text_dim=0xFF8A93A2,
        accent=0xFFE8590C,
        accent_fg=0xFFFFFFFF,
        accent_tint=0xFFFCE4D8,
        success=0xFF2F9E5B,
        warning=0xFFC7841A,
        error=0xFFD64550,
        editor_bg=0xFFFFFFFF,
        editor_fg=0xFF1E232B,
        gutter_bg=0xFFF3F4F7,
        gutter_fg=0xFF9AA3B2,
        cur_line=0xFFF2F5F9,
        select_bg=0xFFCDE3FA,
        caret=0xFFE8590C,
        syn_keyword=0xFFA626A4,
        syn_type=0xFFB7791F,
        syn_string=0xFF3E9B4F,
        syn_comment=0xFF9AA0AA,
        syn_number=0xFFB45309,
        syn_func=0xFF2F6FD0,
        syn_decorator=0xFFC2410C,
        syn_operator=0xFF0E7A8C,
        syn_self=0xFFC2415B,
    )


def midnight_theme() -> Theme:
    # Deep blue dark theme.
    return Theme(
        name="moJoJo Midnight",
        is_dark=True,
        bg=0xFF0F1420,
        panel=0xFF0C101A,
        panel_alt=0xFF121826,
        surface=0xFF1A2233,
        active=0xFF243049,
        hover=0xFF1E2839,
        border=0xFF2B3850,
        border_soft=0xFF1C2536,
        text=0xFFD6DEEB,
        text_soft=0xFF8E9BB3,
        text_dim=0xFF5F6C84,
        accent=0xFF5AA9FF,
        accent_fg=0xFF0B1018,
        accent_tint=0xFF1B2C44,
        success=0xFF6FD08C,
        warning=0xFFE8C170,
        error=0xFFF2707A,
        editor_bg=0xFF121826,
        editor_fg=0xFFD6DEEB,
        gutter_bg=0xFF0E1420,
        gutter_fg=0xFF55627A,
        cur_line=0xFF1A2233,
        select_bg=0xFF2C3F5E,
        caret=0xFF5AA9FF,
        syn_keyword=0xFFC792EA,
        syn_type=0xFFFFCB6B,
        syn_string=0xFFA5D6A7,
        syn_comment=0xFF5F6C84,
        syn_number=0xFFF78C6C,
        syn_func=0xFF82AAFF,
        syn_decorator=0xFFFFCB6B,
        syn_operator=0xFF89DDFF,
        syn_self=0xFFF07178,
    )


def nord_theme() -> Theme:
    # Cool grey-blue dark theme (Nord palette).
    return Theme(
        name="moJoJo Nord",
        is_dark=True,
        bg=0xFF2E3440,
        panel=0xFF2B303B,
        panel_alt=0xFF333A47,
        surface=0xFF3B4252,
        active=0xFF434C5E,
        hover=0xFF3D4556,
        border=0xFF4C566A,
        border_soft=0xFF3A4252,
        text=0xFFECEFF4,
        text_soft=0xFFB8C0CE,
        text_dim=0xFF7B8698,
        accent=0xFF88C0D0,
        accent_fg=0xFF2E3440,
        accent_tint=0xFF3B4C57,
        success=0xFFA3BE8C,
        warning=0xFFEBCB8B,
        error=0xFFBF616A,
        editor_bg=0xFF2E3440,
        editor_fg=0xFFECEFF4,
        gutter_bg=0xFF2B303B,
        gutter_fg=0xFF616E88,
        cur_line=0xFF3B4252,
        select_bg=0xFF4C566A,
        caret=0xFF88C0D0,
        syn_keyword=0xFF81A1C1,
        syn_type=0xFF8FBCBB,
        syn_string=0xFFA3BE8C,
        syn_comment=0xFF616E88,
        syn_number=0xFFB48EAD,
        syn_func=0xFF88C0D0,
        syn_decorator=0xFFEBCB8B,
        syn_operator=0xFF81A1C1,
        syn_self=0xFFBF616A,
    )


def solar_theme() -> Theme:
    # Warm light theme (Solarized Light palette).
    return Theme(
        name="moJoJo Solar",
        is_dark=False,
        bg=0xFFFDF6E3,
        panel=0xFFF5EFDC,
        panel_alt=0xFFFAF3E0,
        surface=0xFFEEE8D5,
        active=0xFFE4DEC9,
        hover=0xFFE9E3CF,
        border=0xFFD3CDB8,
        border_soft=0xFFE6E0CC,
        text=0xFF073642,
        text_soft=0xFF586E75,
        text_dim=0xFF93A1A1,
        accent=0xFFCB4B16,
        accent_fg=0xFFFFFFFF,
        accent_tint=0xFFF6DFD0,
        success=0xFF859900,
        warning=0xFFB58900,
        error=0xFFDC322F,
        editor_bg=0xFFFDF6E3,
        editor_fg=0xFF073642,
        gutter_bg=0xFFF5EFDC,
        gutter_fg=0xFF93A1A1,
        cur_line=0xFFF2ECDA,
        select_bg=0xFFE0DBC8,
        caret=0xFFCB4B16,
        syn_keyword=0xFF859900,
        syn_type=0xFFB58900,
        syn_string=0xFF2AA198,
        syn_comment=0xFF93A1A1,
        syn_number=0xFFD33682,
        syn_func=0xFF268BD2,
        syn_decorator=0xFFCB4B16,
        syn_operator=0xFF6C71C4,
        syn_self=0xFFDC322F,
    )


def theme_count() -> Int:
    return 5


def theme_name(kind: Int) -> String:
    if kind == 1:
        return "Light"
    if kind == 2:
        return "Midnight"
    if kind == 3:
        return "Nord"
    if kind == 4:
        return "Solar"
    return "Dark"


def _hex_val(c: Int) -> Int:
    if c >= 48 and c <= 57:
        return c - 48
    if c >= 65 and c <= 70:
        return c - 55
    if c >= 97 and c <= 102:
        return c - 87
    return -1


def parse_hex_color(s: String) -> UInt32:
    # Parses "RRGGBB" (or "#RRGGBB") into 0xFFRRGGBB; returns 0 when invalid.
    var n = s.byte_length()
    var start = 0
    if n > 0 and Int(s.unsafe_ptr()[0]) == 35:
        start = 1
    if n - start != 6:
        return 0
    var v = 0
    for k in range(start, n):
        var d = _hex_val(Int(s.unsafe_ptr()[k]))
        if d < 0:
            return 0
        v = (v << 4) | d
    return 0xFF000000 | UInt32(v)


def apply_accent(th: Theme, hex: String) -> Theme:
    # Override accent, caret and the accent tint from a user colour.
    var t = th.copy()
    var c = parse_hex_color(hex)
    if c == 0:
        return t
    t.accent = c
    t.caret = c
    # Tint = accent blended ~22% into the background.
    var r = (Int((c >> 16) & 0xFF) * 22 + Int((t.bg >> 16) & 0xFF) * 78) // 100
    var g = (Int((c >> 8) & 0xFF) * 22 + Int((t.bg >> 8) & 0xFF) * 78) // 100
    var b = (Int(c & 0xFF) * 22 + Int(t.bg & 0xFF) * 78) // 100
    t.accent_tint = 0xFF000000 | UInt32((r << 16) | (g << 8) | b)
    return t


def make_theme(kind: Int) -> Theme:
    if kind == THEME_LIGHT:
        return light_theme()
    if kind == 2:
        return midnight_theme()
    if kind == 3:
        return nord_theme()
    if kind == 4:
        return solar_theme()
    return dark_theme()
