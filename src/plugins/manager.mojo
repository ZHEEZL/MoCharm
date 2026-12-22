"""Real moJoJo Plugin System — discovers, installs, toggles, and runs plugins.

Plugins are stored as directories containing a `plugin.cfg` manifest under:
  1. `%APPDATA%\\moJoJo\\plugins\\<plugin-id>\\plugin.cfg`
  2. `<project>\\.mojojo\\plugins\\<plugin-id>\\plugin.cfg`

Supported plugin kinds:
  - `snippet`: inserts Mojo template code at the active editor caret
  - `command`: executes a shell command and streams output in the Run tool window
  - `theme`:   applies a custom accent palette to the IDE
"""

from std.collections import List
from src.platform import host
from src.core.paths import join
from src.core.util import substr, split_lines, str_strip, str_find, trim_cr, starts_with


@fieldwise_init
struct PluginInfo(Movable, Copyable, ImplicitlyCopyable):
    var id: String
    var name: String
    var version: String
    var author: String
    var category: String
    var description: String
    var kind: String          # "snippet", "command", "theme"
    var enabled: Bool
    var installed: Bool
    var dir_path: String
    var action_label: String
    var action_cmd: String
    var accent_hex: String
    var from_project: Bool


def user_plugins_dir() -> String:
    return join(host.fs_config_dir(), "plugins")


def project_plugins_dir(project_root: String) -> String:
    if project_root.byte_length() == 0:
        return ""
    return join(join(project_root, ".mojojo"), "plugins")


def decode_plugin_escapes(s: String) -> String:
    """Convert `\\n` and `\\t` escape sequences in plugin manifests into real text."""
    var out = String()
    var n = s.byte_length()
    var i = 0
    while i < n:
        var c = Int(s.unsafe_ptr()[i])
        if c == 92 and i + 1 < n:
            var nx = Int(s.unsafe_ptr()[i + 1])
            if nx == 110:  # \n
                out += "\n"
                i += 2
                continue
            elif nx == 116:  # \t
                out += "    "
                i += 2
                continue
            elif nx == 92:  # \\
                out += "\\"
                i += 2
                continue
            elif nx == 34:  # \"
                out += "\""
                i += 2
                continue
        out += substr(s, i, i + 1)
        i += 1
    return out


def _encode_plugin_escapes(s: String) -> String:
    var out = String()
    var n = s.byte_length()
    for i in range(n):
        var c = Int(s.unsafe_ptr()[i])
        if c == 10:
            out += "\\n"
        elif c == 13:
            continue
        elif c == 9:
            out += "\\t"
        else:
            out += substr(s, i, i + 1)
    return out


