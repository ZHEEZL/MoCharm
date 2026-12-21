"""Import analysis for Mojo sources.

Checks `from a.b import c` and `import a.b` lines against the project tree:
a module resolves when `<root>/a/b.mojo`, `<root>/a/b/__init__.mojo`, or the
same two relative to the importing file exist. Unresolved imports come back as
warnings so the editor can squiggle them and the Problems panel can list them.
"""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_strip, starts_with, str_find
from src.core.paths import dir_name, join
from src.compiler.diagnostics import Diag, SEV_WARNING


def _module_exists(base: String, mod: String) -> Bool:
    # "a.b.c" -> a\b\c.mojo or a\b\c\__init__.mojo under `base`.
    var rel = String()
    for i in range(mod.byte_length()):
        var c = Int(mod.unsafe_ptr()[i])
        if c == 46:
            rel += "\\"
        else:
            rel += substr(mod, i, i + 1)
    var p1 = join(base, rel + ".mojo")
    if host.fs_exists(p1):
        return True
    var p2 = join(base, rel + "\\__init__.mojo")
    if host.fs_exists(p2):
        return True
    return False


def _module_name(t: String) -> String:
    # Module part of "from X import ..." or "import X [as Y]".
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
    # Warnings for imports whose module cannot be found in the project.
    var out = List[Diag]()
    if text.byte_length() == 0 or path.byte_length() == 0:
        return out^
    var lines = split_lines(text)
    var here = dir_name(path)
    for li in range(len(lines)):
        var line = lines[li]
        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        var t = str_strip(line)
        if not (starts_with(t, "from ") or starts_with(t, "import ")):
            continue
        var mod = _module_name(t)
        if mod.byte_length() == 0:
            continue
        # Standard library modules (std.*) are not part of the project tree.
        if starts_with(mod, "std.") or mod == "std":
            continue
        var found = False
        if root.byte_length() > 0 and _module_exists(root, mod):
            found = True
        # A project opened on its `src` folder imports as `src.pkg.mod`, so
        # also resolve against the parent of the project root.
        if not found and root.byte_length() > 0:
            var parent = dir_name(root)
            if parent.byte_length() > 0 and parent != root and _module_exists(parent, mod):
                found = True
        if not found and here.byte_length() > 0 and _module_exists(here, mod):
            found = True
        if not found:
            # Indentation of the import line, for the squiggle start column.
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
