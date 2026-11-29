# Echidna FPS — changelog

## v2.1 (versionCode 3)
Still FPS only: exactly 40 cards, no diagnostics, 4 languages (pt default), same theme, shared.sh unchanged.

Lag (what the module itself did that could cost FPS)
- Fixed performance mode (`cmd power set-fixed-performance-mode-enabled true`) was ON by default: on most
  SoCs it pins clocks at a sustainable level, so peak FPS drops. Now OFF by default, honest text.
- Thermal status override 0 stays OFF by default (it can make the SoC throttle harder later); honest text.
- Manual-list loop ran `dumpsys activity activities` every 4 s for the whole match (system_server lock work).
  Now the game's own `/proc/<pid>/oom_score_adj` is read with a shell builtin every 5 s (0 = on screen,
  >= 600 twice = left); `dumpsys` foreground read only on phones where /proc is not readable.
- VOID source: per-tick `pidof` replaced by a builtin read of VOID's marker + `/proc/<pid>` check.
- In a match: no dumpsys / pm / settings / file scans / compile; settings, source and game list are cached;
  one light `dumpsys deviceidle get screen` a minute (manual list only) to end a match left with the screen off.
- `am kill-all` (shared.sh helper) 45 s after load killed every background process incl. Google Play
  services, which then restarted during the match. Replaced by a once-per-match job 60 s after load that
  `am kill`s only third-party apps idle in cache (adj >= 900), staggered, max 20.
- Trim memory ran every 15 min on 25 apps (simultaneous GC bursts). Now once per match, max 12, staggered,
  only apps in background (adj >= 700).
- Stop list / trim / kill / restrict never touch: the game and its `pkg:*` processes, Play services /
  Games / Store / GSF, keyboard, launcher, SystemUI, Bluetooth, phone, AxManager / Shizuku, and any app in use
  (adj < 700: visible, music, voice call, foreground service).
- In-game values are written once per session (backup line 3 remembers the value written): a switch change
  in game no longer re-writes the refresh rate and other unchanged keys.
- Refresh rate: only modes with the CURRENT resolution (active mode id / "modeId N" / "real WxH" / wm size);
  unknown resolution with mixed-resolution modes = card locked ("res"). Re-read every 10 min outside matches.
- cached_low: 16 / 24 / 32 by RAM (was 12 on <= 4 GB).
- freezer: only `cached_apps_freezer` (applied at runtime on Android 12+), only with a kernel freezer cgroup,
  locked as "already on" when the phone already freezes; the boot-only device_config flag is no longer touched
  (v2.0 leftovers are given back).
