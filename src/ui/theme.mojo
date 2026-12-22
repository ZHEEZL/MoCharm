"""moJoJo color themes modeled after JetBrains PyCharm New UI (Islands Dark/Light)."""

comptime THEME_ISLANDS_DARK = 0
comptime THEME_ISLANDS_LIGHT = 1
comptime THEME_DARCULA = 2
comptime THEME_MIDNIGHT = 3
comptime THEME_NORD = 4
comptime THEME_MATERIAL_OCEANIC = 5
comptime THEME_MATERIAL_DARKER = 6
comptime THEME_MATERIAL_PALENIGHT = 7
comptime THEME_SYNTHWAVE = 8


@fieldwise_init
struct Theme(Copyable, Movable, ImplicitlyCopyable):
    var name: String
    var is_dark: Bool
    var bg: UInt32          # Outer frame, header bar, stripes, status bar, island gaps
    var panel: UInt32       # Floating island surface (Project, Structure, Bottom tool windows)
    var panel_alt: UInt32   # Popups, dialogs, elevated cards
    var surface: UInt32     # Inputs, dropdown pills, secondary buttons
    var active: UInt32      # Selected row / active pill tint (PyCharm blue wash)
    var hover: UInt32       # Hover fill
    var border: UInt32      # Island & control borders
    var border_soft: UInt32 # Subtle internal hairlines
    var text: UInt32
    var text_soft: UInt32
    var text_dim: UInt32
    var accent: UInt32      # Primary accent (JetBrains Blue #3574F0)
    var accent_fg: UInt32
    var accent_tint: UInt32
    var run_green: UInt32   # Iconic PyCharm green Run triangle
    var stop_red: UInt32    # Iconic PyCharm red Stop square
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


def islands_dark_theme() -> Theme:
    # JetBrains PyCharm 2025.2.4 New UI — Dark (seamless 1px-divided chrome/editor)
    return Theme(
        name="Dark",
        is_dark=True,
        bg=0xFF2B2D30,
        panel=0xFF2B2D30,
        panel_alt=0xFF2B2D30,
        surface=0xFF393B40,
        active=0xFF2E436E,
        hover=0xFF393B40,
        border=0xFF393B40,
        border_soft=0xFF323438,
        text=0xFFDFE1E5,
        text_soft=0xFF9DA0A8,
        text_dim=0xFF6F737A,
        accent=0xFF3574F0,
        accent_fg=0xFFFFFFFF,
        accent_tint=0xFF2E436E,
        run_green=0xFF57965C,
        stop_red=0xFFDB5C5C,
        success=0xFF5FAD65,
        warning=0xFFF2C55C,
        error=0xFFF75464,
        editor_bg=0xFF1E1F22,
        editor_fg=0xFFBCBEC4,
        gutter_bg=0xFF1E1F22,
        gutter_fg=0xFF4B5059,
        cur_line=0xFF26282E,
        select_bg=0xFF214283,
        caret=0xFFCED0D6,
        syn_keyword=0xFFCF8E6D,
        syn_type=0xFF57B2C2,
        syn_string=0xFF6AAB73,
        syn_comment=0xFF7A7E85,
        syn_number=0xFF2AACB8,
        syn_func=0xFF56A8F5,
        syn_decorator=0xFFB3AE60,
        syn_operator=0xFFBCBEC4,
        syn_self=0xFFC77DBB,
    )


def islands_light_theme() -> Theme:
    # JetBrains PyCharm 2025.2.4 New UI — Light
    return Theme(
        name="Light",
        is_dark=False,
        bg=0xFFF7F8FA,
        panel=0xFFF7F8FA,
        panel_alt=0xFFFFFFFF,
        surface=0xFFEBECF0,
        active=0xFFD4E2FF,
        hover=0xFFEBECF0,
        border=0xFFDFE1E5,
        border_soft=0xFFEBECF0,
        text=0xFF080808,
        text_soft=0xFF5A5D6B,
        text_dim=0xFF818594,
        accent=0xFF3574F0,
        accent_fg=0xFFFFFFFF,
        accent_tint=0xFFD4E2FF,
        run_green=0xFF208A3C,
        stop_red=0xFFC94F4F,
        success=0xFF208A3C,
        warning=0xFFA66B00,
        error=0xFFDB3B4B,
        editor_bg=0xFFFFFFFF,
        editor_fg=0xFF080808,
        gutter_bg=0xFFFFFFFF,
        gutter_fg=0xFFAEB3C2,
        cur_line=0xFFF5F8FE,
        select_bg=0xFFA6D2FF,
        caret=0xFF000000,
        syn_keyword=0xFF0033B3,
        syn_type=0xFF006666,
        syn_string=0xFF067D17,
        syn_comment=0xFF8C8C8C,
        syn_number=0xFF1750EB,
        syn_func=0xFF00627A,
        syn_decorator=0xFF9E880D,
        syn_operator=0xFF080808,
        syn_self=0xFF94558D,
    )


