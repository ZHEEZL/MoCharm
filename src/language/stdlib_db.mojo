"""PyCharm-grade Mojo 1.4 stdlib database, import/member completion & hover resolver."""

from std.collections import List
from src.platform import host
from src.core.util import substr, split_lines, str_strip, starts_with, str_find, trim_cr
from src.core.paths import join, dir_name, file_name, ext_lower, stem, path_eq
from src.language.index import (
    Symbol,
    SYM_FUNC,
    SYM_STRUCT,
    SYM_VAR,
    SYM_ALIAS,
    SYM_MODULE,
    index_text,
    enclosing_symbol,
    word_at,
)


def _is_id(c: Int) -> Bool:
    return (c >= 48 and c <= 57) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


def _is_mod_char(c: Int) -> Bool:
    return _is_id(c) or c == 46


def _sym(name: String, kind: Int, mod: String, sig: String, doc: String) -> Symbol:
    return Symbol(name, kind, mod, 0, sig, doc, 0)


def stdlib_modules() -> List[Symbol]:
    """Complete catalog of Mojo 1.4 standard library modules with rich descriptions."""
    var out = List[Symbol]()
    out.append(_sym("std", SYM_MODULE, "std", "package std", "Root package of the Mojo standard library. Contains collections, math, OS, memory, SIMD algorithms, I/O, and FFI."))
    out.append(_sym("std.collections", SYM_MODULE, "std", "module std.collections", "Generic data structures: dynamic arrays (List), hash maps (Dict), sets (Set), queues (Deque), and Optional values."))
    out.append(_sym("std.math", SYM_MODULE, "std", "module std.math", "Hardware-accelerated scalar & SIMD math: trig (sin/cos/tan), roots (sqrt), powers/logs, rounding, and constants (pi, e)."))
    out.append(_sym("std.memory", SYM_MODULE, "std", "module std.memory", "Low-level memory management: raw pointers (UnsafePointer), non-owning views (Span), smart pointers (ArcPointer/OwnedPointer), alloc & memcpy."))
    out.append(_sym("std.sys", SYM_MODULE, "std", "module std.sys", "System & compile-time introspection: CLI args (argv), exit codes, type sizes (size_of), native SIMD widths, and CPU core counts."))
    out.append(_sym("std.os", SYM_MODULE, "std", "module std.os", "Operating system interface: list/create/remove directories and files, read/write environment variables (getenv/setenv), and query working directory."))
    out.append(_sym("std.time", SYM_MODULE, "std", "module std.time", "High-resolution monotonic clocks and timers (perf_counter, perf_counter_ns, sleep) for profiling and benchmarking."))
    out.append(_sym("std.pathlib", SYM_MODULE, "std", "module std.pathlib", "Object-oriented filesystem paths (Path, cwd) for checking existence and reading/writing files cleanly across OSes."))
    out.append(_sym("std.python", SYM_MODULE, "std", "module std.python", "Zero-boilerplate CPython interop: import and call any Python package (NumPy, Matplotlib, etc.) directly from Mojo."))
    out.append(_sym("std.ffi", SYM_MODULE, "std", "module std.ffi", "C Foreign Function Interface: call native C/DLL functions via external_call, load shared libraries (DLHandle), and map C ABI types."))
    out.append(_sym("std.io", SYM_MODULE, "std", "module std.io", "File and console I/O: open files for reading/writing (FileHandle), read stdin lines (input), and wrap OS file descriptors."))
    out.append(_sym("std.algorithm", SYM_MODULE, "std", "module std.algorithm", "High-performance data-parallel algorithms: SIMD loop vectorization (vectorize), multi-threaded parallelize, in-place sort, and map."))
    out.append(_sym("std.benchmark", SYM_MODULE, "std", "module std.benchmark", "Microbenchmarking framework (run, Bench, keep) with automatic warmup and statistical timing reports to prevent dead-code elimination."))
    out.append(_sym("std.testing", SYM_MODULE, "std", "module std.testing", "Unit testing assertions (assert_equal, assert_true, assert_almost_equal, assert_raises) for verifying Mojo code correctness."))
    out.append(_sym("std.random", SYM_MODULE, "std", "module std.random", "Pseudorandom number generators (seed, random_float64, rand, randn) for simulations, shuffling, and tensor initialization."))
    out.append(_sym("std.bit", SYM_MODULE, "std", "module std.bit", "Hardware bit-level instructions: pop_count, count_leading_zeros, byte_swap, bit_reverse, and next_power_of_two."))
    out.append(_sym("std.builtin", SYM_MODULE, "std", "module std.builtin", "Automatically imported core primitives: print, len, range, Int, Float64, String, Bool, SIMD, DType, Tuple, and Error."))
    out.append(_sym("std.atomic", SYM_MODULE, "std", "module std.atomic", "Lock-free atomic primitives (Atomic, Consistency) for safe multi-threaded shared state updates without mutexes."))
    out.append(_sym("std.base64", SYM_MODULE, "std", "module std.base64", "RFC 4648 Base64 encoding and decoding (b64encode, b64decode) for safe text transport of binary payloads."))
    out.append(_sym("std.complex", SYM_MODULE, "std", "module std.complex", "SIMD-accelerated complex numbers (ComplexSIMD, ComplexFloat32, ComplexFloat64) for DSP and scientific computing."))
    out.append(_sym("std.compile", SYM_MODULE, "std", "module std.compile", "Compile-time code generation and target inspection utilities."))
    out.append(_sym("std.format", SYM_MODULE, "std", "module std.format", "Zero-allocation formatting traits (Writable, Writer) used by print() and String formatting."))
    out.append(_sym("std.hash", SYM_MODULE, "std", "module std.hash", "Fast hashing traits and functions (hash, Hasher, Hashable) powering Dict and Set keys."))
    out.append(_sym("std.iter", SYM_MODULE, "std", "module std.iter", "Iterator protocols and lazy adapters (Iterator, Iterable, enumerate, zip) for composable for-loops."))
    out.append(_sym("std.itertools", SYM_MODULE, "std", "module std.itertools", "Combinatoric and infinite iterator generators (product, repeat, count) without allocating intermediate lists."))
    out.append(_sym("std.logger", SYM_MODULE, "std", "module std.logger", "Structured diagnostic logging (Logger, Level) with configurable verbosity levels."))
    out.append(_sym("std.net", SYM_MODULE, "std", "module std.net", "Networking primitives and address helpers."))
    out.append(_sym("std.origin", SYM_MODULE, "std", "module std.origin", "Compile-time lifetime and origin tracking types used for safe non-owning references."))
    out.append(_sym("std.reflection", SYM_MODULE, "std", "module std.reflection", "Compile-time struct field and type introspection utilities."))
    out.append(_sym("std.runtime", SYM_MODULE, "std", "module std.runtime", "Async task scheduling and thread-pool runtime primitives."))
    out.append(_sym("std.subprocess", SYM_MODULE, "std", "module std.subprocess", "Spawn external child processes and capture their stdout output (run)."))
    out.append(_sym("std.tempfile", SYM_MODULE, "std", "module std.tempfile", "Create temporary files and query the OS temporary directory safely."))
    out.append(_sym("std.traits", SYM_MODULE, "std", "module std.traits", "Core value-semantics traits: Copyable, Movable, ImplicitlyCopyable, Comparable, Equatable, Stringable, Sized."))
    out.append(_sym("std.utils", SYM_MODULE, "std", "module std.utils", "Utility containers: fixed-size StaticTuple, tagged union Variant, compile-time IndexList, and StringRef."))
    return out^


def _norm_std_mod(mod: String) -> String:
    if starts_with(mod, "std."):
        return substr(mod, 4, mod.byte_length())
    return mod


