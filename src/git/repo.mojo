"""Full PyCharm-style Git backend backed by direct `git.exe` invocation (no cmd.exe)."""

from std.collections import List
from src.platform import host
from src.core.paths import join
from src.core.util import split_lines, substr, str_strip, trim_cr, starts_with, str_find


@fieldwise_init
struct GitFile(Movable, Copyable, ImplicitlyCopyable):
    var code: String       # e.g. "M", "A", "D", "R", "C", "?"
    var path: String       # relative path from repo toplevel (exact UTF-8, unquoted)
    var orig_path: String  # non-empty for renames/copies (R/C)
    var staged: Bool
    var checked: Bool      # PyCharm Commit sidebar checkbox


@fieldwise_init
struct GitCommit(Movable, Copyable, ImplicitlyCopyable):
    var hash: String
    var short_hash: String
    var subject: String
    var author: String
    var date: String
    var refs: String       # e.g. "HEAD -> main, origin/main, tag: v1.0.0"
    var parents: String    # space-separated parent full hashes
    var is_merge: Bool


@fieldwise_init
struct GitState(Movable, Copyable):
    var is_repo: Bool
    var repo_root: String  # exact `git rev-parse --show-toplevel` (Windows slashes)
    var branch: String
    var files: List[GitFile]
    var local_branches: List[String]
    var remote_branches: List[String]
    var commits: List[GitCommit]
    var message: String


def empty_git() -> GitState:
    return GitState(
        False,
        "",
        "",
        List[GitFile](),
        List[String](),
        List[String](),
        List[GitCommit](),
        "",
    )


def git_exe_path() -> String:
    """Resolve `git.exe` strictly from PATH / standard install dirs (never CWD)."""
    var w = host.which("git.exe")
    if w.byte_length() > 0:
        return w
    var pf = host.getenv("ProgramFiles")
    if pf.byte_length() > 0:
        var cand = join(join(join(pf, "Git"), "cmd"), "git.exe")
        if host.fs_exists(cand):
            return cand
    var pf86 = host.getenv("ProgramFiles(x86)")
    if pf86.byte_length() > 0:
        var cand = join(join(join(pf86, "Git"), "cmd"), "git.exe")
        if host.fs_exists(cand):
            return cand
    return String()


def win_quote_arg(s: String) -> String:
    """Quote a single argument for Win32 CommandLineToArgvW (direct CreateProcessW)."""
    var out = String("\"")
    var bs = 0
    var n = s.byte_length()
    for i in range(n):
        var c = Int(s.unsafe_ptr()[i])
        if c == 92:  # '\'
            bs += 1
        elif c == 34:  # '"'
            for _ in range(bs * 2 + 1):
                out += "\\"
            out += "\""
            bs = 0
        else:
            for _ in range(bs):
                out += "\\"
            bs = 0
            out += substr(s, i, i + 1)
    for _ in range(bs * 2):
        out += "\\"
    out += "\""
    return out^


def _to_win_slashes(s: String) -> String:
    var out = String()
    var n = s.byte_length()
    for i in range(n):
        if Int(s.unsafe_ptr()[i]) == 47:
            out += "\\"
        else:
            out += substr(s, i, i + 1)
    return out^


def git_repo_root(cwd: String) -> String:
    """Resolve the true Git work-tree root via `git rev-parse --show-toplevel`."""
    if cwd.byte_length() == 0 or not host.fs_is_dir(cwd):
        return String()
    var git_exe = git_exe_path()
    if git_exe.byte_length() == 0:
        return String()
    var r = host.proc_run_direct(git_exe, "rev-parse --show-toplevel", cwd, 2500)
    if r[0] != 0:
        return String()
    var top = str_strip(r[1])
    if top.byte_length() == 0:
        return String()
    return _to_win_slashes(top)


def _split_sep(line: String, sep_byte: Int) -> List[String]:
    var out = List[String]()
    var n = line.byte_length()
    var s = 0
    for i in range(n):
        if Int(line.unsafe_ptr()[i]) == sep_byte:
            out.append(substr(line, s, i))
            s = i + 1
    out.append(substr(line, s, n))
    return out^


def _split_nul_bytes(buf: List[Byte], length: Int) -> List[String]:
    var out = List[String]()
    var s = 0
    var lim = min(length, len(buf))
    for i in range(lim):
        if buf[i] == 0:
            if i > s:
                out.append(String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr() + s, length=i - s)))
            else:
                out.append(String())
            s = i + 1
    if s < lim:
        out.append(String(unsafe_from_utf8=Span(unsafe_ptr=buf.unsafe_ptr() + s, length=lim - s)))
    return out^


