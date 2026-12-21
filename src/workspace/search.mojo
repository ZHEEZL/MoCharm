"""Project-wide text search (global search panel).

Walks the project folder, skips hidden/build folders, and reports matching
lines with their file, line number and column.
"""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_find
from src.core.paths import join, file_name, ext_lower

comptime MAX_FILES = 4000
comptime MAX_MATCHES = 500
comptime MAX_FILE_BYTES = 2 * 1024 * 1024


@fieldwise_init
struct Match(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var line: Int      # 1-based
    var col: Int       # 1-based (byte column)
    var text: String   # the matching line, trimmed


def _skip_dir(name: String) -> Bool:
    if name.byte_length() == 0:
        return True
    if Int(name.unsafe_ptr()[0]) == 46:
        return True
    return name == "build" or name == "__pycache__" or name == "node_modules" or name == ".git"


def _skip_file(name: String) -> Bool:
    if name.byte_length() == 0:
        return True
    if Int(name.unsafe_ptr()[0]) == 46:
        return True
    var ext = ext_lower(name)
    # Only text-like files; skip binaries and build outputs.
    if ext == ".exe" or ext == ".dll" or ext == ".lib" or ext == ".obj" or ext == ".pdb":
        return True
    if ext == ".png" or ext == ".jpg" or ext == ".ico" or ext == ".zip" or ext == ".mojoc":
        return True
    return False


def _collect(mut files: List[String], dir: String, depth: Int) -> None:
    if depth > 8 or len(files) >= MAX_FILES:
        return
    var raw = host.fs_list(dir)
    if raw.byte_length() == 0:
        return
    var lines = split_lines(raw)
    for k in range(len(lines)):
        var line = lines[k]
        if line.byte_length() < 3:
            continue
        if Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        if line.byte_length() < 3:
            continue
        var kind = Int(line.unsafe_ptr()[0])
        var name = substr(line, 2, line.byte_length())
        var full = join(dir, name)
        if kind == 68:  # 'D'
            if not _skip_dir(name):
                _collect(files, full, depth + 1)
        else:
            if not _skip_file(name):
                files.append(full)
        if len(files) >= MAX_FILES:
            return


def _ci_find(hay: String, needle_lower: String) -> Int:
    # Case-insensitive byte search; returns byte index or -1.
    var n = hay.byte_length()
    var m = needle_lower.byte_length()
    if m == 0:
        return 0
    if m > n:
        return -1
    var low = hay.lower()
    return str_find(low, needle_lower)


def search_project(root: String, query: String, case_sensitive: Bool) -> List[Match]:
    var out = List[Match]()
    var q = query
    if not case_sensitive:
        q = query.lower()
    if q.byte_length() == 0 or root.byte_length() == 0:
        return out^
    var files = List[String]()
    _collect(files, root, 0)
    for fi in range(len(files)):
        if len(out) >= MAX_MATCHES:
            break
        var path = files[fi]
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var lines = split_lines(text)
        for li in range(len(lines)):
            if len(out) >= MAX_MATCHES:
                break
            var line = lines[li]
            if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
                line = substr(line, 0, line.byte_length() - 1)
            var idx = -1
            if case_sensitive:
                idx = str_find(line, q)
            else:
                idx = _ci_find(line, q)
            if idx >= 0:
                out.append(Match(path, li + 1, idx + 1, line))
    return out^

def _ident_byte(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _word_at_line(line: String, start: Int, word: String) -> Bool:
    # True when `word` starts at `start` and is bounded by non-identifier bytes.
    var n = line.byte_length()
    var m = word.byte_length()
    if start < 0 or start + m > n:
        return False
    if start > 0 and _ident_byte(Int(line.unsafe_ptr()[start - 1])):
        return False
    if start + m < n and _ident_byte(Int(line.unsafe_ptr()[start + m])):
        return False
    return substr(line, start, start + m) == word


def find_usages(root: String, word: String) -> List[Match]:
    # Whole-word occurrences of `word` across the project (find usages).
    var out = List[Match]()
    if word.byte_length() == 0 or root.byte_length() == 0:
        return out^
    var files = List[String]()
    _collect(files, root, 0)
    for fi in range(len(files)):
        if len(out) >= MAX_MATCHES:
            break
        var path = files[fi]
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var lines = split_lines(text)
        for li in range(len(lines)):
            if len(out) >= MAX_MATCHES:
                break
            var line = lines[li]
            if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
                line = substr(line, 0, line.byte_length() - 1)
            var pos = 0
            while pos < line.byte_length():
                var idx = str_find(substr(line, pos, line.byte_length()), word)
                if idx < 0:
                    break
                var at = pos + idx
                if _word_at_line(line, at, word):
                    out.append(Match(path, li + 1, at + 1, line))
                pos = at + 1
    return out^


def rename_in_project(root: String, old_word: String, new_word: String) -> Int:
    # Whole-word rename across every text file in the project; returns the
    # number of replacements written.
    if old_word.byte_length() == 0 or new_word.byte_length() == 0:
        return 0
    if root.byte_length() == 0:
        return 0
    var files = List[String]()
    _collect(files, root, 0)
    var total = 0
    for fi in range(len(files)):
        var path = files[fi]
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var lines = split_lines(text)
        var out = String()
        var changed = False
        for li in range(len(lines)):
            var line = lines[li]
            var cr = line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13
            if cr:
                line = substr(line, 0, line.byte_length() - 1)
            var pos = 0
            var res = String()
            while pos < line.byte_length():
                var idx = str_find(substr(line, pos, line.byte_length()), old_word)
                if idx < 0:
                    break
                var at = pos + idx
                if _word_at_line(line, at, old_word):
                    res += substr(line, pos, at)
                    res += new_word
                    pos = at + old_word.byte_length()
                    total += 1
                    changed = True
                else:
                    res += substr(line, pos, at + 1)
                    pos = at + 1
            res += substr(line, pos, line.byte_length())
            out += res
            if cr:
                out += "\r"
            if li < len(lines) - 1:
                out += "\n"
        if changed:
            _ = host.fs_write(path, out)
    return total