def stdlib_module_symbols(mod_in: String) -> List[Symbol]:
    """Exported structs, functions, and constants for a Mojo stdlib module."""
    var m = _norm_std_mod(mod_in)
    var full = "std." + m if mod_in != "std" else "std"
    var out = List[Symbol]()
    if mod_in == "std":
        var mods = stdlib_modules()
        for i in range(len(mods)):
            if starts_with(mods[i].name, "std."):
                var sub = substr(mods[i].name, 4, mods[i].name.byte_length())
                out.append(_sym(sub, SYM_MODULE, "std", mods[i].signature, mods[i].doc))
        return out^
    if m == "collections":
        out.append(_sym("List", SYM_STRUCT, full, "struct List[T]", "Dynamically-sized contiguous array."))
        out.append(_sym("Dict", SYM_STRUCT, full, "struct Dict[K: KeyElement, V]", "Hash table mapping keys to values."))
        out.append(_sym("Set", SYM_STRUCT, full, "struct Set[T: KeyElement]", "Unordered collection of unique elements."))
        out.append(_sym("Deque", SYM_STRUCT, full, "struct Deque[T]", "Double-ended queue with O(1) push/pop at both ends."))
        out.append(_sym("Optional", SYM_STRUCT, full, "struct Optional[T]", "Value that may or may not be present."))
        out.append(_sym("InlineArray", SYM_STRUCT, full, "struct InlineArray[T, size: Int]", "Fixed-size stack-allocated array."))
        out.append(_sym("BitSet", SYM_STRUCT, full, "struct BitSet[size: Int]", "Compact fixed-size set of bits."))
        out.append(_sym("Counter", SYM_STRUCT, full, "struct Counter[V: KeyElement]", "Dict subclass for counting hashable elements."))
        out.append(_sym("StringSlice", SYM_STRUCT, full, "struct StringSlice[origin]", "Non-owning UTF-8 string view."))
        out.append(_sym("LinkedList", SYM_STRUCT, full, "struct LinkedList[T]", "Doubly-linked list."))
    elif m == "math":
        out.append(_sym("sqrt", SYM_FUNC, full, "fn sqrt(x: SIMD[dtype, w]) -> SIMD[dtype, w]", "Return the square root of x."))
        out.append(_sym("sin", SYM_FUNC, full, "fn sin(x: SIMD[dtype, w]) -> SIMD[dtype, w]", "Return the sine of x (radians)."))
        out.append(_sym("cos", SYM_FUNC, full, "fn cos(x: SIMD[dtype, w]) -> SIMD[dtype, w]", "Return the cosine of x (radians)."))
        out.append(_sym("tan", SYM_FUNC, full, "fn tan(x: SIMD[dtype, w]) -> SIMD[dtype, w]", "Return the tangent of x (radians)."))
        out.append(_sym("asin", SYM_FUNC, full, "fn asin(x) -> Float", "Return the arc sine of x."))
        out.append(_sym("acos", SYM_FUNC, full, "fn acos(x) -> Float", "Return the arc cosine of x."))
        out.append(_sym("atan", SYM_FUNC, full, "fn atan(x) -> Float", "Return the arc tangent of x."))
        out.append(_sym("atan2", SYM_FUNC, full, "fn atan2(y, x) -> Float", "Return the two-argument arc tangent."))
        out.append(_sym("exp", SYM_FUNC, full, "fn exp(x) -> Float", "Return e raised to the power x."))
        out.append(_sym("exp2", SYM_FUNC, full, "fn exp2(x) -> Float", "Return 2 raised to the power x."))
        out.append(_sym("log", SYM_FUNC, full, "fn log(x) -> Float", "Return natural logarithm of x."))
        out.append(_sym("log2", SYM_FUNC, full, "fn log2(x) -> Float", "Return base-2 logarithm of x."))
        out.append(_sym("log10", SYM_FUNC, full, "fn log10(x) -> Float", "Return base-10 logarithm of x."))
        out.append(_sym("pow", SYM_FUNC, full, "fn pow(base, exp) -> Float", "Return base raised to exp."))
        out.append(_sym("floor", SYM_FUNC, full, "fn floor(x) -> Float", "Largest integer value <= x."))
        out.append(_sym("ceil", SYM_FUNC, full, "fn ceil(x) -> Float", "Smallest integer value >= x."))
        out.append(_sym("round", SYM_FUNC, full, "fn round(x) -> Float", "Round x to nearest integer."))
        out.append(_sym("trunc", SYM_FUNC, full, "fn trunc(x) -> Float", "Truncate fractional part of x."))
        out.append(_sym("clamp", SYM_FUNC, full, "fn clamp(val, lower, upper)", "Clamp val into [lower, upper]."))
        out.append(_sym("fma", SYM_FUNC, full, "fn fma(a, b, c)", "Fused multiply-add (a * b + c)."))
        out.append(_sym("isclose", SYM_FUNC, full, "fn isclose(a, b, *, rtol=1e-5, atol=1e-8) -> Bool", "Check approximate floating-point equality."))
        out.append(_sym("isnan", SYM_FUNC, full, "fn isnan(x) -> Bool", "Check if x is NaN."))
        out.append(_sym("isinf", SYM_FUNC, full, "fn isinf(x) -> Bool", "Check if x is infinite."))
        out.append(_sym("pi", SYM_ALIAS, full, "comptime pi: Float64 = 3.141592653589793", "Mathematical constant pi."))
        out.append(_sym("e", SYM_ALIAS, full, "comptime e: Float64 = 2.718281828459045", "Euler's number e."))
        out.append(_sym("tau", SYM_ALIAS, full, "comptime tau: Float64 = 6.283185307179586", "Circle constant 2*pi."))
    elif m == "memory":
        out.append(_sym("UnsafePointer", SYM_STRUCT, full, "struct UnsafePointer[T]", "Raw typed memory pointer."))
        out.append(_sym("Span", SYM_STRUCT, full, "struct Span[T, origin]", "Non-owning view of contiguous memory."))
        out.append(_sym("ArcPointer", SYM_STRUCT, full, "struct ArcPointer[T]", "Atomically reference-counted smart pointer."))
        out.append(_sym("OwnedPointer", SYM_STRUCT, full, "struct OwnedPointer[T]", "Single-ownership heap smart pointer."))
        out.append(_sym("alloc", SYM_FUNC, full, "fn alloc[T](count: Int) -> UnsafePointer[T]", "Allocate count uninitialized elements on heap."))
        out.append(_sym("memcpy", SYM_FUNC, full, "fn memcpy(*, dest, src, count: Int)", "Copy count elements from src to dest."))
        out.append(_sym("memset", SYM_FUNC, full, "fn memset(ptr, value: Byte, count: Int)", "Fill count bytes with value."))
        out.append(_sym("memset_zero", SYM_FUNC, full, "fn memset_zero(ptr, count: Int)", "Zero count elements in memory."))
        out.append(_sym("memcmp", SYM_FUNC, full, "fn memcmp(s1, s2, count: Int) -> Int", "Compare count elements in memory."))
        out.append(_sym("bitcast", SYM_FUNC, full, "fn bitcast[dtype](val)", "Reinterpret bits as another type."))
        out.append(_sym("stack_allocation", SYM_FUNC, full, "fn stack_allocation[count: Int, T]() -> UnsafePointer[T]", "Allocate array on the stack."))
    elif m == "sys":
        out.append(_sym("argv", SYM_FUNC, full, "fn argv() -> VariadicList[StaticString]", "Return command-line arguments."))
        out.append(_sym("exit", SYM_FUNC, full, "fn exit(code: Int = 0)", "Terminate process with exit code."))
        out.append(_sym("size_of", SYM_FUNC, full, "fn size_of[T]() -> Int", "Return size of type T in bytes."))
        out.append(_sym("align_of", SYM_FUNC, full, "fn align_of[T]() -> Int", "Return alignment of type T in bytes."))
        out.append(_sym("bit_width_of", SYM_FUNC, full, "fn bit_width_of[T]() -> Int", "Return width of type T in bits."))
        out.append(_sym("simd_width_of", SYM_FUNC, full, "fn simd_width_of[dtype]() -> Int", "Native SIMD register lane count for dtype."))
        out.append(_sym("num_logical_cores", SYM_FUNC, full, "fn num_logical_cores() -> Int", "Number of logical CPU cores."))
        out.append(_sym("num_physical_cores", SYM_FUNC, full, "fn num_physical_cores() -> Int", "Number of physical CPU cores."))
        out.append(_sym("CompilationTarget", SYM_STRUCT, full, "struct CompilationTarget", "Compile-time target OS/architecture queries."))
    elif m == "os":
        out.append(_sym("listdir", SYM_FUNC, full, "def listdir(path: String = '.') -> List[String]", "Reads directory entries at path (excluding '.' and '..') and returns their names as a List[String]. Use to scan project or data folders."))
        out.append(_sym("mkdir", SYM_FUNC, full, "def mkdir(path: String)", "Creates a single directory at path; raises Error if parent does not exist or directory already exists."))
        out.append(_sym("makedirs", SYM_FUNC, full, "def makedirs(path: String, exist_ok: Bool = False)", "Creates path and all missing parent directories recursively. Set exist_ok=True to skip error when already present."))
        out.append(_sym("remove", SYM_FUNC, full, "def remove(path: String)", "Deletes a file on disk at path (raises Error if path is a directory or missing)."))
        out.append(_sym("unlink", SYM_FUNC, full, "def unlink(path: String)", "POSIX alias for remove(): unlinks and deletes the file at path."))
        out.append(_sym("rmdir", SYM_FUNC, full, "def rmdir(path: String)", "Deletes an empty directory at path; raises Error if directory still contains files."))
        out.append(_sym("removedirs", SYM_FUNC, full, "def removedirs(path: String)", "Removes empty leaf and parent directories recursively until a non-empty folder is reached."))
        out.append(_sym("rename", SYM_FUNC, full, "def rename(src: String, dst: String)", "Atomically renames or moves a file/directory from src to dst on the same filesystem."))
        out.append(_sym("symlink", SYM_FUNC, full, "def symlink(src: String, dst: String)", "Creates a symbolic link at dst pointing to target path src."))
        out.append(_sym("getenv", SYM_FUNC, full, "fn getenv(name: String, default: String = '') -> String", "Reads OS environment variable `name` (e.g. PATH, HOME); returns `default` if unset. Used for config & secrets."))
        out.append(_sym("setenv", SYM_FUNC, full, "fn setenv(name: String, value: String, overwrite: Bool = True)", "Sets process environment variable `name` to `value` for the current process and child subprocesses."))
        out.append(_sym("unsetenv", SYM_FUNC, full, "fn unsetenv(name: String)", "Removes environment variable `name` from the current process environment."))
        out.append(_sym("getcwd", SYM_FUNC, full, "def getcwd() -> String", "Returns the absolute path of the process's current working directory."))
        out.append(_sym("chdir", SYM_FUNC, full, "def chdir(path: String)", "Changes the current working directory of the running process to `path`."))
        out.append(_sym("isatty", SYM_FUNC, full, "fn isatty(fd: Int) -> Bool", "Checks if OS file descriptor `fd` (0=stdin, 1=stdout) is attached to an interactive terminal (useful to disable ANSI colors in pipes)."))
        out.append(_sym("abort", SYM_FUNC, full, "fn abort(msg: String = '')", "Immediately terminates the program with an optional diagnostic message on unrecoverable invariants."))
        out.append(_sym("path", SYM_MODULE, full, "module std.os.path", "Submodule with OS path checks and manipulation: exists(), isdir(), isfile(), join(), dirname(), basename()."))
        out.append(_sym("sep", SYM_ALIAS, full, "comptime sep: String", "Compile-time native directory separator ('\\\\' on Windows, '/' on Linux/macOS)."))
        out.append(_sym("linesep", SYM_ALIAS, full, "comptime linesep: String", "Compile-time native line ending ('\\r\\n' on Windows, '\\n' on POSIX)."))
    elif m == "os.path":
        out.append(_sym("exists", SYM_FUNC, full, "fn exists(path: String) -> Bool", "Check whether path exists."))
        out.append(_sym("isdir", SYM_FUNC, full, "fn isdir(path: String) -> Bool", "Check whether path is a directory."))
        out.append(_sym("isfile", SYM_FUNC, full, "fn isfile(path: String) -> Bool", "Check whether path is a regular file."))
        out.append(_sym("join", SYM_FUNC, full, "fn join(a: String, b: String) -> String", "Join path components."))
        out.append(_sym("dirname", SYM_FUNC, full, "fn dirname(path: String) -> String", "Return parent directory path."))
        out.append(_sym("basename", SYM_FUNC, full, "fn basename(path: String) -> String", "Return final path component."))
    elif m == "time":
        out.append(_sym("perf_counter", SYM_FUNC, full, "fn perf_counter() -> Float64", "High-resolution performance timer in seconds."))
        out.append(_sym("perf_counter_ns", SYM_FUNC, full, "fn perf_counter_ns() -> UInt", "High-resolution performance timer in nanoseconds."))
        out.append(_sym("monotonic", SYM_FUNC, full, "fn monotonic() -> UInt", "Monotonic clock in nanoseconds."))
        out.append(_sym("sleep", SYM_FUNC, full, "fn sleep(sec: Float64)", "Sleep current thread for sec seconds."))
    elif m == "pathlib":
        out.append(_sym("Path", SYM_STRUCT, full, "struct Path", "Filesystem path object with read/write/exists methods."))
        out.append(_sym("cwd", SYM_FUNC, full, "def cwd() -> Path", "Return current working directory as Path."))
    elif m == "python":
        out.append(_sym("Python", SYM_STRUCT, full, "struct Python", "Entry point for importing and calling Python modules."))
        out.append(_sym("PythonObject", SYM_STRUCT, full, "struct PythonObject", "Dynamic reference to a CPython object."))
    elif m == "ffi":
        out.append(_sym("external_call", SYM_FUNC, full, "fn external_call[callee: String, ReturnType](*args) -> ReturnType", "Call an external C ABI function."))
        out.append(_sym("DLHandle", SYM_STRUCT, full, "struct DLHandle", "Handle to a dynamically loaded shared library."))
        out.append(_sym("c_int", SYM_ALIAS, full, "comptime c_int = Int32", "C int type."))
        out.append(_sym("c_uint", SYM_ALIAS, full, "comptime c_uint = UInt32", "C unsigned int type."))
        out.append(_sym("c_long", SYM_ALIAS, full, "comptime c_long = Int32", "C long type."))
        out.append(_sym("c_char", SYM_ALIAS, full, "comptime c_char = Int8", "C char type."))
        out.append(_sym("c_size_t", SYM_ALIAS, full, "comptime c_size_t = UInt", "C size_t type."))
    elif m == "io":
        out.append(_sym("open", SYM_FUNC, full, "def open(path: String, mode: String = 'r') -> FileHandle", "Open a file and return a FileHandle."))
        out.append(_sym("FileHandle", SYM_STRUCT, full, "struct FileHandle", "Open file handle supporting read/write/close."))
        out.append(_sym("FileDescriptor", SYM_STRUCT, full, "struct FileDescriptor", "Low-level OS file descriptor."))
        out.append(_sym("input", SYM_FUNC, full, "def input(prompt: String = '') -> String", "Read a line from standard input."))
    elif m == "algorithm":
        out.append(_sym("vectorize", SYM_FUNC, full, "fn vectorize[func, simd_width](size: Int)", "Execute a loop vectorized across SIMD lanes."))
        out.append(_sym("parallelize", SYM_FUNC, full, "fn parallelize[func](num_work_items: Int)", "Execute work items in parallel across threads."))
        out.append(_sym("sync_parallelize", SYM_FUNC, full, "fn sync_parallelize[func](num_work_items: Int)", "Run parallel tasks and wait for completion."))
        out.append(_sym("sort", SYM_FUNC, full, "fn sort(mut span: Span[T])", "Sort a mutable span in-place."))
        out.append(_sym("map", SYM_FUNC, full, "fn map[func](size: Int)", "Apply func across indices 0..size."))
    elif m == "benchmark":
        out.append(_sym("run", SYM_FUNC, full, "def run[func]() -> Report", "Run a microbenchmark and return timing Report."))
        out.append(_sym("keep", SYM_FUNC, full, "fn keep(val)", "Prevent compiler dead-code elimination of val."))
        out.append(_sym("Report", SYM_STRUCT, full, "struct Report", "Benchmark timing statistics report."))
        out.append(_sym("Bench", SYM_STRUCT, full, "struct Bench", "Multi-benchmark suite runner."))
        out.append(_sym("BenchConfig", SYM_STRUCT, full, "struct BenchConfig", "Configuration for benchmark iterations and warmup."))
    elif m == "testing":
        out.append(_sym("assert_equal", SYM_FUNC, full, "def assert_equal(lhs, rhs, msg: String = '')", "Assert that lhs == rhs."))
        out.append(_sym("assert_not_equal", SYM_FUNC, full, "def assert_not_equal(lhs, rhs, msg: String = '')", "Assert that lhs != rhs."))
        out.append(_sym("assert_true", SYM_FUNC, full, "def assert_true(val: Bool, msg: String = '')", "Assert that val is True."))
        out.append(_sym("assert_false", SYM_FUNC, full, "def assert_false(val: Bool, msg: String = '')", "Assert that val is False."))
        out.append(_sym("assert_almost_equal", SYM_FUNC, full, "def assert_almost_equal(lhs, rhs, *, atol=1e-8, rtol=1e-5)", "Assert floating-point values are close."))
        out.append(_sym("assert_raises", SYM_FUNC, full, "struct assert_raises", "Context manager asserting an Error is raised."))
    elif m == "random":
        out.append(_sym("seed", SYM_FUNC, full, "fn seed(value: Int = 0)", "Seed the random number generator."))
        out.append(_sym("random_float64", SYM_FUNC, full, "fn random_float64(min: Float64 = 0.0, max: Float64 = 1.0) -> Float64", "Generate uniform random Float64."))
        out.append(_sym("random_si64", SYM_FUNC, full, "fn random_si64(min: Int64, max: Int64) -> Int64", "Generate uniform random signed 64-bit int."))
        out.append(_sym("random_ui64", SYM_FUNC, full, "fn random_ui64(min: UInt64, max: UInt64) -> UInt64", "Generate uniform random unsigned 64-bit int."))
        out.append(_sym("rand", SYM_FUNC, full, "fn rand(ptr, size: Int)", "Fill buffer with uniform random values."))
        out.append(_sym("randn", SYM_FUNC, full, "fn randn(ptr, size: Int)", "Fill buffer with normal-distributed random values."))
    elif m == "bit":
        out.append(_sym("pop_count", SYM_FUNC, full, "fn pop_count(val) -> Int", "Count set (1) bits."))
        out.append(_sym("count_leading_zeros", SYM_FUNC, full, "fn count_leading_zeros(val) -> Int", "Count leading zero bits."))
        out.append(_sym("count_trailing_zeros", SYM_FUNC, full, "fn count_trailing_zeros(val) -> Int", "Count trailing zero bits."))
        out.append(_sym("bit_reverse", SYM_FUNC, full, "fn bit_reverse(val)", "Reverse bit order."))
        out.append(_sym("byte_swap", SYM_FUNC, full, "fn byte_swap(val)", "Swap byte endianness."))
        out.append(_sym("next_power_of_two", SYM_FUNC, full, "fn next_power_of_two(val: Int) -> Int", "Smallest power of two >= val."))
    elif m == "subprocess":
        out.append(_sym("run", SYM_FUNC, full, "def run(cmd: String) -> String", "Run a shell command and return stdout."))
    elif m == "base64":
        out.append(_sym("b64encode", SYM_FUNC, full, "fn b64encode(data: String) -> String", "Encode data as Base64."))
        out.append(_sym("b64decode", SYM_FUNC, full, "def b64decode(data: String) -> String", "Decode Base64 string."))
    elif m == "complex":
        out.append(_sym("ComplexSIMD", SYM_STRUCT, full, "struct ComplexSIMD[dtype, size]", "SIMD vector of complex numbers."))
        out.append(_sym("ComplexFloat32", SYM_ALIAS, full, "comptime ComplexFloat32 = ComplexSIMD[DType.float32, 1]", "Single-precision complex number."))
        out.append(_sym("ComplexFloat64", SYM_ALIAS, full, "comptime ComplexFloat64 = ComplexSIMD[DType.float64, 1]", "Double-precision complex number."))
    elif m == "atomic":
        out.append(_sym("Atomic", SYM_STRUCT, full, "struct Atomic[dtype]", "Lock-free atomic scalar."))
        out.append(_sym("Consistency", SYM_STRUCT, full, "struct Consistency", "Atomic memory ordering enum."))
    elif m == "hash":
        out.append(_sym("hash", SYM_FUNC, full, "fn hash(value) -> UInt", "Compute hash of a Hashable value."))
        out.append(_sym("Hashable", SYM_STRUCT, full, "trait Hashable", "Trait for hashable types."))
        out.append(_sym("Hasher", SYM_STRUCT, full, "trait Hasher", "Incremental hash state trait."))
    elif m == "iter":
        out.append(_sym("Iterator", SYM_STRUCT, full, "trait Iterator", "Trait for stateful iterators."))
        out.append(_sym("Iterable", SYM_STRUCT, full, "trait Iterable", "Trait for iterable containers."))
        out.append(_sym("enumerate", SYM_FUNC, full, "fn enumerate(iterable)", "Yield (index, element) pairs."))
        out.append(_sym("zip", SYM_FUNC, full, "fn zip(a, b)", "Iterate two iterables in lockstep."))
    elif m == "itertools":
        out.append(_sym("product", SYM_FUNC, full, "fn product(a, b)", "Cartesian product of iterables."))
        out.append(_sym("repeat", SYM_FUNC, full, "fn repeat(elem, times: Int)", "Repeat element a given number of times."))
        out.append(_sym("count", SYM_FUNC, full, "fn count(start: Int = 0, step: Int = 1)", "Infinite arithmetic sequence."))
    elif m == "logger":
        out.append(_sym("Logger", SYM_STRUCT, full, "struct Logger", "Structured console logger."))
        out.append(_sym("Level", SYM_STRUCT, full, "struct Level", "Log severity level (DEBUG, INFO, WARNING, ERROR)."))
    elif m == "format":
        out.append(_sym("Writable", SYM_STRUCT, full, "trait Writable", "Trait for types that write into a Writer."))
        out.append(_sym("Writer", SYM_STRUCT, full, "trait Writer", "Sink interface for formatted output."))
    elif m == "tempfile":
        out.append(_sym("gettempdir", SYM_FUNC, full, "def gettempdir() -> Optional[String]", "Return system temporary directory."))
        out.append(_sym("NamedTemporaryFile", SYM_STRUCT, full, "struct NamedTemporaryFile", "Temporary file with a visible filesystem name."))
    elif m == "traits":
        out.append(_sym("Copyable", SYM_STRUCT, full, "trait Copyable", "Type can be explicitly copied."))
        out.append(_sym("Movable", SYM_STRUCT, full, "trait Movable", "Type can be moved between locations."))
        out.append(_sym("ImplicitlyCopyable", SYM_STRUCT, full, "trait ImplicitlyCopyable", "Type copies implicitly on value use."))
        out.append(_sym("Comparable", SYM_STRUCT, full, "trait Comparable", "Supports <, <=, >, >=, ==, !=."))
        out.append(_sym("Equatable", SYM_STRUCT, full, "trait Equatable", "Supports == and !=."))
        out.append(_sym("Stringable", SYM_STRUCT, full, "trait Stringable", "Convertible to String."))
        out.append(_sym("Representable", SYM_STRUCT, full, "trait Representable", "Supports repr()."))
        out.append(_sym("Sized", SYM_STRUCT, full, "trait Sized", "Supports len()."))
        out.append(_sym("Boolable", SYM_STRUCT, full, "trait Boolable", "Convertible to Bool."))
    elif m == "utils":
        out.append(_sym("StaticTuple", SYM_STRUCT, full, "struct StaticTuple[T, size: Int]", "Fixed-size homogeneous tuple."))
        out.append(_sym("Variant", SYM_STRUCT, full, "struct Variant[*Ts]", "Type-safe tagged union."))
        out.append(_sym("IndexList", SYM_STRUCT, full, "struct IndexList[size: Int]", "Compile-time sized tuple of indices."))
        out.append(_sym("StringRef", SYM_STRUCT, full, "struct StringRef", "Reference to a string buffer."))
    elif m == "builtin":
        out.append(_sym("print", SYM_FUNC, full, "def print(*values, sep=' ', end='\\n')", "Write values to stdout."))
        out.append(_sym("len", SYM_FUNC, full, "fn len(value) -> Int", "Return number of items in value."))
        out.append(_sym("range", SYM_FUNC, full, "fn range(start: Int, stop: Int, step: Int = 1)", "Generate a sequence of integers."))
        out.append(_sym("min", SYM_FUNC, full, "fn min(a, b)", "Return the smaller value."))
        out.append(_sym("max", SYM_FUNC, full, "fn max(a, b)", "Return the larger value."))
        out.append(_sym("abs", SYM_FUNC, full, "fn abs(x)", "Return absolute value of x."))
        out.append(_sym("Int", SYM_STRUCT, full, "struct Int", "Signed pointer-sized integer."))
        out.append(_sym("UInt", SYM_STRUCT, full, "struct UInt", "Unsigned pointer-sized integer."))
        out.append(_sym("Float32", SYM_STRUCT, full, "struct Float32", "32-bit IEEE 754 floating-point."))
        out.append(_sym("Float64", SYM_STRUCT, full, "struct Float64", "64-bit IEEE 754 floating-point."))
        out.append(_sym("Bool", SYM_STRUCT, full, "struct Bool", "Boolean True or False."))
        out.append(_sym("String", SYM_STRUCT, full, "struct String", "Owned UTF-8 string."))
        out.append(_sym("SIMD", SYM_STRUCT, full, "struct SIMD[dtype: DType, size: Int]", "Hardware SIMD vector type."))
        out.append(_sym("DType", SYM_STRUCT, full, "struct DType", "Element data type descriptor."))
        out.append(_sym("Tuple", SYM_STRUCT, full, "struct Tuple[*Ts]", "Fixed-size heterogeneous tuple."))
        out.append(_sym("Error", SYM_STRUCT, full, "struct Error", "Standard raised error value."))
    return out^