def _write_temp_msg(msg: String) -> String:
    var path = join(host.fs_temp_dir(), "mojojo_commit_msg_" + String(host.time_ms()) + ".txt")
    if host.fs_write(path, msg):
        return path
    return String()


def refresh_git(root: String, branch_filter: String = "") -> GitState:
    if root.byte_length() == 0 or not host.fs_is_dir(root):
        return empty_git()
    var git_exe = git_exe_path()
    if git_exe.byte_length() == 0:
        return empty_git()

    var top = git_repo_root(root)
    if top.byte_length() == 0:
        return empty_git()

    var br_res = host.proc_run_direct(git_exe, "rev-parse --abbrev-ref HEAD", top, 2500)
    var branch: String
    if br_res[0] == 0:
        branch = str_strip(br_res[1])
    else:
        var sym = host.proc_run_direct(git_exe, "symbolic-ref --short HEAD", top, 2000)
        branch = str_strip(sym[1]) if sym[0] == 0 else "main"
    if branch.byte_length() == 0:
        branch = "HEAD"

    # 1) Working tree status using --porcelain -z (handles spaces, Cyrillic & renames cleanly)
    var st_res = host.proc_run_direct_bytes(
        git_exe, "-c core.quotepath=false status --porcelain -z", top, 3000
    )
    var files = List[GitFile]()
    if st_res[0] == 0 and st_res[2] > 0:
        var recs = _split_nul_bytes(st_res[1], st_res[2])
        var idx = 0
        while idx < len(recs):
            var rec = recs[idx]
            idx += 1
            if rec.byte_length() < 4:
                continue
            var x = Int(rec.unsafe_ptr()[0])
            var y = Int(rec.unsafe_ptr()[1])
            var rel = substr(rec, 3, rec.byte_length())
            var orig = String()
            # For renames/copies in porcelain -z, the next NUL record is orig_path.
            if x == 82 or x == 67 or y == 82 or y == 67:
                if idx < len(recs):
                    orig = recs[idx]
                    idx += 1
            if rel.byte_length() == 0:
                continue
            var code = "M"
            var staged = x != 32 and x != 63
            if x == 63 and y == 63:
                code = "?"
                staged = False
            elif x == 82 or y == 82:
                code = "R"
            elif x == 67 or y == 67:
                code = "C"
            elif x == 65 or y == 65:
                code = "A"
            elif x == 68 or y == 68:
                code = "D"
            files.append(GitFile(code, rel, orig, staged, True))
            if len(files) >= 200:
                break

    # 2) Local & Remote branches
    var locals = List[String]()
    var lb_res = host.proc_run_direct(git_exe, "branch --format=%(refname:short)", top, 2500)
    if lb_res[0] == 0 and lb_res[1].byte_length() > 0:
        var blines = split_lines(lb_res[1])
        for k in range(len(blines)):
            var b = str_strip(trim_cr(blines[k]))
            if b.byte_length() > 0:
                locals.append(b)

    var remotes = List[String]()
    var rb_res = host.proc_run_direct(git_exe, "branch -r --format=%(refname:short)", top, 2500)
    if rb_res[0] == 0 and rb_res[1].byte_length() > 0:
        var rlines = split_lines(rb_res[1])
        for k in range(len(rlines)):
            var b = str_strip(trim_cr(rlines[k]))
            if b.byte_length() > 0 and str_find(b, "/") > 0 and str_find(b, "HEAD") < 0:
                remotes.append(b)

    # 3) Commit history log (for PyCharm Git Log)
    var commits = List[GitCommit]()
    var log_args = String(
        "log -n 60 --date=format:%d.%m.%Y,%H:%M --pretty=format:%H%x1f%h%x1f%s%x1f%an%x1f%ad%x1f%D%x1f%P"
    )
    if branch_filter.byte_length() > 0 and not starts_with(branch_filter, "-"):
        log_args = (
            "log -n 60 " + win_quote_arg(branch_filter)
            + " --date=format:%d.%m.%Y,%H:%M --pretty=format:%H%x1f%h%x1f%s%x1f%an%x1f%ad%x1f%D%x1f%P"
        )
    var lg_res = host.proc_run_direct(git_exe, log_args, top, 3500)
    if lg_res[0] == 0 and lg_res[1].byte_length() > 0:
        var clines = split_lines(lg_res[1])
        for k in range(len(clines)):
            var ln = trim_cr(clines[k])
            if ln.byte_length() == 0:
                continue
            var parts = _split_sep(ln, 31)
            if len(parts) < 5:
                continue
            var refs = parts[5] if len(parts) > 5 else ""
            var parents = str_strip(parts[6]) if len(parts) > 6 else ""
            var is_merge = str_find(parents, " ") > 0
            var dstr = parts[4]
            var comma = str_find(dstr, ",")
            if comma > 0:
                dstr = substr(dstr, 0, comma) + ", " + substr(dstr, comma + 1, dstr.byte_length())
            commits.append(GitCommit(parts[0], parts[1], parts[2], parts[3], dstr, refs, parents, is_merge))

    return GitState(True, top, branch, files^, locals^, remotes^, commits^, "")


