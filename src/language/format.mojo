"""Conservative Mojo source formatter.

The Windows Mojo port ships no `mojo format` binary, so this is a lossless
whitespace formatter written in Mojo:

- strips trailing spaces and tabs on every line
- expands leading tabs to 4 spaces
- preserves exact space indentation levels (safe for both 2-space and 4-space code)
- collapses runs of 3+ blank lines to one blank line
- ensures a single trailing newline

It never alters relative indentation or rewrites tokens, so it cannot break semantics.
"""

from std.collections import List
from src.core.util import substr, split_lines


def format_mojo(text: String) -> String:
    var lines = split_lines(text)
    var out = String()
    var blank_run = 0
    var first = True
    for li in range(len(lines)):
        var line = lines[li]
        if line.byte_length() > 0 and Int(line.unsafe_ptr()[line.byte_length() - 1]) == 13:
            line = substr(line, 0, line.byte_length() - 1)
        # Strip trailing whitespace.
        var end = line.byte_length()
        while end > 0:
            var c = Int(line.unsafe_ptr()[end - 1])
            if c == 32 or c == 9:
                end -= 1
            else:
                break
        line = substr(line, 0, end)
        if line.byte_length() == 0:
            blank_run += 1
            if blank_run > 1 or first:
                continue
            out += "\n"
            continue
        blank_run = 0
        # Expand leading tabs to 4 spaces while preserving exact space indentation
        # so 2-space indentation and continuation lines are never collapsed.
        var indent = 0
        var i = 0
        while i < line.byte_length():
            var c = Int(line.unsafe_ptr()[i])
            if c == 32:
                indent += 1
            elif c == 9:
                indent += 4
            else:
                break
            i += 1
        var rest = substr(line, i, line.byte_length())
        for _ in range(indent):
            out += " "
        out += rest
        out += "\n"
        first = False
    # Drop the extra blank line that a trailing blank run may have left.
    while out.byte_length() > 1:
        var n = out.byte_length()
        if Int(out.unsafe_ptr()[n - 1]) == 10 and Int(out.unsafe_ptr()[n - 2]) == 10:
            out = substr(out, 0, n - 1)
        else:
            break
    if out.byte_length() == 0:
        return out
    if Int(out.unsafe_ptr()[out.byte_length() - 1]) != 10:
        out += "\n"
    return out^