def type_member_symbols(type_name: String) -> List[Symbol]:
    """Built-in methods for Mojo standard types (used on dot completion `x.`)."""
    var base = type_name
    var br = str_find(base, "[")
    if br > 0:
        base = substr(base, 0, br)
    var out = List[Symbol]()
    if base == "String" or base == "StringSlice":
        out.append(_sym("byte_length", SYM_FUNC, base, "fn byte_length(self) -> Int", "Return length in UTF-8 bytes."))
        out.append(_sym("split", SYM_FUNC, base, "fn split(self, sep: String = ' ') -> List[String]", "Split string on delimiter."))
        out.append(_sym("strip", SYM_FUNC, base, "fn strip(self) -> String", "Remove leading and trailing whitespace."))
        out.append(_sym("lstrip", SYM_FUNC, base, "fn lstrip(self) -> String", "Remove leading whitespace."))
        out.append(_sym("rstrip", SYM_FUNC, base, "fn rstrip(self) -> String", "Remove trailing whitespace."))
        out.append(_sym("lower", SYM_FUNC, base, "fn lower(self) -> String", "Return lowercase copy."))
        out.append(_sym("upper", SYM_FUNC, base, "fn upper(self) -> String", "Return uppercase copy."))
        out.append(_sym("startswith", SYM_FUNC, base, "fn startswith(self, prefix: String) -> Bool", "Check if string starts with prefix."))
        out.append(_sym("endswith", SYM_FUNC, base, "fn endswith(self, suffix: String) -> Bool", "Check if string ends with suffix."))
        out.append(_sym("find", SYM_FUNC, base, "fn find(self, sub: String, start: Int = 0) -> Int", "Return lowest index of sub, or -1."))
        out.append(_sym("rfind", SYM_FUNC, base, "fn rfind(self, sub: String) -> Int", "Return highest index of sub, or -1."))
        out.append(_sym("replace", SYM_FUNC, base, "fn replace(self, old: String, new: String) -> String", "Replace occurrences of old with new."))
        out.append(_sym("count", SYM_FUNC, base, "fn count(self, sub: String) -> Int", "Count non-overlapping occurrences of sub."))
        out.append(_sym("join", SYM_FUNC, base, "fn join(self, items: List[String]) -> String", "Join items separated by self."))
        out.append(_sym("as_bytes", SYM_FUNC, base, "fn as_bytes(self) -> Span[Byte]", "View underlying UTF-8 bytes."))
        out.append(_sym("unsafe_ptr", SYM_FUNC, base, "fn unsafe_ptr(self) -> UnsafePointer[Byte]", "Pointer to underlying byte buffer."))
        out.append(_sym("copy", SYM_FUNC, base, "fn copy(self) -> String", "Return a deep copy of the string."))
        out.append(_sym("isdigit", SYM_FUNC, base, "fn isdigit(self) -> Bool", "True if all characters are digits."))
        out.append(_sym("isspace", SYM_FUNC, base, "fn isspace(self) -> Bool", "True if all characters are whitespace."))
    elif base == "List":
        out.append(_sym("append", SYM_FUNC, base, "fn append(mut self, var value: T)", "Append an element to the end."))
        out.append(_sym("pop", SYM_FUNC, base, "fn pop(mut self, i: Int = -1) -> T", "Remove and return item at index i."))
        out.append(_sym("clear", SYM_FUNC, base, "fn clear(mut self)", "Remove all elements."))
        out.append(_sym("copy", SYM_FUNC, base, "fn copy(self) -> List[T]", "Return a shallow copy of the list."))
        out.append(_sym("extend", SYM_FUNC, base, "fn extend(mut self, other: List[T])", "Append elements from another list."))
        out.append(_sym("insert", SYM_FUNC, base, "fn insert(mut self, i: Int, var value: T)", "Insert element before index i."))
        out.append(_sym("reverse", SYM_FUNC, base, "fn reverse(mut self)", "Reverse elements in place."))
        out.append(_sym("resize", SYM_FUNC, base, "fn resize(mut self, new_size: Int, value: T)", "Resize list to new_size."))
        out.append(_sym("reserve", SYM_FUNC, base, "fn reserve(mut self, new_cap: Int)", "Pre-allocate capacity."))
        out.append(_sym("index", SYM_FUNC, base, "def index(self, value: T) -> Int", "Return first index of value."))
        out.append(_sym("count", SYM_FUNC, base, "fn count(self, value: T) -> Int", "Count occurrences of value."))
        out.append(_sym("unsafe_ptr", SYM_FUNC, base, "fn unsafe_ptr(self) -> UnsafePointer[T]", "Pointer to underlying contiguous array."))
    elif base == "Dict":
        out.append(_sym("get", SYM_FUNC, base, "fn get(self, key: K, default: V) -> V", "Return value for key or default."))
        out.append(_sym("pop", SYM_FUNC, base, "def pop(mut self, key: K) -> V", "Remove key and return its value."))
        out.append(_sym("keys", SYM_FUNC, base, "fn keys(self)", "Iterate over dictionary keys."))
        out.append(_sym("values", SYM_FUNC, base, "fn values(self)", "Iterate over dictionary values."))
        out.append(_sym("items", SYM_FUNC, base, "fn items(self)", "Iterate over (key, value) pairs."))
        out.append(_sym("clear", SYM_FUNC, base, "fn clear(mut self)", "Remove all entries."))
        out.append(_sym("copy", SYM_FUNC, base, "fn copy(self) -> Dict[K, V]", "Return a copy of the dictionary."))
        out.append(_sym("update", SYM_FUNC, base, "fn update(mut self, other: Dict[K, V])", "Merge entries from other."))
    elif base == "Set":
        out.append(_sym("add", SYM_FUNC, base, "fn add(mut self, elem: T)", "Add element to set."))
        out.append(_sym("remove", SYM_FUNC, base, "def remove(mut self, elem: T)", "Remove element (raises if missing)."))
        out.append(_sym("discard", SYM_FUNC, base, "fn discard(mut self, elem: T)", "Remove element if present."))
        out.append(_sym("pop", SYM_FUNC, base, "def pop(mut self) -> T", "Remove and return an arbitrary element."))
        out.append(_sym("clear", SYM_FUNC, base, "fn clear(mut self)", "Remove all elements."))
        out.append(_sym("union", SYM_FUNC, base, "fn union(self, other: Set[T]) -> Set[T]", "Return union of sets."))
        out.append(_sym("intersection", SYM_FUNC, base, "fn intersection(self, other: Set[T]) -> Set[T]", "Return intersection of sets."))
        out.append(_sym("difference", SYM_FUNC, base, "fn difference(self, other: Set[T]) -> Set[T]", "Return difference of sets."))
    elif base == "Optional":
        out.append(_sym("value", SYM_FUNC, base, "fn value(self) -> T", "Return contained value (aborts if None)."))
        out.append(_sym("or_else", SYM_FUNC, base, "fn or_else(self, default: T) -> T", "Return contained value or default."))
        out.append(_sym("take", SYM_FUNC, base, "fn take(mut self) -> T", "Move value out and leave None."))
        out.append(_sym("unsafe_value", SYM_FUNC, base, "fn unsafe_value(self) -> T", "Unchecked access to contained value."))
    elif base == "Path":
        out.append(_sym("exists", SYM_FUNC, base, "fn exists(self) -> Bool", "Return True if path exists."))
        out.append(_sym("is_dir", SYM_FUNC, base, "fn is_dir(self) -> Bool", "Return True if path is a directory."))
        out.append(_sym("is_file", SYM_FUNC, base, "fn is_file(self) -> Bool", "Return True if path is a file."))
        out.append(_sym("read_text", SYM_FUNC, base, "def read_text(self) -> String", "Read entire file as UTF-8 text."))
        out.append(_sym("read_bytes", SYM_FUNC, base, "def read_bytes(self) -> List[Byte]", "Read entire file as bytes."))
        out.append(_sym("write_text", SYM_FUNC, base, "def write_text(self, data: String)", "Write UTF-8 text to file."))
        out.append(_sym("listdir", SYM_FUNC, base, "def listdir(self) -> List[Path]", "List directory contents."))
        out.append(_sym("name", SYM_FUNC, base, "fn name(self) -> String", "Final path component."))
        out.append(_sym("suffix", SYM_FUNC, base, "fn suffix(self) -> String", "File extension including dot."))
    elif base == "Python":
        out.append(_sym("import_module", SYM_FUNC, base, "def import_module(name: String) -> PythonObject", "Import a Python module by name."))
        out.append(_sym("evaluate", SYM_FUNC, base, "def evaluate(expr: String) -> PythonObject", "Evaluate a Python expression."))
        out.append(_sym("add_to_path", SYM_FUNC, base, "def add_to_path(dir: String)", "Add directory to Python sys.path."))
        out.append(_sym("dict", SYM_FUNC, base, "def dict() -> PythonObject", "Create an empty Python dict."))
        out.append(_sym("list", SYM_FUNC, base, "def list() -> PythonObject", "Create an empty Python list."))
        out.append(_sym("none", SYM_FUNC, base, "fn none() -> PythonObject", "Return Python None."))
    elif base == "FileHandle":
        out.append(_sym("read", SYM_FUNC, base, "def read(self, size: Int = -1) -> String", "Read text from file."))
        out.append(_sym("read_bytes", SYM_FUNC, base, "def read_bytes(self, size: Int = -1) -> List[Byte]", "Read raw bytes from file."))
        out.append(_sym("write", SYM_FUNC, base, "def write(mut self, data: String)", "Write string data to file."))
        out.append(_sym("close", SYM_FUNC, base, "def close(mut self)", "Close the file handle."))
        out.append(_sym("seek", SYM_FUNC, base, "def seek(self, offset: Int) -> Int", "Move file cursor."))
    elif base == "UnsafePointer" or base == "Span":
        out.append(_sym("unsafe_ptr", SYM_FUNC, base, "fn unsafe_ptr(self) -> UnsafePointer[T]", "Return raw pointer."))
        out.append(_sym("copy_from", SYM_FUNC, base, "fn copy_from(self, other, count: Int)", "Copy count elements."))
        out.append(_sym("fill", SYM_FUNC, base, "fn fill(mut self, value: T)", "Fill all elements with value."))
        out.append(_sym("free", SYM_FUNC, base, "fn free(self)", "Free heap allocation."))
        out.append(_sym("bitcast", SYM_FUNC, base, "fn bitcast[NewT](self) -> UnsafePointer[NewT]", "Cast pointer to another element type."))
        out.append(_sym("offset", SYM_FUNC, base, "fn offset(self, idx: Int) -> UnsafePointer[T]", "Pointer arithmetic offset."))
    elif base == "DType":
        out.append(_sym("float32", SYM_ALIAS, base, "comptime float32: DType", "32-bit IEEE float."))
        out.append(_sym("float64", SYM_ALIAS, base, "comptime float64: DType", "64-bit IEEE float."))
        out.append(_sym("float16", SYM_ALIAS, base, "comptime float16: DType", "16-bit IEEE float."))
        out.append(_sym("bfloat16", SYM_ALIAS, base, "comptime bfloat16: DType", "16-bit brain float."))
        out.append(_sym("int8", SYM_ALIAS, base, "comptime int8: DType", "Signed 8-bit integer."))
        out.append(_sym("int16", SYM_ALIAS, base, "comptime int16: DType", "Signed 16-bit integer."))
        out.append(_sym("int32", SYM_ALIAS, base, "comptime int32: DType", "Signed 32-bit integer."))
        out.append(_sym("int64", SYM_ALIAS, base, "comptime int64: DType", "Signed 64-bit integer."))
        out.append(_sym("uint8", SYM_ALIAS, base, "comptime uint8: DType", "Unsigned 8-bit integer."))
        out.append(_sym("uint32", SYM_ALIAS, base, "comptime uint32: DType", "Unsigned 32-bit integer."))
        out.append(_sym("uint64", SYM_ALIAS, base, "comptime uint64: DType", "Unsigned 64-bit integer."))
        out.append(_sym("bool", SYM_ALIAS, base, "comptime bool: DType", "Boolean lane type."))
    return out^


