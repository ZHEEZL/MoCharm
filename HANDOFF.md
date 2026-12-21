# HANDOFF — moJoJo

State as of 2026-12-22. Read this before touching anything.

## v0.3 — Code Intelligence (done, commits e67f0bb..436a36c)

- `src/language/index.mojo`: `Symbol(name, kind, path, line, signature, doc)`;
  `index_project(root)`, `index_file(path)`, `index_text(text, path)` (in-memory buffer),
  `find_symbol`, `completions(prefix)`, `word_at(text, pos)`. Signatures are cut at the
  last `:` outside parentheses, so `def add(a: Int, b: Int) -> Int` stays whole.
- `src/language/format.mojo`: `format_mojo(text)` — whitespace-only formatter (tabs to
  4 spaces, indent rounded to 4, trailing spaces stripped, blank runs collapsed).
  The port has NO `mojo format` binary: `mojo format` fails with "unable to resolve
  Mojo formatter in PATH". Do not wire Ctrl+Shift+I to `mojo format`.
- `src/language/imports.mojo`: `import_diagnostics(root, path, text)` — unresolved
  `from x import y` / `import x` become warnings; `std.*`, the project root, its parent
  (project opened on `src`) and the importing file's folder are resolved.
- `src/compiler/diagnostics.mojo`: `Diag` now carries `fix_text, fix_line, fix_col,
  fix_end_line, fix_end_col` from the JSON `fixIts` (the compiler writes `end` before
  `start`; `_parse_fix` accepts either order). `parse_diagnostics` handles both JSON
  (ANSI-wrapped) and text lines.
- `src/compiler/runner.mojo`: `run_file_command` puts `--diagnostic-format json` BEFORE
  the file — after the file, `mojo run` passes it to the program as an argument.
  `build_command` appends it after `-o <exe>`. `check_command` exists (unused so far).
- `src/editor/scintilla.mojo`: `configure_diagnostics(th)`, `clear_diagnostics(len)`,
  `mark_diagnostic(start, len, severity)` — indicators 0 (error) and 1 (warning),
  `INDIC_SQUIGGLE`. Constants verified against `build/Scintilla.h`.
- `src/ui/model.mojo`: `POPUP_RENAME = 9`, `POPUP_SIG = 10`, actions
  `A_FIND_USAGES = 146`, `A_RENAME_OPEN/FIELD/APPLY/CLOSE = 147..150`,
  `A_FORMAT_DOC = 151`, `A_QUICK_FIX = 152`.
- `src/ui/app.mojo`: `_complete_open/_complete_pick/_complete_move/_draw_complete`,
  `_goto_definition`, `_hover_doc`, `_find_usages`, `_open_rename/_apply_rename/_draw_rename`,
  `_format_document`, `_sig_after_char/_sig_arg_index/_draw_sig`, `_quick_fix`,
  `_all_diags`, `_refresh_import_diags`, `_apply_diag_marks`, `_project_root`.
  `import_diags` is a second list; PROBLEMS, squiggles and click-to-jump use `_all_diags()`.
- Shortcuts: Ctrl+Space complete, F12 go to definition, Shift+F12 find usages, Ctrl+K hover,
  F2 rename, Ctrl+Shift+I format, Ctrl+. quick fix. F2, F12, Ctrl+K, Ctrl+I, Ctrl+.
  are in `mc_is_global_shortcut` (native/mc_gfx.cpp) so Scintilla does not swallow them.
- `scripts/sendinput.ps1`: `f2`, `period` (0xBE), `comma` (0xBC) added. Sequences are
  separated by `|`, not commas. A bare `.` is NOT a key name — use `period`.
- Verified live: autocomplete `parse_diag` -> `parse_diagnostics`; hover card; F12 jumps to
  `diagnostics.mojo:48`; Shift+F12 lists 5 usages; F2 rename rewrote `helper` -> `compute`
  in two files on disk; Ctrl+Shift+I formatted a messy buffer; signature card showed
  `def add(a: Int, b: Int) -> Int` with `arg 1`; JSON diagnostics gave 2 errors and red
  squiggles in the editor; Ctrl+. replaced `helpr` with `helper`; import analysis showed
  2 warnings for `nosuch` and `missing.mod` and none for `lib` / `std.collections`.

Known limits in v0.3:
- The index is a lightweight declaration scanner, not a semantic analyzer. Completions are
  project symbols by prefix (no type-aware member completion).
- Rename is whole-word text replacement across the project folder, no scope analysis.
- Quick fixes only work from the last compile/run diagnostics; no background compile.
- `mojo format` is unavailable in the port; the built-in formatter is whitespace-only.

