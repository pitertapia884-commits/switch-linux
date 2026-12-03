# Architecture and implementation boundaries

## Product definition

Switch Linux is a fullscreen Linux shell whose primary reference is the classic Nintendo Switch (2017). It is not a desktop theme. The interface should reproduce the console's HOME structure, system menus, and interaction model, adapting only where PC hardware or Linux requires it.

## Initial technical direction

The first implementation uses **Qt 6 / Qt Quick (QML)**.

Reasons:
- QML is suited to animated, responsive, controller-like interfaces.
- Qt Quick can render a fullscreen Wayland window without introducing a browser runtime.
- C++ can be added behind the interface for system integration when needed.
- The first prototype can remain small and independent from the existing desktop session.

This is an initial implementation direction, not a commitment to build a custom Wayland compositor immediately.

## Layers

1. **Shell UI (Qt Quick / QML):** HOME, navigation, quick menu, settings screens, themes, and transitions.
2. **Shell logic (C++):** application model, focus/navigation state, settings persistence, and controlled service interfaces.
3. **Linux integrations:** desktop-entry discovery, NetworkManager, Bluetooth/audio, notifications, storage, power, and user-session services. Each integration must be capability-checked and fail safely.
4. **Session/compositor integration (later):** global HOME shortcut, fullscreen app handoff, and background application lifecycle. This must be developed without replacing or modifying the user's existing Niri setup.

## HOME prototype contract

The first screen should:
- Open fullscreen, while remaining an ordinary process that can be closed during testing.
- Adapt its spacing and tile sizes to the available screen dimensions.
- Present a horizontally scrolling row of software tiles.
- Keep the selected tile centered where possible.
- Animate row movement smoothly.
- Support arrow-key navigation, Enter to activate/select, and Escape to go back.
- Provide a light Switch-like theme and an azabache-dark theme.
- Show placeholder destinations in the lower bar without pretending that unimplemented services already work.

The selected tile uses orange in the light theme and crimson/burgundy in the dark theme. The indicator's placement and proportions should remain consistent between themes.

## Input model

Initial prototype:
- Left / Right: move through the software row.
- Up / Down: move focus between the software row and lower navigation.
- Enter: activate the focused item (placeholder action until application launching is implemented).
- Escape: return focus to the software row.

Target shell behavior:
- Super: HOME.
- Hold Super: quick menu.
- Super+C: request normal application closure.

Global Super handling is not implemented in the standalone prototype. Wayland compositors may reserve the key; it must be integrated and tested later rather than simulated with an unreliable application-level shortcut.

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
- Test in a separate session and provide a clear way to exit.
- Avoid privileged operations in the shell UI. Use narrow, documented service interfaces when elevated privileges are unavoidable.
- Do not run destructive file operations as part of discovery, indexing, or migration.
- Account for the target laptop's constrained memory and storage; avoid unnecessary resident services.

## Decisions still open

Implementation details may be selected as development progresses, provided they do not contradict the project overview:
- Desktop-entry filtering and launch behavior.
- Persistent settings format.
- Exact system-service interfaces.
- How to launch and foreground applications under the selected compositor.
- How to expose a separate test session safely.
- Packaging and installation method.
