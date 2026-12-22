# moJoJo v1.0.0 Handoff Notes

## Architecture & Build
- **Host DLL (`native/mc_gfx.cpp`, `native/mc_sys.cpp`)**: Win32 frameless window, Direct2D/DirectWrite display list replay, owned non-topmost popups (`WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE`), Scintilla 5.7 bridge, ConPTY terminal, async jobs, native dialogs.
- **Mojo App (`src/`)**: PyCharm New UI shell, 10-menu bar, searchable 8-section Settings dialog, disk-backed Plugin System (`src/plugins/manager.mojo`), Mojo 1.4 stdlib DB & smart completion with live Quick-Doc (`src/language/stdlib_db.mojo`), Git panel, LLVM/ASM viewer, 1-click Mojo SDK installer (`scripts/install_mojo.ps1`).
- **Build & Verify**:
  - `.\build.ps1` (or `.\build.ps1 -Release` for `-O3`)
  - `powershell -ExecutionPolicy Bypass -File scripts\verify_scintilla_consts.ps1`
  - `.\scripts\package_release.ps1 -Version 1.0.0` → `build\release\moJoJo-1.0.0-win-x64.zip` + `SHA256SUMS.txt`
- **CI/CD**: `.github/workflows/ci.yml` and `.github/workflows/release.yml` (set optional `MOJO_SDK_URL` repo variable/secret for full hosted `moJoJo.exe` release builds).
