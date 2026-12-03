# Switch Linux

A Linux desktop environment inspired by the **classic Nintendo Switch (2017)** experience. The console is the reference: layout, navigation, and behavior should stay faithful wherever Linux and PC hardware allow it.

> This repository is an early development project. The HOME interface is a working prototype. A separate Wayland session test now exists, but Switch Linux is not yet a complete desktop environment.

## Project principles

- Reproduce the classic Switch experience; do not turn this into a conventional desktop environment.
- Fullscreen interface, one foreground application at a time, with background apps managed carefully.
- Keyboard-first during initial development. Arrow keys navigate, Enter confirms, Escape goes back.
- Super is the HOME control: short press returns to HOME; sustained press opens the quick menu.
- Keep the existing Arch Linux installation and Niri/Noctalia configuration untouched.
- Develop incrementally and test in a separate session before considering daily use.
- Keep resource use modest for PCs with limited RAM.

## Current status

- [x] HOME prototype with responsive layout, keyboard navigation, themes, real app discovery, launching, and Todo/Aplicaciones/Juegos filters.
- [x] User confirmed the HOME prototype and filters work on Arch.
- [x] Added a reversible Labwc-based Wayland session test, with configuration stored inside this repository.
- [ ] User validation of the nested independent-session test.
- [x] Add guarded Super+C normal-close request in the nested Labwc test config.
- [ ] Implement the agreed short/long Super behavior and the integrated quick menu.
- [ ] Implement the final Switch-like app switcher.
- [ ] Integrate Linux system services and prepare a safely selectable session.

## HOME prototype

The shell is written in Qt 6 / QML with a small C++ application model. It includes:
- Switch-inspired light and azabache-dark themes.
- A horizontally navigable software row with centered selection, animated scrolling, and detected application icons.
- A responsive fullscreen layout.
- A lower system bar with profile and shell destinations.
- Keyboard navigation with arrow keys, Enter to launch, and Escape.
- Todo, Aplicaciones, and Juegos filters; game classification currently uses the Game category in desktop entries.

The HOME row reads graphical applications from XDG desktop-entry files and launches them through GIO. Game-folder discovery, favorites, custom ordering, and session integration are still pending.

## Independent session test

The project now includes a first session harness using Labwc as a provisional Wayland compositor. It is deliberately separate from Niri and uses configuration files stored in the repository under session/labwc/.

Install Labwc:

~~~sh
sudo pacman -S --needed labwc
~~~

Build the project:

~~~sh
cmake --build build
~~~

From a terminal inside the existing Wayland session, start the nested test:

~~~sh
sh scripts/run-session
~~~

This should open a separate Labwc session window. HOME and applications launched from it should be managed by Labwc rather than Niri. Normal application windows are requested fullscreen. Exit the test session with Ctrl+Alt+Shift+Escape.

The agreed controls are Super (short press for HOME, sustained press for the quick menu) and Super+C (normal app-close request). The short/long Super behavior and quick-menu integration are not implemented yet. No Alt+Tab or Super+Tab substitute is part of the product controls.

This is a development test only. Do not register it as the login session or replace the current desktop.

## Build on Arch Linux

Install the build tools and Qt 6 modules:

~~~sh
sudo pacman -S --needed base-devel cmake ninja qt6-base qt6-declarative
~~~

Build:

~~~sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
~~~

Run the HOME prototype directly (without the separate compositor):

~~~sh
./build/switch-linux
~~~

## Repository layout

~~~text
.
├── docs/
│   ├── architecture.md
│   └── roadmap.md
├── qml/
│   └── Main.qml
├── scripts/
│   └── run-session
├── session/
│   ├── README.md
│   └── labwc/
│       └── rc.xml
├── src/
│   ├── ApplicationModel.cpp
│   ├── ApplicationModel.h
│   ├── AppIconProvider.cpp
│   ├── AppIconProvider.h
│   └── main.cpp
├── CMakeLists.txt
└── README.md
~~~

## Scope boundaries

The project does not include parental controls, NFC/amiibo emulation, or unrelated desktop conveniences. It must not overwrite Niri, Noctalia, or their configuration during development.

See Architecture, Roadmap, and the session test notes for implementation boundaries.