def marketplace_catalog() -> List[PluginInfo]:
    """Curated installable starter plugins shown in Settings -> Plugins -> Marketplace."""
    var out = List[PluginInfo]()
    out.append(
        PluginInfo(
            "mojo-benchmarks",
            "Mojo Benchmark Kit",
            "1.0.0",
            "moJoJo Team",
            "Performance",
            "Adds a high-resolution std.time perf_counter_ns benchmark harness generator for measuring hot Mojo loops and SIMD kernels.",
            "snippet",
            False,
            False,
            "",
            "Insert Benchmark Harness",
            "from std.time import perf_counter_ns\\n\\n\\ndef bench_loop(iters: Int = 1_000_000):\\n    var t0 = perf_counter_ns()\\n    var acc = 0\\n    for i in range(iters):\\n        acc += i\\n    var elapsed_ms = Float64(perf_counter_ns() - t0) / 1_000_000.0\\n    print(\"acc =\", acc, \"elapsed ms =\", elapsed_ms)\\n",
            "FF7549",
            False,
        )
    )
    out.append(
        PluginInfo(
            "mojo-simd-helpers",
            "SIMD Vectorize Templates",
            "1.0.0",
            "moJoJo Team",
            "Code Generation",
            "Generates idiomatic Mojo SIMD vectorize[func, simd_width] loops with hardware-native lane width detection.",
            "snippet",
            False,
            False,
            "",
            "Insert SIMD Vectorize Kernel",
            "from std.algorithm import vectorize\\nfrom std.sys import simd_width_of\\n\\n\\ncomptime SIMD_W = simd_width_of[DType.float32]()\\n\\n\\ndef scale_buffer(buf: UnsafePointer[Float32], n: Int, factor: Float32):\\n    @parameter\\n    def kernel[w: Int](i: Int):\\n        var v = buf.load[width=w](i)\\n        buf.store(i, v * factor)\\n    vectorize[kernel, SIMD_W](n)\\n",
            "3574F0",
            False,
        )
    )
    out.append(
        PluginInfo(
            "mojo-unit-tests",
            "Mojo Unit Test Scaffolder",
            "1.0.0",
            "moJoJo Team",
            "Testing",
            "Quickly scaffolds std.testing unit tests with assert_equal / assert_true assertions so you can verify functions in one click.",
            "snippet",
            False,
            False,
            "",
            "Insert Unit Test Template",
            "from std.testing import assert_equal, assert_true\\n\\n\\ndef test_example() raises:\\n    var result = 2 + 2\\n    assert_equal(result, 4)\\n    assert_true(result > 0)\\n    print(\"test_example passed!\")\\n",
            "2F9E5B",
            False,
        )
    )
    out.append(
        PluginInfo(
            "git-quick-log",
            "Git Quick History",
            "1.0.0",
            "moJoJo Community",
            "Version Control",
            "Displays a compact, decorated 20-commit Git graph history for the current project directly inside the Run tool window.",
            "command",
            False,
            False,
            "",
            "Show Git Commit Graph",
            "git log --oneline --graph --decorate -n 20",
            "8B5CF6",
            False,
        )
    )
    out.append(
        PluginInfo(
            "clean-build-cache",
            "Clean Build Artifacts",
            "1.0.0",
            "moJoJo Community",
            "Build Tools",
            "Removes generated .exe, .ll, and .s outputs in the project build folder to guarantee a clean fresh rebuild.",
            "command",
            False,
            False,
            "",
            "Clean Project Build Outputs",
            "powershell -NoProfile -Command \"Remove-Item -Force -ErrorAction SilentlyContinue build\\*.exe,build\\*.ll,build\\*.s; Write-Host '[Plugin] Cleaned build outputs.'\"",
            "EAB308",
            False,
        )
    )
    out.append(
        PluginInfo(
            "emerald-pro-accent",
            "Emerald Pro Accent",
            "1.0.0",
            "moJoJo Themes",
            "UI Themes",
            "Applies a crisp JetBrains Emerald Pro (#10B981) accent palette across active tabs, buttons, selections, and focus rings.",
            "theme",
            False,
            False,
            "",
            "Apply Emerald Pro Accent",
            "10B981",
            "10B981",
            False,
        )
    )
    return out^


def _parse_manifest(cfg_path: String, dir_path: String, from_project: Bool = False) -> PluginInfo:
    var text = host.fs_read(cfg_path)
    var p = PluginInfo(
        "",
        "",
        "1.0.0",
        "Project Plugin" if from_project else "Local Plugin",
        "Tools",
        "Project-local plugin (requires trust before running commands)." if from_project else "Custom local plugin loaded from disk.",
        "command",
        False if from_project else True,
        True,
        dir_path,
        "Run Plugin",
        "",
        "3574F0",
        from_project,
    )
    if text.byte_length() == 0:
        return p^
    var lines = split_lines(text)
    for k in range(len(lines)):
        var line = str_strip(trim_cr(lines[k]))
        if line.byte_length() == 0 or starts_with(line, "#"):
            continue
        var eq = str_find(line, "=")
        if eq <= 0:
            continue
        var key = str_strip(substr(line, 0, eq))
        var val = str_strip(substr(line, eq + 1, line.byte_length()))
        if key == "id":
            p.id = val
        elif key == "name":
            p.name = val
        elif key == "version":
            p.version = val
        elif key == "author":
            p.author = val
        elif key == "category":
            p.category = val
        elif key == "description":
            p.description = val
        elif key == "kind":
            p.kind = val
        elif key == "enabled":
            p.enabled = val != "0" and val.lower() != "false"
        elif key == "action_label":
            p.action_label = val
        elif key == "action_cmd":
            p.action_cmd = val
        elif key == "accent_hex":
            p.accent_hex = val
    if p.name.byte_length() == 0:
        p.name = p.id
    return p^