def refresh_git_preserving(root: String, branch_filter: String, prev: GitState) -> GitState:
    var fresh = refresh_git(root, branch_filter)
    var old_n = len(prev.files)
    for k in range(len(fresh.files)):
        var p = fresh.files[k].path
        for j in range(old_n):
            if prev.files[j].path == p:
                fresh.files[k].checked = prev.files[j].checked
                break
    return fresh^


def git_local_upstream(local_branch: String, remotes: List[String]) -> String:
    """Return matching remote tracking label (e.g. `origin/main`) if present."""
    var suf = "/" + local_branch
    for k in range(len(remotes)):
        var r = remotes[k]
        var n = r.byte_length()
        var m = suf.byte_length()
        if n > m and substr(r, n - m, n) == suf:
            return r
    return String()


def git_commit_files(root: String, commit_hash: String) -> List[GitFile]:
    var out = List[GitFile]()
    if root.byte_length() == 0 or commit_hash.byte_length() == 0 or starts_with(commit_hash, "-"):
        return out^
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return out^
    var res = host.proc_run_direct_bytes(
        git_exe,
        "-c core.quotepath=false show --name-status -z --format= " + win_quote_arg(commit_hash),
        top,
        3000,
    )
    if res[0] != 0 or res[2] <= 0:
        return out^
    var toks = _split_nul_bytes(res[1], res[2])
    var i = 0
    while i + 1 < len(toks):
        var st = str_strip(toks[i])
        i += 1
        if st.byte_length() == 0:
            continue
        var code = substr(st, 0, 1)
        var rel = toks[i]
        var orig = String()
        i += 1
        # Renames/copies emit: R100\0old\0new\0
        if (code == "R" or code == "C") and i < len(toks):
            orig = rel
            rel = toks[i]
            i += 1
        if rel.byte_length() > 0:
            out.append(GitFile(code, rel, orig, True, True))
    return out^


def git_diff(root: String, rel_path: String) -> String:
    if root.byte_length() == 0 or rel_path.byte_length() == 0:
        return ""
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return "[git.exe not found or not a Git repository]"
    var q = win_quote_arg(rel_path)
    var res = host.proc_run_direct(
        git_exe, "-c core.quotepath=false -c core.safecrlf=false diff -- " + q, top, 3000
    )
    if res[0] == 0 and str_strip(res[1]).byte_length() > 0:
        return res[1]
    var res2 = host.proc_run_direct(
        git_exe, "-c core.quotepath=false -c core.safecrlf=false diff --cached -- " + q, top, 3000
    )
    if res2[0] == 0 and str_strip(res2[1]).byte_length() > 0:
        return res2[1]
    return "[No diff available — file may be untracked or clean]"


def git_stage_all(root: String) -> Tuple[Bool, String]:
    if root.byte_length() == 0:
        return (False, "No project open")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")
    var res = host.proc_run_direct(git_exe, "add -A", top, 4000)
    if res[0] == 0:
        return (True, "Staged all changes")
    return (False, "git add failed: " + str_strip(res[1]))


