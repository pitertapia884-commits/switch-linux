# Development roadmap

This roadmap is ordered by dependencies. A milestone is complete only after its acceptance checks pass on the target Arch Linux system.

## Milestone 0 — Repository and prototype

- [x] Initialize repository.
- [x] Document product boundaries and initial architecture.
- [x] Create a standalone fullscreen HOME prototype.
- [ ] Build with Qt 6 on the target machine.
- [ ] Verify keyboard navigation, resizing, theme switching, and clean exit.
- [ ] Record screenshots and runtime findings before expanding the UI.

**Exit criteria:** the prototype builds and runs as a normal application without changing the current desktop configuration.

## Milestone 1 — HOME shell

- [x] Replace demo tiles with a C++ model that discovers graphical applications from XDG desktop-entry directories.
- [x] Read application names and icon metadata from system and user desktop-entry directories; filter hidden and non-application entries.
- Add favorites, ordering, and hide/show preferences without uninstalling software.
- [x] Launch selected applications through GIO's desktop-entry launcher.
- [x] Add an empty state and launch-failure feedback in the HOME prototype.

**Exit criteria:** HOME can display and launch installed applications without changing their files or package state.

## Milestone 2 — Navigation and quick menu

- Add a consistent focus model for the software row and lower navigation.
- Implement the right-anchored quick menu as part of the fullscreen shell UI.
- Add manual brightness, volume, airplane mode, and manual sleep actions only where supported.
- Preserve the foreground application's state when opening and closing the quick menu.
- Integrate global HOME and hold-to-open behavior through a tested compositor/session mechanism.

**Exit criteria:** navigation and quick-menu behavior are predictable and do not rely on fragile global key grabs.

## Milestone 3 — Settings foundation

- Add settings navigation and persistent per-user preferences.
- Implement themes, internet status/configuration, Bluetooth audio, screen lock, notifications, and manual sleep.
- Add user profile management through real Linux accounts with careful permission boundaries.
- Show only capabilities supported by the current machine and services.

**Exit criteria:** settings changes are validated, persisted, and reversible.

## Milestone 4 — Library and data management

- Add a separate user-selected games folder scanner.
- Detect candidate launch targets without moving or modifying game files.
- Support custom game names, icons, and cover art.
- Add storage usage summaries, including the ten largest folders.
- Add explicit capture export/deletion and save backup/restore where technically reliable.
- Support moving software only when the installation method and destination make it safe.

**Exit criteria:** library and storage operations are transparent, opt-in, and non-destructive.

## Milestone 5 — Console experience

- Add Album/captures, notifications, sound and transition settings, accessibility, and a multimedia destination.
- Add a software-store equivalent only after a safe, clear package-source model is designed.
- Add update status and user-confirmed update handoff; do not silently run package operations.
- Tune animations and layout against the classic Switch reference.

**Exit criteria:** the core console-like experience is coherent without pretending Linux has Nintendo-exclusive online services.

## Milestone 6 — Session integration

- Evaluate the safest way to run the shell as a separate session.
- Preserve Niri and its configuration as a fallback.
- Test suspend/resume, app switching, and memory pressure.
- Only consider primary-session use after repeated successful tests and a documented rollback path.

**Exit criteria:** a reversible, separately selectable session works reliably. No existing desktop configuration is overwritten.

## Working rule

Prefer small, reviewable commits. Each milestone should include build/run instructions and manual acceptance checks. Do not mark a feature complete merely because its UI exists; system behavior must be implemented and tested.


- [x] Add HOME filters for all detected entries, applications only, and games only (games identified through the `Game` desktop-entry category).
