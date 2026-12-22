"""Full PyCharm-style Git backend backed by the system `git` CLI."""

from std.collections import List
from src.platform import host
from src.core.util import split_lines, substr, str_strip, trim_cr, starts_with, str_find


@fieldwise_init
struct GitFile(Movable, Copyable, ImplicitlyCopyable):
    var code: String     # e.g. "M", "A", "D", "?"
    var path: String     # relative path inside repo
    var staged: Bool
    var checked: Bool    # PyCharm Commit sidebar checkbox


@fieldwise_init
struct GitCommit(Movable, Copyable, ImplicitlyCopyable):
    var hash: String
    var short_hash: String
    var subject: String
    var author: String
    var date: String
    var refs: String     # e.g. "HEAD -> main, origin/main, tag: v1.0.0"
    var is_merge: Bool


@fieldwise_init
struct GitState(Movable, Copyable):
    var is_repo: Bool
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
        List[GitFile](),
        List[String](),
        List[String](),
        List[GitCommit](),
        "",
    )


def _escape_arg(s: String) -> String:
    var out = String()
    for i in range(s.byte_length()):
        var c = Int(s.unsafe_ptr()[i])
        if c == 34:  # "
            out += "\\\""
        elif c == 10 or c == 13:
            out += " "
        else:
            out += substr(s, i, i + 1)
    return out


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


def refresh_git(root: String, branch_filter: String = "") -> GitState:
    if root.byte_length() == 0 or not host.fs_is_dir(root):
        return empty_git()
    var br_res = host.proc_run_sync("git rev-parse --abbrev-ref HEAD", root, 2000)
    if br_res[0] != 0:
        return empty_git()
    var branch = str_strip(br_res[1])
    if branch.byte_length() == 0:
        branch = "HEAD"

    # 1) Working tree status (files for Commit sidebar)
    var st_res = host.proc_run_sync("git status --porcelain", root, 2500)
    var files = List[GitFile]()
    if st_res[0] == 0 and st_res[1].byte_length() > 0:
        var lines = split_lines(st_res[1])
        for k in range(len(lines)):
            var ln = trim_cr(lines[k])
            if ln.byte_length() < 4:
                continue
            var x = Int(ln.unsafe_ptr()[0])
            var y = Int(ln.unsafe_ptr()[1])
            var rel = str_strip(substr(ln, 3, ln.byte_length()))
            if rel.byte_length() == 0:
                continue
            var code = "M"
            var staged = x != 32 and x != 63
            if x == 63 and y == 63:
                code = "?"
                staged = False
            elif x == 65 or y == 65:
                code = "A"
            elif x == 68 or y == 68:
                code = "D"
            elif x == 82:
                code = "R"
            files.append(GitFile(code, rel, staged, True))
            if len(files) >= 200:
                break

    # 2) Local & Remote branches
    var locals = List[String]()
    var lb_res = host.proc_run_sync("git branch --format=%(refname:short)", root, 2000)
    if lb_res[0] == 0 and lb_res[1].byte_length() > 0:
        var blines = split_lines(lb_res[1])
        for k in range(len(blines)):
            var b = str_strip(trim_cr(blines[k]))
            if b.byte_length() > 0:
                locals.append(b)

    var remotes = List[String]()
    var rb_res = host.proc_run_sync("git branch -r --format=%(refname:short)", root, 2000)
    if rb_res[0] == 0 and rb_res[1].byte_length() > 0:
        var rlines = split_lines(rb_res[1])
        for k in range(len(rlines)):
            var b = str_strip(trim_cr(rlines[k]))
            if b.byte_length() > 0 and str_find(b, "HEAD") < 0:
                remotes.append(b)

    # 3) Commit history log (for PyCharm Git Log)
    var commits = List[GitCommit]()
    var log_cmd = "git log -n 60 --date=format:%d.%m.%Y,%H:%M --pretty=format:%H%x1f%h%x1f%s%x1f%an%x1f%ad%x1f%D%x1f%P"
    if branch_filter.byte_length() > 0:
        log_cmd = "git log -n 60 \"" + _escape_arg(branch_filter) + "\" --date=format:%d.%m.%Y,%H:%M --pretty=format:%H%x1f%h%x1f%s%x1f%an%x1f%ad%x1f%D%x1f%P"
    var lg_res = host.proc_run_sync(log_cmd, root, 3000)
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
            # Format date "dd.mm.yyyy,HH:MM" -> "dd.mm.yyyy, HH:MM"
            var dstr = parts[4]
            var comma = str_find(dstr, ",")
            if comma > 0:
                dstr = substr(dstr, 0, comma) + ", " + substr(dstr, comma + 1, dstr.byte_length())
            commits.append(GitCommit(parts[0], parts[1], parts[2], parts[3], dstr, refs, is_merge))

    return GitState(True, branch, files^, locals^, remotes^, commits^, "")