def darcula_theme() -> Theme:
    # Classic PyCharm Darcula (warm charcoal palette)
    return Theme(
        name="Darcula",
        is_dark=True,
        bg=0xFF3C3F41,
        panel=0xFF2B2B2B,
        panel_alt=0xFF313335,
        surface=0xFF3C3F41,
        active=0xFF2F65CA,
        hover=0xFF45494C,
        border=0xFF515658,
        border_soft=0xFF383A3C,
        text=0xFFBBBBBB,
        text_soft=0xFF909396,
        text_dim=0xFF707376,
        accent=0xFF4A88C7,
        accent_fg=0xFFFFFFFF,
        accent_tint=0xFF2D3E52,
        run_green=0xFF499C54,
        stop_red=0xFFC75450,
        success=0xFF499C54,
        warning=0xFFBE9117,
        error=0xFFFF5261,
        editor_bg=0xFF2B2B2B,
        editor_fg=0xFFA9B7C6,
        gutter_bg=0xFF313335,
        gutter_fg=0xFF606366,
        cur_line=0xFF323232,
        select_bg=0xFF214283,
        caret=0xFFBBBBBB,
        syn_keyword=0xFFCC7832,
        syn_type=0xFF4EADE5,
        syn_string=0xFF6A8759,
        syn_comment=0xFF808080,
        syn_number=0xFF6897BB,
        syn_func=0xFFFFC66D,
        syn_decorator=0xFFBBB529,
        syn_operator=0xFFA9B7C6,
        syn_self=0xFF94558D,
    )


def midnight_theme() -> Theme:
    return Theme(
        name="Midnight",
        is_dark=True,
        bg=0xFF1A2030,
        panel=0xFF101521,
        panel_alt=0xFF161D2D,
        surface=0xFF1D263B,
        active=0xFF233961,
        hover=0xFF242E45,
        border=0xFF2B3852,
        border_soft=0xFF1C2436,
        text=0xFFD6DEEB,
        text_soft=0xFF8E9BB3,
        text_dim=0xFF5F6C84,
        accent=0xFF5AA9FF,
        accent_fg=0xFF0B1018,
        accent_tint=0xFF1B2C44,
        run_green=0xFF56B870,
        stop_red=0xFFE06C75,
        success=0xFF6FD08C,
        warning=0xFFE8C170,
        error=0xFFF2707A,
        editor_bg=0xFF101521,
        editor_fg=0xFFD6DEEB,
        gutter_bg=0xFF101521,
        gutter_fg=0xFF4A5670,
        cur_line=0xFF171E30,
        select_bg=0xFF253C63,
        caret=0xFF5AA9FF,
        syn_keyword=0xFFC792EA,
        syn_type=0xFF7FDBCA,
        syn_string=0xFFADDB67,
        syn_comment=0xFF637777,
        syn_number=0xFFF78C6C,
        syn_func=0xFF82AAFF,
        syn_decorator=0xFFFFCB6B,
        syn_operator=0xFF89DDFF,
        syn_self=0xFFFF5874,
    )


