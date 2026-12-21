"""Small UTF-8 and text helpers shared by the UI layer."""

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
    var n = s.byte_length()
    var m = needle.byte_length()
    if m == 0:
        return 0
    if m > n:
        return -1
    var p = s.unsafe_ptr()
    var q = needle.unsafe_ptr()
    var i = 0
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

def strip_ansi(text: String) -> String:
    # Remove ANSI/VT escape sequences (CSI, OSC) and control characters except
    # CR/LF/TAB, so ConPTY output can be shown as plain text.
    var out = String()
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var i = 0
    while i < n:
        var c = Int(p[i])
        if c == 27:  # ESC
            i += 1
            if i < n and Int(p[i]) == 91:  # '[' CSI
                i += 1
                while i < n and not (Int(p[i]) >= 64 and Int(p[i]) <= 126):
                    i += 1
                if i < n:
                    i += 1
            elif i < n and Int(p[i]) == 93:  # ']' OSC ... BEL or ST
                i += 1
                while i < n and Int(p[i]) != 7 and Int(p[i]) != 27:
                    i += 1
                if i < n and Int(p[i]) == 27:
                    i += 1
                    if i < n and Int(p[i]) == 92:
                        i += 1
                elif i < n:
                    i += 1
            else:
                i += 1
            continue
        if c == 13:  # CR: drop (LF carries the line break)
            i += 1
            continue
        if c < 32 and c != 10 and c != 9:
            i += 1
            continue
        out += substr(text, i, i + 1)
        i += 1
    return out