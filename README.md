# Null-ADB Plugin Hub

Null-ADB is a branded Android plugin workspace for **AxManager**. The same interface works as a standalone browser catalog and as the local WebUI of an importable AxManager plugin. It is not an APK or a replacement for the AxManager host.

## Try the WebUI

Requires Node.js 20.19+ or 22.12+ and Python 3.10+ for ZIP packaging.

```sh
npm ci
npm run dev
```

Explore 307 entries indexed from the [Magisk Module AxManager directory](https://www.magiskmodule.com/category/axmanager-plugin) on **2026-11-29**. Search by name or author, filter by category, and save a local shortlist. Directory metadata is a static snapshot, so use each listing’s upstream link for current releases and compatibility. Categories are assigned by Null-ADB for browsing, not device support guarantees.

## Install in AxManager

1. Use a recent [AxManager](https://github.com/fahrez182/AxManager) with plugin API `30000` and an active service. ADB/shell mode is enough for supported diagnostics; exact access varies by Android version and OEM.
2. In the browser preview, choose **Get Null-ADB → Download ZIP**, or run `npm run package:plugin` and copy `public/downloads/null-adb.zip` to your Android device.
3. Import the ZIP from AxManager’s **Plugins** screen, open **Null-ADB Plugin Hub → WebUI**, and select **Diagnostics**.

The six built-in tools read device info, memory, battery, thermal status, interface counters, and disk space. The browser view provides labeled samples, not live device values. Inside AxManager the WebUI uses only bundled assets and invokes a fixed list of read-only probes through the asynchronous bridge; diagnostic results stay on the device. The plugin does not start background services or apply tweaks.

Third-party modules are **indexed, not bundled, rebranded, or automatically installed**. Original names and authors are retained. Inspect upstream code, licensing, permissions, and compatibility before installing community releases. The included diagnostic adaptations are credited in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES), with the upstream MIT notice retained.

## Build and verify

```sh
npm test
npm run build
```

- `dist/`: static browser build, including `downloads/null-adb.zip`.
- `public/downloads/null-adb.zip`: the AxManager installation archive, with `module.prop` at its root and the self-contained interface under `webroot/`.
- `src/catalog.js` and `src/directory-snapshot.js`: the catalog and local diagnostic definitions.
- `plugin/system/bin/nulladb-diagnose`: the fixed, read-only Android command dispatcher.

On-device smoke test: with AxManager running in shell mode, open the WebUI, run **Device Overview**, and check that it reports the expected Android version. Then check **Battery Status**, navigate back, and open an upstream listing to confirm it leaves the plugin WebView. Permission failures on some OEM builds are shown in the diagnostic dialog.