def _path_to_module(root: String, full_path: String) -> String:
    if full_path.byte_length() == 0:
        return ""
    var rel = full_path
    if root.byte_length() > 0:
        var r = root
        var rn = r.byte_length()
        if rn > 0 and (Int(r.unsafe_ptr()[rn - 1]) == 92 or Int(r.unsafe_ptr()[rn - 1]) == 47):
            r = substr(r, 0, rn - 1)
        if full_path.byte_length() > r.byte_length() + 1 and starts_with(full_path.lower(), r.lower()):
            rel = substr(full_path, r.byte_length() + 1, full_path.byte_length())
    if ext_lower(rel) == ".mojo":
        rel = substr(rel, 0, rel.byte_length() - 5)
    var out = String()
    for i in range(rel.byte_length()):
        var c = Int(rel.unsafe_ptr()[i])
        if c == 92 or c == 47:
            out += "."
        else:
            out += substr(rel, i, i + 1)
    if out.endswith(".__init__"):
        out = substr(out, 0, out.byte_length() - 9)
    return out


def _resolve_mod_file(root: String, cur_path: String, mod_name: String) -> String:
    var rel = String()
    var base_dir = root
    var start = 0
    if starts_with(mod_name, "."):
        base_dir = dir_name(cur_path) if cur_path.byte_length() > 0 else root
        var dots = 0
        while dots < mod_name.byte_length() and Int(mod_name.unsafe_ptr()[dots]) == 46:
            dots += 1
        for _ in range(1, dots):
            var up = dir_name(base_dir)
            if up.byte_length() > 0:
                base_dir = up
        start = dots
    for i in range(start, mod_name.byte_length()):
        var c = Int(mod_name.unsafe_ptr()[i])
        if c == 46:
            rel += "\\"
        else:
            rel += substr(mod_name, i, i + 1)
    if rel.byte_length() == 0:
        return base_dir
    var c1 = join(base_dir, rel + ".mojo")
    if host.fs_exists(c1):
        return c1
    var c2 = join(base_dir, rel)
    if host.fs_is_dir(c2):
        return c2
    if root.byte_length() > 0:
        var parent = dir_name(root)
        if parent.byte_length() > 0:
            var c3 = join(parent, rel + ".mojo")
            if host.fs_exists(c3):
                return c3
            var c4 = join(parent, rel)
            if host.fs_is_dir(c4):
                return c4
    return ""


