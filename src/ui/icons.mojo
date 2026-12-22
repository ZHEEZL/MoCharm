"""Crisp geometric vector icon set inspired by JetBrains New UI (ExpUI).

All arc angles are in DEGREES (matching native/mc_gfx.cpp CMD_ARC).
"""

from std.collections import List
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
comptime ICON_MENU = 26
comptime ICON_GIT = 27
comptime ICON_STRUCTURE = 28
comptime ICON_SPLIT = 29
comptime ICON_MINIMAP = 30
comptime ICON_FORMAT = 31
comptime ICON_LLVM = 32
comptime ICON_MOJO = 33
comptime ICON_MIN = 34
comptime ICON_MAX = 35
comptime ICON_RESTORE = 36
comptime ICON_FOLDER_OPEN = 37
comptime ICON_RUN_EXE = 38
comptime ICON_MOON = 39
comptime ICON_CHEV_LEFT = 40
comptime ICON_COMMIT = 41
comptime ICON_CLEAR = 42
comptime ICON_FILE_JSON = 43
comptime ICON_FILE_MD = 44
comptime ICON_FILE_CFG = 45
comptime ICON_FILE_CSV = 46
comptime ICON_FILE_SCRIPT = 47
comptime ICON_FILE_CODE = 48
comptime ICON_RUN_HOLLOW = 49
comptime ICON_PROBLEMS = 50
comptime ICON_MORE_VERT = 51
comptime ICON_MORE_HORIZ = 52
comptime ICON_BELL = 53


def _poly(c: Canvas, pts: List[Float32], color: UInt32, width: Float32 = 1.3, closed: Bool = False, fill: Bool = False) -> None:
    c.poly(pts, color, Int(width) if fill else 1, closed, fill)


def _pts2(x0: Float32, y0: Float32, x1: Float32, y1: Float32, x2: Float32, y2: Float32) -> List[Float32]:
    var pts = List[Float32]()
    pts.append(x0)
    pts.append(y0)
    pts.append(x1)
    pts.append(y1)
    pts.append(x2)
    pts.append(y2)
    return pts^