def git_commit_files(root: String, commit_hash: String) -> List[GitFile]:
    var out = List[GitFile]()
    if root.byte_length() == 0 or commit_hash.byte_length() == 0:
        return out^
    var res = host.proc_run_sync(
        "git show --name-status --format= " + commit_hash, root, 2500
    )
    if res[0] != 0 or res[1].byte_length() == 0:
        return out^
    var lines = split_lines(res[1])
    for k in range(len(lines)):
        var ln = trim_cr(lines[k])
        if ln.byte_length() < 3:
            continue
        var tab = str_find(ln, "\t")
        if tab <= 0:
            continue
        var code = substr(ln, 0, 1)
        var rel = str_strip(substr(ln, tab + 1, ln.byte_length()))
        if rel.byte_length() > 0:
            out.append(GitFile(code, rel, True, True))
    return out^


def git_diff(root: String, rel_path: String) -> String:
    if root.byte_length() == 0 or rel_path.byte_length() == 0:
        return ""
    var res = host.proc_run_sync("git -c core.safecrlf=false diff -- \"" + _escape_arg(rel_path) + "\"", root, 2500)
    if res[0] == 0 and str_strip(res[1]).byte_length() > 0:
        return res[1]
    var res2 = host.proc_run_sync("git -c core.safecrlf=false diff --cached -- \"" + _escape_arg(rel_path) + "\"", root, 2500)
    if res2[0] == 0 and str_strip(res2[1]).byte_length() > 0:
        return res2[1]
    return "[No diff available — file may be untracked or clean]"


def git_stage_all(root: String) -> Tuple[Bool, String]:
    if root.byte_length() == 0:
        return (False, "No project open")
    var res = host.proc_run_sync("git add -A", root, 4000)
    if res[0] == 0:
        return (True, "Staged all changes")
    return (False, "git add failed: " + str_strip(res[1]))


def git_rollback_file(root: String, rel_path: String) -> Tuple[Bool, String]:
    if root.byte_length() == 0 or rel_path.byte_length() == 0:
        return (False, "Select a file to rollback")
    var res = host.proc_run_sync("git checkout -- \"" + _escape_arg(rel_path) + "\"", root, 3000)
    if res[0] == 0:
        return (True, "Rolled back " + rel_path)
    return (False, "Rollback failed: " + str_strip(res[1]))


def git_commit_checked(
    root: String, files: List[GitFile], message: String, amend: Bool
) -> Tuple[Bool, String]:
    var msg = str_strip(message)
    if root.byte_length() == 0:
        return (False, "No project open")
    if msg.byte_length() == 0:
        return (False, "Enter a commit message")
    var any_checked = False
    for k in range(len(files)):
        if files[k].checked:
            any_checked = True
            _ = host.proc_run_sync("git add -- \"" + _escape_arg(files[k].path) + "\"", root, 3000)
    if not any_checked and not amend:
        return (False, "Check at least one file to commit")
    var cmd = "git commit " + ("--amend " if amend else "") + "-m \"" + _escape_arg(msg) + "\""
    var res = host.proc_run_sync(cmd, root, 5000)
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
    var res = host.proc_run_sync("git commit -m \"" + _escape_arg(msg) + "\"", root, 5000)
    if res[0] == 0:
        return (True, "Committed: " + msg)
    var err = str_strip(res[1])
    if err.byte_length() == 0:
        err = "exit code " + String(res[0])
    return (False, "Commit failed: " + err)


def git_push(root: String) -> Tuple[Bool, String]:
    if root.byte_length() == 0:
        return (False, "No project open")
    var res = host.proc_run_sync("git push", root, 15000)
    if res[0] == 0:
        return (True, "Pushed to remote successfully")
    var err = str_strip(res[1])
    if err.byte_length() == 0:
        err = "exit code " + String(res[0])
    return (False, "Push failed: " + err)


def git_pull(root: String) -> Tuple[Bool, String]:
    if root.byte_length() == 0:
        return (False, "No project open")
    var res = host.proc_run_sync("git pull", root, 15000)
    if res[0] == 0:
        return (True, "Pulled latest changes")
    var err = str_strip(res[1])
    if err.byte_length() == 0:
        err = "exit code " + String(res[0])
    return (False, "Pull failed: " + err)
