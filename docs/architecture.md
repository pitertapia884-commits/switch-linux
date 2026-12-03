# Architecture and implementation boundaries

## Product definition

Switch Linux is a **complete Linux desktop environment** designed to reproduce the classic Nintendo Switch (2017) experience. It is not a launcher, desktop theme, dock, or application running on top of the user's current desktop.

HOME is the desktop shell. Application launching, foreground/background lifecycle, fullscreen presentation, app switching, quick settings, system settings, notifications, and session behavior belong to Switch Linux as one coherent environment.

The Nintendo Switch is the product reference. Linux-specific differences are adaptations required by PC hardware, application compatibility, and system services—not a reason to turn the project into a conventional desktop.

## Desktop architecture

A complete desktop environment needs more than a fullscreen Qt window. The project is divided into these layers:

1. **Desktop shell UI (Qt 6 / Qt Quick QML):** HOME, software carousel, app switcher, quick menu, settings, profiles, notifications, themes, and transitions.
2. **Desktop/session services (C++):** application catalogue and launch lifecycle, focus/navigation, settings persistence, profile/session coordination, and system-service interfaces.
3. **Window-management and compositor layer:** owns fullscreen presentation, one-visible-app behavior, focus, workspace/session transitions, HOME key handling, and app background lifecycle. This is a required project layer, not a configuration patch to the user's existing desktop.
4. **Linux system integrations:** desktop-entry discovery, audio, NetworkManager, Bluetooth, notifications, storage, power, user sessions, and graphics/input. Each integration must be capability-checked and fail safely.

The initial Qt HOME prototype is a development milestone only. It does not by itself constitute the desktop environment. The window-management/compositor technology must be evaluated and implemented as a dedicated milestone before Switch Linux can be called a functional desktop.

## Relationship with the user's existing system

- Existing Arch Linux installation remains the development platform.
- Niri and Noctalia must remain installed and untouched as a fallback.
- **Do not edit, append to, replace, reload, or otherwise modify Niri configuration.**
- Do not add Niri-specific keybinds, window rules, scripts, or installation steps as a requirement for Switch Linux.
- Do not make Switch Linux depend on the user manually configuring Niri.
- Develop and test Switch Linux as an independent desktop/session, selectable only after a safe, reversible session implementation exists.
- Until then, run the current HOME prototype only for visual and interaction tests; be explicit that it is not yet the desktop session.

## Initial technical direction

The shell UI uses Qt 6 / Qt Quick QML with C++ logic. This is suitable for a responsive, animated console-style interface, but it is not a compositor. The compositor/window-management layer remains a separate architectural requirement and must be selected based on Wayland compatibility, maintainability, resource use, and the ability to deliver the agreed console behavior.

Do not assume that embedding independent Wayland applications inside a Qt window is the solution. Native applications should be managed by the desktop session and compositor, not treated as arbitrary tabs inside HOME.

## HOME prototype contract

- Fullscreen Switch-like HOME, responsive to PC screen sizes.
- Horizontal software row with centered selection and smooth scrolling.
- Real installed application entries and their icons.
- Filters for all entries, applications, and games.
- Arrow-key navigation; Enter confirms; Escape goes back.
- Light and azabache-dark themes.
- The selected tile uses orange in the light theme and crimson/burgundy in the dark theme.
- The current prototype remains an ordinary test process until a separate desktop session exists.

## Target desktop behavior

- Only one application visible at a time, fullscreen.
- Multiple applications may remain running in the background, subject to memory limits.
- HOME returns to the shell without terminating the previous application.
- A fullscreen app switcher moves between running applications.
- Super is the HOME control; holding Super opens the quick menu; Super+C requests normal application closure.
- Quick menu appears as an integrated part of the desktop experience and returns to the same app/state when closed.
- No floating windows or picture-in-picture.

## Linux integration rules

- Discover installed graphical applications through desktop-entry files; do not scrape package-manager output as the application catalogue.
- Keep game discovery separate from installed desktop applications. The user will choose the games folder later.
- Do not move, rewrite, or modify game files during discovery.
- Windows games use the user's existing Bottles bottle; never create bottles or alter Bottles internals automatically.
- Settings that depend on hardware or services must be hidden or clearly unavailable when unsupported.
- Data-management actions must be explicit and user-triggered. Save backup/restore only where a game's save format can be handled reliably.
- No automatic sleep/suspend. Sleep is a manual action.
- Airplane Mode toggles Wi-Fi and Bluetooth only; no NFC functionality.
- Do not implement software archiving, parental controls, or unrelated desktop features.

## Safety and fallback

- Never overwrite Niri configuration or remove the current desktop environment.
- Do not install Switch Linux as the login session during prototype development.
- Build and test an independent session with a clear rollback path before making it selectable.
- Avoid privileged operations in the shell UI. Use narrow, documented service interfaces when elevated privileges are unavoidable.
- Do not run destructive file operations as part of discovery, indexing, or migration.
- Account for the target laptop's constrained memory and storage; avoid unnecessary resident services.

## Decisions still open

- Selection and implementation strategy for the compositor/window-management layer.
- Session startup, login-manager integration, and rollback strategy.
- Application lifecycle and fullscreen handoff across Wayland/XWayland applications.
- Global HOME/quick-menu input handling without modifying Niri.
- Persistent settings format and system-service interfaces.
- Packaging and installation method.
