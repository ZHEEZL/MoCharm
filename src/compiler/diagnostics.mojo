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
    # First compiler fix-it (JSON "fixIts"): replacement text and its 1-based
    # start/end line:column span. Empty text / zero end means no fix.
    var fix_text: String
    var fix_line: Int
    var fix_col: Int
    var fix_end_line: Int
    var fix_end_col: Int


def _parse_fix(line: String) -> Diag:
    # First compiler fix-it: {"fixIts":[{"end":{"column":C,"line":L},"start":{...},"text":"..."}]}
    # Returned as a Diag whose path is empty and whose fix_* fields carry the span.
    var k = str_find(line, "\"fixIts\":[{")
    if k < 0:
        return Diag("", 0, 0, 0, "", "", 0, 0, 0, 0)
    var tail = substr(line, k + 10, line.byte_length())
    var s = str_find(tail, "\"start\":{")
    var e = str_find(tail, "\"end\":{")
    if s < 0 or e < 0:
        return Diag("", 0, 0, 0, "", "", 0, 0, 0, 0)
    # The compiler writes "end" before "start"; accept either order.
    var sseg = ""
    var eseg = ""
    if s < e:
        sseg = substr(tail, s, e)
        eseg = substr(tail, e, tail.byte_length())
    else:
        eseg = substr(tail, e, s)
        sseg = substr(tail, s, tail.byte_length())
    var sl = _json_int(sseg, "line")
    var sc = _json_int(sseg, "column")
    var el = _json_int(eseg, "line")
    var ec = _json_int(eseg, "column")
    var ft = _json_str(tail, "text")
    return Diag("", sl, sc, 0, "", ft, sl, sc, el, ec)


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
    # Value of "key":"..." (tolerating optional whitespace after ':').
    var pat = "\"" + key + "\""
    var k = str_find(line, pat)
    if k < 0:
        return ""
    var i = k + pat.byte_length()
    var n = line.byte_length()
    while i < n and (Int(line.unsafe_ptr()[i]) == 32 or Int(line.unsafe_ptr()[i]) == 9):
        i += 1
    if i >= n or Int(line.unsafe_ptr()[i]) != 58:
        return ""
    i += 1
    while i < n and (Int(line.unsafe_ptr()[i]) == 32 or Int(line.unsafe_ptr()[i]) == 9):
        i += 1
    if i >= n or Int(line.unsafe_ptr()[i]) != 34:
        return ""
    i += 1
    var out = String()
    while i < n:
        var c = Int(line.unsafe_ptr()[i])
        if c == 92 and i + 1 < n:
            var nx = Int(line.unsafe_ptr()[i + 1])
            if nx == 34 or nx == 92 or nx == 47:
                out += substr(line, i + 1, i + 2)
            elif nx == 110:
                out += "\n"
            elif nx == 114:
                out += ""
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
    # Value of "key":N (tolerating optional whitespace after ':').
    var pat = "\"" + key + "\""
    var k = str_find(line, pat)
    if k < 0:
        return -1
    var i = k + pat.byte_length()
    var n = line.byte_length()
    while i < n and (Int(line.unsafe_ptr()[i]) == 32 or Int(line.unsafe_ptr()[i]) == 9):
        i += 1
    if i >= n or Int(line.unsafe_ptr()[i]) != 58:
        return -1
    i += 1
    while i < n and (Int(line.unsafe_ptr()[i]) == 32 or Int(line.unsafe_ptr()[i]) == 9):
        i += 1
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
    var fx = _parse_fix(line)
    return Diag(path, ln, col, sev, msg, fx.fix_text, fx.fix_line, fx.fix_col, fx.fix_end_line, fx.fix_end_col)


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
                                result.append(Diag(full, line_no, col_no, sev, msg, "", 0, 0, 0, 0))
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