Test hygiene: `%APPDATA%\moJoJo\session.cfg` and `recovery\` persist between runs. Delete
them before a UI test that expects a single tab, or the old tabs come back and input lands
in the wrong file.

## What works right now (verified)

- `.\build.ps1` builds `build\bin\mojojo_host.dll` and `build\bin\moJoJo.exe` (~20 s total).
  App compile alone is ~10–24 s with `-O2`.
- `build\bin\moJoJo.exe` starts, restores the last session (`%APPDATA%\moJoJo\session.cfg`),
  and opens a window titled `hello.mojo - demo - moJoJo` with the demo project.
- Idle working set measured at ~57 MB.
- Editor: Scintilla 5.7, Mojo lexer in `src/editor/lexer.mojo`, tabs, dirty markers, save/save-as.
- Run/Build/Run EXE/Stop via `cmd.exe` child processes (`native/mc_sys.cpp`, job objects + pipes).
- Diagnostics: `src/compiler/diagnostics.mojo` parses `file:line:col: error|warning|note: msg`;
  clicking a row in PROBLEMS jumps to the line.
- Build output: `mojo build <file> -o <project>\build\<stem>.exe` with `-O0 -g1` (Debug) or `-O3`
  (Release); runtime DLLs are copied next to the exe from the SDK's `out\native`.
- Settings dialog: theme, editor font, font size, SDK path, auto-detect, configuration.

## Verified compiler facts (from `mojo build --help`)

- `--emit <exe|llvm|asm|llvm-bitcode|object|shared-lib|air>` — LLVM IR and asm viewers can be
  built on `--emit llvm` / `--emit asm` without new compiler work.
- `-O0..-O3`, `-g0/-g1/-g2`, `-I <path>`, `-D KEY=VALUE`, `-j`, `--diagnostic-format text|json`,
  `-Xlinker <arg>`, `--target-triple`, `--target-cpu`, `--target-features`, `--target-accelerator`.
- `mojo format`, `mojo doc`, `mojo demangle`, `mojo precompile`, `mojo debug` exist as commands.
- The launcher `mojo.cmd` needs `out\native` beside it; `detect_sdk` in `src/compiler/sdk.mojo`
  resolves `mojo.cmd` from settings, `MOJO_HOME`, PATH, then the dev fallback path.

## Known gaps / bugs to fix next

1. **Find/replace is done** (commit 70f2d8f, extended in e549794): Ctrl+F / Ctrl+H bar,
   case toggle (`Aa`), regex toggle (`.*`), Prev/Next, Replace, Replace All,
   Enter/Shift+Enter, F3, ESC. Search flags: `SCS_CASEINSENSITIVE` = 0x4 (so "Aa" on means
   no flag), `SCS_REGEXP` = 0x200000. Uses `mc_sci_search`, `mc_sci_replace_one`,
   `mc_sci_replace_all`.
2. **Go to Line is done** (e549794): Ctrl+G, digits only, clamps to line count.
   `POPUP_GOTO` is a popup surface; `focus_main()` must be called AFTER `popup_show()`
   or typing lands in the popup window.
3. **Editor scrollbars are light on the dark theme — separate task.** Verified by pixel
   sampling (149,149,149 band): the Scintilla 5.7 build in `third_party/scintilla` has no
   dark mode (no DarkMode strings in the DLL). `SetWindowTheme(g.sci, L"DarkMode_Explorer")`,
   `SetPreferredAppMode(1)` (also tried before window creation) and DWM dark attributes all
   left the scrollbar at 149,149,149. Do not claim it is fixed. Options: a Scintilla build
   with dark mode, or hide the native scrollbars and draw our own.
4. **v0.1 editor features are done** (verified in the running window, not just wired):
   folding by indentation (`compute_fold_levels` in `src/editor/lexer.mojo`) and click on
   the fold marker toggles it; brace matching highlight updates as the caret moves;
   auto-close brackets and Enter between a pair; auto-indent on Enter (Scintilla's
   SCI_SETTABINDENTS does it, do not add it again); multiple cursors (Ctrl+Click);
   CRLF/LF per tab; drag tabs; external file change detection; split view; minimap.
   Notes: `mc_sci_add_text` suppresses notifications while inserting (otherwise the app
   treats its own text as typing and recurses); `mc_sci_clear` must send an ANSI empty
   string (a wide `L""` literal is a no-op); `SCI_SETREADONLY` is per document, so the
   minimap is disabled with `EnableWindow(FALSE)` instead.
   All Scintilla message constants were re-verified against `Scintilla.h` (commit 29732f7);
   `scripts/verify_scintilla_consts.ps1` re-runs that check.
   `scripts/sci_text.ps1 -ProcessId <pid>` dumps every view's text for tests.
5. **v0.2 is done** (commits 31215e0, ba24961, 00a4fc0, 1b63497, c436b0d):
   - Welcome window is its own top-level window (surface 2, `moJoJoWelcomeWindow`);
     main window is created hidden and shown when a project/tab opens; closing the
     last tab returns to the welcome window. Popups anchor to the visible window.
   - Global search: Ctrl+Shift+F, SEARCH tab, `src/workspace/search.mojo`.
   - Terminal: ConPTY in the TERMINAL tab (`mc_term_*` in `native/mc_sys.cpp`).
     `mc_term_stop` must call `ClosePseudoConsole` BEFORE joining the reader thread.
     Output is ANSI-stripped by `strip_ansi()` in `src/core/util.mojo`.
   - Themes: Dark, Light, Midnight, Nord, Solar + custom accent (settings `accent=`).
   - Crash recovery: `session.lock` + `recovery/buf-N.txt` + `meta.txt`; autosave
     every ~3 s; on start, a surviving lock triggers `_recover_after_crash()`.
6. **Terminal is minimal** — single-line input, no arrow-key history, no resize.
7. **Settings dialog** has no full custom palette editor; accent colour only.
8. **Diagnostics path normalization** (`_norm_path`) prefixes cwd for relative paths; verify with
   paths that contain spaces.
9. `src/ai`, `src/git`, `src/debugger`, `src/profiler`, `src/plugins`, `src/terminal`,
   `src/graphics` (only canvas) are empty `__init__.mojo` placeholders.
   `src/language` is populated (index, format, imports).
10. Compiler warnings in `src/editor/lexer.mojo` (unused `expect`, deprecated `p[j]`) — harmless,
   clean up when touching the lexer.
11. `build\demo\hello.mojo` is the scratch demo project (git-ignored) and may contain test edits.

## Multi-view Scintilla (split + minimap)

`native/mc_sys.cpp` hosts three Scintilla windows: main (`g.sci`, id 1001), split (`g.sci2`,
id 1002) and minimap (`g.sci3`, id 1003). The split and minimap views share the main document
via `SCI_GETDOCPOINTER` / `SCI_ADDREFDOCUMENT` / `SCI_SETDOCPOINTER`.

- `mc_sci_target(0|1|2)` selects which view the following `mc_sci_*` calls act on.
- `sci_t()` returns the selected view; never use `g.sci` directly in new code.
- Styles are per view, so the minimap sets its own tiny styles; the lexer pass is applied to
  all three views in `App.refresh_lex`.
- The minimap is read-only, has no margins/caret line, and uses `SCI_SETZOOM -8`.

## Architecture map

- `src/main.mojo` → `run_app()` in `src/ui/app.mojo`.
- `App` struct holds all state; `draw()` rebuilds `hits` (click regions) each frame and emits a
  display list to surface 0. Popups/menus/settings use surface 1 (`draw_popup`).
- `src/platform/host.mojo` is the only FFI boundary: every `mc_*` function is a direct C call
  through `mojojo_host.lib` (`-Xlinker build\bin\mojojo_host.lib`).
- `native/mc_gfx.cpp`: window, message pump, D2D/DWrite display list, popup surface, Scintilla
  child window hosting, event queue.
- `native/mc_sys.cpp`: Scintilla messages, child processes, dialogs, clipboard, filesystem,
  settings dir (`%APPDATA%\moJoJo`).
- `src/ui/model.mojo`: layout constants and all action ids (`A_*`). New UI actions go here first.

## Testing UI without a human

Do not use `SendKeys`: it delivers characters as `VK_PACKET` (231), so Ctrl+letter
shortcuts never reach the app. Use the two scripts in `scripts/`:

```powershell
# real virtual-key input: ctrl+f, text:Hello, enter, esc, tab, f3, ctrl+h, shift+enter ...
powershell -File scripts\sendinput.ps1 -ProcessId <pid> -Sequence "ctrl+h|text:Hello|tab|text:Hi|enter"
# click the centre of a hit region from the UI dump (DPI-aware)
powershell -File scripts\click_hit.ps1 -ProcessId <pid> -Action 119
```

`MOJOJO_UI_DUMP=<path>` makes the app write window size, editor rect, hit regions and
popup geometry every frame; `MOJOJO_KEYLOG=<path>` is not compiled in any more (it was a
temporary diagnostic and was removed).

Note: the test shell is DPI-unaware, so `click_hit.ps1` calls `SetProcessDPIAware` before
reading window coordinates. Without it clicks land at 1/1.75 of the intended position.

## How to add a UI action

1. Add `A_*` id in `src/ui/model.mojo`.
2. Handle it in `App._dispatch` (`src/ui/app.mojo`).
3. Emit a `Hit(x, y, w, h, A_*, arg)` in `draw()` (or `_pbtn`/`_field` for popups).
4. Add a menu entry in `_menu_items` and/or a shortcut in `_on_key`.

## Build / test commands

```powershell
.\build.ps1                     # full build
.\build.ps1 -HostOnly           # C++ host only
.\build\bin\moJoJo.exe         # run
powershell -File scripts\screenshot.ps1 -ProcessId <pid> -Out build\shot.png
```

UI dump for automated checks: set `MOJOJO_UI_DUMP=build\ui_dump.txt` before launching; the app
writes window size, editor rect, hit regions and popup geometry every frame.

## Rules

- Do not edit `D:\projects\mojo` (the compiler repo) from this project.
- Keep the C++ host minimal; new logic goes in Mojo.
- Do not claim test results that were not actually run.
