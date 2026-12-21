# moJoJo Roadmap

## v0.1 — Working Editor (current)

Done:
- Native Win32 window, custom-drawn chrome, dark and light themes
- Scintilla editor: tabs, line numbers, current-line highlight, Mojo syntax highlighting
- Open file / open folder / save / save as / close tab with unsaved-changes prompt
- Explorer tree with expand/collapse and refresh
- Run file (JIT), build `.exe` (Debug `-O0 -g1` / Release `-O3`), run built exe, stop
- Output panel with streamed stdout/stderr, Problems panel with parsed diagnostics
- Click a diagnostic to jump to the line
- Settings dialog: theme, editor font, font size, SDK path, auto-detect, configuration
- Session restore: project, open tabs, active tab
- Find / replace bar (Ctrl+F / Ctrl+H): case toggle, regex toggle, Prev/Next, Replace, Replace All, F3
- Go to Line dialog (Ctrl+G)
- Code folding by indentation, click the fold marker to collapse/expand
- Brace matching highlight (updates as the caret moves; red when unmatched)
- Auto-close brackets ( ) [ ] { } and Enter between a pair splits it
- Auto-indent on Enter (copied from the previous line)
- Multiple cursors (Ctrl+Click adds a cursor, typing goes to all)
- CRLF/LF per tab (status bar toggle, SCI_CONVERTEOLS + SCI_SETEOLMODE)
- Drag tabs to reorder
- External file change detection (reload when clean, keep edits when dirty)
- Split editor (second Scintilla view sharing the document)
- Minimap (third Scintilla view sharing the document)
- `build.ps1` one-command build

Not yet in v0.1:
- Dark scrollbars on the editor: separate task. This Scintilla 5.7 build has no dark mode
  (no DarkMode strings in the DLL); SetWindowTheme(DarkMode_Explorer) with
  SetPreferredAppMode(1, before window creation) and DWM dark attributes all left the
  scrollbar at 149,149,149. Options: a Scintilla build with dark mode, or hide the native
  scrollbars and draw our own.

## v0.2 — Workspace (done)

- Welcome window (separate window, PyCharm-style): New File, Open File, Open Folder,
  Clone Git Repository, Configure Mojo SDK, recent projects, project templates
  (Hello World, Benchmark, Package)
- Integrated terminal (ConPTY) in the TERMINAL panel tab: cmd.exe in the project
  root, output view with ANSI stripping, single input line
- Global search across the project (Ctrl+Shift+F): SEARCH tab, case toggle,
  click a result to open the file at that line and column
- Themes: Dark, Light, Midnight, Nord, Solar; custom accent colour (RRGGBB)
- Crash-safe session recovery: unsaved buffers snapshotted every ~3 s, restored
  on the next start after a crash (lock file + recovery/ folder)

Known limits in v0.2:
- Terminal input is a single line (no arrow-key history, no resize yet)
- Git clone runs `git clone` into the last project folder; progress is shown in
  the clone dialog, the output panel is not used

## v0.3 — Code Intelligence

- Autocomplete, signature help, hover docs
- Go to definition, find usages, rename
- Project index, import analysis, formatting
- Inline diagnostics and quick fixes

## v0.4 — Developer Tools

- Git panel (status, diff, commit)
- Test runner
- LLVM IR viewer, assembly viewer
- Benchmark runner

## v0.5 — Advanced Features

- GPU kernel explorer, PTX viewer
- Profiler, SIMD inspector
- Extensions

## v1.0 — Stable Release

- Performance tuning, accessibility, MSI installer, portable ZIP, docs, clean-Windows test
