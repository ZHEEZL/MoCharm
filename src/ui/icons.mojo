"""Small vector icon set drawn directly through the host display list."""

from src.graphics.canvas import Canvas, FONT_UI, CENTER, VCENTER

comptime ICON_FILES = 1
comptime ICON_SEARCH = 2
comptime ICON_RUN = 3
comptime ICON_STOP = 4
comptime ICON_BUILD = 5
comptime ICON_SAVE = 6
comptime ICON_GEAR = 7
comptime ICON_CLOSE = 8
comptime ICON_CHEV_RIGHT = 9
comptime ICON_CHEV_DOWN = 10
comptime ICON_CHEV_UP = 11
comptime ICON_FOLDER = 12
comptime ICON_FILE = 13
comptime ICON_PLUS = 14
comptime ICON_TERMINAL = 15
comptime ICON_WARNING = 16
comptime ICON_ERROR = 17
comptime ICON_REFRESH = 18
comptime ICON_SUN = 19
comptime ICON_SIDEBAR = 20
comptime ICON_PANEL = 21
comptime ICON_OPEN = 22
comptime ICON_NEW = 23
comptime ICON_CHECK = 24
comptime ICON_TRASH = 25


def _seg(c: Canvas, x1: Int, y1: Int, x2: Int, y2: Int, color: UInt32, w: Int = 1) -> None:
    c.line(x1, y1, x2, y2, color, w)


def _tri(c: Canvas, pts: List[Float32], color: UInt32) -> None:
    c.poly(pts, color, 1, True, True)


