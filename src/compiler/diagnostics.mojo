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


def parse_diagnostics(output: String, cwd: String) -> List[Diag]:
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