def _symbols_in_project_module(
    root: String, cur_path: String, mod_name: String, project_syms: List[Symbol]
) -> List[Symbol]:
    var out = List[Symbol]()
    var target = _resolve_mod_file(root, cur_path, mod_name)
    if target.byte_length() == 0:
        return out^
    if host.fs_is_dir(target):
        # Package directory: list child .mojo modules + subdirs + __init__.mojo symbols
        var raw = host.fs_list(target)
        var lines = split_lines(raw)
        for k in range(len(lines)):
            var ln = trim_cr(lines[k])
            if ln.byte_length() < 3:
                continue
            var kch = Int(ln.unsafe_ptr()[0])
            var nm = substr(ln, 2, ln.byte_length())
            if nm == "__init__.mojo" or starts_with(nm, ".") or starts_with(nm, "__"):
                continue
            if kch == 68:
                out.append(_sym(nm, SYM_MODULE, mod_name, "package " + mod_name + "." + nm, "Project package."))
            elif ext_lower(nm) == ".mojo":
                var st = stem(nm)
                out.append(_sym(st, SYM_MODULE, mod_name, "module " + mod_name + "." + st, "Project Mojo module."))
        var init_p = join(target, "__init__.mojo")
        if host.fs_exists(init_p):
            var isyms = index_text(host.fs_read(init_p), init_p)
            for k in range(len(isyms)):
                if isyms[k].depth == 0:
                    out.append(isyms[k].copy())
        return out^
    # Single .mojo file: pull from project_syms or parse file directly
    for k in range(len(project_syms)):
        if project_syms[k].depth == 0 and path_eq(project_syms[k].path, target):
            out.append(project_syms[k].copy())
    if len(out) == 0 and host.fs_exists(target):
        var fsyms = index_text(host.fs_read(target), target)
        for k in range(len(fsyms)):
            if fsyms[k].depth == 0:
                out.append(fsyms[k].copy())
    return out^


