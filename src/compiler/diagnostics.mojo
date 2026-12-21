"""Parser for Mojo compiler diagnostics (`file:line:col: error: message`)."""

from std.collections import List
from src.core.paths import path_eq
from src.core.util import substr, str_find, str_strip, str_ends_with

comptime SEV_ERROR = 0
comptime SEV_WARNING = 1
comptime SEV_NOTE = 2


@fieldwise_init
struct Diag(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var line: Int
    var col: Int
    var severity: Int
    var message: String


def _find_marker(line: String, marker: String) -> Int:
    return str_find(line, marker)


def _parse_int(s: String) -> Int:
    try:
        return Int(str_strip(s))
    except e:
        return -1


def _norm_path(raw: String, cwd: String) -> String:
    if raw.byte_length() == 0:
        return raw
    var c0 = Int(raw.unsafe_ptr()[0])
    var is_abs = False
    if raw.byte_length() >= 2 and Int(raw.unsafe_ptr()[1]) == 58:
        is_abs = True
    if c0 == 92 or c0 == 47:
        is_abs = True
    if is_abs:
        return raw
    if cwd.byte_length() == 0:
        return raw
    return cwd + "\\" + raw


def _json_str(line: String, key: String) -> String:
    # Value of "key":"..." in a JSON line, with \\" and \\\\ unescaped.
    var pat = "\"" + key + "\":\""
    var k = str_find(line, pat)
    if k < 0:
        return ""
    var i = k + pat.byte_length()
    var n = line.byte_length()
    var out = String()
    while i < n:
        var c = Int(line.unsafe_ptr()[i])
        if c == 92 and i + 1 < n:
            var nx = Int(line.unsafe_ptr()[i + 1])
            if nx == 34 or nx == 92 or nx == 47:
                out += substr(line, i + 1, i + 2)
            elif nx == 110:
                out += "\n"
            elif nx == 116:
                out += "\t"
            else:
                out += substr(line, i, i + 2)
            i += 2
            continue
        if c == 34:
            break
        out += substr(line, i, i + 1)
        i += 1
    return out


def _json_int(line: String, key: String) -> Int:
    # Value of "key":N in a JSON line (-1 when absent).
    var pat = "\"" + key + "\":"
    var k = str_find(line, pat)
    if k < 0:
        return -1
    var i = k + pat.byte_length()
    var n = line.byte_length()
    var b = i
    while i < n:
        var c = Int(line.unsafe_ptr()[i])
        if c < 48 or c > 57:
            break
        i += 1
    if i == b:
        return -1
    return _parse_int(substr(line, b, i))


def _parse_json_diag(line: String) -> Diag:
    # One compiler JSON diagnostic line:
    # {"diagnostic":{"file":..,"location":{"column":N,"line":N},..},"kind":..,"message":..}
    var path = _json_str(line, "file")
    var ln = _json_int(line, "line")
    var col = _json_int(line, "column")
    var kind = _json_str(line, "kind")
    var msg = _json_str(line, "message")
    var sev = SEV_ERROR
    if kind == "warning":
        sev = SEV_WARNING
    elif kind == "note" or kind == "remark":
        sev = SEV_NOTE
    return Diag(path, ln, col, sev, msg)


def parse_diagnostics(output: String, cwd: String) -> List[Diag]:
    # Handles both the text format (file:line:col: error: msg) and the JSON
    # format produced by --diagnostic-format json.
    var result = List[Diag]()
    var n = output.byte_length()
    var p = output.unsafe_ptr()
    var i = 0
    while i < n:
        var j = i
        while j < n and Int(p[j]) != 10:
            j += 1
        var end = j
        if end > i and Int(p[end - 1]) == 13:
            end -= 1
        if end > i:
            var line = substr(output, i, end)
            # JSON diagnostics may be wrapped in ANSI colour codes.
            var jl = line
            var jb = str_find(jl, "{\"")
            if jb >= 0 and str_find(jl, "\"diagnostic\"") >= 0:
                jl = substr(jl, jb, jl.byte_length())
                var jd = _parse_json_diag(jl)
                if jd.path.byte_length() > 0 and jd.line > 0:
                    jd.path = _norm_path(jd.path, cwd)
                    result.append(jd)
                i = j + 1
                continue
            var ie = _find_marker(line, ": error: ")
            var iw = _find_marker(line, ": warning: ")
            var inote = _find_marker(line, ": note: ")
            var idx = -1
            var mlen = 0
            var sev = SEV_ERROR
            if ie >= 0:
                idx = ie
                mlen = 9
                sev = SEV_ERROR
            if iw >= 0 and (idx < 0 or iw < idx):
                idx = iw
                mlen = 11
                sev = SEV_WARNING
            if inote >= 0 and (idx < 0 or inote < idx):
                idx = inote
                mlen = 8
                sev = SEV_NOTE
            if idx > 0:
                var prefix = substr(line, 0, idx)
                var msg = substr(line, idx + mlen, line.byte_length())
                # prefix must end with :line:col
                var plen = prefix.byte_length()
                var q1 = plen - 1
                while q1 >= 0 and Int(prefix.unsafe_ptr()[q1]) != 58:
                    q1 -= 1
                var q2 = q1 - 1
                while q2 >= 0 and Int(prefix.unsafe_ptr()[q2]) != 58:
                    q2 -= 1
                if q1 > 0 and q2 > 0:
                    var col_s = substr(prefix, q1 + 1, plen)
                    var line_s = substr(prefix, q2 + 1, q1)
                    var line_no = _parse_int(line_s)
                    var col_no = _parse_int(col_s)
                    if line_no > 0 and col_no > 0:
                        var raw_path = substr(prefix, 0, q2)
                        # Skip pseudo-frames like "C:\...\mojo.exe" (not numeric anyway).
                        if raw_path.byte_length() > 0:
                            var full = _norm_path(raw_path, cwd)
                            if not str_ends_with(full.lower(), ".exe"):
                                result.append(Diag(full, line_no, col_no, sev, msg))
        i = j + 1
    return result^


def count_errors(diags: List[Diag]) -> Int:
    var c = 0
    for k in range(len(diags)):
        if diags[k].severity == SEV_ERROR:
            c += 1
    return c


def count_warnings(diags: List[Diag]) -> Int:
    var c = 0
    for k in range(len(diags)):
        if diags[k].severity == SEV_WARNING:
            c += 1
    return c


def find_for_path(diags: List[Diag], path: String) -> List[Diag]:
    var out = List[Diag]()
    for k in range(len(diags)):
        if path_eq(diags[k].path, path):
            out.append(diags[k])
    return out^
