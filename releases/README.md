# Downloads

Installable Null-ADB module builds. These are the same artifacts produced by
`sh build.sh` at the repository root — committed here so they can be downloaded
directly from GitHub without a Release asset.

| Version | File | Size | SHA-256 |
|---|---|---|---|
| **v1.0.2** | [`nulladb-v1.0.2.zip`](nulladb-v1.0.2.zip) | 772 KB | `2b24ce0723eb533c24bcdbd0f02ced90120d60e74380b50c9bfe8a66ebd589ae` |
| v1.0.0 | [`nulladb-v1.0.0.zip`](nulladb-v1.0.0.zip) | 976 KB | `84bd8950367d3fe51eba14912041cce2bf00d36c6ed95b862be8716ae55c6d98` |

## Install

1. Download the zip on your phone.
2. Flash it in **KernelSU**, **AxManager** or **Magisk** (Android 10+ / API 29+).
3. Reboot once so the module mounts.
4. Open the module's **WebUI**, or tap its **Action** button for a one-tap profile.

## Verify before flashing

```sh
sha256sum nulladb-v1.0.2.zip
# 2b24ce0723eb533c24bcdbd0f02ced90120d60e74380b50c9bfe8a66ebd589ae  nulladb-v1.0.2.zip
```

## Contents

```
META-INF/com/google/android/update-binary    installer entry
module.prop                                  id=nulladb · author=Gab · v1.0.2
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
```

## v1.0.2 highlights

- New **anime banner**, static (`banner.png`) and animated (`banner.svg`).
- The **same artwork appears inside the WebUI**, with falling sakura petals.
- **AxManager support**: `axeronPlugin=10400` + `minAxManagerVersion=3.0.0`.
- **Action button fixed**: it finds the module from any working directory and
  no longer surfaces a shell error.