def _struct_members_in_list(syms: List[Symbol], struct_name: String) -> List[Symbol]:
    var out = List[Symbol]()
    var inside = False
    var spath = ""
    for k in range(len(syms)):
        var s = syms[k].copy()
        if s.depth == 0:
            if s.kind == SYM_STRUCT and s.name == struct_name:
                inside = True
                spath = s.path
            else:
                if inside and path_eq(s.path, spath):
                    inside = False
        elif inside and path_eq(s.path, spath):
            out.append(s^)
    return out^


def _strip_comment(s: String) -> String:
    var h = str_find(s, "#")
    if h >= 0:
        return str_strip(substr(s, 0, h))
    return str_strip(s)


def _imported_module_for_alias(text: String, alias_name: String) -> String:
    """Resolve `import X [as alias]` or `from pkg import mod [as alias]`."""
    var lines = split_lines(text)
    for k in range(len(lines)):
        var t = _strip_comment(trim_cr(lines[k]))
        if starts_with(t, "import "):
            var rest = str_strip(substr(t, 7, t.byte_length()))
            var cur = 0
            while cur < rest.byte_length():
                var comma = str_find(substr(rest, cur, rest.byte_length()), ",")
                var chunk = str_strip(substr(rest, cur, cur + comma) if comma >= 0 else substr(rest, cur, rest.byte_length()))
                var as_i = str_find(chunk, " as ")
                if as_i > 0:
                    var mod = str_strip(substr(chunk, 0, as_i))
                    var al = str_strip(substr(chunk, as_i + 4, chunk.byte_length()))
                    if al == alias_name:
                        return mod
                else:
                    if chunk == alias_name:
                        return chunk
                    var dot = -1
                    for j in range(chunk.byte_length()):
                        if Int(chunk.unsafe_ptr()[j]) == 46:
                            dot = j
                    if dot >= 0 and substr(chunk, dot + 1, chunk.byte_length()) == alias_name:
                        return chunk
                if comma < 0:
                    break
                cur += comma + 1
        elif starts_with(t, "from "):
            var imp_i = str_find(t, " import ")
            if imp_i > 5:
                var pkg = str_strip(substr(t, 5, imp_i))
                var names_s = str_strip(substr(t, imp_i + 8, t.byte_length()))
                var cur = 0
                while cur < names_s.byte_length():
                    var comma = str_find(substr(names_s, cur, names_s.byte_length()), ",")
                    var chunk = str_strip(substr(names_s, cur, cur + comma) if comma >= 0 else substr(names_s, cur, names_s.byte_length()))
                    var as_i = str_find(chunk, " as ")
                    var orig = chunk
                    var al = chunk
                    if as_i > 0:
                        orig = str_strip(substr(chunk, 0, as_i))
                        al = str_strip(substr(chunk, as_i + 4, chunk.byte_length()))
                    if al == alias_name:
                        return pkg + "." + orig
                    if comma < 0:
                        break
                    cur += comma + 1
    return ""


def _module_doc_for(mod_name: String) -> String:
    var mods = stdlib_modules()
    for k in range(len(mods)):
        if mods[k].name == mod_name or _norm_std_mod(mods[k].name) == mod_name:
            return mods[k].doc
    return "Imported Mojo module."


def _collect_imported_symbols(text: String) -> List[Symbol]:
    """Collect imported modules (`import std.os` -> `std.os`, `os`, `std`) and `from ... import ...` symbols."""
    var out = List[Symbol]()
    var lines = split_lines(text)
    for k in range(len(lines)):
        var t = _strip_comment(trim_cr(lines[k]))
        if starts_with(t, "import "):
            var rest = str_strip(substr(t, 7, t.byte_length()))
            var cur = 0
            while cur < rest.byte_length():
                var comma = str_find(substr(rest, cur, rest.byte_length()), ",")
                var chunk = str_strip(substr(rest, cur, cur + comma) if comma >= 0 else substr(rest, cur, rest.byte_length()))
                var as_i = str_find(chunk, " as ")
                if as_i > 0:
                    var mod = str_strip(substr(chunk, 0, as_i))
                    var al = str_strip(substr(chunk, as_i + 4, chunk.byte_length()))
                    if al.byte_length() > 0:
                        out.append(_sym(al, SYM_MODULE, mod, "module " + mod + " (as " + al + ")", _module_doc_for(mod)))
                elif chunk.byte_length() > 0:
                    var mdoc = _module_doc_for(chunk)
                    out.append(_sym(chunk, SYM_MODULE, chunk, "module " + chunk, mdoc))
                    var first_dot = str_find(chunk, ".")
                    if first_dot > 0:
                        var root_pkg = substr(chunk, 0, first_dot)
                        out.append(_sym(root_pkg, SYM_MODULE, root_pkg, "package " + root_pkg, _module_doc_for(root_pkg)))
                        var last_dot = first_dot
                        for j in range(first_dot + 1, chunk.byte_length()):
                            if Int(chunk.unsafe_ptr()[j]) == 46:
                                last_dot = j
                        var leaf = substr(chunk, last_dot + 1, chunk.byte_length())
                        if leaf.byte_length() > 0 and leaf != chunk:
                            out.append(_sym(leaf, SYM_MODULE, chunk, "module " + chunk, mdoc))
                if comma < 0:
                    break
                cur += comma + 1
        elif starts_with(t, "from "):
            var imp_i = str_find(t, " import ")
            if imp_i > 5:
                var pkg = str_strip(substr(t, 5, imp_i))
                var names_s = str_strip(substr(t, imp_i + 8, t.byte_length()))
                var pkg_syms = stdlib_module_symbols(pkg)
                var cur = 0
                while cur < names_s.byte_length():
                    var comma = str_find(substr(names_s, cur, names_s.byte_length()), ",")
                    var chunk = str_strip(substr(names_s, cur, cur + comma) if comma >= 0 else substr(names_s, cur, names_s.byte_length()))
                    if starts_with(chunk, "("):
                        chunk = str_strip(substr(chunk, 1, chunk.byte_length()))
                    if chunk.endswith(")"):
                        chunk = str_strip(substr(chunk, 0, chunk.byte_length() - 1))
                    if chunk.byte_length() > 0 and chunk != "*":
                        var as_i = str_find(chunk, " as ")
                        var orig = chunk
                        var al = chunk
                        if as_i > 0:
                            orig = str_strip(substr(chunk, 0, as_i))
                            al = str_strip(substr(chunk, as_i + 4, chunk.byte_length()))
                        var matched = False
                        for j in range(len(pkg_syms)):
                            if pkg_syms[j].name == orig:
                                var s = pkg_syms[j].copy()
                                s.name = al
                                out.append(s^)
                                matched = True
                                break
                        if not matched and al.byte_length() > 0:
                            out.append(_sym(al, SYM_FUNC, pkg, "from " + pkg + " import " + orig, "Imported symbol."))
                    if comma < 0:
                        break
                    cur += comma + 1
    return out^


def _imported_submodules(text: String, parent_pkg: String) -> List[Symbol]:
    """Return submodules of `parent_pkg` that are explicitly imported (so `std.` puts `os` first)."""
    var out = List[Symbol]()
    var want_pref = parent_pkg + "."
    var lines = split_lines(text)
    for k in range(len(lines)):
        var t = _strip_comment(trim_cr(lines[k]))
        if starts_with(t, "import "):
            var rest = str_strip(substr(t, 7, t.byte_length()))
            if starts_with(rest, want_pref):
                var tail = substr(rest, want_pref.byte_length(), rest.byte_length())
                var stop = str_find(tail, " ")
                if stop >= 0:
                    tail = substr(tail, 0, stop)
                var dot = str_find(tail, ".")
                if dot >= 0:
                    tail = substr(tail, 0, dot)
                if tail.byte_length() > 0:
                    out.append(_sym(tail, SYM_MODULE, parent_pkg, "module " + parent_pkg + "." + tail, "Imported submodule."))
        elif starts_with(t, "from "):
            var imp_i = str_find(t, " import ")
            if imp_i > 5:
                var pkg = str_strip(substr(t, 5, imp_i))
                if starts_with(pkg, want_pref):
                    var tail = substr(pkg, want_pref.byte_length(), pkg.byte_length())
                    var dot = str_find(tail, ".")
                    if dot >= 0:
                        tail = substr(tail, 0, dot)
                    if tail.byte_length() > 0:
                        out.append(_sym(tail, SYM_MODULE, parent_pkg, "module " + parent_pkg + "." + tail, "Imported submodule."))
    return out^


