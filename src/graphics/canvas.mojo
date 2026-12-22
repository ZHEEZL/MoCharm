"""Drawing helpers on top of the host display list. All coordinates are
logical pixels at 96 DPI; the host applies the monitor scale."""

from std.collections import List
from src.platform import host
from src.ui.theme import Theme

comptime LEFT = 0
comptime CENTER = 1
comptime RIGHT = 2
comptime VCENTER = 4
comptime WRAP = 8
comptime ELLIPSIS = 16
comptime BOTTOM = 64

comptime FONT_UI = 0
comptime FONT_MONO = 1


struct Canvas:
    var surf: Int
    var bg: UInt32
    var fg: UInt32
    var soft: UInt32
    var dim: UInt32
    var border: UInt32
    var accent: UInt32
    var surface: UInt32
    var active: UInt32
    var mono_font: String

    def __init__(out self, surf: Int, theme: Theme):
        self.surf = surf
        self.bg = theme.bg
        self.fg = theme.text
        self.soft = theme.text_soft
        self.dim = theme.text_dim
        self.border = theme.border
        self.accent = theme.accent
        self.surface = theme.surface
        self.active = theme.active
        self.mono_font = "JetBrains Mono"

    def rect(
        self,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        color: UInt32,
        radius: Int = 0,
        stroke: Int = 0,
    ) -> None:
        if w <= 0 or h <= 0:
            return
        host.draw_rect(
            self.surf,
            Float32(x),
            Float32(y),
            Float32(w),
            Float32(h),
            color,
            Float32(radius),
            Float32(stroke),
        )

    def grad_rect(
        self,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        c0: UInt32,
        c1: UInt32,
        radius: Int = 0,
        vertical: Bool = False,
    ) -> None:
        if w <= 0 or h <= 0:
            return
        host.draw_grad_rect(
            self.surf,
            Float32(x),
            Float32(y),
            Float32(w),
            Float32(h),
            c0,
            c1,
            Float32(radius),
            vertical,
        )

    def line_f(
        self, x1: Float32, y1: Float32, x2: Float32, y2: Float32, color: UInt32, width: Float32 = 1.25
    ) -> None:
        host.draw_line(self.surf, x1, y1, x2, y2, color, width)

    def circle_f(self, cx: Float32, cy: Float32, r: Float32, color: UInt32, stroke: Float32 = 0.0) -> None:
        host.draw_circle(self.surf, cx, cy, r, color, stroke)

    def outline(self, x: Int, y: Int, w: Int, h: Int, color: UInt32, radius: Int = 0) -> None:
        if w <= 0 or h <= 0:
            return
        host.draw_rect(
            self.surf,
            Float32(x) + Float32(0.5),
            Float32(y) + Float32(0.5),
            Float32(w) - Float32(1),
            Float32(h) - Float32(1),
            color,
            Float32(radius),
            Float32(1),
        )

    def line(self, x1: Int, y1: Int, x2: Int, y2: Int, color: UInt32, width: Int = 1) -> None:
        host.draw_line(
            self.surf,
            Float32(x1),
            Float32(y1),
            Float32(x2),
            Float32(y2),
            color,
            Float32(width),
        )

    def circle(self, cx: Int, cy: Int, r: Int, color: UInt32, stroke: Int = 0) -> None:
        host.draw_circle(self.surf, Float32(cx), Float32(cy), Float32(r), color, Float32(stroke))

    def arc(
        self,
        cx: Int,
        cy: Int,
        r: Int,
        a0: Float32,
        sweep: Float32,
        color: UInt32,
        width: Int = 1,
    ) -> None:
        host.draw_arc(
            self.surf, Float32(cx), Float32(cy), Float32(r), a0, sweep, color, Float32(width)
        )

    def poly(
        self, pts: List[Float32], color: UInt32, width: Int = 1, closed: Bool = False, fill: Bool = False
    ) -> None:
        host.draw_poly(self.surf, pts, color, Float32(width), closed, fill)

    def text(
        self,
        s: String,
        x: Int,
        y: Int,
        w: Int,
        h: Int,
        size: Float32,
        weight: Int,
        color: UInt32,
        align: Int = LEFT,
        fam: Int = FONT_UI,
    ) -> None:
        host.draw_text(self.surf, s, Float32(x), Float32(y), Float32(w), Float32(h), size, weight, color, align, fam)

    def text_w(self, s: String, size: Float32, weight: Int = 400, fam: Int = FONT_UI) -> Int:
        return Int(host.text_width(s, size, weight, fam))

    def clip(self, x: Int, y: Int, w: Int, h: Int) -> None:
        host.push_clip(self.surf, Float32(x), Float32(y), Float32(max(w, 0)), Float32(max(h, 0)))

    def unclip(self) -> None:
        host.pop_clip(self.surf)
