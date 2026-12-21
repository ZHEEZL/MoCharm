# HANDOFF — MoCharm

State as of 2026-12-21. Read this before touching anything.

## What works right now (verified)

- `.\build.ps1` builds `build\bin\mocharm_host.dll` and `build\bin\MoCharm.exe` (~20 s total).
  App compile alone is ~10–24 s with `-O2`.
- `build\bin\MoCharm.exe` starts, restores the last session (`%APPDATA%\MoCharm\session.cfg`),
  and opens a window titled `hello.mojo - demo - MoCharm` with the demo project.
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
3. **Editor scrollbars are light on the dark theme.** Verified by pixel sampling
   (149,149,149 band): the Scintilla build in `third_party/scintilla` has no dark mode
   (no DarkMode strings in the DLL), and `SetWindowTheme(g.sci, L"DarkMode_Explorer")`
   plus `SetPreferredAppMode(1)` did not change the painted scrollbar. Do not claim it
   is fixed. Options: a Scintilla build with dark mode, or hide the native scrollbars
   and draw our own.
4. **No minimap, split editor, tab drag-reorder, folding UI.** `mc_sci_set_fold_levels`
   exists in the host; the lexer does not compute fold levels yet.
5. **Start screen is minimal** — no recent projects list, no templates, no Git clone, no SDK setup
   wizard. It only shows New File / Open File / Open Folder.
6. **Terminal tab is a placeholder** — ConPTY not implemented.
7. **Settings dialog** has no custom color scheme editor; theme is dark/light only.
8. **Diagnostics path normalization** (`_norm_path`) prefixes cwd for relative paths; verify with
   paths that contain spaces.
9. `src/ai`, `src/git`, `src/debugger`, `src/profiler`, `src/plugins`, `src/terminal`,
   `src/language`, `src/graphics` (only canvas) are empty `__init__.mojo` placeholders.
10. Compiler warnings in `src/editor/lexer.mojo` (unused `expect`, deprecated `p[j]`) — harmless,
   clean up when touching the lexer.
11. `build\demo\hello.mojo` currently contains an intentional error (`not_defined`) left from the
   diagnostics test. The demo project is in `build\demo`, which is git-ignored.

## Architecture map

- `src/main.mojo` → `run_app()` in `src/ui/app.mojo`.
- `App` struct holds all state; `draw()` rebuilds `hits` (click regions) each frame and emits a
  display list to surface 0. Popups/menus/settings use surface 1 (`draw_popup`).
- `src/platform/host.mojo` is the only FFI boundary: every `mc_*` function is a direct C call
  through `mocharm_host.lib` (`-Xlinker build\bin\mocharm_host.lib`).
- `native/mc_gfx.cpp`: window, message pump, D2D/DWrite display list, popup surface, Scintilla
  child window hosting, event queue.
- `native/mc_sys.cpp`: Scintilla messages, child processes, dialogs, clipboard, filesystem,
  settings dir (`%APPDATA%\MoCharm`).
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

`MOCHARM_UI_DUMP=<path>` makes the app write window size, editor rect, hit regions and
popup geometry every frame; `MOCHARM_KEYLOG=<path>` is not compiled in any more (it was a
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
.\build\bin\MoCharm.exe         # run
powershell -File scripts\screenshot.ps1 -ProcessId <pid> -Out build\shot.png
```

UI dump for automated checks: set `MOCHARM_UI_DUMP=build\ui_dump.txt` before launching; the app
writes window size, editor rect, hit regions and popup geometry every frame.

## Rules

- Do not edit `D:\projects\mojo` (the compiler repo) from this project.
- Keep the C++ host minimal; new logic goes in Mojo.
- Do not claim test results that were not actually run.
