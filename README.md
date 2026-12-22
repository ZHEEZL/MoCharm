<div align="center">
# ATTENTION!! CRITICAL BUGS WERE FOUND, DO NOT USE WHILE YOU SEE THIS TEXT
# moJoJo

**Native Mojo IDE for Windows x64 — crafted in Mojo with a PyCharm New UI experience**

[![CI](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml/badge.svg)](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/ZHEEZL/moJoJo?color=3574F0&label=Release)](https://github.com/ZHEEZL/moJoJo/releases)
[![Platform](https://img.shields.io/badge/Platform-Windows%20x64-0078D6?logo=windows)](https://github.com/ZHEEZL/moJoJo/releases)
[![Mojo](https://img.shields.io/badge/Mojo-1.4-FF6B35)](https://www.modular.com/mojo)
[![Renderer](https://img.shields.io/badge/UI-Direct2D%20%2B%20Scintilla%205.7-2F9E5B)](#architecture)

<br/>

![moJoJo Main IDE — PyCharm Dark Theme](docs/screenshots/ide-dark.png)

</div>

---

## Highlights

- **Authentic PyCharm New UI — 1-to-1 Layout & Chrome**
  - Frameless Windows 11 custom window with native snap/resize, integrated `38px` Main Header (Project Switcher, Git Branch widget, Run/Build/Stop cluster, Search Everywhere, Settings), full `26px` Main Menu Bar (`File`, `Edit`, `View`, `Navigate`, `Code`, `Refactor`, `Run`, `Tools`, `Git`, `Help`), `40px` left/right tool window stripes, auto-sized flat editor tabs with Inspection Widget, and `28px` Status Bar with live breadcrumbs and Quick Theme Chooser.
- **Smart Mojo Editor & Context-Aware Code Intelligence**
  - **Live Autocomplete with Quick-Doc Previews**: context-aware suggestions for `from` / `import`, `from <pkg> import`, imported modules (`import std.os` → `std.os.` / `os.`), `self.` struct members, and locally type-inferred builtin methods (`String`, `List`, `Dict`, `Set`, `Optional`, `Path`, `Python`, `UnsafePointer`, `DType`, etc.). Every package and function includes a live explanation of **how it works and what it's for** right inside the popup and on mouse hover.
  - **PyCharm Smart Editing**: smart `Enter` auto-indent after `:`/`(`/ `[`/`{`, automatic dedent on `else:`/`elif:`/`except:`/`finally:` and after `return`/`break`/`continue`, smart bracket/quote pairing & Smart Overtype, Code Vision usage counts (`no usages` / `N usages`), clickable green Run gutter arrow on `main()`, word-under-caret occurrence highlighting, and `Alt+Up`/`Alt+Down` line movement.
- **PyCharm Settings Dialog & Real Plugin System**
  - Searchable PyCharm Settings tree (`Ctrl+Alt+S` / `Ctrl+,`) with **Appearance**, **Keymap**, **Editor › General / Font** (with live syntax-colored Mojo preview), **Plugins (Marketplace & Installed)**, **Mojo Interpreter**, **Terminal**, and **Git**.
  - Built-in **Plugin Marketplace** + real disk-backed plugins (`%APPDATA%\moJoJo\plugins\` and `<project>\.mojojo\plugins\`) supporting snippet, command, and theme plugins surfaced automatically in the `Tools` menu and `Search Everywhere`.
- **1-Click Automatic Mojo SDK Installer**
  - Missing Mojo on a fresh PC? Click **Install Mojo SDK** in Settings, Tools, Welcome Screen, or when prompted on Run/Build — `moJoJo` runs `install_mojo.ps1` with live output streaming in the Run panel to set up Pixi + official Modular Mojo and wire `mojo.cmd` automatically.
- **Full Developer Workflow Built In**
  - Asynchronous `mojo run` / `mojo build` (Debug `-O0 -g1` & Release `-O3`) with live JSON compiler diagnostics & quick fixes.
  - Built-in **LLVM IR / Assembly (ASM)** compiler inspector.
  - Integrated **Windows ConPTY Terminal** (PowerShell & `cmd.exe`).
  - Integrated **Git** status, diff preview, Stage All, Commit, and Clone Repository.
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

## Quick Start

### 1. Download Portable Release (Recommended)
1. Download `moJoJo-1.0.0-win-x64.zip` from [**GitHub Releases**](https://github.com/ZHEEZL/moJoJo/releases).
2. Extract to any folder and launch `moJoJo.exe` (zero startup console window, fully portable).
3. If Mojo is not installed yet, click **Install Mojo SDK** in `Tools → Install Mojo SDK Automatically...` or `Settings → Project → Mojo Interpreter`.

### 2. Build from Source (Windows x64)
Requirements:
- Visual Studio 2022 / Build Tools with **Desktop development with C++ (x64)**
- **Mojo 1.4+** Windows toolchain (`mojo.cmd` in `PATH` or via `-MojoCmd` / `MOJO_CMD`)

```powershell
# Build native host (mojojo_host.dll) + moJoJo.exe into build\bin\
.\build.ps1

# Optimized Release build (-O3)
.\build.ps1 -Release

# Verify all 148 Scintilla constants against Scintilla.h
powershell -ExecutionPolicy Bypass -File scripts\verify_scintilla_consts.ps1

# Package portable ZIP + SHA256SUMS.txt into build\release\
.\scripts\package_release.ps1 -Version 1.0.0
```

---

## Plugin System

`moJoJo` loads plugins from:
- `%APPDATA%\moJoJo\plugins\<plugin-id>\plugin.cfg` (user-wide)
- `<project>\.mojojo\plugins\<plugin-id>\plugin.cfg` (project-local)

Install curated starter plugins in one click from **Settings (`Ctrl+Alt+S`) → Plugins → Marketplace**, or create your own plugin in 10 seconds:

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
| Rename Symbol | `F2` |
| Reformat Code | `Ctrl+Alt+L` |
| Context Actions / Quick Fix | `Alt+Enter` |
| Toggle Line Comment | `Ctrl+/` |
| Move Line Up / Down | `Alt+Up` / `Alt+Down` |
| Duplicate / Delete Line | `Ctrl+D` / `Ctrl+Shift+K` |
| Find / Replace / Find in Files | `Ctrl+F` / `Ctrl+H` / `Ctrl+Shift+F` |
| Go to Line / Toggle Bottom Panel | `Ctrl+G` / `Ctrl+J` |

---

## Architecture

`moJoJo` keeps the native C++ layer minimal (~1,700 lines total) and implements the IDE itself in **Mojo**:

```text
native/
  mc_gfx.cpp         Win32 frameless window, Direct2D/DirectWrite display list replay, owned popups
  mc_sys.cpp         Scintilla 5.7 host bridge, Win32 ConPTY terminal, async jobs, filesystem & dialogs
src/
  ui/                PyCharm New UI renderer, Menu Bar, Settings, Welcome Screen, 9 themes, vector icons
  editor/            Mojo lexer, fold calculator, Scintilla 5.7 typed bindings
  language/          Mojo 1.4 stdlib DB (34 modules), smart completion, hover resolver, formatter, palette
  plugins/           Real plugin manifest loader, Marketplace catalog, install/enable/uninstall manager
  compiler/          SDK auto-detection, async runner, JSON diagnostic parser, LLVM/ASM emit
  git/               Git branch, status, diff, stage, and commit integration
  workspace/         Project tree, project-wide search, usages & cross-file rename
```

---

## CI/CD & GitHub Releases

Two GitHub Actions workflows live in `.github/workflows/`:

- **[`ci.yml`](.github/workflows/ci.yml)** — runs on every push/PR to `main` on `windows-latest`: verifies all 148 Scintilla constants against upstream `Scintilla.h`, validates all PowerShell scripts, builds `mojojo_host.dll`, and builds the full `moJoJo.exe` when `MOJO_SDK_URL` is configured.
- **[`release.yml`](.github/workflows/release.yml)** — triggers automatically when pushing a version tag (`git tag v1.0.0 && git push origin v1.0.0`) or via `workflow_dispatch`: builds, packages `moJoJo-<version>-win-x64.zip` + `SHA256SUMS.txt`, and publishes a GitHub Release with generated notes.

---

## Known Limitations

- **Debugger breakpoints / step-through** are not yet wired (coming in v1.1).
- **LSP client** is currently implemented as a fast built-in Mojo 1.4 indexer + stdlib database rather than spawning an external `mojo-lsp-server`.
- Native Windows builds require a Windows x64 Mojo SDK; on machines without native Mojo, the built-in `Install Mojo SDK` helper automatically configures official Modular Mojo via **WSL2 + Pixi** with a transparent `mojo.cmd` bridge.

---

## License

`moJoJo` bundles Scintilla 5.7 under the Scintilla BSD-style license (`third_party/scintilla/License.txt`).
