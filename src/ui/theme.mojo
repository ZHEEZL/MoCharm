"""MoCharm color themes (dark and light) and palette helpers."""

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
        name="MoCharm Dark",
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
        name="MoCharm Light",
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


def make_theme(kind: Int) -> Theme:
    if kind == THEME_LIGHT:
        return light_theme()
    return dark_theme()
