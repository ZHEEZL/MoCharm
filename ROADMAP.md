# MoCharm Roadmap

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

## v0.2 — Workspace

- Start screen: recent projects, templates, clone Git repo, SDK setup
- Integrated terminal (ConPTY) — placeholder tab only today
- Global search across the project
- Custom color schemes, more themes
- Crash-safe session recovery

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
