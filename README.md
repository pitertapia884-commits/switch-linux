# Switch Linux

A Linux shell inspired by the **classic Nintendo Switch (2017)** experience. The console is the reference: layout, navigation, and behavior should stay faithful wherever Linux and PC hardware allow it.

> This repository is an early development project. The current HOME screen is a visual and interaction prototype, not a replacement desktop or a complete system shell.

## Project principles

- Reproduce the classic Switch experience; do not turn this into a conventional desktop environment.
- Fullscreen interface, one foreground application at a time, with background apps managed carefully.
- Keyboard-first during initial development. Arrow keys navigate, Enter confirms, Escape goes back.
- Super is intended to act as HOME; the exact global shortcut will depend on compositor integration.
- Keep the existing Arch Linux installation and Niri configuration untouched.
- Develop incrementally and test in a separate session before considering daily use.
- Keep resource use modest for PCs with limited RAM.

## Current status

- [x] Repository initialized.
- [x] Initial architecture and development boundaries documented.
- [x] First fullscreen HOME prototype created with responsive layout and keyboard navigation.
- [ ] Build and runtime validation on the target Arch Linux machine.
- [x] Discover installed graphical applications from XDG desktop entries and launch them through GIO.
- [ ] Add the Switch-like quick menu and settings shell.
- [ ] Integrate Linux services and session management.

## Prototype: HOME

The shell is written in Qt 6 / QML with a small C++ application model. It includes:
- Switch-inspired light and azabache-dark themes.
- A horizontally navigable software row with centered selection, animated scrolling, and detected application icons.
- A responsive fullscreen layout.
- A lower system bar with profile and shell destinations.
- Keyboard navigation with arrow keys, Enter to launch, and Escape.

The HOME row now reads graphical applications from XDG desktop-entry files and launches them through GIO. HOME also offers Todo, Aplicaciones, and Juegos filters; game classification currently uses the `Game` category in desktop entries. Game-folder discovery, favorites, custom ordering, and session integration are still pending.

## Build on Arch Linux

Install the build tools and Qt 6 modules:

```sh
sudo pacman -S --needed base-devel cmake ninja qt6-base qt6-declarative
```

Build:

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

Run the prototype:

```sh
./build/switch-linux
```

The prototype opens fullscreen. To close it, use the window manager's normal application-termination shortcut or switch to a terminal and stop the process. Do not configure it as the login session yet.

## Repository layout

```text
.
├── docs/
│   ├── architecture.md
│   └── roadmap.md
├── qml/
│   └── Main.qml
├── src/
│   ├── ApplicationModel.cpp
│   ├── ApplicationModel.h
│   ├── AppIconProvider.cpp
│   ├── AppIconProvider.h
│   └── main.cpp
├── CMakeLists.txt
└── README.md
```

## Scope boundaries

The project does not include parental controls, NFC/amiibo emulation, or unrelated desktop conveniences. It must not overwrite Niri, Noctalia, or their configuration during development.

See [Architecture](docs/architecture.md) and [Roadmap](docs/roadmap.md) for implementation boundaries and next steps.


HOME filters: Todo, Aplicaciones y Juegos. Game detection currently relies on the `Game` category in each `.desktop` entry; a separate user-selected games folder remains a later milestone.
