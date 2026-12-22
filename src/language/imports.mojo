"""Import analysis for Mojo sources.

Checks `from a.b import c`, relative `from .lib import c`, and `import a.b`
lines against the project tree while skipping docstrings, comments and known
standard library packages.
"""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_strip, starts_with, str_find, trim_cr
from src.core.paths import dir_name, join
from src.compiler.diagnostics import Diag, SEV_WARNING


def _module_exists(base: String, mod: String) -> Bool:
    if mod.byte_length() == 0:
        return host.fs_exists(join(base, "__init__.mojo"))
    var rel = String()
    for i in range(mod.byte_length()):
        var c = Int(mod.unsafe_ptr()[i])
        if c == 46:
            rel += "\\"
        else:
            rel += substr(mod, i, i + 1)
    if host.fs_exists(join(base, rel + ".mojo")):
        return True
    if host.fs_exists(join(base, rel + "\\__init__.mojo")):
        return True
    return False


def _is_stdlib_module(mod: String) -> Bool:
    var top = mod
    var dot = str_find(mod, ".")
    if dot >= 0:
        top = substr(mod, 0, dot)
    if top == "std" or top == "builtin" or top == "collections" or top == "memory":
        return True
    if top == "sys" or top == "os" or top == "python" or top == "time" or top == "math":
        return True
    if top == "algorithm" or top == "testing" or top == "benchmark" or top == "utils":
        return True
    if top == "bit" or top == "buffer" or top == "complex" or top == "ffi" or top == "gpu":
        return True
    if top == "io" or top == "layout" or top == "logger" or top == "pathlib" or top == "random":
        return True
    if top == "reflection" or top == "runtime" or top == "stdlib" or top == "subprocess":
        return True
    if top == "tensor" or top == "max":
        return True
    return False


def _module_name(t: String) -> String:
    var rest = String()
    if starts_with(t, "from "):
        rest = substr(t, 5, t.byte_length())
        var k = str_find(rest, " import")
        if k < 0:
            return ""
        rest = substr(rest, 0, k)
    elif starts_with(t, "import "):
        rest = substr(t, 7, t.byte_length())
        var k = str_find(rest, " as ")
        if k >= 0:
            rest = substr(rest, 0, k)
    else:
        return ""
    return str_strip(rest)


def import_diagnostics(root: String, path: String, text: String) -> List[Diag]:
    var out = List[Diag]()
    if text.byte_length() == 0 or path.byte_length() == 0:
        return out^
    var lines = split_lines(text)
    var here = dir_name(path)
    var in_triple = 0
    for li in range(len(lines)):
        var line = trim_cr(lines[li])
        var t = str_strip(line)
        if t.byte_length() == 0:
            continue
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
        if not (starts_with(t, "from ") or starts_with(t, "import ")):
            continue
        var mod = _module_name(t)
        if mod.byte_length() == 0:
            continue
        # Handle relative imports: `.lib` -> here/lib.mojo, `..pkg` -> parent(here)/pkg.mojo
        var dots = 0
        while dots < mod.byte_length() and Int(mod.unsafe_ptr()[dots]) == 46:
            dots += 1
        var found = False
        if dots > 0:
            var base = here
            for _ in range(dots - 1):
                var par = dir_name(base)
                if par.byte_length() == 0 or par == base:
                    break
                base = par
            var rel_mod = substr(mod, dots, mod.byte_length())
            found = _module_exists(base, rel_mod)
        else:
            if _is_stdlib_module(mod):
                continue
            if root.byte_length() > 0 and _module_exists(root, mod):
                found = True
            if not found and root.byte_length() > 0:
                var parent = dir_name(root)
                if parent.byte_length() > 0 and parent != root and _module_exists(parent, mod):
                    found = True
            if not found and here.byte_length() > 0 and _module_exists(here, mod):
                found = True
        if not found:
            var indent = 0
            while indent < line.byte_length() and Int(line.unsafe_ptr()[indent]) == 32:
                indent += 1
            out.append(
                Diag(
                    path,
                    li + 1,
                    indent + 1,
                    SEV_WARNING,
                    "Unresolved import: " + mod,
                    "",
                    0,
                    0,
                    0,
                    0,
                )
            )
    return out^
