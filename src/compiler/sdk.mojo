"""Locating the Mojo SDK (mojo.cmd) and its runtime DLL directory."""

from std.collections import List
from src.platform import host
from src.core.paths import join, dir_name


@fieldwise_init
struct Sdk(Movable, Copyable, ImplicitlyCopyable):
    var mojo_cmd: String
    var native_dir: String
    var found: Bool
    var runtime_found: Bool


def _native_from_cmd(cmd: String) -> String:
    var opt = dir_name(cmd)
    var cands = List[String]()
    cands.append(join(join(opt, "out"), "native"))
    cands.append(join(opt, "native"))
    cands.append(opt)
    for k in range(len(cands)):
        if host.fs_exists(join(cands[k], "CompilerRT.dll")):
            return cands[k]
    return String()


def _check_file(cmd: String) -> Sdk:
    if cmd.byte_length() > 0 and host.fs_exists(cmd):
        var nat = _native_from_cmd(cmd)
        return Sdk(cmd, nat, True, nat.byte_length() > 0)
    return Sdk("", "", False, False)


def _resolve(cand: String) -> Sdk:
    if cand.byte_length() == 0:
        return Sdk("", "", False, False)
    if host.fs_is_dir(cand):
        var subs = List[String]()
        subs.append("mojo.cmd")
        subs.append(join(join("out", "opt"), "mojo.cmd"))
        subs.append(join(join(join("windows", "out"), "opt"), "mojo.cmd"))
        subs.append(join("bin", "mojo.cmd"))
        subs.append("mojo.exe")
        for k in range(len(subs)):
            var s = _check_file(join(cand, subs[k]))
            if s.found:
                return s
        return Sdk("", "", False, False)
    return _check_file(cand)


def detect_sdk(settings_sdk: String) -> Sdk:
    var s = _resolve(settings_sdk)
    if s.found:
        return s
    var env = host.getenv("MOJO_HOME")
    if env.byte_length() > 0:
        s = _resolve(env)
        if s.found:
            return s
    var w = host.which("mojo.cmd")
    if w.byte_length() > 0:
        s = _check_file(w)
        if s.found:
            return s
    w = host.which("mojo.exe")
    if w.byte_length() > 0:
        s = _check_file(w)
        if s.found:
            return s
    # Check moJoJo auto-installed SDK locations (%LOCALAPPDATA%\moJoJo\sdk, %APPDATA%\moJoJo\sdk, Pixi)
    var local_app = host.getenv("LOCALAPPDATA")
    if local_app.byte_length() > 0:
        s = _resolve(join(join(local_app, "moJoJo"), "sdk"))
        if s.found:
            return s
    s = _resolve(join(host.fs_config_dir(), "sdk"))
    if s.found:
        return s
    var user_prof = host.getenv("USERPROFILE")
    if user_prof.byte_length() > 0:
        s = _resolve(join(join(user_prof, ".pixi"), "bin"))
        if s.found:
            return s
    # Development fallback used on the author's machine; override in Settings.
    s = _check_file("D:\\projects\\mojo\\windows\\out\\opt\\mojo.cmd")
    if s.found:
        return s
    return Sdk("", "", False, False)