def git_rollback_file(root: String, rel_path: String) -> Tuple[Bool, String]:
    """Safely rollback a modified/staged file without ever deleting newly-added files."""
    if root.byte_length() == 0 or rel_path.byte_length() == 0:
        return (False, "Select a file to rollback")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")
    var q = win_quote_arg(rel_path)
    var in_head = (
        host.proc_run_direct(git_exe, "cat-file -e " + win_quote_arg("HEAD:" + rel_path), top, 2500)[0]
        == 0
    )
    if in_head:
        var res = host.proc_run_direct(
            git_exe, "restore --source=HEAD --staged --worktree -- " + q, top, 3500
        )
        if res[0] == 0:
            return (True, "Rolled back " + rel_path)
        return (False, "Rollback failed: " + str_strip(res[1]))
    # File is NOT in HEAD: check if it is staged (newly added). Unstage ONLY — never delete from disk!
    var in_index = host.proc_run_direct(git_exe, "ls-files --error-unmatch -- " + q, top, 2500)[0] == 0
    if in_index:
        var res2 = host.proc_run_direct(git_exe, "restore --staged -- " + q, top, 3500)
        if res2[0] == 0:
            return (True, "Unstaged new file " + rel_path + " (kept on disk)")
        return (False, "Unstage failed: " + str_strip(res2[1]))
    return (False, "Untracked file has no Git history to rollback")


def git_commit_checked(
    root: String, files: List[GitFile], message: String, amend: Bool
) -> Tuple[Bool, String]:
    var msg = str_strip(message)
    if root.byte_length() == 0:
        return (False, "No project open")
    if msg.byte_length() == 0:
        return (False, "Enter a commit message")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")

    var checked_paths = List[String]()
    var untracked_paths = List[String]()
    for k in range(len(files)):
        if files[k].checked and files[k].path.byte_length() > 0:
            if files[k].orig_path.byte_length() > 0:
                checked_paths.append(files[k].orig_path)
            checked_paths.append(files[k].path)
            if files[k].code == "?":
                untracked_paths.append(files[k].path)

    if len(checked_paths) == 0 and not amend:
        return (False, "Check at least one file to commit")

    var msg_file = _write_temp_msg(msg)
    if msg_file.byte_length() == 0:
        return (False, "Failed to write temporary commit message file")

    var in_merge = host.proc_run_direct(git_exe, "rev-parse --verify -q MERGE_HEAD", top, 2000)[0] == 0
    var has_head = host.proc_run_direct(git_exe, "rev-parse --verify -q HEAD", top, 2000)[0] == 0

    var path_args = String()
    for k in range(len(checked_paths)):
        if k > 0:
            path_args += " "
        path_args += win_quote_arg(checked_paths[k])

    if in_merge:
        # Git forbids partial commits (`--only -- <paths>`) during a merge;
        # stage checked changes into the index and commit the merge cleanly.
        if len(checked_paths) > 0:
            var add_m = host.proc_run_direct(git_exe, "add -A -- " + path_args, top, 4000)
            if add_m[0] != 0:
                _ = host.fs_remove(msg_file)
                return (False, "git add failed: " + str_strip(add_m[1]))
        var mres = host.proc_run_direct(git_exe, "commit -F " + win_quote_arg(msg_file), top, 6000)
        _ = host.fs_remove(msg_file)
        if mres[0] == 0:
            return (True, "Committed merge: " + msg)
        var merr = str_strip(mres[1])
        if merr.byte_length() == 0:
            merr = "exit code " + String(mres[0])
        return (False, "Merge commit failed: " + merr)

    # Only run `git add` for untracked (`?`) checked files so already-deleted/staged
    # files never trigger `pathspec did not match`.
    if len(untracked_paths) > 0:
        var uargs = String()
        for k in range(len(untracked_paths)):
            if k > 0:
                uargs += " "
            uargs += win_quote_arg(untracked_paths[k])
        var add_res = host.proc_run_direct(git_exe, "add -- " + uargs, top, 4000)
        if add_res[0] != 0:
            _ = host.fs_remove(msg_file)
            return (False, "git add failed: " + str_strip(add_res[1]))

    var cmd_args = String("commit ")
    if amend:
        cmd_args += "--amend "
    if len(checked_paths) > 0:
        if has_head:
            cmd_args += "--only -F " + win_quote_arg(msg_file) + " -- " + path_args
        else:
            # Unborn branch: ensure all checked tracked/modified/deleted changes are staged
            # and unstage unchecked files before the initial commit.
            _ = host.proc_run_direct(git_exe, "add -A -- " + path_args, top, 4000)
            for k in range(len(files)):
                if not files[k].checked and files[k].staged:
                    _ = host.proc_run_direct(
                        git_exe, "rm --cached -- " + win_quote_arg(files[k].path), top, 2500
                    )
            cmd_args += "-F " + win_quote_arg(msg_file)
    else:
        # Amend with 0 checked files: keep `--only` so unrelated staged index entries
        # are NOT swept into the amended commit!
        cmd_args += "--only -F " + win_quote_arg(msg_file)

    var res = host.proc_run_direct(git_exe, cmd_args, top, 6000)
    _ = host.fs_remove(msg_file)
    if res[0] == 0:
        return (True, "Committed: " + msg)
    var err = str_strip(res[1])
    if err.byte_length() == 0:
        err = "exit code " + String(res[0])
    return (False, "Commit failed: " + err)


