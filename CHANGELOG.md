# Changelog

All notable changes to Null-ADB. Author & developer: **Gab**.

## v1.0.0 — first unified release

### Added
- **One module instead of eight.** All tweak logic merged into `core/lib.sh` with a
  single registry of 56 switches across 7 categories.
- **New WebUI** — animated memory core, live CPU/temp/refresh/battery telemetry,
  9-tab shell with scroll-snap navigation, searchable 56-switch catalog, per-switch
  detail sheet with risk and root requirements, 4 presets and master restore.
- **Animated banner** (`banner.svg`) and a matching static module banner (`banner.png`).
- **Frame-rate holder** with target picker (60/90/120/144 Hz) and game-mode re-assertion.
- **Exact restore contract**: every primitive records the original once and
  `uninstall.sh` / *Restore all* write it back, deleting keys that did not exist.
- **Capability probing** so shell-only installs skip property switches with a clear
  message instead of silently failing.
- **Test suites**: 84 shell assertions (dash + busybox ash) and 34 WebUI assertions (jsdom).

### Changed
- Device spoofing, kernel sysfs writes, iptables DNS redirection and `pm.dexopt`
  overrides from the legacy modules were deliberately **not** merged — see
  [docs/CREDITS.md](docs/CREDITS.md#what-changed-in-the-merge).
- The eight original modules moved to `legacy/` with their history and licenses intact.

### Fixed
- Rootless installs no longer report success for switches they could not apply.
- Turning a switch off now restores the *original* value, not a hard-coded default.
