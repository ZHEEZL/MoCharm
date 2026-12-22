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


def _rename_text_code_only(
    text: String, old_word: String, new_word: String, apply: Bool
) -> Tuple[Int, String]:
    """Scan/replace whole-word `old_word` in code only (skipping # comments and strings)."""
    var n = text.byte_length()
    var m = old_word.byte_length()
    if n == 0 or m == 0:
        return (0, text if apply else String())
    var ptr = text.unsafe_ptr()
    var wptr = old_word.unsafe_ptr()
    var out = String()
    var last = 0
    var count = 0
    var i = 0
    # state: 0=code, 1=single ', 2=double ", 3=triple ''', 4=triple """, 5=comment #
    var st = 0
    while i < n:
        var c = Int(ptr[i])
        if st == 5:
            if c == 10:
                st = 0
            i += 1
            continue
        elif st == 1 or st == 2:
            var q = 39 if st == 1 else 34
            if c == 92 and i + 1 < n:  # backslash escape
                i += 2
                continue
            if c == q or c == 10:
                st = 0
            i += 1
            continue
        elif st == 3 or st == 4:
            var q = 39 if st == 3 else 34
            if c == 92 and i + 1 < n:
                i += 2
                continue
            if c == q and i + 2 < n and Int(ptr[i + 1]) == q and Int(ptr[i + 2]) == q:
                st = 0
                i += 3
                continue
            i += 1
            continue

        # In code state (st == 0)
        if c == 35:  # '#'
            st = 5
            i += 1
            continue
        if c == 39:  # '\''
            if i + 2 < n and Int(ptr[i + 1]) == 39 and Int(ptr[i + 2]) == 39:
                st = 3
                i += 3
            else:
                st = 1
                i += 1
            continue
        if c == 34:  # '"'
            if i + 2 < n and Int(ptr[i + 1]) == 34 and Int(ptr[i + 2]) == 34:
                st = 4
                i += 3
            else:
                st = 2
                i += 1
            continue

        if c == Int(wptr[0]) and i + m <= n:
            var left_ok = (i == 0) or (not _ident_byte(Int(ptr[i - 1])))
            var right_ok = (i + m == n) or (not _ident_byte(Int(ptr[i + m])))
            if left_ok and right_ok:
                var eq = True
                for k in range(1, m):
                    if ptr[i + k] != wptr[k]:
                        eq = False
                        break
                if eq:
                    count += 1
                    if apply:
                        out += substr(text, last, i)
                        out += new_word
                        last = i + m
                    i += m
                    continue
        i += 1
    if apply:
        if count > 0:
            out += substr(text, last, n)
            return (count, out^)
        return (0, text)
    return (count, String())


def count_rename_in_project(root: String, old_word: String) -> Tuple[Int, Int]:
    """Return (occurrences, files_affected) for a code-only whole-word rename preview."""
    if old_word.byte_length() == 0 or root.byte_length() == 0:
        return (0, 0)
    var files = List[String]()
    _collect(files, root, 0, True)
    var total = 0
    var file_cnt = 0
    for fi in range(len(files)):
        var path = files[fi]
        var size = host.fs_size(path)
        if size <= 0 or size > MAX_FILE_BYTES:
            continue
        if host.fs_is_binary(path) != 0:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var r = _rename_text_code_only(text, old_word, old_word, False)
        if r[0] > 0:
            total += r[0]
            file_cnt += 1
    return (total, file_cnt)


def rename_in_project(root: String, old_word: String, new_word: String) -> Int:
    """Whole-word rename scoped safely to .mojo source files, skipping strings and comments."""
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
        if host.fs_is_binary(path) != 0:
            continue
        var text = host.fs_read(path)
        if text.byte_length() == 0:
            continue
        var r = _rename_text_code_only(text, old_word, new_word, True)
        if r[0] > 0:
            total += r[0]
            _ = host.fs_write(path, r[1])
    return total