def draw_icon(c: Canvas, icon: Int, cx: Int, cy: Int, size: Int, color: UInt32) -> None:
    var s = Float32(max(8, size))
    var fx = Float32(cx)
    var fy = Float32(cy)
    var h = s * Float32(0.5)
    var sw = Float32(1.35) if size >= 13 else Float32(1.2)

    if icon == ICON_RUN:
        # Clean rounded-feel play triangle (JetBrains Run)
        var pts = _pts2(fx - h * 0.58, fy - h * 0.72, fx + h * 0.74, fy, fx - h * 0.58, fy + h * 0.72)
        c.poly(pts, color, 1, True, True)
    elif icon == ICON_RUN_HOLLOW:
        # PyCharm 2025 ExpUI hollow outlined green play triangle
        var pts = _pts2(fx - h * 0.54, fy - h * 0.72, fx + h * 0.72, fy, fx - h * 0.54, fy + h * 0.72)
        c.poly(pts, color, 1, True, False)
    elif icon == ICON_RUN_EXE:
        # Outlined play inside subtle rounded box (exact PyCharm Run stripe icon)
        c.outline(cx - Int(h), cy - Int(h) + 1, size, size - 2, color, 3)
        var pts = _pts2(fx - 2.2, fy - 3.4, fx + 3.4, fy, fx - 2.2, fy + 3.4)
        c.poly(pts, color, 1, True, False)
    elif icon == ICON_STOP:
        var d = max(6, size - 4)
        c.rect(cx - d // 2, cy - d // 2, d, d, color, 2)
    elif icon == ICON_BUILD:
        # Crisp JetBrains ExpUI hollow hammer outline
        c.line_f(fx - h * 0.70, fy + h * 0.68, fx + h * 0.14, fy - h * 0.16, color, 1.5)
        var head = List[Float32]()
        head.append(fx - h * 0.12)
        head.append(fy - h * 0.58)
        head.append(fx + h * 0.58)
        head.append(fy - h * 0.12)
        head.append(fx + h * 0.28)
        head.append(fy + h * 0.24)
        head.append(fx - h * 0.42)
        head.append(fy - h * 0.22)
        c.poly(head, color, 1, True, False)
    elif icon == ICON_FILES or icon == ICON_FOLDER:
        # Clean JetBrains ExpUI outline folder with subtle top tab
        var l = fx - h * 0.85
        var r = fx + h * 0.85
        var t = fy - h * 0.65
        var b = fy + h * 0.65
        var pts = List[Float32]()
        pts.append(l)
        pts.append(t)
        pts.append(l + s * 0.34)
        pts.append(t)
        pts.append(l + s * 0.46)
        pts.append(t + s * 0.16)
        pts.append(r)
        pts.append(t + s * 0.16)
        pts.append(r)
        pts.append(b)
        pts.append(l)
        pts.append(b)
        c.poly(pts, color, 1, True, False)
    elif icon == ICON_FOLDER_OPEN:
        # Outline folder with angled open flap
        var l = fx - h * 0.86
        var r = fx + h * 0.86
        var t = fy - h * 0.62
        var b = fy + h * 0.64
        var pts = List[Float32]()
        pts.append(l)
        pts.append(b)
        pts.append(l)
        pts.append(t)
        pts.append(l + s * 0.34)
        pts.append(t)
        pts.append(l + s * 0.46)
        pts.append(t + s * 0.16)
        pts.append(r - s * 0.08)
        pts.append(t + s * 0.16)
        pts.append(r - s * 0.08)
        pts.append(t + s * 0.34)
        c.poly(pts, color, 1, False, False)
        var flap = List[Float32]()
        flap.append(l)
        flap.append(b)
        flap.append(l + s * 0.16)
        flap.append(t + s * 0.38)
        flap.append(r + s * 0.06)
        flap.append(t + s * 0.38)
        flap.append(r - s * 0.08)
        flap.append(b)
        c.poly(flap, color, 1, True, False)
    elif icon == ICON_FILE:
        # Crisp folded-corner document icon
        var l = fx - h * 0.66
        var r = fx + h * 0.66
        var t = fy - h * 0.82
        var b = fy + h * 0.82
        var fold = s * 0.28
        var pts = List[Float32]()
        pts.append(l)
        pts.append(t)
        pts.append(r - fold)
        pts.append(t)
        pts.append(r)
        pts.append(t + fold)
        pts.append(r)
        pts.append(b)
        pts.append(l)
        pts.append(b)
        c.poly(pts, color, 1, True, False)
        var fpts = _pts2(r - fold, t, r - fold, t + fold, r, t + fold)
        c.poly(fpts, color, 1, False, False)
    elif icon == ICON_MOJO:
        # Sleek .mojo source file badge (small orange-coral M)
        var sz = max(12, size)
        var half = sz // 2
        c.rect(cx - half, cy - half + 1, sz, sz - 2, 0x26FF7234, 3)
        c.outline(cx - half, cy - half + 1, sz, sz - 2, 0x99FF7234, 3)
        var mw = s * 0.26
        var yt = fy - s * 0.20
        var ym = fy + s * 0.02
        var yb = fy + s * 0.24
        var mpts = List[Float32]()
        mpts.append(fx - mw)
        mpts.append(yb)
        mpts.append(fx - mw)
        mpts.append(yt)
        mpts.append(fx)
        mpts.append(ym)
        mpts.append(fx + mw)
        mpts.append(yt)
        mpts.append(fx + mw)
        mpts.append(yb)
        c.poly(mpts, 0xFFFF8246, 1, False, False)
    elif icon == ICON_SEARCH:
        var r = h * 0.56
        c.circle_f(fx - h * 0.14, fy - h * 0.14, r, color, sw)
        c.line_f(fx + r * 0.52, fy + r * 0.52, fx + h * 0.78, fy + h * 0.78, color, sw + 0.2)
    elif icon == ICON_GEAR:
        # Clean JetBrains cog wheel
        c.circle_f(fx, fy, h * 0.44, color, sw)
        c.circle_f(fx, fy, h * 0.22, color, 0.0)
        var r0 = h * 0.54
        var r1 = h * 0.80
        c.line_f(fx, fy - r0, fx, fy - r1, color, 1.8)
        c.line_f(fx, fy + r0, fx, fy + r1, color, 1.8)
        c.line_f(fx - r0, fy, fx - r1, fy, color, 1.8)
        c.line_f(fx + r0, fy, fx + r1, fy, color, 1.8)
        var d0 = r0 * 0.72
        var d1 = r1 * 0.72
        c.line_f(fx - d0, fy - d0, fx - d1, fy - d1, color, 1.7)
        c.line_f(fx + d0, fy - d0, fx + d1, fy - d1, color, 1.7)
        c.line_f(fx - d0, fy + d0, fx - d1, fy + d1, color, 1.7)
        c.line_f(fx + d0, fy + d0, fx + d1, fy + d1, color, 1.7)
    elif icon == ICON_MENU:
        var w2 = h * 0.80
        c.line_f(fx - w2, fy - h * 0.48, fx + w2, fy - h * 0.48, color, sw)
        c.line_f(fx - w2, fy, fx + w2, fy, color, sw)
        c.line_f(fx - w2, fy + h * 0.48, fx + w2, fy + h * 0.48, color, sw)
    elif icon == ICON_GIT:
        # Clean Git branch graph (two circles + branch arc)
        c.circle_f(fx - h * 0.40, fy - h * 0.48, 2.0, color, sw)
        c.circle_f(fx - h * 0.40, fy + h * 0.50, 2.0, color, sw)
        c.circle_f(fx + h * 0.46, fy - h * 0.22, 2.0, color, sw)
        c.line_f(fx - h * 0.40, fy - h * 0.22, fx - h * 0.40, fy + h * 0.24, color, sw)
        var bp = _pts2(fx + h * 0.46, fy + 0.5, fx + h * 0.42, fy + h * 0.34, fx - h * 0.20, fy + h * 0.46)
        c.poly(bp, color, 1, False, False)
    elif icon == ICON_COMMIT:
        c.line_f(fx - h * 0.80, fy, fx - h * 0.32, fy, color, sw)
        c.circle_f(fx, fy, h * 0.34, color, sw)
        c.line_f(fx + h * 0.32, fy, fx + h * 0.80, fy, color, sw)
    elif icon == ICON_STRUCTURE:
        # PyCharm Structure icon (stacked semantic blocks)
        c.rect(cx - Int(h * 0.72), cy - Int(h * 0.68), Int(h * 0.58), Int(h * 0.58), color, 2)
        c.rect(cx + Int(h * 0.14), cy - Int(h * 0.68), Int(h * 0.58), Int(h * 0.58), color, 2)
        c.rect(cx - Int(h * 0.72), cy + Int(h * 0.12), Int(h * 0.58), Int(h * 0.58), color, 2)
        c.outline(cx + Int(h * 0.14), cy + Int(h * 0.12), Int(h * 0.58), Int(h * 0.58), color, 2)
    elif icon == ICON_TERMINAL:
        var bx = cx - Int(h * 0.88)
        var by = cy - Int(h * 0.72)
        var bw = max(10, Int(s * 0.88))
        var bh = max(8, Int(s * 0.72))
        c.outline(bx, by, bw, bh, color, 3)
        var ch = _pts2(fx - h * 0.46, fy - h * 0.24, fx - h * 0.12, fy, fx - h * 0.46, fy + h * 0.24)
        c.poly(ch, color, 1, False, False)
        c.line_f(fx + h * 0.04, fy + h * 0.24, fx + h * 0.48, fy + h * 0.24, color, sw)
    elif icon == ICON_REFRESH:
        # Clean circular arrow (angles in degrees!)
        var r = max(4, Int(h * 0.72))
        c.arc(cx, cy, r, Float32(-30.0), Float32(275.0), color, 1)
        var ax = fx + Float32(r) * Float32(0.866)
        var ay = fy - Float32(r) * Float32(0.500)
        var tip = _pts2(ax - 3.6, ay - 0.8, ax + 0.6, ay + 0.8, ax + 0.2, ay - 3.8)
        c.poly(tip, color, 1, True, True)
    elif icon == ICON_CLOSE:
        var d = h * 0.58
        c.line_f(fx - d, fy - d, fx + d, fy + d, color, sw)
        c.line_f(fx + d, fy - d, fx - d, fy + d, color, sw)
    elif icon == ICON_MIN:
        var d = h * 0.65
        c.line_f(fx - d, fy + 0.5, fx + d, fy + 0.5, color, 1.2)
    elif icon == ICON_MAX:
        var d = Int(h * 0.62)
        c.outline(cx - d, cy - d, d * 2, d * 2, color, 1)
    elif icon == ICON_RESTORE:
        var d = Int(h * 0.52)
        c.outline(cx - d + 2, cy - d - 2, d * 2, d * 2, color, 1)
        c.outline(cx - d - 1, cy - d + 1, d * 2, d * 2, color, 1)
    elif icon == ICON_CHEV_RIGHT:
        var pts = _pts2(fx - 2.0, fy - 4.0, fx + 2.2, fy, fx - 2.0, fy + 4.0)
        c.poly(pts, color, 1, False, False)
    elif icon == ICON_CHEV_LEFT:
        var pts = _pts2(fx + 2.0, fy - 4.0, fx - 2.2, fy, fx + 2.0, fy + 4.0)
        c.poly(pts, color, 1, False, False)
    elif icon == ICON_CHEV_DOWN:
        var pts = _pts2(fx - 3.8, fy - 1.8, fx, fy + 2.2, fx + 3.8, fy - 1.8)
        c.poly(pts, color, 1, False, False)
    elif icon == ICON_CHEV_UP:
        var pts = _pts2(fx - 3.8, fy + 1.8, fx, fy - 2.2, fx + 3.8, fy + 1.8)
        c.poly(pts, color, 1, False, False)
    elif icon == ICON_PLUS:
        var d = h * 0.62
        c.line_f(fx - d, fy, fx + d, fy, color, sw)
        c.line_f(fx, fy - d, fx, fy + d, color, sw)
    elif icon == ICON_SAVE:
        var d = Int(h * 0.78)
        c.outline(cx - d, cy - d, d * 2, d * 2, color, 2)
        c.line_f(fx, fy - h * 0.42, fx, fy + h * 0.25, color, sw)
        var arr = _pts2(fx - 3.0, fy, fx, fy + h * 0.30, fx + 3.0, fy)
        c.poly(arr, color, 1, False, False)
    elif icon == ICON_WARNING:
        var pts = _pts2(fx, fy - h * 0.76, fx + h * 0.84, fy + h * 0.72, fx - h * 0.84, fy + h * 0.72)
        c.poly(pts, color, 1, True, False)
        c.line_f(fx, fy - h * 0.24, fx, fy + h * 0.22, color, sw)
        c.circle_f(fx, fy + h * 0.46, 0.9, color, 0.0)
    elif icon == ICON_ERROR:
        c.circle_f(fx, fy, h * 0.76, color, sw)
        c.line_f(fx, fy - h * 0.34, fx, fy + h * 0.14, color, sw)
        c.circle_f(fx, fy + h * 0.40, 0.9, color, 0.0)
    elif icon == ICON_SUN:
        c.circle_f(fx, fy, h * 0.38, color, sw)
        var r0 = h * 0.56
        var r1 = h * 0.82
        c.line_f(fx, fy - r0, fx, fy - r1, color, sw)
        c.line_f(fx, fy + r0, fx, fy + r1, color, sw)
        c.line_f(fx - r0, fy, fx - r1, fy, color, sw)
        c.line_f(fx + r0, fy, fx + r1, fy, color, sw)
    elif icon == ICON_MOON:
        c.arc(cx, cy, max(4, Int(h * 0.68)), Float32(45.0), Float32(235.0), color, 2)
        c.arc(cx + 2, cy - 2, max(3, Int(h * 0.50)), Float32(95.0), Float32(150.0), color, 1)
    elif icon == ICON_SIDEBAR:
        var bx = cx - Int(h * 0.84)
        var by = cy - Int(h * 0.68)
        var bw = max(10, Int(s * 0.84))
        var bh = max(8, Int(s * 0.68))
        c.outline(bx, by, bw, bh, color, 2)
        c.line_f(Float32(bx) + 4.5, Float32(by + 1), Float32(bx) + 4.5, Float32(by + bh - 1), color, sw)
    elif icon == ICON_PANEL:
        var bx = cx - Int(h * 0.84)
        var by = cy - Int(h * 0.68)
        var bw = max(10, Int(s * 0.84))
        var bh = max(8, Int(s * 0.68))
        c.outline(bx, by, bw, bh, color, 2)
        c.line_f(Float32(bx + 1), Float32(by + bh - 4), Float32(bx + bw - 1), Float32(by + bh - 4), color, sw)
    elif icon == ICON_SPLIT:
        var bx = cx - Int(h * 0.82)
        var by = cy - Int(h * 0.68)
        var bw = max(10, Int(s * 0.82))
        var bh = max(8, Int(s * 0.68))
        c.outline(bx, by, bw, bh, color, 2)
        c.line_f(fx, Float32(by + 1), fx, Float32(by + bh - 1), color, sw)
    elif icon == ICON_MINIMAP:
        var bx = cx - Int(h * 0.82)
        var by = cy - Int(h * 0.68)
        var bw = max(10, Int(s * 0.82))
        var bh = max(8, Int(s * 0.68))
        c.outline(bx, by, bw, bh, color, 2)
        c.line_f(Float32(bx + bw - 4), Float32(by + 3), Float32(bx + bw - 4), Float32(by + bh - 3), color, 1.0)
        c.line_f(Float32(bx + 3), Float32(by + 4), Float32(bx + bw - 7), Float32(by + 4), color, 1.0)
        c.line_f(Float32(bx + 3), Float32(by + 7), Float32(bx + bw - 9), Float32(by + 7), color, 1.0)
    elif icon == ICON_FORMAT:
        c.line_f(fx - h * 0.72, fy - h * 0.48, fx + h * 0.72, fy - h * 0.48, color, sw)
        c.line_f(fx - h * 0.36, fy - h * 0.14, fx + h * 0.72, fy - h * 0.14, color, sw)
        c.line_f(fx - h * 0.36, fy + h * 0.20, fx + h * 0.48, fy + h * 0.20, color, sw)
        c.line_f(fx - h * 0.72, fy + h * 0.54, fx + h * 0.72, fy + h * 0.54, color, sw)
    elif icon == ICON_LLVM:
        var d = Int(h * 0.56)
        c.outline(cx - d, cy - d, d * 2, d * 2, color, 2)
        c.line_f(fx - 2.0, fy - Float32(d) - 2.5, fx - 2.0, fy - Float32(d), color, 1.1)
        c.line_f(fx + 2.0, fy - Float32(d) - 2.5, fx + 2.0, fy - Float32(d), color, 1.1)
        c.line_f(fx - 2.0, fy + Float32(d), fx - 2.0, fy + Float32(d) + 2.5, color, 1.1)
        c.line_f(fx + 2.0, fy + Float32(d), fx + 2.0, fy + Float32(d) + 2.5, color, 1.1)
        c.line_f(fx - Float32(d) - 2.5, fy, fx - Float32(d), fy, color, 1.1)
        c.line_f(fx + Float32(d), fy, fx + Float32(d) + 2.5, fy, color, 1.1)
    elif icon == ICON_OPEN or icon == ICON_NEW:
        if icon == ICON_OPEN:
            # Clean open-folder icon (with subtle plus-like folder silhouette)
            var l = fx - h * 0.82
            var r = fx + h * 0.82
            var t = fy - h * 0.58
            var b = fy + h * 0.62
            var pts = List[Float32]()
            pts.append(l)
            pts.append(b)
            pts.append(l)
            pts.append(t)
            pts.append(l + s * 0.32)
            pts.append(t)
            pts.append(l + s * 0.44)
            pts.append(t + s * 0.16)
            pts.append(r)
            pts.append(t + s * 0.16)
            pts.append(r)
            pts.append(b)
            c.poly(pts, color, 1, True, False)
            c.line_f(fx, fy - 0.5, fx, fy + 3.4, color, 1.2)
            c.line_f(fx - 2.0, fy + 1.4, fx + 2.0, fy + 1.4, color, 1.2)
        else:
            var d = Int(h * 0.72)
            c.outline(cx - d, cy - d, d * 2, d * 2, color, 2)
            c.line_f(fx - 3.0, fy, fx + 3.0, fy, color, sw)
            c.line_f(fx, fy - 3.0, fx, fy + 3.0, color, sw)
    elif icon == ICON_CHECK:
        var pts = _pts2(fx - h * 0.60, fy + 0.4, fx - h * 0.14, fy + h * 0.50, fx + h * 0.66, fy - h * 0.46)
        c.poly(pts, color, 1, False, False)
    elif icon == ICON_CLEAR:
        var d = Int(h * 0.64)
        c.circle_f(fx, fy, Float32(d), color, sw)
        c.line_f(fx - Float32(d) * 0.68, fy + Float32(d) * 0.68, fx + Float32(d) * 0.68, fy - Float32(d) * 0.68, color, sw)
    elif icon == ICON_FILE_JSON:
        c.text("{}", cx - 8, cy - 8, 16, 16, 11.0, 700, 0xFFEBCB8B, CENTER | VCENTER, FONT_UI)
    elif icon == ICON_FILE_MD:
        c.outline(cx - 6, cy - 6, 12, 12, 0xFF56A8F5, 2)
        c.text("M", cx - 6, cy - 6, 12, 12, 8.5, 700, 0xFF56A8F5, CENTER | VCENTER, FONT_UI)
    elif icon == ICON_FILE_CFG:
        c.outline(cx - 6, cy - 6, 12, 12, 0xFF8D9199, 2)
        c.text("T", cx - 6, cy - 6, 12, 12, 8.5, 700, 0xFF8D9199, CENTER | VCENTER, FONT_UI)
    elif icon == ICON_FILE_CSV:
        c.line_f(fx - 5.0, fy - 4.0, fx + 5.0, fy - 4.0, 0xFF6AAB73, 1.3)
        c.line_f(fx - 5.0, fy, fx + 5.0, fy, 0xFF6AAB73, 1.3)
        c.line_f(fx - 5.0, fy + 4.0, fx + 5.0, fy + 4.0, 0xFF6AAB73, 1.3)
    elif icon == ICON_FILE_SCRIPT:
        var pts = _pts2(fx - 5.0, fy - 3.5, fx - 1.5, fy, fx - 5.0, fy + 3.5)
        c.poly(pts, 0xFF2AACB8, 1, False, False)
        c.line_f(fx + 0.5, fy + 3.5, fx + 5.0, fy + 3.5, 0xFF2AACB8, 1.3)
    elif icon == ICON_FILE_CODE:
        var lpts = _pts2(fx - 1.8, fy - 3.5, fx - 5.2, fy, fx - 1.8, fy + 3.5)
        var rpts = _pts2(fx + 1.8, fy - 3.5, fx + 5.2, fy, fx + 1.8, fy + 3.5)
        c.poly(lpts, 0xFFC77DBB, 1, False, False)
        c.poly(rpts, 0xFFC77DBB, 1, False, False)
    elif icon == ICON_PROBLEMS:
        # PyCharm Problems icon: crisp '!' inside hollow circle
        c.circle_f(fx, fy, h * 0.80, color, sw)
        c.line_f(fx, fy - h * 0.42, fx, fy + h * 0.12, color, 1.5)
        c.circle(cx, cy + Int(h * 0.44), 1, color)
    elif icon == ICON_MORE_VERT:
        c.circle(cx, cy - 4, 1, color)
        c.circle(cx, cy, 1, color)
        c.circle(cx, cy + 4, 1, color)
    elif icon == ICON_MORE_HORIZ:
        c.circle(cx - 4, cy, 1, color)
        c.circle(cx, cy, 1, color)
        c.circle(cx + 4, cy, 1, color)
    elif icon == ICON_BELL:
        # PyCharm Notifications bell outline
        c.arc(cx, cy - 1, max(3, Int(h * 0.54)), Float32(180.0), Float32(180.0), color, 1)
        c.line_f(fx - h * 0.54, fy - 1.0, fx - h * 0.68, fy + h * 0.48, color, sw)
        c.line_f(fx + h * 0.54, fy - 1.0, fx + h * 0.68, fy + h * 0.48, color, sw)
        c.line_f(fx - h * 0.72, fy + h * 0.48, fx + h * 0.72, fy + h * 0.48, color, sw)
        c.line_f(fx - 1.5, fy + h * 0.74, fx + 1.5, fy + h * 0.74, color, sw)
    elif icon == ICON_TRASH:
        var l = fx - h * 0.50
        var r = fx + h * 0.50
        c.line_f(fx - h * 0.72, fy - h * 0.44, fx + h * 0.72, fy - h * 0.44, color, sw)
        var box = List[Float32]()
        box.append(l)
        box.append(fy - h * 0.44)
        box.append(l + 1.0)
        box.append(fy + h * 0.72)
        box.append(r - 1.0)
        box.append(fy + h * 0.72)
        box.append(r)
        box.append(fy - h * 0.44)
        c.poly(box, color, 1, False, False)
    else:
        c.circle_f(fx, fy, h * 0.55, color, sw)


def logo(c: Canvas, cx: Int, cy: Int, size: Int) -> None:
    """Signature moJoJo squircle emblem matching assets/mojojo.ico."""
    var half = size // 2
    var x = cx - half
    var y = cy - half
    var r = max(3, size // 4)
    c.grad_rect(x, y, size, size, 0xFFFF7234, 0xFF3574F0, r, False)
    var ip = max(2, Int(Float32(size) * 0.16))
    var iw = size - ip * 2
    c.rect(x + ip, y + ip, iw, iw, 0xFF18191D, max(2, r - 2))
    var s = Float32(size)
    var fx = Float32(cx)
    var fy = Float32(cy)
    var mw = s * 0.20
    var yt = fy - s * 0.17
    var ym = fy + s * 0.02
    var yb = fy + s * 0.15
    var pts = List[Float32]()
    pts.append(fx - mw)
    pts.append(yb)
    pts.append(fx - mw)
    pts.append(yt)
    pts.append(fx)
    pts.append(ym)
    pts.append(fx + mw)
    pts.append(yt)
    pts.append(fx + mw)
    pts.append(yb)
    c.poly(pts, 0xFFFFFFFF, 1, False, False)
    var by = fy + s * 0.25
    c.line_f(fx - mw, by, fx + s * 0.03, by, 0xFFFF8244, max(Float32(1.2), s * 0.06))


def project_badge(c: Canvas, x: Int, y: Int, size: Int, initials: String, c0: UInt32, c1: UInt32) -> None:
    """PyCharm-style colored rounded square project avatar."""
    var r = max(4, size // 4)
    c.grad_rect(x, y, size, size, c0, c1, r, False)
    var fs = Float32(size) * Float32(0.46)
    c.text(initials, x, y, size, size, fs, 700, 0xFFFFFFFF, CENTER | VCENTER, FONT_UI)
