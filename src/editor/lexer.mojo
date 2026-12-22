"""Mojo syntax lexer used to highlight the active editor buffer.

Style ids (mapped to colors by src/editor/scintilla.mojo):
0 default, 1 keyword, 2 type, 3 string, 4 comment, 5 operator,
6 function definition, 7 decorator, 8 self, 9 number.
"""

from std.collections import List
from src.core.util import substr, split_lines

comptime ST_DEFAULT = 0
comptime ST_KEYWORD = 1
comptime ST_TYPE = 2
comptime ST_STRING = 3
comptime ST_COMMENT = 4
comptime ST_OPERATOR = 5
comptime ST_FUNC = 6
comptime ST_DECORATOR = 7
comptime ST_SELF = 8
comptime ST_NUMBER = 9


@fieldwise_init
struct LexResult(Movable, Copyable):
    var starts: List[Int32]
    var lengths: List[Int32]
    var styles: List[Int32]
    var line_count: Int


comptime FOLD_BASE = 0x400
comptime FOLD_HEADER = 0x2000


def _indent_of(line: String) -> Int:
    var n = line.byte_length()
    var i = 0
    var col = 0
    while i < n:
        var c = Int(line.unsafe_ptr()[i])
        if c == 32:
            col += 1
        elif c == 9:
            col += 4
        else:
            break
        i += 1
    return col


def compute_fold_levels(text: String) -> Tuple[List[Int32], List[Int32]]:
    """Indentation-based folding: header when next non-blank line indents deeper."""
    var lines = split_lines(text)
    var n = len(lines)
    var nums = List[Int32]()
    var levels = List[Int32]()
    var indents = List[Int32]()
    var blank = List[Bool]()
    for k in range(n):
        var ln = lines[k]
        if ln.byte_length() > 0 and Int(ln.unsafe_ptr()[ln.byte_length() - 1]) == 13:
            ln = substr(ln, 0, ln.byte_length() - 1)
        var ind = _indent_of(ln)
        indents.append(Int32(ind))
        blank.append(ind >= ln.byte_length())
    var stack = List[Int32]()
    for k in range(n):
        var v = FOLD_BASE + len(stack)
        if not blank[k]:
            var ind = Int(indents[k])
            while len(stack) > 0 and Int(stack[len(stack) - 1]) >= ind:
                _ = stack.pop()
            v = FOLD_BASE + len(stack)
            var m = k + 1
            while m < n and blank[m]:
                m += 1
            if m < n and Int(indents[m]) > ind:
                v = v | FOLD_HEADER
                stack.append(Int32(ind))
        nums.append(Int32(k))
        levels.append(Int32(v))
    return (nums^, levels^)


def _add(
    mut starts: List[Int32],
    mut lengths: List[Int32],
    mut styles: List[Int32],
    start: Int,
    length: Int,
    style: Int,
) -> None:
    if length <= 0 or style == ST_DEFAULT:
        return
    var n = len(starts)
    if n > 0 and Int(styles[n - 1]) == style and Int(starts[n - 1]) + Int(lengths[n - 1]) == start:
        lengths[n - 1] = lengths[n - 1] + Int32(length)
        return
    starts.append(Int32(start))
    lengths.append(Int32(length))
    styles.append(Int32(style))


def _is_digit(c: Int) -> Bool:
    return c >= 48 and c <= 57


