# Assembly-UI Gallery

An interactive **Widgets & Framework Showcase** written in pure **x86_64 GNU assembly** (`as` + `ld`), powered by [**Assembly**Assembly-UI**UI**](https://github.comhttps://github.com/DuttaABDuttaAB-dev/Assembly-UIdev/Assembly-UI).

## Features

- **Zero libc / zero external dependencies**: static ELF binary linking `../assembly-ui/build/x86_64/linux/libassembly-ui.a`.
- **Two-section navigation sidebar**:
  - **WIDGETS**: `Buttons`, `Text Box`, `Banners`, `Scrollbars`, `Toggles`, `Sliders`, `Popovers` — each using reusable `assembly-ui` widget modules (`src/x86_64/widgets/*.s` & `src/include/ui_widgets.inc`).
  - **FRAMEWORK**: `Squircles`, `Typography`, `HeaderBar`, `Primitives`, `Palette`, `Events`.
- **Sample Assembly Code Drawer**: collapsible x86_64 snippet viewer rendered with `assembly-ui`'s monospace font (`draw_string_mono`).
- **Dual Display Backends & Headless Dump**: Wayland native with X11 fallback (`--x11`), plus `--dump <out.ppm> [w] [h] [tab] [c|m|p]`.

## Build & Run

Clone `Assembly-UI` alongside `Assembly-UI-Gallery`:

```bash
git clone https://github.com/DuttaAB-dev/Assembly-UI assembly-ui
git clone https://github.com/DuttaAB-dev/Assembly-UI-Gallery
cd Assembly-UI-Gallery
make
./gallery                # Native Wayland (auto-falls back to X11)
./gallery --x11          # Force X11 backend
./gallery --dump out.ppm # Headless PPM frame dump
```

If `assembly-ui` is located somewhere else, pass `UI_DIR=/path/to/assembly-ui`:

```bash
make UI_DIR=/path/to/assembly-ui
```

To package a standalone AppImage (requires `appimagetool`):

```bash
make appimage
```

## Keyboard Shortcuts

- `1`-`9`: Quick-select sidebar items
- `Up` / `Down`: Navigate components
- `C`: Toggle Sample Assembly drawer
- `R`: Reset demo state
- `Esc` / `Q`: Quit (when Text Box is unfocused)
