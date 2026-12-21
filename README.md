# MoCharm

A native IDE for the Mojo programming language on Windows x64, written primarily in Mojo.

The application logic, UI state, event loop, rendering model and compiler integration are Mojo.
A small C++ host (`mocharm_host.dll`) provides the Win32 window, Direct2D/DirectWrite drawing,
the Scintilla bridge and child-process management behind a stable C ABI.

## Status

**v0.1 — Working Editor.** You can open a folder, edit and save `.mojo` files, run them with the
real Windows Mojo compiler, build a standalone `.exe`, see compiler diagnostics and jump to the
offending line.

## Requirements

- Windows x64
- Mojo Windows-native compiler at `D:\projects\mojo\windows\out\opt\mojo.cmd` (override with `-MojoCmd`)
- Visual Studio Build Tools x64 (`D:\VSBuildTools\VC\Auxiliary\Build\vcvars64.bat`) for the host DLL

## Build

```powershell
.\build.ps1              # host DLL + MoCharm.exe -> build\bin
.\build.ps1 -Clean       # rebuild from scratch
.\build.ps1 -HostOnly    # only the native host
```

Output: `build\bin\MoCharm.exe` with the runtime DLLs and `Scintilla.dll` staged beside it.

## Run

```powershell
.\build\bin\MoCharm.exe
.\build\bin\MoCharm.exe path\to\file.mojo
.\build\bin\MoCharm.exe path\to\project
```

## Layout

| Path | Purpose |
| --- | --- |
| `src/main.mojo` | Entry point |
| `src/ui/` | App state, event handling, rendering, icons, theme |
| `src/editor/` | Scintilla configuration, Mojo lexer |
| `src/compiler/` | SDK detection, process jobs, diagnostics parser |
| `src/workspace/` | Project tree scanning |
| `src/settings/` | Settings and session persistence (`%APPDATA%\MoCharm`) |
| `src/platform/host.mojo` | Typed bindings to `mocharm_host.dll` |
| `native/` | C++ host: Win32, Direct2D, DirectWrite, Scintilla, processes |
| `third_party/scintilla/` | Scintilla 5.7 (BSD) |

## Shortcuts

`Ctrl+N` new · `Ctrl+O` open · `Ctrl+S` save · `Ctrl+Shift+S` save as · `Ctrl+W` close tab ·
`Ctrl+B` build exe · `F5` run · `F6` run built exe · `F9` stop · `Ctrl+J` toggle panel ·
`Ctrl+=` / `Ctrl+-` / `Ctrl+0` font size · `Ctrl+,` settings · `F1` about

## License notes

Scintilla is BSD-licensed (see `third_party/scintilla/License.txt`).