def _infer_var_type(text: String, var_name: String, caret_line1: Int) -> String:
    """Lightweight PyCharm-style local type inference for `var_name.` member completion."""
    var lines = split_lines(text)
    var lim = min(len(lines), caret_line1)
    var best = ""
    for k in range(lim):
        var t = str_strip(trim_cr(lines[k]))
        if t.byte_length() == 0 or Int(t.unsafe_ptr()[0]) == 35:
            continue
        # 1) Parameter annotation in def/fn: `(..., var_name: Type, ...)`
        if starts_with(t, "def ") or starts_with(t, "fn "):
            var pat = var_name + ":"
            var p = str_find(t, pat)
            if p > 0 and not _is_id(Int(t.unsafe_ptr()[p - 1])):
                var after = str_strip(substr(t, p + pat.byte_length(), t.byte_length()))
                var e = 0
                while e < after.byte_length():
                    var c = Int(after.unsafe_ptr()[e])
                    if c == 44 or c == 41 or c == 61 or c == 32:
                        break
                    e += 1
                if e > 0:
                    best = substr(after, 0, e)
        # 2) `var x: Type` or `var x = Type(...)` or `var x = "..."`
        var vstart = -1
        if starts_with(t, "var "):
            vstart = 4
        elif starts_with(t, "let "):
            vstart = 4
        if vstart > 0:
            var rest = str_strip(substr(t, vstart, t.byte_length()))
            if starts_with(rest, var_name):
                var after_n = substr(rest, var_name.byte_length(), rest.byte_length())
                if after_n.byte_length() > 0 and not _is_id(Int(after_n.unsafe_ptr()[0])):
                    var s2 = str_strip(after_n)
                    if starts_with(s2, ":"):
                        var ty = str_strip(substr(s2, 1, s2.byte_length()))
                        var e = 0
                        while e < ty.byte_length():
                            var c = Int(ty.unsafe_ptr()[e])
                            if c == 61 or c == 32 or c == 35:
                                break
                            e += 1
                        if e > 0:
                            best = substr(ty, 0, e)
                    elif starts_with(s2, "="):
                        var rhs = str_strip(substr(s2, 1, s2.byte_length()))
                        if starts_with(rhs, "\"") or starts_with(rhs, "'") or starts_with(rhs, "f\"") or starts_with(rhs, "String("):
                            best = "String"
                        elif starts_with(rhs, "[") or starts_with(rhs, "List"):
                            best = "List"
                        elif starts_with(rhs, "Dict"):
                            best = "Dict"
                        elif starts_with(rhs, "Set"):
                            best = "Set"
                        elif starts_with(rhs, "Optional"):
                            best = "Optional"
                        elif starts_with(rhs, "Path("):
                            best = "Path"
                        else:
                            # Constructor call `TypeName(` or `TypeName[`
                            var e = 0
                            while e < rhs.byte_length() and _is_id(Int(rhs.unsafe_ptr()[e])):
                                e += 1
                            if e > 0 and e < rhs.byte_length():
                                var nx = Int(rhs.unsafe_ptr()[e])
                                var fc = Int(rhs.unsafe_ptr()[0])
                                if (nx == 40 or nx == 91) and fc >= 65 and fc <= 90:
                                    best = substr(rhs, 0, e)
    return best


def _collect_local_vars(text: String, caret_line1: Int) -> List[Symbol]:
    """Collect local vars and parameters in the enclosing function."""
    var out = List[Symbol]()
    var lines = split_lines(text)
    if caret_line1 < 1 or caret_line1 > len(lines):
        return out^
    # Walk upward to find enclosing def/fn header
    var fn_line = 0
    for k in range(caret_line1 - 1, -1, -1):
        var t = str_strip(trim_cr(lines[k]))
        if starts_with(t, "def ") or starts_with(t, "fn "):
            fn_line = k
            break
    var lim = min(len(lines), caret_line1)
    for k in range(fn_line, lim):
        var t = str_strip(trim_cr(lines[k]))
        if starts_with(t, "var ") or starts_with(t, "let "):
            var rest = str_strip(substr(t, 4, t.byte_length()))
            var e = 0
            while e < rest.byte_length() and _is_id(Int(rest.unsafe_ptr()[e])):
                e += 1
            if e > 0:
                var nm = substr(rest, 0, e)
                out.append(_sym(nm, SYM_VAR, "local", t, "Local variable."))
        elif starts_with(t, "for "):
            var rest = str_strip(substr(t, 4, t.byte_length()))
            var e = 0
            while e < rest.byte_length() and _is_id(Int(rest.unsafe_ptr()[e])):
                e += 1
            if e > 0:
                var nm = substr(rest, 0, e)
                if nm != "_":
                    out.append(_sym(nm, SYM_VAR, "local", "for " + nm, "Loop variable."))
    return out^


def _append_unique(
    mut out: List[Symbol],
    mut seen: List[String],
    cand: List[Symbol],
    prefix_low: String,
    limit: Int,
) -> None:
    # Exact prefix match pass
    for k in range(len(cand)):
        if len(out) >= limit:
            return
        var nm = cand[k].name
        if prefix_low.byte_length() > 0 and not starts_with(nm.lower(), prefix_low):
            continue
        var dup = False
        for j in range(len(seen)):
            if seen[j] == nm:
                dup = True
                break
        if dup:
            continue
        seen.append(nm)
        out.append(cand[k].copy())
    # Substring fallback pass (when prefix is non-empty and room remains)
    if prefix_low.byte_length() >= 2 and len(out) < limit:
        for k in range(len(cand)):
            if len(out) >= limit:
                return
            var nm = cand[k].name
            if str_find(nm.lower(), prefix_low) < 0:
                continue
            var dup = False
            for j in range(len(seen)):
                if seen[j] == nm:
                    dup = True
                    break
            if dup:
                continue
            seen.append(nm)
            out.append(cand[k].copy())


def _project_module_symbols(root: String, project_files: List[String]) -> List[Symbol]:
    var out = List[Symbol]()
    for k in range(len(project_files)):
        var fp = project_files[k]
        if ext_lower(fp) != ".mojo":
            continue
        var mod = _path_to_module(root, fp)
        if mod.byte_length() > 0:
            out.append(_sym(mod, SYM_MODULE, "project", "module " + mod, fp))
    return out^


def _builtin_general_symbols() -> List[Symbol]:
    var out = stdlib_module_symbols("builtin")
    out.append(_sym("List", SYM_STRUCT, "std.collections", "struct List[T]", "Dynamic growable array."))
    out.append(_sym("Dict", SYM_STRUCT, "std.collections", "struct Dict[K, V]", "Hash map dictionary."))
    out.append(_sym("Optional", SYM_STRUCT, "std.collections", "struct Optional[T]", "Nullable value wrapper."))
    out.append(_sym("Span", SYM_STRUCT, "std.memory", "struct Span[T]", "Non-owning contiguous slice."))
    out.append(_sym("UnsafePointer", SYM_STRUCT, "std.memory", "struct UnsafePointer[T]", "Raw typed memory pointer."))
    out.append(_sym("comptime", SYM_ALIAS, "keyword", "comptime NAME = expr", "Compile-time constant or alias."))
    out.append(_sym("struct", SYM_STRUCT, "keyword", "struct Name:", "Define a value type struct."))
    out.append(_sym("trait", SYM_STRUCT, "keyword", "trait Name:", "Define a trait interface."))
    out.append(_sym("def", SYM_FUNC, "keyword", "def name(args):", "Define a function."))
    out.append(_sym("fn", SYM_FUNC, "keyword", "fn name(args):", "Define a strict function."))
    out.append(_sym("from", SYM_MODULE, "keyword", "from module import symbol", "Import symbols from a module."))
    out.append(_sym("import", SYM_MODULE, "keyword", "import module", "Import a module."))
    out.append(_sym("return", SYM_ALIAS, "keyword", "return value", "Return from function."))
    out.append(_sym("elif", SYM_ALIAS, "keyword", "elif cond:", "Else-if branch."))
    out.append(_sym("else", SYM_ALIAS, "keyword", "else:", "Else branch."))
    out.append(_sym("while", SYM_ALIAS, "keyword", "while cond:", "While loop."))
    out.append(_sym("for", SYM_ALIAS, "keyword", "for x in iterable:", "For loop."))
    out.append(_sym("match", SYM_ALIAS, "keyword", "match value:", "Pattern match statement."))
    out.append(_sym("raises", SYM_ALIAS, "keyword", "def f() raises:", "Declare that a function may raise Error."))
    return out^


def _ltrim(s: String) -> String:
    var n = s.byte_length()
    var i = 0
    while i < n and (Int(s.unsafe_ptr()[i]) == 32 or Int(s.unsafe_ptr()[i]) == 9):
        i += 1
    return substr(s, i, n)


