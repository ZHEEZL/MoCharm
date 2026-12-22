"""Automated regression tests for security, Git edge cases (1-9), branches, formatter, plugins, and file safety."""

from std.collections import List
from src.platform import host
from src.core.paths import join
from src.core.util import str_find, str_strip, split_lines
from src.git.repo import (
    git_exe_path,
    win_quote_arg,
    git_repo_root,
    refresh_git,
    refresh_git_preserving,
    git_commit_checked,
    git_diff,
    git_stage_all,
    git_rollback_file,
    git_create_branch,
    git_checkout_branch,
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

    _ = host.fs_write(join(repo, "git.bat"), "@echo PWNED > PWNED.txt\r\n")
    var st0 = refresh_git(repo)
    assert_true(st0.is_repo, "refresh_git detected repo")
    assert_true(not host.fs_exists(join(repo, "PWNED.txt")), "malicious repo git.bat was NOT executed")
    _ = host.fs_remove(join(repo, "git.bat"))

    # ------------------------------------------------------------------
    # 2. Partial commit (--only), checkbox preservation, spaces & Cyrillic,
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
            st1.files[k].checked = False

    assert_true(found_cyr, "porcelain -z parsed spaces + Cyrillic path unquoted")
    assert_true(found_secret, "found pre-staged secret.txt in status")

    var st2 = refresh_git_preserving(repo, "", st1)
    var secret_still_unchecked = False
    for k in range(len(st2.files)):
        if st2.files[k].path == "secret.txt" and not st2.files[k].checked:
            secret_still_unchecked = True
    assert_true(secret_still_unchecked, "refresh_git_preserving kept secret.txt unchecked")

    var cmsg = "fix \"a & b\""
    var cres = git_commit_checked(repo, st2.files, cmsg, False)
    assert_true(cres[0], "git_commit_checked succeeded: " + cres[1])

    var last_subj = str_strip(_run_git(gexe, "log -1 --format=%s", repo))
    assert_true(last_subj == cmsg, "commit message preserved verbatim: " + last_subj)

    var committed = _run_git(gexe, "-c core.quotepath=false show --name-only --format= HEAD", repo)
    assert_true(str_find(committed, "secret.txt") < 0, "unchecked staged secret.txt was NOT committed")
    assert_true(str_find(committed, "base.mojo") >= 0, "checked base.mojo WAS committed")
    assert_true(str_find(committed, cyr_name) >= 0, "checked Cyrillic/spaces file WAS committed")

    _ = host.fs_write(join(repo, cyr_name), "def hi():\n    print(99)\n")
    var d = git_diff(repo, cyr_name)
    assert_true(str_find(d, "+    print(99)") >= 0, "git_diff worked on spaces + Cyrillic filename")

    # ------------------------------------------------------------------
    # 3. Review case 1: Delete file -> Stage All -> Commit
    # ------------------------------------------------------------------
    _ = _run_git(gexe, "restore --staged secret.txt", repo)
    _ = host.fs_remove(join(repo, "secret.txt"))
    _ = _run_git(gexe, "checkout -- " + win_quote_arg(cyr_name), repo)
    _ = host.fs_write(join(repo, "to_delete.mojo"), "var x = 1\n")
    _ = _run_git(gexe, "add to_delete.mojo", repo)
    _ = _run_git(gexe, "commit -m add_to_delete", repo)

    _ = host.fs_remove(join(repo, "to_delete.mojo"))
    var sa_res = git_stage_all(repo)
    assert_true(sa_res[0], "git_stage_all succeeded after file delete")
    var st_del = refresh_git(repo)
    var del_commit = git_commit_checked(repo, st_del.files, "remove deleted file", False)
    assert_true(del_commit[0], "case 1: delete + Stage All + commit succeeded: " + del_commit[1])
    var ls_after_del = _run_git(gexe, "ls-files to_delete.mojo", repo)
    assert_true(str_strip(ls_after_del).byte_length() == 0, "case 1: deleted file removed from HEAD")

    # ------------------------------------------------------------------
    # 4. Review case 2: `git mv old new` commits BOTH old removal and new file
    # ------------------------------------------------------------------
    _ = host.fs_write(join(repo, "old_name.mojo"), "var moved = 1\n")
    _ = _run_git(gexe, "add old_name.mojo", repo)
    _ = _run_git(gexe, "commit -m add_old_name", repo)
    _ = _run_git(gexe, "mv old_name.mojo new_name.mojo", repo)
    var st_mv = refresh_git(repo)
    var found_mv_orig = False
    for k in range(len(st_mv.files)):
        if st_mv.files[k].path == "new_name.mojo" and st_mv.files[k].orig_path == "old_name.mojo":
            found_mv_orig = True
    assert_true(found_mv_orig, "case 2: porcelain -z recorded orig_path for git mv")
    var mv_commit = git_commit_checked(repo, st_mv.files, "rename file", False)
    assert_true(mv_commit[0], "case 2: git mv commit succeeded: " + mv_commit[1])
    var tree_files = _run_git(gexe, "ls-tree --name-only HEAD", repo)
    assert_true(str_find(tree_files, "new_name.mojo") >= 0, "case 2: new_name.mojo is in HEAD")
    assert_true(str_find(tree_files, "old_name.mojo") < 0, "case 2: old_name.mojo was removed from HEAD")

    # ------------------------------------------------------------------
    # 5. Review case 3: Amend with 0 checked files must NOT sweep staged index
    # ------------------------------------------------------------------
    _ = host.fs_write(join(repo, "staged_only.txt"), "DO_NOT_SWEEP\n")
    _ = _run_git(gexe, "add staged_only.txt", repo)
    var st_am = refresh_git(repo)
    for k in range(len(st_am.files)):
        st_am.files[k].checked = False
    var am_res = git_commit_checked(repo, st_am.files, "renamed cleanly (amended)", True)
    assert_true(am_res[0], "case 3: amend with 0 checked files succeeded: " + am_res[1])
    var am_subj = str_strip(_run_git(gexe, "log -1 --format=%s", repo))
    assert_true(am_subj == "renamed cleanly (amended)", "case 3: amended commit message updated")
    var am_files = _run_git(gexe, "show --name-only --format= HEAD", repo)
    assert_true(str_find(am_files, "staged_only.txt") < 0, "case 3: staged_only.txt was NOT swept into amend")

    # ------------------------------------------------------------------
    # 6. Review case 8: Rollback after Stage All (tracked vs newly added)
    # ------------------------------------------------------------------
    _ = host.fs_write(join(repo, "base.mojo"), "def main():\n    print(999)\n")
    _ = git_stage_all(repo)
    var rb1 = git_rollback_file(repo, "base.mojo")
    assert_true(rb1[0], "case 8a: rollback staged tracked file succeeded: " + rb1[1])
    var base_after_rb = host.fs_read(join(repo, "base.mojo"))
    assert_true(str_find(base_after_rb, "print(2)") >= 0, "case 8a: base.mojo reverted to HEAD content")

    # Rollback newly added staged file (`staged_only.txt`) must unstage WITHOUT deleting from disk!
    var rb2 = git_rollback_file(repo, "staged_only.txt")
    assert_true(rb2[0], "case 8b: rollback staged new file succeeded: " + rb2[1])
    assert_true(host.fs_exists(join(repo, "staged_only.txt")), "case 8b: newly added file kept on disk")
    var idx_chk = host.proc_run_direct(gexe, "ls-files --error-unmatch staged_only.txt", repo, 2000)
    assert_true(idx_chk[0] != 0, "case 8b: newly added file was unstaged from index")
    _ = host.fs_remove(join(repo, "staged_only.txt"))

    # ------------------------------------------------------------------
    # 7. Review case 4 + Branch ops: Create branch, checkout, and MERGE_HEAD commit
    # ------------------------------------------------------------------
    var orig_br = refresh_git(repo).branch
    var cb = git_create_branch(repo, "feature/test-merge")
    assert_true(cb[0], "git_create_branch created feature/test-merge")
    _ = host.fs_write(join(repo, "feat.mojo"), "var f = 1\n")
    _ = _run_git(gexe, "add feat.mojo", repo)
    _ = _run_git(gexe, "commit -m feat_commit", repo)

    var co = git_checkout_branch(repo, orig_br)
    assert_true(co[0], "git_checkout_branch returned to " + orig_br)
    _ = host.fs_write(join(repo, "main_side.mojo"), "var m = 1\n")
    _ = _run_git(gexe, "add main_side.mojo", repo)
    _ = _run_git(gexe, "commit -m main_side_commit", repo)

    # Start a merge without auto-committing so MERGE_HEAD exists!
    _ = _run_git(gexe, "merge --no-commit --no-ff feature/test-merge", repo)
    var st_mrg = refresh_git(repo)
    var mrg_res = git_commit_checked(repo, st_mrg.files, "Merge feature/test-merge", False)
    assert_true(mrg_res[0], "case 4: commit during MERGE_HEAD succeeded: " + mrg_res[1])
    var mrg_parents = str_strip(_run_git(gexe, "log -1 --format=%P", repo))
    assert_true(str_find(mrg_parents, " ") > 0, "case 4: resulting commit is a true 2-parent merge commit")

    # ------------------------------------------------------------------
    # 8. Review case 9: Opening a subfolder of a Git repo
    # ------------------------------------------------------------------
    var sub = join(join(repo, "pkg"), "sub")
    _ = host.fs_mkdirs(sub)
    _ = host.fs_write(join(repo, "root_edit.mojo"), "var r = 7\n")
    var st_sub = refresh_git(sub)
    assert_true(st_sub.is_repo, "case 9: refresh_git works from repo subfolder")
    var sub_commit = git_commit_checked(sub, st_sub.files, "commit from subfolder", False)
    assert_true(sub_commit[0], "case 9: commit from repo subfolder succeeded: " + sub_commit[1])

    # ------------------------------------------------------------------
    # 9. Formatter preserves 2-space nested indentation
    # ------------------------------------------------------------------
    var src2 = "def f(a: Bool, b: Bool):   \n  if a:\n    if b:\n      print(1)  \n"
    var fmt2 = format_mojo(src2)
    var expected2 = "def f(a: Bool, b: Bool):\n  if a:\n    if b:\n      print(1)\n"
    assert_true(fmt2 == expected2, "format_mojo preserved 2/4/6-space indentation levels")

    # ------------------------------------------------------------------
    # 10. Plugin security: project plugin cannot override built-in ID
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
    # 11. File safety: full-file NUL detection (>8KB), UTF-16 BOM, code-only F2 rename
    # ------------------------------------------------------------------
    var utf8_p = join(base, "utf8.mojo")
    _ = host.fs_write(utf8_p, "var foo = 1\n# foo comment\nvar s = \"foo string\"\nvar t = '''foo triple'''\nprint(foo)\n")
    assert_true(host.fs_is_binary(utf8_p) == 0, "UTF-8 file detected as text (0)")

    var utf16_p = join(base, "utf16.txt")
    var u16_bytes = List[Byte]()
    u16_bytes.append(255)
    u16_bytes.append(254)
    u16_bytes.append(65)
    u16_bytes.append(0)
    var u16_s = String(unsafe_from_utf8=Span(unsafe_ptr=u16_bytes.unsafe_ptr(), length=4))
    _ = host.fs_write(utf16_p, u16_s)
    assert_true(host.fs_is_binary(utf16_p) == 2, "UTF-16 LE BOM detected (2)")

    # NUL byte at 12 KB (past the old 8 KB limit!)
    var late_nul_p = join(base, "late_nul.bin")
    var big = List[Byte](length=12288, fill=65)
    big[12000] = 0
    var big_s = String(unsafe_from_utf8=Span(unsafe_ptr=big.unsafe_ptr(), length=12288))
    _ = host.fs_write(late_nul_p, big_s)
    assert_true(host.fs_is_binary(late_nul_p) == 1, "case 6: NUL byte past 8KB (at 12KB) detected (1)")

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
