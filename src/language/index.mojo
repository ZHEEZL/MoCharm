"""Project symbol index for code intelligence (autocomplete, go to definition,
structure outline, breadcrumbs).

Parses .mojo files and records declarations: def / fn / struct / trait / enum /
alias / comptime / top-level var / let, with indentation depth, line number,
signature and docstring.
"""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_strip, starts_with, str_find, trim_cr
from src.core.paths import join, ext_lower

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
    var depth: Int       # 0 = top-level, 1+ = method/member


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
        var line = trim_cr(lines[k])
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


def _indent_cols(line: String) -> Int:
    var col = 0
    for i in range(line.byte_length()):
        var c = Int(line.unsafe_ptr()[i])
        if c == 32:
            col += 1
        elif c == 9:
            col += 4
        else:
            break
    return col


def _doc_after(lines: List[String], idx: Int) -> String:
    var k = idx + 1
    var n = len(lines)
    while k < n and k <= idx + 3:
        var t = str_strip(trim_cr(lines[k]))
        if t.byte_length() == 0:
            k += 1
            continue
        var delim = ""
        if starts_with(t, "\"\"\""):
            delim = "\"\"\""
        elif starts_with(t, "'''"):
            delim = "'''"
        if delim.byte_length() == 3:
            var rest = substr(t, 3, t.byte_length())
            var endq = str_find(rest, delim)
            if endq >= 0:
                return str_strip(substr(rest, 0, endq))
            return str_strip(rest)
        return ""
    return ""


def _decl_signature(t: String) -> String:
    var sig = t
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
    return sig


def index_file(path: String) -> List[Symbol]:
    var text = host.fs_read(path)
    return index_text(text, path)


def index_text(text: String, path: String) -> List[Symbol]:
    """Index declarations in an in-memory buffer. Skips local vars inside functions."""
    var out = List[Symbol]()
    if text.byte_length() == 0:
        return out^
    var lines = split_lines(text)
    var in_triple = 0  # 0 = none, 34 = """, 39 = '''
    var cur_type_indent = -1
    for k in range(len(lines)):
        var line = trim_cr(lines[k])
        var t = str_strip(line)
        if t.byte_length() == 0:
            continue
        # Skip multi-line docstrings / triple-quoted string literals
        if in_triple != 0:
            var d = "\"\"\"" if in_triple == 34 else "'''"
            if str_find(t, d) >= 0:
                in_triple = 0
            continue
        if Int(t.unsafe_ptr()[0]) == 35:
            continue
        if starts_with(t, "\"\"\"") or starts_with(t, "'''"):
            var q = Int(t.unsafe_ptr()[0])
            var d = "\"\"\"" if q == 34 else "'''"
            var rest = substr(t, 3, t.byte_length())
            if str_find(rest, d) < 0:
                in_triple = q
            continue

        var ind = _indent_cols(line)
        if cur_type_indent >= 0 and ind <= cur_type_indent:
            cur_type_indent = -1

        var kind = -1
        var rest_off = 0
        if starts_with(t, "def "):
            kind = SYM_FUNC
            rest_off = 4
        elif starts_with(t, "fn "):
            kind = SYM_FUNC
            rest_off = 3
        elif starts_with(t, "struct "):
            kind = SYM_STRUCT
            rest_off = 7
        elif starts_with(t, "trait "):
            kind = SYM_STRUCT
            rest_off = 6
        elif starts_with(t, "enum "):
            kind = SYM_STRUCT
            rest_off = 5
        elif starts_with(t, "alias "):
            kind = SYM_ALIAS
            rest_off = 6
        elif starts_with(t, "comptime "):
            kind = SYM_ALIAS
            rest_off = 9
        elif starts_with(t, "var ") or starts_with(t, "let "):
            kind = SYM_VAR
            rest_off = 4

        if kind < 0:
            continue
        # Keep var/let only at top level or direct fields of a struct/trait
        var is_top = ind == 0
        var is_member = cur_type_indent >= 0 and ind == cur_type_indent + 4
        if kind == SYM_VAR and not is_top and not is_member:
            continue
        if (kind == SYM_ALIAS) and not is_top and not is_member:
            continue
        if kind == SYM_FUNC and not is_top and not is_member:
            continue

        var name = _ident_at(t, rest_off)
        if name.byte_length() == 0:
            continue
        if kind == SYM_STRUCT and is_top:
            cur_type_indent = ind
        var depth = 0 if is_top else 1
        out.append(Symbol(name, kind, path, k + 1, _decl_signature(t), _doc_after(lines, k), depth))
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
    var best = -1
    for k in range(len(syms)):
        if syms[k].name == name:
            if syms[k].kind == SYM_FUNC or syms[k].kind == SYM_STRUCT:
                return k
            if best < 0:
                best = k
    return best


