# Development roadmap

A milestone is complete only after its acceptance checks pass on the target Arch Linux system.

## Milestone 0 — Repository and HOME prototype

- [x] Initialize repository and document product boundaries.
- [x] Create a standalone fullscreen HOME prototype.
- [x] Discover installed applications through XDG desktop-entry files.
- [x] Launch selected applications through GIO in the prototype.
- [x] Add HOME filters for all entries, applications, and games.
- [x] User confirmed the current prototype and filters work on Arch.
- [ ] Continue visual comparison against the classic Switch HOME.

**Status:** the HOME prototype is a tested development application, not a complete desktop environment.

## Milestone 1 — Independent Wayland session and compositor strategy

- [x] Compare practical compositor/session options at an initial level.
- [x] Select Labwc as the first provisional compositor candidate for a reversible test.
- [x] Add a dedicated Labwc configuration inside the repository.
- [x] Add a session runner that starts HOME as Labwc's session client.
- [x] Add a development-only emergency exit.
- [ ] User validates nested startup from the existing Wayland session.
- [ ] Confirm application windows opened from HOME are managed by Labwc, not Niri.
- [ ] Confirm normal application windows are fullscreen in the test session.
- [ ] Review memory use, input behavior, and stability on the target laptop.
- [ ] Decide whether Labwc remains the compositor base or whether another approach is needed.
- [x] Keep Niri and Noctalia untouched; no Niri config edits, scripts, rules, binds, or reloads.
- [ ] Document a separate-session test and rollback plan before implementing login integration.

**Exit criteria:** a user-validated architecture for a standalone desktop session, independent of the user's existing Niri configuration.

## Milestone 2 — Core Switch desktop behavior

- [ ] Start Switch Linux shell as the session's desktop shell.
- [ ] Launch native Wayland and XWayland applications as managed fullscreen foreground apps.
- [ ] Return to HOME without closing the previous app.
- [x] Add a guarded Super+C normal-close request in the Labwc test config (HOME is protected).
- [x] Add temporary Alt+Tab / Alt+Shift+Tab window cycling for nested Labwc tests; Super can be intercepted by the host compositor.
- [ ] Replace the temporary window switcher with the custom Switch-like app switcher.
- [ ] Add a fullscreen Switch-like app switcher and restore app focus/state where supported.
- [ ] Implement short Super press to return to HOME and sustained Super press to open the quick menu; this needs session-level press/hold detection and Wayland focus coordination.
- [ ] Validate behavior with representative Wayland and XWayland applications.

**Exit criteria:** Switch Linux operates as an independent desktop environment, not as a launcher running inside another desktop.

## Milestone 3 — HOME and system navigation

- [ ] Favorites, ordering, and hide/show preferences.
- [ ] Separate user-selected games library with custom names/icons/covers.
- [ ] Integrated quick menu with manual brightness, volume, airplane mode, and manual sleep where supported.
- [ ] Preserve the foreground app when opening and closing the quick menu.

## Milestone 4 — Settings and system services

- [ ] Settings navigation and persistent per-user preferences.
- [ ] Themes, internet, Bluetooth audio, screen lock, notifications, and manual sleep.
- [ ] User profile management through real Linux accounts with careful permission boundaries.
- [ ] Capability checks for hardware-dependent features.

## Milestone 5 — Library and data management

- [ ] Storage usage summaries, including the ten largest folders.
- [ ] Explicit capture export/deletion and save backup/restore where technically reliable.
- [ ] Move software only when installation method and destination make it safe.

## Milestone 6 — Console experience and release

- [ ] Album/captures, notifications, sound and transition settings, accessibility, and multimedia destination.
- [ ] Software-store equivalent only after a safe package-source model is designed.
- [ ] Update status and user-confirmed update handoff; no silent package operations.
- [ ] Repeated session tests, memory-pressure tests, suspend/resume tests, and documented rollback.
- [ ] Only after successful validation, offer Switch Linux as a separately selectable login session.

## Working rules

- Switch Linux is a desktop environment, not a launcher.
- Never modify the user's Niri or Noctalia configuration.
- Prefer small, reviewable commits.
- Test on the target Arch system before marking behavior complete.
- Never confuse a UI mockup with a working system integration.
