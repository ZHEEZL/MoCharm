"""Project folder scanning for the Explorer tree."""

from std.collections import List
from src.platform import host
from src.core.util import substr, starts_with, split_lines
from src.core.paths import join, path_eq


@fieldwise_init
struct TreeRow(Movable, Copyable, ImplicitlyCopyable):
    var name: String
    var path: String
    var depth: Int
    var is_dir: Bool
    var expanded: Bool


def _is_hidden(name: String) -> Bool:
    if name.byte_length() == 0:
        return True
    if Int(name.unsafe_ptr()[0]) == 46:
        return True
    if name == "build" or name == "__pycache__" or name == "node_modules":
        return True
    return False


def _has_expanded(expanded: List[String], path: String) -> Bool:
    for k in range(len(expanded)):
        if path_eq(expanded[k], path):
            return True
    return False


def _scan(
    mut rows: List[TreeRow],
    expanded: List[String],
    dir: String,
    depth: Int,
) -> None:
    if depth > 6 or len(rows) > 500:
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
        if _is_hidden(name):
            continue
        var full = join(dir, name)
        var is_dir = kind == 68  # 'D'
        var is_exp = is_dir and _has_expanded(expanded, full)
        rows.append(TreeRow(name, full, depth, is_dir, is_exp))
        if is_dir and is_exp:
            _scan(rows, expanded, full, depth + 1)
        if len(rows) > 500:
            return


@fieldwise_init
struct Project(Movable, Copyable):
    var root: String
    var expanded: List[String]
    var rows: List[TreeRow]

    def refresh(mut self) -> None:
        self.rows = List[TreeRow]()
        if self.root.byte_length() > 0:
            _scan(self.rows, self.expanded, self.root, 0)

    def toggle(mut self, path: String, is_dir: Bool) -> Bool:
        if not is_dir:
            return False
        var found = -1
        for k in range(len(self.expanded)):
            if path_eq(self.expanded[k], path):
                found = k
                break
        if found >= 0:
            var rest = List[String]()
            for k in range(len(self.expanded)):
                if k != found and not starts_with(self.expanded[k], path + "\\"):
                    rest.append(self.expanded[k])
            self.expanded = rest^
        else:
            self.expanded.append(path)
        self.refresh()
        return True

    def name(self) -> String:
        if self.root.byte_length() == 0:
            return "No folder"
        var p = self.root
        var n = p.byte_length()
        var i = n - 1
        if i >= 0 and Int(p.unsafe_ptr()[i]) == 92:
            i -= 1
        var end = i + 1
        while i >= 0 and Int(p.unsafe_ptr()[i]) != 92 and Int(p.unsafe_ptr()[i]) != 47:
            i -= 1
        return substr(p, i + 1, end)
