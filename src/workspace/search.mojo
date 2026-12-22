"""Project-wide text search, find usages, and safe Mojo symbol rename."""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_find, str_find_from, trim_cr
from src.core.paths import join, ext_lower

comptime MAX_FILES = 4000
comptime MAX_MATCHES = 500
comptime MAX_FILE_BYTES = 2 * 1024 * 1024


@fieldwise_init
struct Match(Movable, Copyable, ImplicitlyCopyable):
    var path: String
    var line: Int      # 1-based
    var col: Int       # 1-based (byte column)
    var text: String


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
    if ext == ".exe" or ext == ".dll" or ext == ".lib" or ext == ".obj" or ext == ".pdb":
        return True
    if ext == ".png" or ext == ".jpg" or ext == ".ico" or ext == ".zip" or ext == ".mojoc":
        return True
    return False


def _collect(mut files: List[String], dir: String, depth: Int, mojo_only: Bool = False) -> None:
    if depth > 8 or len(files) >= MAX_FILES:
        return
    var raw = host.fs_list(dir)
    if raw.byte_length() == 0:
        return
    var lines = split_lines(raw)
    for k in range(len(lines)):
        var line = trim_cr(lines[k])
        if line.byte_length() < 3:
            continue
        var kind = Int(line.unsafe_ptr()[0])
        var name = substr(line, 2, line.byte_length())
        var full = join(dir, name)
        if kind == 68:
            if not _skip_dir(name):
                _collect(files, full, depth + 1, mojo_only)
        else:
            if mojo_only:
                if ext_lower(name) == ".mojo":
                    files.append(full)
            elif not _skip_file(name):
                files.append(full)
        if len(files) >= MAX_FILES:
            return


def collect_project_files(root: String, limit: Int = 2000) -> List[String]:
    """Return list of readable project files for Search Everywhere."""
    var files = List[String]()
    if root.byte_length() == 0:
        return files^
    _collect(files, root, 0, False)
    while len(files) > limit:
        _ = files.pop()
    return files^


def _ci_find(hay: String, needle_lower: String) -> Int:
    var n = hay.byte_length()
    var m = needle_lower.byte_length()
    if m == 0:
        return 0
    if m > n:
        return -1
    return str_find(hay.lower(), needle_lower)


def search_project(root: String, query: String, case_sensitive: Bool) -> List[Match]:
    var out = List[Match]()
    var q = query if case_sensitive else query.lower()
    if q.byte_length() == 0 or root.byte_length() == 0:
        return out^
    var files = List[String]()
    _collect(files, root, 0, False)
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
            var line = trim_cr(lines[li])
            var idx = str_find(line, q) if case_sensitive else _ci_find(line, q)
            if idx >= 0:
                out.append(Match(path, li + 1, idx + 1, line))
    return out^


def _ident_byte(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _word_at_line(line: String, start: Int, word: String) -> Bool:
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
    var out = List[Match]()
    if word.byte_length() == 0 or root.byte_length() == 0:
        return out^
    var files = List[String]()
    _collect(files, root, 0, True)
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
            var line = trim_cr(lines[li])
            var pos = 0
            while pos < line.byte_length():
                var at = str_find_from(line, word, pos)
                if at < 0:
                    break
                if _word_at_line(line, at, word):
                    out.append(Match(path, li + 1, at + 1, line))
                pos = at + max(1, word.byte_length())
    return out^


def rename_in_project(root: String, old_word: String, new_word: String) -> Int:
    """Whole-word rename scoped safely to .mojo source files."""
    if old_word.byte_length() == 0 or new_word.byte_length() == 0:
        return 0
    if root.byte_length() == 0:
        return 0
    var files = List[String]()
    _collect(files, root, 0, True)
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
                var at = str_find_from(line, old_word, pos)
                if at < 0:
                    break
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
