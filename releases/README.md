# Downloads

Installable Null-ADB module builds. These are the same artifacts produced by
`sh build.sh` at the repository root — committed here so they can be downloaded
directly from GitHub without a Release asset.

| Version | File | Size | SHA-256 |
|---|---|---|---|
| **v1.0.3** | [`nulladb-v1.0.3.zip`](nulladb-v1.0.3.zip) | 550 KB | `7242c57dfa442159ab4ee30f4e225cff8324c7eb654dda796e97060ef4ef4c61` |
| v1.0.2 | [`nulladb-v1.0.2.zip`](nulladb-v1.0.2.zip) | 772 KB | `2b24ce0723eb533c24bcdbd0f02ced90120d60e74380b50c9bfe8a66ebd589ae` |
| v1.0.0 | [`nulladb-v1.0.0.zip`](nulladb-v1.0.0.zip) | 976 KB | `84bd8950367d3fe51eba14912041cce2bf00d36c6ed95b862be8716ae55c6d98` |

## Install

1. Download the zip on your phone.
2. Flash it in **KernelSU**, **AxManager** or **Magisk** (Android 10+ / API 29+).
3. Reboot once so the module mounts.
4. Open the module's **WebUI**, or tap its **Action** button for a one-tap profile.

## Verify before flashing

```sh
sha256sum nulladb-v1.0.3.zip
# 7242c57dfa442159ab4ee30f4e225cff8324c7eb654dda796e97060ef4ef4c61  nulladb-v1.0.3.zip
```

## Contents

```
META-INF/com/google/android/update-binary    installer entry
module.prop                                  id=nulladb · author=Gab · v1.0.3
                                             axeronPlugin=10400 (AxManager >= 3.0)
customize.sh                                 verifies scripts, probes device
service.sh / action.sh / uninstall.sh        boot apply, profile toggle, exact restore
post-fs-data.sh                              log rotation only
core/lib.sh                                  56-switch engine with backup/restore
core/bridge.sh                               resilient entry point used by the WebUI
system/bin/nulladb                           CLI
webroot/                                     the dashboard (anime hero + dashboard)
webroot/assets/anime-art.png                 key visual used behind the dashboard hero
banner.png                                   module banner (anime, 1200x320)
banner.svg                                   the same banner as a 4.7 KB vector
```

## v1.0.3 highlights

- **Install fixed.** The module no longer aborts with
  `syntax error: unexpected ";"`. `core/lib.sh` and `core/bridge.sh` now use
  `if`/`elif` dispatch instead of `case`, so not one `;;` terminator ships.
- **Minimalist, lighter WebUI.** The hero keeps the key visual and one wash; the
  sakura, aurora, drifting art, animated grid, blurred orbs, scan band and grain
  are gone, along with every looping animation in the dashboard.
- **`backdrop-filter` removed** from all six glass surfaces — the sticky bars
  were re-blurring the page on every scroll frame.
- **Minimalist banner.** Flat cream type, one hairline, one small figure.
  `banner.svg` went from 556 KB to **4.7 KB**; the zip from 772 KB to **550 KB**.

## v1.0.2 highlights

- New anime banner, static (`banner.png`) and animated (`banner.svg`).
- The same artwork appears inside the WebUI, with falling sakura petals.
- **AxManager support**: `axeronPlugin=10400` + `minAxManagerVersion=3.0.0`.
- **Action button fixed**: it finds the module from any working directory and
  no longer surfaces a shell error.