def nord_theme() -> Theme:
    return Theme(
        name="Nord",
        is_dark=True,
        bg=0xFF3B4252,
        panel=0xFF2E3440,
        panel_alt=0xFF343B49,
        surface=0xFF3B4252,
        active=0xFF43536D,
        hover=0xFF434C5E,
        border=0xFF4C566A,
        border_soft=0xFF39404F,
        text=0xFFECEFF4,
        text_soft=0xFFB8C0CE,
        text_dim=0xFF7B8698,
        accent=0xFF88C0D0,
        accent_fg=0xFF2E3440,
        accent_tint=0xFF364857,
        run_green=0xFFA3BE8C,
        stop_red=0xFFBF616A,
        success=0xFFA3BE8C,
        warning=0xFFEBCB8B,
        error=0xFFBF616A,
        editor_bg=0xFF2E3440,
        editor_fg=0xFFECEFF4,
        gutter_bg=0xFF2E3440,
        gutter_fg=0xFF616E88,
        cur_line=0xFF343B49,
        select_bg=0xFF434C5E,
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


def material_oceanic_theme() -> Theme:
    # Modeled after JetBrains Material Theme UI — Oceanic
    return Theme(
        name="Material Oceanic",
        is_dark=True,
        bg=0xFF1E272C,
        panel=0xFF263238,
        panel_alt=0xFF2E3C43,
        surface=0xFF2E3C43,
        active=0xFF344954,
        hover=0xFF32424A,
        border=0xFF37474F,
        border_soft=0xFF2B3940,
        text=0xFFCDD3DE,
        text_soft=0xFF90A4AE,
        text_dim=0xFF607D8B,
        accent=0xFF80CBC4,
        accent_fg=0xFF182226,
        accent_tint=0xFF264044,
        run_green=0xFFC3E88D,
        stop_red=0xFFF07178,
        success=0xFFC3E88D,
        warning=0xFFFFCB6B,
        error=0xFFFF5370,
        editor_bg=0xFF263238,
        editor_fg=0xFFCDD3DE,
        gutter_bg=0xFF263238,
        gutter_fg=0xFF546E7A,
        cur_line=0xFF1F2A30,
        select_bg=0xFF37474F,
        caret=0xFFFFCC00,
        syn_keyword=0xFFC792EA,
        syn_type=0xFFFFCB6B,
        syn_string=0xFFC3E88D,
        syn_comment=0xFF546E7A,
        syn_number=0xFFF78C6C,
        syn_func=0xFF82AAFF,
        syn_decorator=0xFF89DDFF,
        syn_operator=0xFF89DDFF,
        syn_self=0xFFF07178,
    )


def material_darker_theme() -> Theme:
    return Theme(
        name="Material Darker",
        is_dark=True,
        bg=0xFF1A1A1A,
        panel=0xFF212121,
        panel_alt=0xFF2A2A2A,
        surface=0xFF2C2C2C,
        active=0xFF383838,
        hover=0xFF303030,
        border=0xFF383838,
        border_soft=0xFF282828,
        text=0xFFEEFFFF,
        text_soft=0xFF9E9E9E,
        text_dim=0xFF616161,
        accent=0xFFFF9800,
        accent_fg=0xFF141414,
        accent_tint=0xFF3A2B18,
        run_green=0xFFC3E88D,
        stop_red=0xFFF07178,
        success=0xFFC3E88D,
        warning=0xFFFFCB6B,
        error=0xFFFF5370,
        editor_bg=0xFF212121,
        editor_fg=0xFFEEFFFF,
        gutter_bg=0xFF212121,
        gutter_fg=0xFF545454,
        cur_line=0xFF191919,
        select_bg=0xFF353535,
        caret=0xFFFFCC00,
        syn_keyword=0xFFC792EA,
        syn_type=0xFFFFCB6B,
        syn_string=0xFFC3E88D,
        syn_comment=0xFF545454,
        syn_number=0xFFF78C6C,
        syn_func=0xFF82AAFF,
        syn_decorator=0xFF89DDFF,
        syn_operator=0xFF89DDFF,
        syn_self=0xFFF07178,
    )


def material_palenight_theme() -> Theme:
    return Theme(
        name="Palenight",
        is_dark=True,
        bg=0xFF1F2233,
        panel=0xFF292D3E,
        panel_alt=0xFF32374D,
        surface=0xFF343A52,
        active=0xFF404868,
        hover=0xFF363C54,
        border=0xFF3F4560,
        border_soft=0xFF30354A,
        text=0xFFA6ACCD,
        text_soft=0xFF8790B5,
        text_dim=0xFF676E95,
        accent=0xFFAB47BC,
        accent_fg=0xFFFFFFFF,
        accent_tint=0xFF3B2848,
        run_green=0xFFC3E88D,
        stop_red=0xFFF07178,
        success=0xFFC3E88D,
        warning=0xFFFFCB6B,
        error=0xFFFF5370,
        editor_bg=0xFF292D3E,
        editor_fg=0xFFA6ACCD,
        gutter_bg=0xFF292D3E,
        gutter_fg=0xFF545B7A,
        cur_line=0xFF222636,
        select_bg=0xFF3B4261,
        caret=0xFFFFCC00,
        syn_keyword=0xFFC792EA,
        syn_type=0xFFFFCB6B,
        syn_string=0xFFC3E88D,
        syn_comment=0xFF676E95,
        syn_number=0xFFF78C6C,
        syn_func=0xFF82AAFF,
        syn_decorator=0xFF89DDFF,
        syn_operator=0xFF89DDFF,
        syn_self=0xFFF07178,
    )


def synthwave_theme() -> Theme:
    # Exact sampled JetBrains PyCharm 2025.2.4 — SynthWave '84 (Material)
    return Theme(
        name="SynthWave '84",
        is_dark=True,
        bg=0xFF2A2139,
        panel=0xFF2A2139,
        panel_alt=0xFF2B2239,
        surface=0xFF34294F,
        active=0xFF443763,
        hover=0xFF372B4D,
        border=0xFF34294F,
        border_soft=0xFF463564,
        text=0xFFF1EBF8,
        text_soft=0xFFB6AACF,
        text_dim=0xFF7E719B,
        accent=0xFFF92AAD,
        accent_fg=0xFFFFFFFF,
        accent_tint=0xFF443763,
        run_green=0xFF72F1B8,
        stop_red=0xFFFE4450,
        success=0xFF72F1B8,
        warning=0xFFFEDE5D,
        error=0xFFFE4450,
        editor_bg=0xFF262335,
        editor_fg=0xFFF1EBF8,
        gutter_bg=0xFF262335,
        gutter_fg=0xFF61577E,
        cur_line=0xFF362B4D,
        select_bg=0xFF4A3B6A,
        caret=0xFFFF7EDB,
        syn_keyword=0xFFFEDE5D,
        syn_type=0xFFFE4450,
        syn_string=0xFFFF8B39,
        syn_comment=0xFF848BBD,
        syn_number=0xFFF97E72,
        syn_func=0xFF36F9F6,
        syn_decorator=0xFFFF7EDB,
        syn_operator=0xFFFEDE5D,
        syn_self=0xFFFF7EDB,
    )


def theme_count() -> Int:
    return 9


def theme_name(kind: Int) -> String:
    if kind == THEME_ISLANDS_LIGHT:
        return "Light"
    if kind == THEME_DARCULA:
        return "Darcula"
    if kind == THEME_MIDNIGHT:
        return "Midnight"
    if kind == THEME_NORD:
        return "Nord"
    if kind == THEME_MATERIAL_OCEANIC:
        return "Material Oceanic"
    if kind == THEME_MATERIAL_DARKER:
        return "Material Darker"
    if kind == THEME_MATERIAL_PALENIGHT:
        return "Palenight"
    if kind == THEME_SYNTHWAVE:
        return "SynthWave '84"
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
    var t = th.copy()
    var c = parse_hex_color(hex)
    if c == 0:
        return t
    t.accent = c
    t.accent_fg = 0xFFFFFFFF
    var r = (Int((c >> 16) & 0xFF) * 24 + Int((t.panel >> 16) & 0xFF) * 76) // 100
    var g = (Int((c >> 8) & 0xFF) * 24 + Int((t.panel >> 8) & 0xFF) * 76) // 100
    var b = (Int(c & 0xFF) * 24 + Int(t.panel & 0xFF) * 76) // 100
    t.accent_tint = 0xFF000000 | UInt32((r << 16) | (g << 8) | b)
    return t


def make_theme(kind: Int) -> Theme:
    if kind == THEME_ISLANDS_LIGHT:
        return islands_light_theme()
    if kind == THEME_DARCULA:
        return darcula_theme()
    if kind == THEME_MIDNIGHT:
        return midnight_theme()
    if kind == THEME_NORD:
        return nord_theme()
    if kind == THEME_MATERIAL_OCEANIC:
        return material_oceanic_theme()
    if kind == THEME_MATERIAL_DARKER:
        return material_darker_theme()
    if kind == THEME_MATERIAL_PALENIGHT:
        return material_palenight_theme()
    if kind == THEME_SYNTHWAVE:
        return synthwave_theme()
    return islands_dark_theme()
