<div align="center">

<img src="anime-banner-full.jpg" alt="Null-ADB — Android Performance Suite by Gab" width="100%">

# NULL-ADB

**A single, reversible performance layer for Android — 56 switches, one animated dashboard, zero guesswork.**

Author &amp; developer: **Gab** · `v1.0.1`

[![Android](https://img.shields.io/badge/Android-10%20–%2016-22e0ff?style=flat-square)](#requirements)
[![Root](https://img.shields.io/badge/Root-optional-7c5cff?style=flat-square)](#root-vs-shell)
[![WebUI](https://img.shields.io/badge/KernelSU%20·%20AxManager%20·%20Magisk-WebUI-ff4fd8?style=flat-square)](#the-webui)
[![Reversible](https://img.shields.io/badge/Every%20switch-100%25%20reversible-3de8a8?style=flat-square)](#safety)

</div>

---

## What it is

Null-ADB merges eight separate Android tweak modules into **one module with one interface**:

| Absorbed module | What came across |
|---|---|
| **Echidna FPS** | Frame-rate holder loop, game detection, per-game Game Mode assertions |
| **VOID CPU Ultra** | 50 CPU/GPU/render/power tweaks — scheduler, USAP, compaction, phantom killer, renderer flags |
| **NexaCore** | RAM-adaptive `activity_manager` constants, power harmony, touch drift, network threading, perf stride |
| **Amethyst RAM** | Soft compaction pass and background trim behaviour |
| **Touch Enhancer** | Touch sensitivity, tap delay, palm-rejection / velocity-tracker config |
| **MLBB Optimizer** | Renderer + touch-prop knowledge folded into graphics/interface switches |
| **HyperUnlocked** | High-refresh-rate lock and the responsive-device idea behind the WebUI |
| **Others** | Verification & logging toggles, fstrim scheduling, dithering, tuning flags |

The originals are preserved untouched in [`legacy/`](legacy) for reference. Nothing is copied blindly: every operation was rewritten into a single POSIX library with a **backup-before-write** contract, so no switch can leave your phone half-tuned.

```
56 switches   ·   7 categories   ·   4 presets   ·   1 WebUI   ·   0 leftover values
```

---

## The WebUI

The dashboard runs inside **KernelSU**, **AxManager** or **Magisk**'s WebUI shell — and in any browser for preview.

```
webroot/
├─ index.html        semantic shell, inline SVG sprite
├─ css/app.css       design system: tokens, ambient layer, components
├─ js/catalog.js     presentation metadata for all 56 switches
├─ js/app.js         state, shell bridge, rendering, gestures
└─ assets/           launcher icon (96 / 192 / 512)
```

**Highlights**

- **Live memory core** — a conic gradient ring fed by real `/proc/meminfo`, plus CPU load, silicon temperature, refresh rate and battery, refreshed every 5 s while visible.
- **5-slot tab bar** (Home · Perf · Game · Tune · More) that fits a 360 px screen without scrolling, with the deep sections one tap away in the More sheet — plus per-category progress bars on the dashboard.
- **Every switch is documented** — tap any row for risk level, root requirement and an honest description of what it changes.
- **Presets** — *Performance*, *Gaming*, *Battery*, *Balanced* apply a curated bundle in one tap.
- **Search** across labels, descriptions and ids.
- **Restore points** — the Device tab lists every original value Null-ADB has recorded, so you can see exactly what is revertible before you touch anything.
- **Master restore** — one confirm dialog, every original value put back.
- **Hardware-aware presets** — low-RAM phones get a tighter cache ceiling instead of the generic 64.
- **Honest degradation** — without `ksu.exec` the UI runs in preview mode; without root it explains which switches it skipped instead of failing silently.
- **Cheap on a phone** — page-driven layer animation, spring transitions kept short and GPU-friendly. A [CSS contract test](tests/ui.test.js) asserts there are no external font/image requests.

<div align="center">
<img src="webroot/assets/icon.png" width="96" alt="Null-ADB icon">
</div>

---

## Install

1. Download **[`releases/nulladb-v1.0.3.zip`](releases/nulladb-v1.0.3.zip)** — direct link, no release page needed.
   - SHA-256 checksum: [`nulladb-v1.0.3.zip.sha256`](releases/nulladb-v1.0.3.zip.sha256)
   - direct raw URL: `https://raw.githubusercontent.com/Inkflow-Gab/Null-ADB/arena/a6f9782e-null-adb/releases/nulladb-v1.0.3.zip`
   - or run `sh build.sh` yourself
2. Flash it in **KernelSU / AxManager / Magisk** — Android 10+ (API 29).
3. Reboot once so the module mounts.
4. Open the module's **WebUI**, or press its **Action** button for a one-tap profile.

CLI, if you prefer a terminal:

```sh
nulladb status           # JSON: every switch + game list
nulladb device           # hardware / battery snapshot
nulladb on  ui.hzmax     # toggle a switch
nulladb off ui.hzmax
nulladb preset gaming    # balanced | performance | battery | gaming
nulladb fps 120          # frame-rate holder target
nulladb clean            # one-shot deep clean
nulladb restore          # put every original value back
```

---

## Root vs shell

| | Shell / ADB (no root) | Root |
|---|---|---|
| `settings`, `cmd device_config` switches | ✅ | ✅ |
| Frame-rate holder, Game Mode, cleaners | ✅ | ✅ |
| WebUI | ✅ | ✅ |
| `debug.*` / `persist.*` property switches (Graphics tab, log buffers, dithering) | skipped with a clear message | ✅ |

Null-ADB probes capabilities at install time (`settings`, `cmd`, `device_config`, uid) and shows exactly which mode you are in on the Device tab.

---

## Safety

- **Backup before write.** Each primitive stores the original once, keyed by namespace and name, before anything changes.
- **Exact undo.** Turning a switch off restores the original value — including *deleting* a key that did not exist before.
- **Master restore & uninstall both work.** `uninstall.sh` calls the same restore path, so removing the module reverts everything.
- **No blind `su`.** When root is missing, property switches report `needs root` instead of silently misbehaving.
- **No network.** The WebUI makes zero requests — no fonts, no images, no telemetry.
- **Input is validated.** Package names and switch ids are matched against the registry; a value containing `;` can never reach the shell.

---

## Build & test

```sh
sh build.sh            # -> nulladb-v1.0.3.zip
sh tests/run.sh        # core: 84 assertions on dash + busybox ash
node tests/ui.test.js  # WebUI: 34 assertions in jsdom
```

`tests/run.sh` fakes `settings`, `cmd`, `device_config`, `getprop`, `dumpsys`, `pm`, `am` and `setprop`, then for **every one of the 56 switches** asserts:

1. turning it on writes the expected value,
2. turning it off restores the store to a byte-identical snapshot,
3. state tracking is correct,
4. a full `restore_all` clears everything.

It also covers rootless refusal, command-injection attempts, JSON escaping and refresh-rate detection — on both `dash` and `busybox ash`, the two shells that matter on Android.

---

## Layout

```
nulladb/
├─ module.prop            id=nulladb · author=Gab · banner=banner.png
├─ customize.sh           installer: verifies scripts, probes device
├─ service.sh             re-applies enabled switches after boot
├─ action.sh              one-tap profile toggle
├─ uninstall.sh           exact restore, then cleanup
├─ post-fs-data.sh        log rotation only — never blocks boot
├─ core/lib.sh            the whole engine: registry, backups, CLI, JSON
├─ system/bin/nulladb     CLI entry point
├─ webroot/               the dashboard
├─ banner.svg             minimal anime banner — 4.7 KB, hand-written, static
├─ banner.png             same banner raster (module.prop), 104 KB
├─ banner.jpg             JPEG for listings, 34 KB
├─ anime-banner-full.jpg  1600×900 key visual (README / social), 76 KB
├─ anime-banner.webp      compact copy used by listings, 7.5 KB
├─ core/bridge.sh         resilient shell entry point (see Troubleshooting)
├─ .assets-src/           font + art sources and the reproducible builders
├─ legacy/                the eight original modules, untouched
├─ docs/CREDITS.md        what came from where
├─ preview/index.html     open this to preview the WebUI locally
└─ tests/                 shell mock harness + jsdom UI suite
```

---

## Credits

Null-ADB is authored and maintained by **Gab**. Its tweak catalog was derived from the eight modules preserved in [`legacy/`](legacy); each original author's code and license stays in its own folder, and [`docs/CREDITS.md`](docs/CREDITS.md) records exactly which switch came from which module.

> Null-ADB is not affiliated with Google, KernelSU, AxManager or Magisk. Tweaks change OS behaviour — use at your own risk, and start with a preset rather than all 56 switches at once.