def git_commit(root: String, message: String) -> Tuple[Bool, String]:
    var msg = str_strip(message)
    if root.byte_length() == 0:
        return (False, "No project open")
    if msg.byte_length() == 0:
        return (False, "Enter a commit message")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")
    var msg_file = _write_temp_msg(msg)
    if msg_file.byte_length() == 0:
        return (False, "Failed to write temporary commit message file")
    var res = host.proc_run_direct(git_exe, "commit -F " + win_quote_arg(msg_file), top, 6000)
    _ = host.fs_remove(msg_file)
    if res[0] == 0:
        return (True, "Committed: " + msg)
    var err = str_strip(res[1])
    if err.byte_length() == 0:
        err = "exit code " + String(res[0])
    return (False, "Commit failed: " + err)


def git_checkout_branch(root: String, branch: String) -> Tuple[Bool, String]:
    var b = str_strip(branch)
    if root.byte_length() == 0 or b.byte_length() == 0 or starts_with(b, "-"):
        return (False, "Invalid branch name")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")
    var res = host.proc_run_direct(git_exe, "checkout " + win_quote_arg(b), top, 5000)
    if res[0] == 0:
        return (True, "Switched to " + b)
    return (False, "Checkout failed: " + str_strip(res[1]))


def git_create_branch(root: String, name: String) -> Tuple[Bool, String]:
    var b = str_strip(name)
    if root.byte_length() == 0 or b.byte_length() == 0 or starts_with(b, "-"):
        return (False, "Enter a valid branch name")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")
    var res = host.proc_run_direct(git_exe, "checkout -b " + win_quote_arg(b), top, 5000)
    if res[0] == 0:
        return (True, "Created and switched to branch " + b)
    return (False, "Create branch failed: " + str_strip(res[1]))


def git_checkout_remote(root: String, remote_branch: String) -> Tuple[Bool, String]:
    var rb = str_strip(remote_branch)
    if root.byte_length() == 0 or rb.byte_length() == 0 or starts_with(rb, "-"):
        return (False, "Invalid remote branch")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")
    var res = host.proc_run_direct(git_exe, "checkout --track " + win_quote_arg(rb), top, 5000)
    if res[0] == 0:
        return (True, "Checked out " + rb)
    # If local branch already exists, switch to it directly.
    var slash = str_find(rb, "/")
    if slash > 0 and slash + 1 < rb.byte_length():
        var local_name = substr(rb, slash + 1, rb.byte_length())
        var res2 = host.proc_run_direct(git_exe, "checkout " + win_quote_arg(local_name), top, 5000)
        if res2[0] == 0:
            return (True, "Switched to " + local_name)
    return (False, "Checkout remote failed: " + str_strip(res[1]))


def git_push(root: String) -> Tuple[Bool, String]:
    if root.byte_length() == 0:
        return (False, "No project open")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")
    var res = host.proc_run_direct(git_exe, "push", top, 15000)
    if res[0] == 0:
        return (True, "Pushed to remote successfully")
    var err = str_strip(res[1])
    if err.byte_length() == 0:
        err = "exit code " + String(res[0])
    return (False, "Push failed: " + err)


def git_pull(root: String) -> Tuple[Bool, String]:
    if root.byte_length() == 0:
        return (False, "No project open")
    var git_exe = git_exe_path()
    var top = git_repo_root(root)
    if git_exe.byte_length() == 0 or top.byte_length() == 0:
        return (False, "git.exe not found or not a Git repository")
    var res = host.proc_run_direct(git_exe, "pull", top, 15000)
    if res[0] == 0:
        return (True, "Pulled latest changes")
    var err = str_strip(res[1])
    if err.byte_length() == 0:
        err = "exit code " + String(res[0])
    return (False, "Pull failed: " + err)