def enclosing_symbol(syms: List[Symbol], line1: Int) -> Tuple[String, String]:
    """Return (struct_name, func_name) enclosing the 1-based cursor line for breadcrumbs."""
    var cur_struct = ""
    var cur_func = ""
    for k in range(len(syms)):
        var s = syms[k].copy()
        if s.line > line1:
            break
        if s.kind == SYM_STRUCT and s.depth == 0:
            cur_struct = s.name
            cur_func = ""
        elif s.kind == SYM_FUNC:
            if s.depth == 0:
                cur_struct = ""
            cur_func = s.name
    return (cur_struct, cur_func)


def _builtin_symbols() -> List[Symbol]:
    var out = List[Symbol]()
    out.append(Symbol("print", SYM_FUNC, "builtin", 0, "def print(*values, sep=' ', end='\\n')", "Write values to stdout.", 0))
    out.append(Symbol("len", SYM_FUNC, "builtin", 0, "def len(value) -> Int", "Return the number of items.", 0))
    out.append(Symbol("range", SYM_FUNC, "builtin", 0, "def range(start, stop, step=1)", "Generate a sequence of integers.", 0))
    out.append(Symbol("min", SYM_FUNC, "builtin", 0, "def min(a, b)", "Return the smaller value.", 0))
    out.append(Symbol("max", SYM_FUNC, "builtin", 0, "def max(a, b)", "Return the larger value.", 0))
    out.append(Symbol("abs", SYM_FUNC, "builtin", 0, "def abs(x)", "Return absolute value.", 0))
    out.append(Symbol("Int", SYM_STRUCT, "builtin", 0, "struct Int", "Signed pointer-sized integer.", 0))
    out.append(Symbol("UInt", SYM_STRUCT, "builtin", 0, "struct UInt", "Unsigned pointer-sized integer.", 0))
    out.append(Symbol("Float32", SYM_STRUCT, "builtin", 0, "struct Float32", "32-bit IEEE floating-point number.", 0))
    out.append(Symbol("Float64", SYM_STRUCT, "builtin", 0, "struct Float64", "64-bit IEEE floating-point number.", 0))
    out.append(Symbol("Bool", SYM_STRUCT, "builtin", 0, "struct Bool", "Boolean True/False value.", 0))
    out.append(Symbol("String", SYM_STRUCT, "builtin", 0, "struct String", "UTF-8 string.", 0))
    out.append(Symbol("List", SYM_STRUCT, "builtin", 0, "struct List[T]", "Dynamic growable array.", 0))
    out.append(Symbol("Dict", SYM_STRUCT, "builtin", 0, "struct Dict[K, V]", "Hash map dictionary.", 0))
    out.append(Symbol("Optional", SYM_STRUCT, "builtin", 0, "struct Optional[T]", "Nullable value wrapper.", 0))
    out.append(Symbol("Tuple", SYM_STRUCT, "builtin", 0, "struct Tuple[*Ts]", "Fixed-size heterogeneous tuple.", 0))
    out.append(Symbol("Span", SYM_STRUCT, "builtin", 0, "struct Span[T]", "Non-owning contiguous slice.", 0))
    out.append(Symbol("SIMD", SYM_STRUCT, "builtin", 0, "struct SIMD[dtype, size]", "SIMD vector register.", 0))
    out.append(Symbol("DType", SYM_STRUCT, "builtin", 0, "struct DType", "Element data type descriptor.", 0))
    out.append(Symbol("comptime", SYM_ALIAS, "keyword", 0, "comptime NAME = expr", "Compile-time constant or alias.", 0))
    out.append(Symbol("struct", SYM_STRUCT, "keyword", 0, "struct Name:", "Define a value type struct.", 0))
    out.append(Symbol("trait", SYM_STRUCT, "keyword", 0, "trait Name:", "Define a trait interface.", 0))
    out.append(Symbol("def", SYM_FUNC, "keyword", 0, "def name(args):", "Define a function.", 0))
    out.append(Symbol("fn", SYM_FUNC, "keyword", 0, "fn name(args):", "Define a strict function.", 0))
    return out^


def completions(syms: List[Symbol], prefix: String, limit: Int) -> List[Symbol]:
    var out = List[Symbol]()
    var seen = List[String]()
    var low = prefix.lower()
    # Pass 1: project symbols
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
    # Pass 2: builtins & keywords when room remains
    if len(out) < limit:
        var builtins = _builtin_symbols()
        for k in range(len(builtins)):
            if len(out) >= limit:
                break
            var nm = builtins[k].name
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
            out.append(builtins[k].copy())
    return out^


def word_at(text: String, pos_in: Int) -> String:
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