def _is_alpha(c: Int) -> Bool:
    return (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _is_alnum(c: Int) -> Bool:
    return _is_alpha(c) or _is_digit(c)


def _is_operator(c: Int) -> Bool:
    if c == 43 or c == 45 or c == 42 or c == 47 or c == 37:
        return True
    if c == 61 or c == 60 or c == 62 or c == 33:
        return True
    if c == 38 or c == 124 or c == 94 or c == 126:
        return True
    if c == 63 or c == 58:
        return True
    return False


def _expect_for(word: String) -> Int:
    if word == "def" or word == "fn":
        return 1
    if word == "struct" or word == "trait" or word == "alias" or word == "enum":
        return 2
    return 0


def _is_keyword(word: String) -> Bool:
    if word == "def" or word == "fn" or word == "struct" or word == "trait" or word == "enum":
        return True
    if word == "alias" or word == "var" or word == "let" or word == "ref" or word == "read":
        return True
    if word == "mut" or word == "owned" or word == "out" or word == "inout" or word == "borrowed":
        return True
    if word == "raises" or word == "raise" or word == "return" or word == "if" or word == "elif":
        return True
    if word == "else" or word == "for" or word == "while" or word == "in" or word == "break":
        return True
    if word == "continue" or word == "pass" or word == "import" or word == "from" or word == "as":
        return True
    if word == "try" or word == "except" or word == "finally" or word == "with" or word == "comptime":
        return True
    if word == "async" or word == "await" or word == "yield" or word == "and" or word == "or":
        return True
    if word == "not" or word == "is" or word == "True" or word == "False" or word == "None":
        return True
    if word == "where" or word == "requires" or word == "parallelize" or word == "capturing":
        return True
    if word == "match" or word == "case" or word == "deinit" or word == "copy":
        return True
    return False


def _is_builtin_type(word: String) -> Bool:
    if word == "Int" or word == "Int8" or word == "Int16" or word == "Int32" or word == "Int64":
        return True
    if word == "UInt" or word == "UInt8" or word == "UInt16" or word == "UInt32" or word == "UInt64":
        return True
    if word == "Float16" or word == "Float32" or word == "Float64" or word == "Bool":
        return True
    if word == "String" or word == "StringSlice" or word == "StringRef" or word == "List":
        return True
    if word == "Dict" or word == "Set" or word == "Optional" or word == "Tuple":
        return True
    if word == "Pointer" or word == "UnsafePointer" or word == "Span" or word == "SIMD":
        return True
    if word == "DType" or word == "Error" or word == "NoneType" or word == "AnyType":
        return True
    if word == "Coroutine" or word == "PythonObject" or word == "Byte" or word == "Bytes":
        return True
    if word == "Copyable" or word == "Movable" or word == "ImplicitlyCopyable" or word == "Stringable":
        return True
    if word == "Writable" or word == "TrivialRegisterPassable" or word == "Sized":
        return True
    return False


def _is_str_prefix(c: Int) -> Bool:
    return c == 102 or c == 70 or c == 114 or c == 82 or c == 98 or c == 66 or c == 117 or c == 85


def lex(text: String) -> LexResult:
    var starts = List[Int32]()
    var lengths = List[Int32]()
    var styles = List[Int32]()
    var n = text.byte_length()
    var p = text.unsafe_ptr()
    var i = 0
    var line_count = 1
    var at_line_start = True
    var expect = 0

    while i < n:
        var c = Int(p[i])
        if c == 10:
            line_count += 1
            at_line_start = True
            expect = 0
            i += 1
            continue
        if c == 32 or c == 9 or c == 13:
            i += 1
            continue
        if c == 35:  # comment
            var j = i
            while j < n and Int(p[j]) != 10:
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_COMMENT)
            i = j
            at_line_start = False
            expect = 0
            continue
        # Prefixed string literals: f"...", r"...", b"...", fr"..."
        var str_off = 0
        if _is_str_prefix(c) and i + 1 < n:
            var n1 = Int(p[i + 1])
            if n1 == 34 or n1 == 39:
                str_off = 1
            elif _is_str_prefix(n1) and i + 2 < n and (Int(p[i + 2]) == 34 or Int(p[i + 2]) == 39):
                str_off = 2
        if c == 34 or c == 39 or str_off > 0:
            var qs = i + str_off
            var quote = Int(p[qs])
            var triple = qs + 2 < n and Int(p[qs + 1]) == quote and Int(p[qs + 2]) == quote
            var j = qs + (3 if triple else 1)
            var closed = False
            while j < n and not closed:
                var d = Int(p[j])
                if d == 92 and j + 1 < n:
                    j += 2
                    continue
                if triple:
                    if d == quote and j + 2 < n and Int(p[j + 1]) == quote and Int(p[j + 2]) == quote:
                        j += 3
                        closed = True
                    else:
                        if d == 10:
                            line_count += 1
                        j += 1
                else:
                    if d == quote:
                        j += 1
                        closed = True
                    elif d == 10:
                        closed = True
                    else:
                        j += 1
            _add(starts, lengths, styles, i, j - i, ST_STRING)
            i = j
            at_line_start = False
            expect = 0
            continue
        if _is_digit(c):
            var j = i + 1
            while j < n:
                var d = Int(p[j])
                if _is_alnum(d) or d == 46 or d == 95:
                    j += 1
                elif (d == 43 or d == 45) and j > i and (Int(p[j - 1]) == 101 or Int(p[j - 1]) == 69):
                    j += 1
                else:
                    break
            _add(starts, lengths, styles, i, j - i, ST_NUMBER)
            i = j
            at_line_start = False
            expect = 0
            continue
        if c == 64 and at_line_start:  # decorator
            var j = i + 1
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) == 46):
                j += 1
            _add(starts, lengths, styles, i, j - i, ST_DECORATOR)
            i = j
            at_line_start = False
            expect = 0
            continue
        if _is_alpha(c) or c >= 128:
            var j = i
            while j < n and (_is_alnum(Int(p[j])) or Int(p[j]) >= 128):
                j += 1
            var word = substr(text, i, j)
            var style = ST_DEFAULT
            var next_expect = 0
            if expect == 1:
                style = ST_FUNC
            elif expect == 2:
                style = ST_TYPE
            elif word == "self" or word == "Self":
                style = ST_SELF
            elif _is_keyword(word):
                style = ST_KEYWORD
                next_expect = _expect_for(word)
            elif _is_builtin_type(word):
                style = ST_TYPE
            else:
                var first = Int(p[i])
                if first >= 65 and first <= 90:
                    style = ST_TYPE
            _add(starts, lengths, styles, i, j - i, style)
            expect = next_expect
            i = j
            at_line_start = False
            continue
        if _is_operator(c):
            var j = i + 1
            if j < n and _is_operator(Int(p[j])):
                if Int(p[j]) != 58 and c != 58:
                    j += 1
            _add(starts, lengths, styles, i, j - i, ST_OPERATOR)
            i = j
            at_line_start = False
            expect = 0
            continue
        at_line_start = False
        expect = 0
        i += 1

    return LexResult(starts^, lengths^, styles^, line_count)