def smart_completions(
    text: String,
    pos_in: Int,
    cur_path: String,
    project_root: String,
    project_files: List[String],
    project_syms: List[Symbol],
    cur_outline: List[Symbol],
    caret_line1: Int,
    limit: Int,
) -> Tuple[List[Symbol], Int, Int]:
    """Context-aware PyCharm completion: `from`/`import`, `.` members, locals, project & stdlib.
    Returns (items, replace_start_byte, context_kind: 0=general, 1=import_mod, 2=import_sym, 3=member).
    """
    var n = text.byte_length()
    var pos = min(max(0, pos_in), n)
    # Extract current line up to caret (keep trailing spaces!)
    var ls = pos
    while ls > 0 and Int(text.unsafe_ptr()[ls - 1]) != 10 and Int(text.unsafe_ptr()[ls - 1]) != 13:
        ls -= 1
    var before = substr(text, ls, pos)
    var trimmed = _ltrim(before)

    var out = List[Symbol]()
    var seen = List[String]()

    # --- 1) `from <mod> import <sym_prefix>`
    if starts_with(trimmed, "from "):
        var imp_i = str_find(trimmed, " import ")
        if imp_i > 5:
            var mod_name = str_strip(substr(trimmed, 5, imp_i))
            # Find start of current symbol token (after space or comma or '(')
            var tok_s = pos
            while tok_s > ls and _is_id(Int(text.unsafe_ptr()[tok_s - 1])):
                tok_s -= 1
            var pref = substr(text, tok_s, pos).lower()
            var std_cands = stdlib_module_symbols(mod_name)
            _append_unique(out, seen, std_cands, pref, limit)
            var proj_cands = _symbols_in_project_module(project_root, cur_path, mod_name, project_syms)
            _append_unique(out, seen, proj_cands, pref, limit)
            return (out^, tok_s, 2)
        # --- 2) `from <mod_prefix>`
        var tok_s = pos
        while tok_s > ls and _is_mod_char(Int(text.unsafe_ptr()[tok_s - 1])):
            tok_s -= 1
        var pref = substr(text, tok_s, pos).lower()
        var mods = stdlib_modules()
        _append_unique(out, seen, mods, pref, limit)
        var pmods = _project_module_symbols(project_root, project_files)
        _append_unique(out, seen, pmods, pref, limit)
        return (out^, tok_s, 1)

    # --- 3) `import <mod_prefix>`
    if starts_with(trimmed, "import "):
        var tok_s = pos
        while tok_s > ls and _is_mod_char(Int(text.unsafe_ptr()[tok_s - 1])):
            tok_s -= 1
        var pref = substr(text, tok_s, pos).lower()
        var mods = stdlib_modules()
        _append_unique(out, seen, mods, pref, limit)
        var pmods = _project_module_symbols(project_root, project_files)
        _append_unique(out, seen, pmods, pref, limit)
        return (out^, tok_s, 1)

    # --- 4) Member / dot completion: `<qualifier>.<prefix>`
    var id_s = pos
    while id_s > ls and _is_id(Int(text.unsafe_ptr()[id_s - 1])):
        id_s -= 1
    if id_s > ls and Int(text.unsafe_ptr()[id_s - 1]) == 46:
        var dot_pos = id_s - 1
        var q_s = dot_pos
        while q_s > ls and _is_mod_char(Int(text.unsafe_ptr()[q_s - 1])):
            q_s -= 1
        var qual = substr(text, q_s, dot_pos)
        var pref = substr(text, id_s, pos).lower()
        if qual.byte_length() > 0:
            # 4a) `self.` -> members of enclosing struct
            if qual == "self":
                var enc = enclosing_symbol(cur_outline, caret_line1)
                if enc[0].byte_length() > 0:
                    var mems = _struct_members_in_list(cur_outline, enc[0])
                    _append_unique(out, seen, mems, pref, limit)
                return (out^, id_s, 3)
            # 4b) Imported module alias (`host.`, `scintilla.`, `icons.`, `math.`, `std.`, `std.os.`, `os.`)
            var imp_subs = _imported_submodules(text, qual)
            _append_unique(out, seen, imp_subs, pref, limit)
            var imp_mod = _imported_module_for_alias(text, qual)
            var try_mod = imp_mod if imp_mod.byte_length() > 0 else qual
            var std_m = stdlib_module_symbols(try_mod)
            _append_unique(out, seen, std_m, pref, limit)
            var proj_m = _symbols_in_project_module(project_root, cur_path, try_mod, project_syms)
            _append_unique(out, seen, proj_m, pref, limit)
            # 4c) Direct type or inferred variable type (`String.`, `List.`, `x.`)
            var t_direct = type_member_symbols(qual)
            _append_unique(out, seen, t_direct, pref, limit)
            var s_direct = _struct_members_in_list(project_syms, qual)
            _append_unique(out, seen, s_direct, pref, limit)
            var inferred = _infer_var_type(text, qual, caret_line1)
            if inferred.byte_length() > 0:
                var t_inf = type_member_symbols(inferred)
                _append_unique(out, seen, t_inf, pref, limit)
                var s_inf_cur = _struct_members_in_list(cur_outline, inferred)
                _append_unique(out, seen, s_inf_cur, pref, limit)
                var s_inf = _struct_members_in_list(project_syms, inferred)
                _append_unique(out, seen, s_inf, pref, limit)
            return (out^, id_s, 3)

    # --- 5) General identifier completion
    var pref = substr(text, id_s, pos).lower()
    var locals = _collect_local_vars(text, caret_line1)
    _append_unique(out, seen, locals, pref, limit)
    var imported = _collect_imported_symbols(text)
    _append_unique(out, seen, imported, pref, limit)
    _append_unique(out, seen, cur_outline, pref, limit)
    _append_unique(out, seen, project_syms, pref, limit)
    var builtins = _builtin_general_symbols()
    _append_unique(out, seen, builtins, pref, limit)
    return (out^, id_s, 0)


def resolve_hover_symbol(
    text: String,
    pos_in: Int,
    cur_path: String,
    project_root: String,
    project_syms: List[Symbol],
    cur_outline: List[Symbol],
    caret_line1: Int,
) -> Tuple[String, Symbol]:
    """Resolve symbol at byte position (including `module.member` and stdlib) for PyCharm Hover Card.
    Returns (module_label, Symbol). Empty sym.name means not found.
    """
    var empty = Symbol("", 0, "", 0, "", "", 0)
    var n = text.byte_length()
    if pos_in < 0 or pos_in >= n:
        return ("", empty^)
    var word = word_at(text, pos_in)
    if word.byte_length() == 0:
        return ("", empty^)

    # Check if preceded by `<qualifier>.`
    var b = pos_in
    while b > 0 and _is_id(Int(text.unsafe_ptr()[b - 1])):
        b -= 1
    var qual = ""
    if b >= 2 and Int(text.unsafe_ptr()[b - 1]) == 46:
        var qs = b - 1
        while qs > 0 and _is_mod_char(Int(text.unsafe_ptr()[qs - 1])):
            qs -= 1
        qual = substr(text, qs, b - 1)

    if qual.byte_length() > 0:
        if qual == "self":
            var enc = enclosing_symbol(cur_outline, caret_line1)
            if enc[0].byte_length() > 0:
                var mems = _struct_members_in_list(cur_outline, enc[0])
                for k in range(len(mems)):
                    if mems[k].name == word:
                        var mod_lbl = _path_to_module(project_root, cur_path)
                        if mod_lbl.byte_length() == 0:
                            mod_lbl = stem(file_name(cur_path))
                        return (mod_lbl + "." + enc[0], mems[k].copy())
        var imp_mod = _imported_module_for_alias(text, qual)
        var try_mod = imp_mod if imp_mod.byte_length() > 0 else qual
        # Check project module first
        var pm = _symbols_in_project_module(project_root, cur_path, try_mod, project_syms)
        for k in range(len(pm)):
            if pm[k].name == word:
                return (try_mod, pm[k].copy())
        # Check stdlib module
        var sm = stdlib_module_symbols(try_mod)
        for k in range(len(sm)):
            if sm[k].name == word:
                return (sm[k].path, sm[k].copy())
        # Check variable type / builtin methods
        var inferred = _infer_var_type(text, qual, caret_line1)
        var tname = inferred if inferred.byte_length() > 0 else qual
        var tm = type_member_symbols(tname)
        for k in range(len(tm)):
            if tm[k].name == word:
                return (tname, tm[k].copy())
        var smem = _struct_members_in_list(project_syms, tname)
        for k in range(len(smem)):
            if smem[k].name == word:
                return (tname, smem[k].copy())

    # Check current file outline first
    for k in range(len(cur_outline)):
        if cur_outline[k].name == word:
            var mod_lbl = _path_to_module(project_root, cur_path)
            if mod_lbl.byte_length() == 0:
                mod_lbl = stem(file_name(cur_path))
            return (mod_lbl, cur_outline[k].copy())
    # Check project symbols
    for k in range(len(project_syms)):
        if project_syms[k].name == word and project_syms[k].depth == 0:
            var mod_lbl = _path_to_module(project_root, project_syms[k].path)
            if mod_lbl.byte_length() == 0:
                mod_lbl = stem(file_name(project_syms[k].path))
            return (mod_lbl, project_syms[k].copy())
    # Check imported symbols (e.g. `from std.os import listdir` or `import std.os`)
    var imp_syms = _collect_imported_symbols(text)
    for k in range(len(imp_syms)):
        if imp_syms[k].name == word:
            return (imp_syms[k].path, imp_syms[k].copy())
    # Check stdlib modules & builtins
    var std_b = _builtin_general_symbols()
    for k in range(len(std_b)):
        if std_b[k].name == word and std_b[k].path != "keyword":
            return (std_b[k].path, std_b[k].copy())
    var mods = stdlib_modules()
    for k in range(len(mods)):
        if mods[k].name == word or _norm_std_mod(mods[k].name) == word:
            return ("std", mods[k].copy())
    return ("", empty^)
