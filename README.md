
# ATTENTION!! CRITICAL BUGS WERE FOUND, DO NOT USE WHILE YOU SEE THIS TEXT

**Native Mojo IDE for Windows x64 — crafted in Mojo with a PyCharm New UI experience**

[![CI](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml/badge.svg)](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/ZHEEZL/moJoJo?color=3574F0&label=Release)](https://github.com/ZHEEZL/moJoJo/releases)
[![Platform](https://img.shields.io/badge/Platform-Windows%20x64-0078D6?logo=windows)](https://github.com/ZHEEZL/moJoJo/releases)
[![License](https://img.shields.io/badge/License-MIT-2F9E5B)](LICENSE)
[![Renderer](https://img.shields.io/badge/UI-Direct2D%20%2B%20Scintilla%205.7-2F9E5B)](#architecture)

<br/>

![moJoJo Main IDE — PyCharm Dark Theme](docs/screenshots/ide-dark.png)

</div>

---

## Highlights

- **PyCharm New UI Layout & Typography**
  - Frameless Windows 11 custom window with native snap/resize, integrated `38px` Main Header (Hamburger-expandable inline Menu Bar, Project Switcher, Git Branch widget, Run/Build/Stop cluster, Search Everywhere, Settings), `40px` left/right tool window stripes, flat editor tabs with dirty indicator + close button and Inspection Widget, and `28px` Status Bar with live breadcrumbs and Quick Theme Chooser.
  - Bundled **JetBrains Mono** (`Regular`, `Medium`, `Bold`, `Italic` under SIL OFL 1.1) loaded privately at runtime — no system font installation required.
- **Smart Mojo Editor & Context-Aware Code Intelligence**
  - **Live Autocomplete with Quick-Doc Previews**: context-aware suggestions for `from` / `import`, `from <pkg> import`, imported modules (`import std.os` → `std.os.` / `os.`), `self.` struct members, and locally type-inferred builtin methods (`String`, `List`, `Dict`, `Set`, `Optional`, `Path`, `Python`, `UnsafePointer`, `DType`, etc.).
  - **PyCharm Smart Editing**: smart `Enter` auto-indent after `:`/`(`/ `[`/`{`, automatic dedent on `else:`/`elif:`/`except:`/`finally:` and after `return`/`break`/`continue`, smart bracket/quote pairing & Smart Overtype, `Ctrl+Z`/`Ctrl+Y`/`Ctrl+Shift+Z` with instant re-highlighting, dark themed right-click editor context menu, Code Vision usage counts, clickable Run gutter arrow on `main()`, occurrence highlighting, and `Alt+Up`/`Alt+Down` line movement.
  - **Safe File & Refactoring Operations**: atomic file writes (`temp` + `FlushFileBuffers` + `MoveFileExW`), external disk modification conflict prompt on `Ctrl+S`, UTF-16 & NUL-byte binary file protection, lossless 2-space/4-space whitespace formatter (`Ctrl+Alt+L`), and code-only `F2` Rename with preview confirmation (skipping strings and `#` comments).
- **PyCharm Commit Sidebar & 3-Pane Git Log**
  - Left **Commit** sidebar with per-file checkboxes (preserved across refreshes), inline commit message box, Amend toggle, Diff preview, and Rollback.
  - Bottom 3-pane **Git Log** (Branches tree, Commit graph + refs/author/date table, and Changed Files pane).
  - Hardened Git backend: invokes `git.exe` directly via `CreateProcessW` (never `cmd.exe`, immune to CWD `git.bat`/`git.exe` hijacking), uses `-c core.quotepath=false status --porcelain -z` for spaces & non-ASCII/Cyrillic paths, commits only checked files via `git commit --only -F <temp> -- <paths...>`, and runs `push`/`pull` asynchronously without freezing the UI.
- **PyCharm Settings Dialog & Plugin System**
  - Searchable Settings (`Ctrl+Alt+S` / `Ctrl+,`) with **Appearance**, **Keymap**, **Editor › General / Font**, **Plugins (Marketplace & Installed)**, **Mojo Interpreter**, **Terminal**, and **Git**.
  - Built-in **Plugin Marketplace** + disk-backed plugins (`%APPDATA%\moJoJo\plugins\` and `<project>\.mojojo\plugins\`). Project-local plugins cannot override built-in/user plugin IDs and require explicit confirmation before executing shell commands.
- **Integrated Toolchain & Developer Workflow**
  - Asynchronous `mojo run` / `mojo build` (Debug `-O0 -g1` & Release `-O3`) with live JSON compiler diagnostics & quick fixes.
  - Built-in **LLVM IR / Assembly (ASM)** compiler inspector.
  - Integrated **Windows ConPTY Terminal** (PowerShell & `cmd.exe`).
  - **9 Built-in Themes**: `Dark`, `Light`, `Darcula`, `Midnight`, `Nord`, `Material Oceanic`, `Material Darker`, `Palenight`, and `SynthWave '84`, plus custom hex accent colors.

---

## Screenshots

<table>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/ide-autocomplete.png" alt="Smart Autocomplete with Quick-Doc" />
      <p align="center"><b>Live <code>std.os.</code> Completion & Quick-Doc Descriptions</b></p>
    </td>
    <td width="50%">
      <img src="docs/screenshots/settings-plugins.png" alt="PyCharm Settings & Plugin Marketplace" />
      <p align="center"><b>PyCharm Settings & Real Plugin Marketplace</b></p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="docs/screenshots/ide-git.png" alt="PyCharm Commit Sidebar & 3-Pane Git Log" />
      <p align="center"><b>PyCharm Commit Sidebar & 3-Pane Git Log</b></p>
    </td>
    <td width="50%">
      <img src="docs/screenshots/ide-synthwave.png" alt="SynthWave '84 Theme" />
      <p align="center"><b>Instant Theme Switching — SynthWave '84</b></p>
    </td>
  </tr>
</table>

---

## Mojo Toolchain Note (Important)

> **Official Modular Mojo vs. Native Windows Port**
>
> Modular's official Mojo releases (currently `1.2.x` via Pixi) officially target **Linux** and **macOS** (and Windows via **WSL2**); Modular has not yet published a release date for an official native Windows x64 compiler.
>
> - **Compiling `moJoJo.exe` itself** requires a **native Windows x64 Mojo compiler** (built from an experimental/custom Windows port of Mojo) passed via `-MojoCmd`, `MOJO_CMD`, or `PATH`.
> - **Running your own `.mojo` scripts via WSL2**: if you don't have a native Windows Mojo compiler, `Tools → Install Mojo SDK Automatically...` (`scripts/install_mojo.ps1`) installs official Modular Mojo inside **WSL2 + Pixi** and creates a `mojo.cmd` shim so you can run Linux Mojo scripts from inside `moJoJo`. Note that the WSL2 shim invokes the **Linux** Mojo compiler and therefore produces Linux ELF binaries — it cannot compile Windows `.exe` executables or rebuild `moJoJo.exe`.

---

## Quick Start

### 1. Releases
Check [**GitHub Releases**](https://github.com/ZHEEZL/moJoJo/releases):
- Full portable IDE archive: `moJoJo-<version>-win-x64.zip` (contains `moJoJo.exe`, `mojojo_host.dll`, `Scintilla.dll`, runtime DLLs, and bundled JetBrains Mono fonts).
- Note: automated GitHub Actions builds on `windows-latest` attach only `mojojo-host-<version>-win-x64.zip` (the native C++ host DLL + Scintilla) unless the `MOJO_SDK_URL` repository secret points to a native Windows x64 Mojo SDK archive, or a maintainer uploads the full `moJoJo-<version>-win-x64.zip` package directly to the release.

### 2. Build from Source (Windows x64)
Requirements:
- Visual Studio 2022 / Build Tools with **Desktop development with C++ (x64)**
- A **native Windows x64 Mojo compiler** (`mojo.cmd` in `PATH`, `MOJO_CMD`, `MOJO_HOME`, or passed via `-MojoCmd`)

```powershell
# Build native host only (mojojo_host.dll — works without Mojo SDK)
.\build.ps1 -HostOnly

# Build native host (mojojo_host.dll) + moJoJo.exe into build\bin\
.\build.ps1 -MojoCmd C:\path\to\mojo.cmd

# Optimized Release build (-O3)
.\build.ps1 -Release -MojoCmd C:\path\to\mojo.cmd

# Verify all 148 Scintilla constants against Scintilla.h
powershell -ExecutionPolicy Bypass -File scripts\verify_scintilla_consts.ps1

# Package portable ZIP + SHA256SUMS.txt into build\release\
.\scripts\package_release.ps1 -Version 1.0.0
```

---

## Plugin System

`moJoJo` loads plugins from:
- `%APPDATA%\moJoJo\plugins\<plugin-id>\plugin.cfg` (user-wide)
- `<project>\.mojojo\plugins\<plugin-id>\plugin.cfg` (project-local — cannot override built-in/user plugin IDs; command plugins are disabled by default and prompt before execution)

Install curated starter plugins in one click from **Settings (`Ctrl+Alt+S`) → Plugins → Marketplace**, or create your own plugin:

```ini
id=my-mojo-helper
name=My Mojo Helper
version=1.0.0
author=Your Name
category=Code Generation
description=Inserts a fast Mojo main() boilerplate with timing.
kind=snippet
enabled=1
action_label=Insert Timed main()
action_cmd=from std.time import perf_counter_ns\n\ndef main():\n    var t0 = perf_counter_ns()\n    print("done in", perf_counter_ns() - t0, "ns")\n
accent_hex=3574F0
```

Supported `kind` values:
| Kind | Behavior |
| --- | --- |
| `snippet` | Inserts decoded `action_cmd` text at the active editor caret (undoable). |
| `command` | Runs `action_cmd` in the project directory and streams output in the **Run** tool window. |
| `theme` | Applies the `RRGGBB` accent color in `action_cmd` / `accent_hex`. |

---

## Keyboard Shortcuts

| Action | Shortcut |
| --- | --- |
| Search Everywhere / Command Palette | `Ctrl+E` / `Ctrl+Shift+A` |
| Settings | `Ctrl+Alt+S` / `Ctrl+,` |
| Run Current File / Stop | `F5` / `F9` |
| Build Executable / Run Built EXE | `Ctrl+B` / `F6` |
| Code Completion | `Ctrl+Space` |
| Quick Documentation | `Ctrl+K` (or mouse hover) |
| Go to Declaration / Find Usages | `F12` / `Shift+F12` |
| Rename Symbol (code-only, with preview) | `F2` |
| Reformat Code | `Ctrl+Alt+L` |
| Context Actions / Quick Fix | `Alt+Enter` |
| Toggle Line Comment | `Ctrl+/` |
| Move Line Up / Down | `Alt+Up` / `Alt+Down` |
| Duplicate / Delete Line | `Ctrl+D` / `Ctrl+Shift+K` |
| Undo / Redo | `Ctrl+Z` / `Ctrl+Y` (`Ctrl+Shift+Z`) |
| Find / Replace / Find in Files | `Ctrl+F` / `Ctrl+H` / `Ctrl+Shift+F` |
| Go to Line / Toggle Bottom Panel | `Ctrl+G` / `Ctrl+J` |

---

## Architecture

`moJoJo` keeps the native C++ layer minimal and implements the IDE itself in **Mojo**:

```text
native/
  mc_internal.h      Shared host state (heap-allocated display lists)
  mc_gfx.cpp         Win32 frameless window, Direct2D/DirectWrite display list replay, owned popups
  mc_sys.cpp         Scintilla 5.7 bridge, ConPTY terminal, direct process spawning, atomic I/O, dialogs
src/
  ui/                PyCharm New UI renderer, Menu Bar, Settings, Welcome Screen, 9 themes, vector icons
  editor/            Mojo lexer, fold calculator, Scintilla 5.7 typed bindings
  language/          Mojo stdlib DB (34 modules), smart completion, hover resolver, formatter, palette
  plugins/           Plugin manifest loader, Marketplace catalog, sandboxed project-plugin checks
  compiler/          SDK auto-detection, async runner, JSON diagnostic parser, LLVM/ASM emit
  git/               Direct git.exe backend (--porcelain -z, partial --only commits, diff, log, async push/pull)
  workspace/         Project tree, project-wide search, usages & code-only cross-file rename
```

---

## CI/CD & GitHub Releases

Two GitHub Actions workflows live in `.github/workflows/`:

- **[`ci.yml`](.github/workflows/ci.yml)** — runs on every push/PR to `main` on `windows-latest`: verifies all 148 Scintilla constants against upstream `Scintilla.h`, validates all PowerShell scripts, builds `mojojo_host.dll`, and additionally compiles `moJoJo.exe` if the `MOJO_SDK_URL` secret is configured.
- **[`release.yml`](.github/workflows/release.yml)** — triggers on version tags (`v*`) or `workflow_dispatch`: builds `mojojo-host-<ver>-win-x64.zip` (or the full `moJoJo-<ver>-win-x64.zip` when `MOJO_SDK_URL` is configured) with `SHA256SUMS.txt` and publishes a GitHub Release.

---

## Known Limitations

- **Debugger breakpoints / step-through** are not yet wired (planned for a future release).
- **LSP client** is currently implemented as a fast built-in Mojo indexer + stdlib database rather than spawning an external `mojo-lsp-server`.
- **Native Windows Mojo compiler** is not yet officially released by Modular; compiling `moJoJo.exe` from source currently requires a native Windows Mojo build.

---

## License & Attribution

- `moJoJo` source code is licensed under the **MIT License** ([`LICENSE`](LICENSE)).
- Bundles **Scintilla 5.7** under the Scintilla license ([`third_party/scintilla/License.txt`](third_party/scintilla/License.txt)).
- Bundles **JetBrains Mono** under the **SIL Open Font License 1.1** ([`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)).
- *Disclaimer: `moJoJo` is an independent open-source project and is not affiliated with, endorsed by, or sponsored by JetBrains s.r.o. or Modular Inc. PyCharm and JetBrains are trademarks of JetBrains s.r.o.; Mojo is a trademark of Modular Inc.*
