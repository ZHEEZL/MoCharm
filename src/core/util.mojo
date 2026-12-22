"""Small UTF-8 and text helpers shared across moJoJo."""

from std.collections import List


def bytes_to_string(bs: List[Byte]) -> String:
    return String(unsafe_from_utf8=Span(unsafe_ptr=bs.unsafe_ptr(), length=len(bs)))


def substr(s: String, a: Int, b: Int) -> String:
    var n = s.byte_length()
    var lo = a
    var hi = b
    if lo < 0:
        lo = 0
    if hi > n:
        hi = n
    if hi <= lo:
        return String()
    return String(unsafe_from_utf8=Span(unsafe_ptr=s.unsafe_ptr() + lo, length=hi - lo))


def str_find(s: String, needle: String) -> Int:
    return str_find_from(s, needle, 0)


def str_find_from(s: String, needle: String, start: Int) -> Int:
    var n = s.byte_length()
    var m = needle.byte_length()
    if m == 0:
        return start if start <= n else n
    if start < 0:
        return str_find_from(s, needle, 0)
    if m > n or start + m > n:
        return -1
    var p = s.unsafe_ptr()
    var q = needle.unsafe_ptr()
    var i = start
    while i + m <= n:
        var j = 0
        while j < m and Int(p[i + j]) == Int(q[j]):
            j += 1
        if j == m:
            return i
        i += 1
    return -1


def str_strip(s: String) -> String:
    var n = s.byte_length()
    if n == 0:
        return String()
    var p = s.unsafe_ptr()
    var a = 0
    var b = n
    while a < b:
        var c = Int(p[a])
        if c == 32 or c == 9 or c == 10 or c == 13:
            a += 1
        else:
            break
    while b > a:
        var c = Int(p[b - 1])
        if c == 32 or c == 9 or c == 10 or c == 13:
            b -= 1
        else:
            break
    if b <= a:
        return String()
    return substr(s, a, b)


def starts_with(s: String, prefix: String) -> Bool:
    var m = prefix.byte_length()
    if m > s.byte_length():
        return False
    var p = s.unsafe_ptr()
    var q = prefix.unsafe_ptr()
    for i in range(m):
        if Int(p[i]) != Int(q[i]):
            return False
    return True


def utf8_append(s: String, cp: Int) -> String:
    var bs = List[Byte]()
    if cp < 0:
        return s
    if cp < 0x80:
        bs.append(Byte(cp))
    elif cp < 0x800:
        bs.append(Byte(0xC0 | (cp >> 6)))
        bs.append(Byte(0x80 | (cp & 0x3F)))
    elif cp < 0x10000:
        bs.append(Byte(0xE0 | (cp >> 12)))
        bs.append(Byte(0x80 | ((cp >> 6) & 0x3F)))
        bs.append(Byte(0x80 | (cp & 0x3F)))
    else:
        bs.append(Byte(0xF0 | (cp >> 18)))
        bs.append(Byte(0x80 | ((cp >> 12) & 0x3F)))
        bs.append(Byte(0x80 | ((cp >> 6) & 0x3F)))
        bs.append(Byte(0x80 | (cp & 0x3F)))
    return s + bytes_to_string(bs)


def utf8_pop(s: String) -> String:
    var n = s.byte_length()
    if n == 0:
        return s
    var p = s.unsafe_ptr()
    var i = n - 1
    while i > 0 and (Int(p[i]) & 0xC0) == 0x80:
        i -= 1
    return substr(s, 0, i)


def strip_bom(s: String) -> String:
    if (
        s.byte_length() >= 3
        and Int(s.unsafe_ptr()[0]) == 0xEF
        and Int(s.unsafe_ptr()[1]) == 0xBB
        and Int(s.unsafe_ptr()[2]) == 0xBF
    ):
        return substr(s, 3, s.byte_length())
    return s


def with_alpha(c: UInt32, a: Int) -> UInt32:
    var aa: UInt32 = 0
    if a <= 0:
        aa = 0
    elif a >= 255:
        aa = 255
    else:
        aa = UInt32(a)
    return (c & 0x00FFFFFF) | (aa << 24)


def spaces(n: Int) -> String:
    var out = String()
    for _ in range(n):
        out += " "
    return out


def str_ends_with(s: String, suffix: String) -> Bool:
    var n = s.byte_length()
    var m = suffix.byte_length()
    if m > n:
        return False
    var p = s.unsafe_ptr()
    var q = suffix.unsafe_ptr()
    for i in range(m):
        if Int(p[n - m + i]) != Int(q[i]):
            return False
    return True


def split_lines(text: String) -> List[String]:
    var out = List[String]()
    var n = text.byte_length()
    var start = 0
    var i = 0
    while i < n:
        if Int(text.unsafe_ptr()[i]) == 10:
            out.append(substr(text, start, i))
            start = i + 1
        i += 1
    out.append(substr(text, start, n))
    return out^


