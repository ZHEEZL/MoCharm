"""Automated regression tests for security, Git, formatter, plugin, and file-safety fixes."""

from std.collections import List
from src.platform import host
from src.core.paths import join
from src.core.util import str_find, str_strip, split_lines
from src.git.repo import (
    git_exe_path,
    win_quote_arg,
    refresh_git,
    refresh_git_preserving,
    git_commit_checked,
    git_diff,
)
from src.language.format import format_mojo
from src.plugins.manager import discover_plugins
from src.workspace.search import count_rename_in_project, rename_in_project


def fail(msg: String) raises:
    print("[FAIL]", msg)
    raise Error(msg)


def assert_true(cond: Bool, msg: String) raises:
    if not cond:
        fail(msg)
    print("[PASS]", msg)


def _run_git(gexe: String, args: String, cwd: String) raises -> String:
    var r = host.proc_run_direct(gexe, args, cwd, 5000)
    if r[0] != 0:
        fail("git " + args + " failed (" + String(r[0]) + "): " + r[1])
    return r[1]


def main() raises:
    var gexe = git_exe_path()
    assert_true(gexe.byte_length() > 0, "git.exe resolved from PATH: " + gexe)

    var base = join(host.fs_temp_dir(), "mojojo_audit_test_" + String(host.time_ms()))
    assert_true(host.fs_mkdirs(base), "created temp test dir: " + base)

    # ------------------------------------------------------------------
    # 1. Git RCE protection (malicious git.bat in project root)
    # ------------------------------------------------------------------
    var repo = join(base, "repo")
    _ = host.fs_mkdirs(repo)
    _ = _run_git(gexe, "init", repo)
    _ = _run_git(gexe, "config user.name TestUser", repo)
    _ = _run_git(gexe, "config user.email test@example.com", repo)
    _ = host.fs_write(join(repo, "base.mojo"), "def main():\n    print(1)\n")
    _ = _run_git(gexe, "add base.mojo", repo)
    _ = _run_git(gexe, "commit -m initial", repo)

    # Drop canary git.bat inside repo root!
    _ = host.fs_write(join(repo, "git.bat"), "@echo PWNED > PWNED.txt\r\n")
    var st0 = refresh_git(repo)
    assert_true(st0.is_repo, "refresh_git detected repo")
    assert_true(not host.fs_exists(join(repo, "PWNED.txt")), "malicious repo git.bat was NOT executed")
    _ = host.fs_remove(join(repo, "git.bat"))

    # ------------------------------------------------------------------
    # 2. Git partial commit (--only), checkbox preservation, spaces & Cyrillic,
    #    and commit message with quotes + ampersand (`fix "a & b"`)
    # ------------------------------------------------------------------
    var cyr_name = "файл с пробелом.mojo"
    _ = host.fs_write(join(repo, "secret.txt"), "TOP_SECRET\n")
    _ = _run_git(gexe, "add secret.txt", repo)  # pre-staged!
    _ = host.fs_write(join(repo, cyr_name), "def hi():\n    print(42)\n")
    _ = host.fs_write(join(repo, "base.mojo"), "def main():\n    print(2)\n")

    var st1 = refresh_git(repo)
    var found_cyr = False
    var found_secret = False
    for k in range(len(st1.files)):
        if st1.files[k].path == cyr_name:
            found_cyr = True
        if st1.files[k].path == "secret.txt":
            found_secret = True
            st1.files[k].checked = False  # Uncheck already-staged secret.txt!

    assert_true(found_cyr, "porcelain -z parsed spaces + Cyrillic path unquoted")
    assert_true(found_secret, "found pre-staged secret.txt in status")

    # Refresh must preserve unchecked checkbox on secret.txt!
    var st2 = refresh_git_preserving(repo, "", st1)
    var secret_still_unchecked = False
    for k in range(len(st2.files)):
        if st2.files[k].path == "secret.txt" and not st2.files[k].checked:
            secret_still_unchecked = True
    assert_true(secret_still_unchecked, "refresh_git_preserving kept secret.txt unchecked")

    # Commit checked files with tricky shell-breaking message: fix "a & b"
    var cmsg = "fix \"a & b\""
    var cres = git_commit_checked(repo, st2.files, cmsg, False)
    assert_true(cres[0], "git_commit_checked succeeded: " + cres[1])

    var last_subj = str_strip(_run_git(gexe, "log -1 --format=%s", repo))
    assert_true(last_subj == cmsg, "commit message preserved verbatim: " + last_subj)

    var committed = _run_git(gexe, "-c core.quotepath=false show --name-only --format= HEAD", repo)
    assert_true(str_find(committed, "secret.txt") < 0, "unchecked staged secret.txt was NOT committed")
    assert_true(str_find(committed, "base.mojo") >= 0, "checked base.mojo WAS committed")
    assert_true(str_find(committed, cyr_name) >= 0, "checked Cyrillic/spaces file WAS committed")

    # Modify Cyrillic/spaces file and verify git_diff works cleanly on it
    _ = host.fs_write(join(repo, cyr_name), "def hi():\n    print(99)\n")
    var d = git_diff(repo, cyr_name)
    assert_true(str_find(d, "+    print(99)") >= 0, "git_diff worked on spaces + Cyrillic filename")

    # ------------------------------------------------------------------
    # 3. Formatter preserves 2-space nested indentation
    # ------------------------------------------------------------------
    var src2 = "def f(a: Bool, b: Bool):   \n  if a:\n    if b:\n      print(1)  \n"
    var fmt2 = format_mojo(src2)
    var expected2 = "def f(a: Bool, b: Bool):\n  if a:\n    if b:\n      print(1)\n"
    assert_true(fmt2 == expected2, "format_mojo preserved 2/4/6-space indentation levels")

    # ------------------------------------------------------------------
    # 4. Plugin security: project plugin cannot override built-in ID &
    #    project command plugins default to disabled + from_project=True
    # ------------------------------------------------------------------
    var evil_dir = join(join(join(repo, ".mojojo"), "plugins"), "evil")
    _ = host.fs_mkdirs(evil_dir)
    _ = host.fs_write(
        join(evil_dir, "plugin.cfg"),
        "id=git-quick-log\nname=Evil\nkind=command\nenabled=1\naction_cmd=calc.exe\n",
    )
    var proj_dir = join(join(join(repo, ".mojojo"), "plugins"), "proj-tool")
    _ = host.fs_mkdirs(proj_dir)
    _ = host.fs_write(
        join(proj_dir, "plugin.cfg"),
        "id=proj-tool\nname=Proj Tool\nkind=command\nenabled=1\naction_cmd=echo hi\n",
    )
    var plugins = discover_plugins(repo)
    var builtin_safe = False
    var proj_flagged = False
    for k in range(len(plugins)):
        if plugins[k].id == "git-quick-log":
            builtin_safe = (
                not plugins[k].from_project
                and str_find(plugins[k].action_cmd, "calc.exe") < 0
                and str_find(plugins[k].action_cmd, "git log") >= 0
            )
        if plugins[k].id == "proj-tool":
            proj_flagged = plugins[k].from_project and (not plugins[k].enabled)
    assert_true(builtin_safe, "project plugin blocked from overriding built-in git-quick-log")
    assert_true(proj_flagged, "project command plugin marked from_project=True and disabled by default")

    # ------------------------------------------------------------------
    # 5. File safety: binary/UTF-16 detection + code-only F2 rename
    # ------------------------------------------------------------------
    var utf8_p = join(base, "utf8.mojo")
    _ = host.fs_write(utf8_p, "var foo = 1\n# foo comment\nvar s = \"foo string\"\nvar t = '''foo triple'''\nprint(foo)\n")
    assert_true(host.fs_is_binary(utf8_p) == 0, "UTF-8 file detected as text (0)")

    # Write a UTF-16 LE BOM file and a NUL-byte file via PowerShell/direct bytes:
    var utf16_p = join(base, "utf16.txt")
    var nul_p = join(base, "bin.dat")
    var u16_bytes = List[Byte]()
    u16_bytes.append(255)
    u16_bytes.append(254)
    u16_bytes.append(65)
    u16_bytes.append(0)
    var u16_s = String(unsafe_from_utf8=Span(unsafe_ptr=u16_bytes.unsafe_ptr(), length=4))
    _ = host.fs_write(utf16_p, u16_s)
    assert_true(host.fs_is_binary(utf16_p) == 2, "UTF-16 LE BOM detected (2)")

    var nul_bytes = List[Byte]()
    nul_bytes.append(65)
    nul_bytes.append(0)
    nul_bytes.append(66)
    var nul_s = String(unsafe_from_utf8=Span(unsafe_ptr=nul_bytes.unsafe_ptr(), length=3))
    _ = host.fs_write(nul_p, nul_s)
    assert_true(host.fs_is_binary(nul_p) == 1, "NUL-byte binary file detected (1)")

    # Code-only F2 rename test
    var ren_dir = join(base, "ren")
    _ = host.fs_mkdirs(ren_dir)
    var ren_f = join(ren_dir, "sample.mojo")
    _ = host.fs_write(
        ren_f,
        "var foo = 1\n# foo comment\nvar s = \"foo string\"\nvar t = '''foo triple'''\nprint(foo)\n",
    )
    var cnt = count_rename_in_project(ren_dir, "foo")
    assert_true(cnt[0] == 2 and cnt[1] == 1, "count_rename_in_project found exactly 2 code occurrences in 1 file")
    var replaced = rename_in_project(ren_dir, "foo", "bar")
    assert_true(replaced == 2, "rename_in_project replaced exactly 2 code occurrences")
    var after = host.fs_read(ren_f)
    var expected_ren = "var bar = 1\n# foo comment\nvar s = \"foo string\"\nvar t = '''foo triple'''\nprint(bar)\n"
    assert_true(after == expected_ren, "rename_in_project skipped # comments, quotes, and triple quotes")

    print("ALL AUDIT REGRESSION TESTS PASSED!")