def draw_icon(c: Canvas, icon: Int, cx: Int, cy: Int, size: Int, color: UInt32) -> None:
    var s = size
    if s < 8:
        s = 8
    var h = s // 2
    if icon == ICON_RUN:
        var pts = List[Float32]()
        pts.append(Float32(cx - h + 2))
        pts.append(Float32(cy - h))
        pts.append(Float32(cx + h))
        pts.append(Float32(cy))
        pts.append(Float32(cx - h + 2))
        pts.append(Float32(cy + h))
        _tri(c, pts, color)
    elif icon == ICON_STOP:
        c.rect(cx - h + 2, cy - h + 2, s - 4, s - 4, color, 2)
    elif icon == ICON_BUILD:
        # hammer: diagonal handle + head
        _seg(c, cx - h + 3, cy + h - 3, cx + 1, cy - 1, color, 3)
        c.rect(cx - 1, cy - h, h + 2, 4, color, 1)
        _seg(c, cx - 1, cy - h + 2, cx + 1, cy - h + 2, color, 1)
        c.rect(cx - h + 2, cy - h + 1, 4, h, color, 1)
    elif icon == ICON_SAVE:
        _seg(c, cx, cy - h, cx, cy + 2, color, 2)
        _seg(c, cx - 4, cy - 2, cx, cy + 2, color, 2)
        _seg(c, cx + 4, cy - 2, cx, cy + 2, color, 2)
        _seg(c, cx - h, cy + h - 1, cx + h, cy + h - 1, color, 2)
        _seg(c, cx - h, cy + h - 1, cx - h, cy + 2, color, 2)
        _seg(c, cx + h, cy + h - 1, cx + h, cy + 2, color, 2)
    elif icon == ICON_FILES:
        c.outline(cx - h + 4, cy - h, s - 5, s - 4, color, 2)
        c.outline(cx - h, cy - h + 3, s - 5, s - 3, color, 2)
    elif icon == ICON_SEARCH:
        c.circle(cx - 2, cy - 2, h - 2, color, 1)
        _seg(c, cx + 2, cy + 2, cx + h, cy + h, color, 2)
    elif icon == ICON_GEAR:
        c.circle(cx, cy, h - 4, color, 1)
        c.circle(cx, cy, 2, color)
        _seg(c, cx, cy - h, cx, cy - h + 4, color, 2)
        _seg(c, cx, cy + h - 4, cx, cy + h, color, 2)
        _seg(c, cx - h, cy, cx - h + 4, cy, color, 2)
        _seg(c, cx + h - 4, cy, cx + h, cy, color, 2)
        _seg(c, cx - h + 3, cy - h + 3, cx - h + 6, cy - h + 6, color, 2)
        _seg(c, cx + h - 6, cy - h + 6, cx + h - 3, cy - h + 3, color, 2)
        _seg(c, cx - h + 3, cy + h - 3, cx - h + 6, cy + h - 6, color, 2)
        _seg(c, cx + h - 6, cy + h - 6, cx + h - 3, cy + h - 3, color, 2)
    elif icon == ICON_CLOSE:
        _seg(c, cx - h + 3, cy - h + 3, cx + h - 3, cy + h - 3, color, 1)
        _seg(c, cx + h - 3, cy - h + 3, cx - h + 3, cy + h - 3, color, 1)
    elif icon == ICON_CHEV_RIGHT:
        _seg(c, cx - 2, cy - 4, cx + 2, cy, color, 1)
        _seg(c, cx + 2, cy, cx - 2, cy + 4, color, 1)
    elif icon == ICON_CHEV_DOWN:
        _seg(c, cx - 4, cy - 2, cx, cy + 2, color, 1)
        _seg(c, cx, cy + 2, cx + 4, cy - 2, color, 1)
    elif icon == ICON_CHEV_UP:
        _seg(c, cx - 4, cy + 2, cx, cy - 2, color, 1)
        _seg(c, cx, cy - 2, cx + 4, cy + 2, color, 1)
    elif icon == ICON_FOLDER:
        c.rect(cx - h + 1, cy - h + 4, s - 2, s - 6, color, 2)
        c.rect(cx - h + 4, cy - h + 3, s - 3, s - 4, color, 2)
    elif icon == ICON_FILE:
        c.outline(cx - h + 3, cy - h + 1, s - 6, s - 2, color, 2)
        _seg(c, cx - 2, cy - 1, cx + 3, cy - 1, color, 1)
        _seg(c, cx - 2, cy + 2, cx + 3, cy + 2, color, 1)
    elif icon == ICON_PLUS:
        _seg(c, cx - 4, cy, cx + 4, cy, color, 1)
        _seg(c, cx, cy - 4, cx, cy + 4, color, 1)
    elif icon == ICON_TERMINAL:
        c.outline(cx - h, cy - h + 2, s, s - 4, color, 2)
        _seg(c, cx - h + 3, cy - 2, cx - 1, cy + 1, color, 1)
        _seg(c, cx - 1, cy + 1, cx - h + 3, cy + 4, color, 1)
        _seg(c, cx + 1, cy + 4, cx + h - 3, cy + 4, color, 1)
    elif icon == ICON_WARNING:
        _seg(c, cx, cy - h + 2, cx + h, cy + h - 2, color, 1)
        _seg(c, cx + h, cy + h - 2, cx - h, cy + h - 2, color, 1)
        _seg(c, cx - h, cy + h - 2, cx, cy - h + 2, color, 1)
        _seg(c, cx, cy - 2, cx, cy + 2, color, 1)
        c.circle(cx, cy + 5, 1, color)
    elif icon == ICON_ERROR:
        c.circle(cx, cy, h, color, 1)
        _seg(c, cx, cy - 4, cx, cy + 1, color, 1)
        c.circle(cx, cy + 4, 1, color)
    elif icon == ICON_REFRESH:
        c.arc(cx, cy, h - 2, Float32(-1.2), Float32(4.4), color, 2)
        _seg(c, cx + h - 6, cy - 3, cx + h - 2, cy - 4, color, 2)
        _seg(c, cx + h - 2, cy - 4, cx + h - 3, cy, color, 2)
    elif icon == ICON_SUN:
        c.circle(cx, cy, h - 5, color, 1)
        c.circle(cx, cy, 2, color)
        _seg(c, cx, cy - h + 1, cx, cy - h + 4, color, 1)
        _seg(c, cx, cy + h - 4, cx, cy + h - 1, color, 1)
        _seg(c, cx - h + 1, cy, cx - h + 4, cy, color, 1)
        _seg(c, cx + h - 4, cy, cx + h - 1, cy, color, 1)
    elif icon == ICON_SIDEBAR:
        c.outline(cx - h, cy - h + 2, s, s - 4, color, 2)
        _seg(c, cx - h + 5, cy - h + 3, cx - h + 5, cy + h - 3, color, 1)
    elif icon == ICON_PANEL:
        c.outline(cx - h, cy - h + 2, s, s - 4, color, 2)
        _seg(c, cx - h + 1, cy + 1, cx + h - 1, cy + 1, color, 1)
    elif icon == ICON_OPEN:
        c.outline(cx - h + 2, cy - h + 2, s - 4, s - 4, color, 2)
        _seg(c, cx - h + 2, cy - h + 2, cx, cy, color, 1)
        _seg(c, cx, cy, cx + h - 4, cy - h + 4, color, 1)
    elif icon == ICON_CHECK:
        _seg(c, cx - 4, cy, cx - 1, cy + 3, color, 1)
        _seg(c, cx - 1, cy + 3, cx + 4, cy - 3, color, 1)
    elif icon == ICON_TRASH:
        c.outline(cx - h + 4, cy - h + 4, s - 8, s - 5, color, 2)
        _seg(c, cx - h + 3, cy - h + 3, cx + h - 3, cy - h + 3, color, 1)
    else:
        c.circle(cx, cy, h - 3, color, 1)


def logo(c: Canvas, cx: Int, cy: Int, size: Int, bg_color: UInt32, fg_color: UInt32) -> None:
    var half = size // 2
    c.rect(cx - half, cy - half, size, size, bg_color, size // 3)
    var fs = Float32(size) * Float32(0.72)
    c.text("M", cx - half, cy - half - 1, size, size, fs, 800, fg_color, CENTER | VCENTER, FONT_UI)