def trim_cr(s: String) -> String:
    var n = s.byte_length()
    if n > 0 and Int(s.unsafe_ptr()[n - 1]) == 13:
        return substr(s, 0, n - 1)
    return s


def strip_ansi(text: String) -> String:
    """Strip ANSI/VT escape sequences (CSI, OSC, DCS) and apply CR/BS cleanly."""
    var out = List[Byte]()
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var i = 0
    var line_start = 0
    while i < n:
        var c = Int(p[i])
        if c == 27:  # ESC
            i += 1
            if i >= n:
                break
            var nx = Int(p[i])
            if nx == 91:  # '[' CSI
                i += 1
                while i < n and not (Int(p[i]) >= 64 and Int(p[i]) <= 126):
                    i += 1
                if i < n:
                    i += 1
            elif nx == 93:  # ']' OSC ... BEL or ESC \
                i += 1
                while i < n and Int(p[i]) != 7 and Int(p[i]) != 27:
                    i += 1
                if i < n and Int(p[i]) == 27:
                    i += 1
                    if i < n and Int(p[i]) == 92:
                        i += 1
                elif i < n:
                    i += 1
            elif nx == 80 or nx == 95 or nx == 94:  # DCS/APC/PM ... ST
                i += 1
                while i < n and Int(p[i]) != 27:
                    i += 1
                if i < n:
                    i += 1
                    if i < n and Int(p[i]) == 92:
                        i += 1
            else:
                i += 1
            continue
        if c == 13:  # CR: if followed by LF treat as newline, else rewind line
            if i + 1 < n and Int(p[i + 1]) == 10:
                i += 1
                continue
            # Overwrite current line buffer on lone CR (progress bars / prompt redraw)
            while len(out) > line_start:
                _ = out.pop()
            i += 1
            continue
        if c == 8:  # BS
            if len(out) > line_start:
                _ = out.pop()
            i += 1
            continue
        if c == 10:
            out.append(Byte(10))
            line_start = len(out)
            i += 1
            continue
        if c < 32 and c != 9:
            i += 1
            continue
        out.append(Byte(c))
        i += 1
    return bytes_to_string(out)


def project_initials(name: String) -> String:
    """Return 2-letter uppercase avatar initials like PyCharm project badges."""
    var n = name.byte_length()
    if n == 0:
        return "MJ"
    var first = ""
    var second = ""
    var want_next = False
    for i in range(n):
        var c = Int(name.unsafe_ptr()[i])
        var is_sep = c == 45 or c == 95 or c == 32 or c == 46
        if is_sep:
            want_next = first.byte_length() > 0 and second.byte_length() == 0
            continue
        if first.byte_length() == 0:
            first = substr(name, i, i + 1).upper()
        elif second.byte_length() == 0 and (want_next or (c >= 65 and c <= 90)):
            second = substr(name, i, i + 1).upper()
            break
    if second.byte_length() == 0 and n >= 2:
        for i in range(1, n):
            var c = Int(name.unsafe_ptr()[i])
            if (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or (c >= 48 and c <= 57):
                second = substr(name, i, i + 1).upper()
                break
    return first + second


def project_badge_colors(name: String) -> Tuple[UInt32, UInt32]:
    """Deterministic PyCharm-style gradient badge colors from project name."""
    var h = 5381
    for i in range(name.byte_length()):
        h = ((h << 5) + h) + Int(name.unsafe_ptr()[i])
    if h < 0:
        h = -h
    var idx = h % 6
    if idx == 0:
        return (0xFF3574F0, 0xFF6B5CE7)
    if idx == 1:
        return (0xFFE56D43, 0xFFD9468F)
    if idx == 2:
        return (0xFF289672, 0xFF2F80ED)
    if idx == 3:
        return (0xFF9B51E0, 0xFF3574F0)
    if idx == 4:
        return (0xFFCF8E43, 0xFFD4524E)
    return (0xFF1F9D8F, 0xFF3B82F6)


def fuzzy_match(text: String, query: String) -> Int:
    """Simple case-insensitive subsequence match score (0 = no match, higher = better)."""
    var qlen = query.byte_length()
    if qlen == 0:
        return 1
    var t = text.lower()
    var q = query.lower()
    var direct = str_find(t, q)
    if direct == 0:
        return 1000 - min(500, t.byte_length())
    if direct > 0:
        return 600 - min(300, direct * 4) - min(200, t.byte_length())
    var qi = 0
    var ti = 0
    var score = 0
    var streak = 0
    var tn = t.byte_length()
    while ti < tn and qi < qlen:
        if Int(t.unsafe_ptr()[ti]) == Int(q.unsafe_ptr()[qi]):
            streak += 1
            score += 10 + streak * 5
            qi += 1
        else:
            streak = 0
        ti += 1
    if qi < qlen:
        return 0
    return max(1, score - tn)
