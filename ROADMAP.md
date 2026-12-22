# moJoJo Roadmap

## v1.0.0 — Release (Completed)
- [x] Frameless Win32 + Direct2D/DirectWrite PyCharm New UI shell (zero console window at startup)
- [x] Full PyCharm Main Menu Bar (`File`, `Edit`, `View`, `Navigate`, `Code`, `Refactor`, `Run`, `Tools`, `Git`, `Help`)
- [x] PyCharm-style Settings dialog (`Ctrl+Alt+S`) with searchable tree & live font preview
- [x] Real Plugin System (`plugin.cfg` manifests) with Marketplace & Installed manager
- [x] Mojo 1.4 editor intelligence: smart indent/dedent, smart brackets/quotes/overtype, `from`/`import` & `std.os.` completion with live package/function descriptions, hover Quick-Doc cards, Code Vision, word occurrence highlighting
- [x] Automatic 1-click Mojo SDK installer (`scripts/install_mojo.ps1`)
- [x] 9 built-in themes (Dark, Light, Darcula, Midnight, Nord, Material Oceanic/Darker, Palenight, SynthWave '84)
- [x] Integrated ConPTY Terminal, Git panel, LLVM IR / ASM viewer, Search Everywhere
- [x] Portable Windows x64 release packaging (`SHA256SUMS.txt`) & GitHub Actions CI/CD

## v1.1.0 — Planned
- [ ] Optional `mojo-lsp-server` client bridge for full semantic type checking
- [ ] Integrated debugger (LLDB/GDB breakpoints, call stack, variable inspector)
- [ ] Multi-cursor column selection & customizable keymap bindings
- [ ] Remote community plugin registry index