- Speed compile starts only with the screen off (a running dexopt can't be stopped if a game opens).

Universal Unlock (why nothing was edited, fixed)
- Android/data path: the first readable of /sdcard, /storage/emulated/<user>, /storage/self/primary,
  /data/media/<user>, /mnt/user/<user>/emulated/<user>; per game the first path where its folder is visible;
  write access tested; card locked with a reason when Android/data can't be read at all.
- Games without a visible folder were silently dropped from the set; now reported ("nodir").
- Edits happen at once for every selected game that is not running (turn on, target change, game added,
  boot, new "Aplicar agora" / applynow). A game process lingering in background is reported as "running"
  and retried when it closes; `pkg:push`-type service processes no longer count as the game running.
- Content sniffing instead of extensions: <= 4 MB, first 4 KB without NUL = text (INI/CFG/JSON/XML/key=value/
  key: value/YAML); GVAS = Unreal save; PNG/JPEG/OGG/RIFF/ZIP/UnityFS/gzip skipped by magic; depth 8,
  ~3000 files and a time budget per game; one grep per batch pre-filters files with FPS words.
- Keys normalized (case, `_ . -` and spaces ignored), broader list (fps, fpscap, framelimit, frameratecap,
  targetframerate, refreshrate 30-144, high-FPS booleans -> on, vsync/vSyncCount -> off, bSmoothFrameRate,
  fpsmode/fpslevel only 30/45/60/90); JSON quoted numbers/booleans and keys with spaces; XML key="" value="".
  Formatting kept (quotes, spacing, case, 60.0 stays a float, True/true/1, CRLF, final newline).
- Also scanned: text files of Android/obb/<pkg>/ (.obb skipped) and a top-level storage folder named after the
  game (package words / app label from the WebUI), only if it exists.
- `[Section]` INI files are no longer mistaken for JSON arrays; Engine.ini in Saved/Config/Android is always
  handled (the block adds the FPS keys it lacks).
- A family whose file type changed is still given back (manifest families outside the current type are restored).
- Read-only files: the manifest is rolled back when the write fails (nothing claimed that wasn't written).
- Per-game result file res/<pkg> (ok / none + folders scanned + counts / running / ingame / nodir / ro / off /
  budget) shown in the "Arquivos editados" sheet instead of a generic "Nada editado".
- File guard: one `pm list packages --show-versioncode` for all games + APK path; never while a game is on
  screen; folder scans requested during a match are deferred until it ends.

Compatibility
- Never assumes busybox: missing applets are linked (fallback only) to a busybox found in Magisk / KernelSU /
  APatch / AxManager / system paths; code paths without od (GVAS locked), cmp/md5sum (cksum), pidof (ps / /proc),
  xargs (per file), timeout; no `sed -i` on /sdcard (temp + `cat >`), no `stat`, no `od` for line endings,
  busybox `ps` `{comm}` format handled; tested under busybox ash, dash, and mksh + toybox + one-true-awk.
- Lock reasons per card (sdk29/30/31/33/34, noprop, nosettings, nodevcfg, nocmd, brand, noapp, nofiles,
  notool, res, hz60, nofreezer, already, refused) shown in the 4 languages.
- OEM refresh keys: only keys that already exist on the phone (read in compat): Hz-number keys
  (miui_refresh_rate, user_refresh_rate system/secure, screen_refresh_rate, refresh_rate, display_refresh_rate)
  get the game's rate; oneplus_screen_refresh_rate 1 (60 Hz) -> 0. The Xiaomi card is now "Other makers".
- min_refresh_rate card gated to Android 11+, peak to Android 10+.

UI
- "Selecionar todos" + "Limpar" in every app picker (manual games, restrict list, stop list, Universal
  "Só os escolhidos"), applied to what the search shows. Manual game list now uses the same picker.
- "Aplicar agora" on the Universal card and in the result sheet (async; waits for the worker, then opens results).
- Universal card status line when Android/data is not readable.

Migration v2.0 -> v2.1 (once, marker `.init3`)
- fixedperf and thermal_hint switched off once (log line); every other setting, list and per-game choice kept;
  v2.0 manifests are understood (keys normalized) and restored byte-exact; cached hz / package lists re-read.

## v2.0 (versionCode 2)
FPS only: exactly 40 functions, no diagnostics.

New
- Universal Unlock (master switch, opt-in): scans only `/sdcard/Android/data/<game>/` of the games in the
  active list (depth 9, files < 2 MB, media/cache/bundles/databases skipped) and raises FPS keys / turns VSync
  off in INI-CFG-TXT-properties, JSON (shape-checked before and after), XML (3 forms) and Unreal GVAS .sav.
  Never lowers a value; per-file manifest with original values; restore writes back only Echidna's keys.
- Family cards: ue_engine (in-place + marked block with missing keys only), ue_vsync, ue_gus, gvas_fps,
  pubg_fps (FPSLevel), mc_fps, json_fps, xml_fps.
- file_guard: re-scan after game exit and when versionCode / lastUpdateTime change (dumpsys package, 10 min).
- boot_guard: re-scan at boot.
- hz split into hz_game (peak), hz_floor (min), hz_samsung, hz_xiaomi; per game "don't touch the screen".
- saver_hold now also holds automatic_power_save_mode (dynamic saver).
- hwui_debug_off (own card), strict_off (pointer location, show taps, layout bounds off during a game).
- FPS target 144; scope "all installed games of the list" / "only the ones I pick"; per-file result sheet.

Removed (not FPS): dnd_game, headsup_off, pause_store, log_quiet, presets, profile export/import,
charge_only_max, hot_guard card (heat safety is now internal: fixed performance + thermal hint release at
44 °C battery, back at 41 °C), per_game switch (per-game target always honoured), ue.list, log button.

Migration v1.0 -> v2.0 (once, at install / first run, marker `.init2`)
- Restores DND (kept if you changed it mid-match), heads-up, store RUN_ANY_IN_BACKGROUND, log buffer sizes
  from bk/gbk and releases their shared claims; gives back v1.0 file unlocks (PUBG byte, Minecraft keys,
  Engine.ini block) and deletes fbk/; drops preset.bak, ue.list and the removed keys; keeps your consent to
  file edits (universal_unlock=1) and adds those games to the manual list.

Fixes / efficiency
- busybox awk without math library: no `^` operator anywhere (float decode uses a loop).
- Text edits keep CRLF and a missing final newline byte-exact; work copy + cmp: files are written only
  when something really changed.
- apply_global no longer re-scans game files at boot unless boot_guard is on.
- set only accepts keys that exist in DEFAULTS (and never `enabled`).
