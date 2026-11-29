# Changelog

All notable changes to Null-ADB. Author & developer: **Gab**.

## v1.0.2 — anime identity

### Changed
- **New banner.** The module banner is now an anime key visual — a girl in a
  flowing summer dress watching a huge glowing sunset — with the NULL·ADB
  wordmark set in Dela Gothic One and a pink-to-cyan title gradient.
- **`banner.svg` is animated.** Drifting sakura petals, a breathing sun bloom,
  god rays, twinkling stars and a light sweep across the wordmark. All motion is
  `transform`/`opacity` only and stops under `prefers-reduced-motion`.
- **The WebUI uses the same artwork** as a slowly drifting layer in the hero,
  under a graduated veil so every figure keeps full contrast, with eight sakura
  petals falling in the DOM.
- Typography in the banner is traced to vector paths, so it looks identical on a
  phone, in a browser and inside a manager's image renderer — no font install.
- Banner weight cut from 2.0 MB to 238 KB (8-bit, 256-colour palette).

### Fixed
- `na_games_list` returned exit 1 when no games had been scanned yet, which made
  the dashboard report a shell error on first open.

## v1.0.1 — AxManager plugin support & shell hardening

### Fixed
- **AxManager rejected the plugin.** `module.prop` now carries the two gating keys
  AxManager looks for — `axeronPlugin=10400` and `minAxManagerVersion=3.0.0` — so the
  module loads as an AxManager plugin instead of failing at install.
- **Action button could fail with a shell error.** Every button now goes through
  `core/bridge.sh`, a POSIX-only entry point that finds the module from any working
  directory, under any manager shell (dash, mksh, busybox ash, toybox sh), and never
  needs to write inside a read-only plugin directory.
- **Preset buttons reported failure when they had actually worked.** A preset now
  reports how many switches it applied and succeeds if at least one took effect.

### Added
- `core/bridge.sh` with both plain commands (`status`, `on 05`, `preset gaming`, …)
  and a guarded pass-through for the library functions the WebUI calls directly.
- Friendly, actionable error messages in the WebUI when a command cannot run.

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
