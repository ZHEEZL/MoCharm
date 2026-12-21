"""Project symbol index for code intelligence (autocomplete, go to definition).

Parses .mojo files in the project folder and records top-level and member
declarations: def / fn / struct / trait / alias / var / let, with the line,
a signature and the docstring that follows.
"""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_strip, starts_with
from src.core.paths import join, file_name, ext_lower

comptime SYM_FUNC = 0
comptime SYM_STRUCT = 1
comptime SYM_VAR = 2
comptime SYM_ALIAS = 3
comptime SYM_MODULE = 4

comptime MAX_INDEX_FILES = 400
comptime MAX_INDEX_SYMBOLS = 4000


@fieldwise_init
struct Symbol(Movable, Copyable, ImplicitlyCopyable):
    var name: String
    var kind: Int
    var path: String
    var line: Int        # 1-based
    var signature: String
    var doc: String


def _skip_dir(name: String) -> Bool:
    if name.byte_length() == 0:
        return True
    if Int(name.unsafe_ptr()[0]) == 46:
        return True
    return name == "build" or name == "__pycache__" or name == "node_modules"


def _collect_files(mut files: List[String], dir: String, depth: Int) -> None:
    if depth > 8 or len(files) >= MAX_INDEX_FILES:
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
        if kind == 68:
            if not _skip_dir(name):
                _collect_files(files, full, depth + 1)
        elif ext_lower(name) == ".mojo":
            files.append(full)
        if len(files) >= MAX_INDEX_FILES:
            return


def _ident_at(line: String, start: Int) -> String:
    # Reads an identifier starting at `start` (skips spaces).
    var n = line.byte_length()
    var i = start
    while i < n and Int(line.unsafe_ptr()[i]) == 32:
        i += 1
    var b = i
    while i < n:
        var c = Int(line.unsafe_ptr()[i])
        var ok = (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95
        if not ok:
            break
        i += 1
    return substr(line, b, i)


def _doc_after(lines: List[String], idx: Int) -> String:
    # The docstring is the first triple-quoted line after the declaration.
    var k = idx + 1
    var n = len(lines)
    while k < n and k <= idx + 3:
        var t = str_strip(lines[k])
        if t.byte_length() == 0:
            k += 1
            continue
        if starts_with(t, "\"\"\"") or starts_with(t, "'''"):
            var q = substr(t, 3, t.byte_length())
            var endq = q.byte_length()
            for j in range(q.byte_length()):
                if Int(q.unsafe_ptr()[j]) == 34 or Int(q.unsafe_ptr()[j]) == 39:
                    endq = j
                    break
            return str_strip(substr(q, 0, endq))
        return ""
    return ""


def index_file(path: String) -> List[Symbol]:
    var text = host.fs_read(path)
    return index_text(text, path)


def index_text(text: String, path: String) -> List[Symbol]:
    # Index declarations in an in-memory buffer (unsaved edits included).
    var out = List[Symbol]()
    if text.byte_length() == 0:
        return out^
    var lines = split_lines(text)
    for k in range(len(lines)):
        var line = lines[k]
        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        var t = str_strip(line)
        if t.byte_length() == 0 or Int(t.unsafe_ptr()[0]) == 35:
            continue
        var kind = -1
        var rest = 0
        if starts_with(t, "def "):
            kind = SYM_FUNC
            rest = 4
        elif starts_with(t, "fn "):
            kind = SYM_FUNC
            rest = 3
        elif starts_with(t, "struct "):
            kind = SYM_STRUCT
            rest = 7
        elif starts_with(t, "trait "):
            kind = SYM_STRUCT
            rest = 6
        elif starts_with(t, "alias "):
            kind = SYM_ALIAS
            rest = 6
        elif starts_with(t, "var ") or starts_with(t, "let "):
            kind = SYM_VAR
            rest = 4
        if kind < 0:
            continue
        var name = _ident_at(t, rest)
        if name.byte_length() == 0:
            continue
        var sig = t
        # Cut at the last ':' outside parentheses/brackets (the one that ends
        # the signature); colons inside parameter lists are part of it.
        var colon = -1
        var depth = 0
        for j in range(sig.byte_length()):
            var cj = Int(sig.unsafe_ptr()[j])
            if cj == 40 or cj == 91 or cj == 123:
                depth += 1
            elif cj == 41 or cj == 93 or cj == 125:
                if depth > 0:
                    depth -= 1
            elif cj == 58 and depth == 0:
                colon = j
        if colon > 0:
            sig = str_strip(substr(sig, 0, colon))
        out.append(Symbol(name, kind, path, k + 1, sig, _doc_after(lines, k)))
    return out^


def index_project(root: String) -> List[Symbol]:
    var out = List[Symbol]()
    if root.byte_length() == 0:
        return out^
    var files = List[String]()
    _collect_files(files, root, 0)
    for f in range(len(files)):
        if len(out) >= MAX_INDEX_SYMBOLS:
            break
        var syms = index_file(files[f])
        for s in range(len(syms)):
            out.append(syms[s].copy())
    return out^


def find_symbol(syms: List[Symbol], name: String) -> Int:
    # Prefer a function/struct over a variable when names collide.
    var best = -1
    for k in range(len(syms)):
        if syms[k].name == name:
            if syms[k].kind == SYM_FUNC or syms[k].kind == SYM_STRUCT:
                return k
            if best < 0:
                best = k
    return best


def completions(syms: List[Symbol], prefix: String, limit: Int) -> List[Symbol]:
    # Symbols whose name starts with prefix (case-insensitive), deduplicated.
    var out = List[Symbol]()
    var seen = List[String]()
    var low = prefix.lower()
    for k in range(len(syms)):
        if len(out) >= limit:
            break
        var nm = syms[k].name
        if prefix.byte_length() > 0 and not starts_with(nm.lower(), low):
            continue
        var dup = False
        for j in range(len(seen)):
            if seen[j] == nm:
                dup = True
                break
        if dup:
            continue
        seen.append(nm)
        out.append(syms[k].copy())
    return out^


def word_at(text: String, pos_in: Int) -> String:
    # Identifier around byte position `pos` (for go to definition / hover).
    var n = text.byte_length()
    var pos = pos_in
    if pos > n:
        pos = n
    var b = pos
    while b > 0:
        var c = Int(text.unsafe_ptr()[b - 1])
        var ok = (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95
        if not ok:
            break
        b -= 1
    var e = pos
    while e < n:
        var c2 = Int(text.unsafe_ptr()[e])
        var ok2 = (c2 >= 48 and c2 <= 57) or (c2 >= 65 and c2 <= 90) or (c2 >= 97 and c2 <= 122) or c2 == 95
        if not ok2:
            break
        e += 1
    return substr(text, b, e)