def _write_manifest(p: PluginInfo) -> Bool:
    if p.dir_path.byte_length() == 0:
        return False
    _ = host.fs_mkdirs(p.dir_path)
    var out = String()
    out += "id=" + p.id + "\n"
    out += "name=" + p.name + "\n"
    out += "version=" + p.version + "\n"
    out += "author=" + p.author + "\n"
    out += "category=" + p.category + "\n"
    out += "description=" + p.description + "\n"
    out += "kind=" + p.kind + "\n"
    out += "enabled=" + ("1" if p.enabled else "0") + "\n"
    out += "action_label=" + p.action_label + "\n"
    out += "action_cmd=" + _encode_plugin_escapes(p.action_cmd) + "\n"
    out += "accent_hex=" + p.accent_hex + "\n"
    return host.fs_write(join(p.dir_path, "plugin.cfg"), out)


def _scan_dir(base_dir: String, mut disk_plugins: List[PluginInfo], from_project: Bool) -> None:
    if base_dir.byte_length() == 0 or not host.fs_is_dir(base_dir):
        return
    var raw = host.fs_list(base_dir)
    var lines = split_lines(raw)
    for k in range(len(lines)):
        var ln = trim_cr(lines[k])
        if ln.byte_length() < 3:
            continue
        if Int(ln.unsafe_ptr()[0]) != 68:  # 'D' directory
            continue
        var folder = substr(ln, 2, ln.byte_length())
        var pdir = join(base_dir, folder)
        var cfg = join(pdir, "plugin.cfg")
        if not host.fs_exists(cfg):
            continue
        var parsed = _parse_manifest(cfg, pdir, from_project)
        if parsed.id.byte_length() == 0:
            parsed.id = folder
        if parsed.name.byte_length() == 0:
            parsed.name = folder
        if from_project:
            parsed.from_project = True
            # Never auto-enable untrusted project-local command plugins from disk.
            if parsed.kind == "command":
                parsed.enabled = False
        var replaced = False
        for j in range(len(disk_plugins)):
            if disk_plugins[j].id == parsed.id:
                if not from_project:
                    disk_plugins[j] = parsed.copy()
                replaced = True
                break
        if not replaced:
            disk_plugins.append(parsed^)


def discover_plugins(project_root: String) -> List[PluginInfo]:
    """Load installed plugins from disk and merge with Marketplace catalog.

    Security invariant: project-local plugins under `<project>\\.mojojo\\plugins`
    are NEVER allowed to override built-in catalog or user-installed plugin IDs.
    """
    var user_disk = List[PluginInfo]()
    _scan_dir(user_plugins_dir(), user_disk, False)

    var out = marketplace_catalog()
    for i in range(len(user_disk)):
        var dp = user_disk[i].copy()
        var found = False
        for j in range(len(out)):
            if out[j].id == dp.id:
                out[j].installed = True
                out[j].enabled = dp.enabled
                out[j].dir_path = dp.dir_path
                out[j].from_project = False
                if dp.version.byte_length() > 0:
                    out[j].version = dp.version
                if dp.action_cmd.byte_length() > 0:
                    out[j].action_cmd = dp.action_cmd
                found = True
                break
        if not found:
            out.append(dp^)

    var proj_disk = List[PluginInfo]()
    _scan_dir(project_plugins_dir(project_root), proj_disk, True)
    for i in range(len(proj_disk)):
        var pp = proj_disk[i].copy()
        var conflict = False
        for j in range(len(out)):
            if out[j].id == pp.id:
                conflict = True
                break
        if not conflict:
            out.append(pp^)
    return out^


def install_plugin(mut p: PluginInfo) -> Bool:
    var root = user_plugins_dir()
    _ = host.fs_mkdirs(root)
    p.dir_path = join(root, p.id)
    p.installed = True
    p.enabled = True
    return _write_manifest(p)


def set_plugin_enabled(mut p: PluginInfo, enabled: Bool) -> Bool:
    if not p.installed:
        return False
    p.enabled = enabled
    return _write_manifest(p)


def uninstall_plugin(mut p: PluginInfo) -> Bool:
    if not p.installed:
        return False
    if p.dir_path.byte_length() > 0:
        _ = host.fs_remove(join(p.dir_path, "plugin.cfg"))
    p.installed = False
    p.enabled = False
    p.dir_path = ""
    return True
