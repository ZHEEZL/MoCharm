"""String path helpers (Windows paths, backslash separated)."""

from src.core.util import substr


def dir_name(path: String) -> String:
    var n = path.byte_length()
    var i = n - 1
    while i >= 0:
        var c = Int(path.unsafe_ptr()[i])
        if c == 92 or c == 47:
            if i == 2 and Int(path.unsafe_ptr()[1]) == 58:
                return substr(path, 0, 3)
            return substr(path, 0, i)
        i -= 1
    return String()


def file_name(path: String) -> String:
    var n = path.byte_length()
    var i = n - 1
    while i >= 0:
        var c = Int(path.unsafe_ptr()[i])
        if c == 92 or c == 47:
            return substr(path, i + 1, n)
        i -= 1
    return path


def join(a: String, b: String) -> String:
    if a.byte_length() == 0:
        return b
    if b.byte_length() == 0:
        return a
    var last = Int(a.unsafe_ptr()[a.byte_length() - 1])
    if last == 92 or last == 47:
        return a + b
    return a + "\\" + b


def stem(name: String) -> String:
    var n = name.byte_length()
    var i = n - 1
    while i >= 0:
        if Int(name.unsafe_ptr()[i]) == 46:
            return substr(name, 0, i)
        i -= 1
    return name


def ext_lower(name: String) -> String:
    var n = name.byte_length()
    var i = n - 1
    while i >= 0:
        var c = Int(name.unsafe_ptr()[i])
        if c == 46:
            return substr(name, i, n).lower()
        if c == 92 or c == 47:
            break
        i -= 1
    return String()


def path_eq(a: String, b: String) -> Bool:
    if a.byte_length() != b.byte_length():
        return False
    var pa = a.unsafe_ptr()
    var pb = b.unsafe_ptr()
    var n = a.byte_length()
    for i in range(n):
        var ca = Int(pa[i])
        var cb = Int(pb[i])
        if ca >= 65 and ca <= 90:
            ca += 32
        if cb >= 65 and cb <= 90:
            cb += 32
        if ca == 47:
            ca = 92
        if cb == 47:
            cb = 92
        if ca != cb:
            return False
    return True


def lower_str(s: String) -> String:
    return s.lower()
