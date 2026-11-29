# Null-ADB — Provenance

**Author & developer: Gab.**

Null-ADB is a single module. Its switch catalog was derived from the eight
modules that previously lived at the repository root and are now preserved,
unmodified, in [`legacy/`](../legacy). Those directories retain their own
licenses (`legacy/HyperUnlocked/LICENSE` is GPL-3.0, `legacy/TouchEnhancerV5.0/LICENSE`
is All-Rights-Reserved) and are kept only as reference material — they are not
built into the Null-ADB zip.

Per the project owner's instruction, the shipping module (`module.prop`,
installer output, WebUI and documentation) carries the Null-ADB name with **Gab**
as author and developer. This page exists so the technical lineage is auditable:
if a switch misbehaves, you can see which original module the technique came
from and read that module's own notes.

## Where each switch came from

| Null-ADB switch id | Technique originated in |
|---|---|
| `perf.sustained` | VOID CPU Ultra `tweaks/cpu/01_sustained_perf_mode.sh` |
| `perf.scheduler` | VOID CPU Ultra `02_scheduler_max_load.sh` |
| `perf.settle` | VOID CPU Ultra `03_bg_settle_time.sh` |
| `perf.grace` | VOID CPU Ultra `04_top_fgs_grace.sh` |
| `perf.cached` | VOID CPU Ultra `05_max_cached_procs.sh` |
| `perf.usap` | VOID CPU Ultra `06_usap_pool.sh`, MLBB `system.prop` |
| `perf.compaction` | VOID CPU Ultra `07_compact_action.sh`, Amethyst RAM |
| `perf.phantom` | VOID CPU Ultra `08_phantom_killer_off.sh` |
| `perf.atrace` | VOID CPU Ultra `09_disable_atrace.sh` |
| `perf.standby` | VOID CPU Ultra `10_app_standby_off.sh` |
| `perf.priority` | VOID CPU Ultra `tweaks/gpu/07_render_priority.sh` |
| `perf.async` | NexaCore `05_perf_stride.sh` |
| `perf.previous` | NexaCore `01_task_synergy.sh` constants |
| `gpu.renderer` | VOID CPU Ultra `tweaks/gpu/01_skia_renderer.sh`, MLBB GPU selector |
| `gpu.vsync` | VOID CPU Ultra `02_gpu_vsync.sh` |
| `gpu.multithread` | VOID CPU Ultra `03_multithread_render.sh` |
| `gpu.tracing` | VOID CPU Ultra `04_gpu_tracing_off.sh` |
| `gpu.layers` | VOID CPU Ultra `05_hwui_layers_off.sh` |
| `gpu.overdraw` | VOID CPU Ultra `06_hwui_overdraw_off.sh` |
| `gpu.debuglayers` | VOID CPU Ultra `08_debug_layers_off.sh` |
| `gpu.vrflinger` | VOID CPU Ultra `09_vr_flinger_off.sh` |
| `gpu.forcedark` | VOID CPU Ultra `tweaks/render/06_force_dark_off.sh` |
| `ui.anim05` / `ui.anim0` | VOID CPU Ultra `tweaks/render/03–05_*_anim*.sh` |
| `ui.blur` | VOID CPU Ultra `tweaks/render/02_blur_off.sh` |
| `ui.bubbles` | VOID CPU Ultra `tweaks/render/07_disable_bubbles.sh` |
| `ui.badging` | VOID CPU Ultra `tweaks/system/05_notification_dots_off.sh` |
| `ui.smartselect` | VOID CPU Ultra `tweaks/system/03_smart_selection_off.sh` |
| `ui.spellcheck` | VOID CPU Ultra `tweaks/system/04_spell_checker_off.sh` |
| `ui.led` | VOID CPU Ultra `tweaks/system/06_led_off.sh` |
| `ui.dtmf` | VOID CPU Ultra `tweaks/system/07_dtmf_off.sh` |
| `ui.touch` | NexaCore `03_touch_drift.sh`, Touch Enhancer V5 habits |
| `ui.hzmax` | VOID CPU Ultra `tweaks/render/01_refresh_rate.sh`, HyperUnlocked device levels |
| `game.mode` | VOID CPU Ultra `tweaks/game/01_game_mode_api.sh`, Echidna FPS |
| `game.overlay` | VOID CPU Ultra `tweaks/game/02_global_game_opt.sh` |
| `game.jank` | VOID CPU Ultra `tweaks/game/06_jank_monitor_off.sh` |
| `game.finish` | VOID CPU Ultra `tweaks/game/08_always_finish_off.sh` |
| `game.fps` | Echidna FPS `core.sh` loop + VOID GPU Engine game detection |
| `bat.saver` | VOID CPU Ultra `tweaks/power/02_power_save_off.sh` (inverted) |
| `bat.adaptive` | VOID CPU Ultra `tweaks/power/01_adaptive_battery_off.sh`, NexaCore `02_power_harmony.sh` |
| `bat.doze` | VOID CPU Ultra `tweaks/power/03_doze_disable.sh` |
| `bat.ambient` | VOID CPU Ultra `tweaks/power/05_ambient_display_off.sh` |
| `bat.wifi` | VOID CPU Ultra `tweaks/power/06_wifi_sleep.sh` |
| `bat.netdata` | VOID CPU Ultra `tweaks/power/07_mobile_data_on.sh` |
| `bat.wake` | VOID CPU Ultra `tweaks/power/08_wifi_wakeup_off.sh` |
| `net.wifi` | NexaCore `04_net_thread.sh` |
| `net.netstats` | NexaCore `04_net_thread.sh` |
| `net.dns` / `net.dnsgoogle` | MLBB DNS changer (`system/etc/resolv.conf` + iptables) reimplemented as Private DNS |
| `net.ble` | NexaCore `02_power_harmony.sh` (`ble_scan_always_available`) |
| `sys.log` | VOID CPU Ultra `tweaks/system/01_disable_logging.sh` |
| `sys.verifier` | VOID CPU Ultra `tweaks/system/08_package_verifier_off.sh` |
| `sys.trim` | NexaCore `05_perf_stride.sh` (`fstrim_mandatory_interval`) |
| `sys.dither` / `sys.tuning` | NexaCore `05_perf_stride.sh` |
| `sys.classifier` | VOID CPU Ultra `tweaks/system/02_text_classifier_off.sh` |

## What changed in the merge

The originals are script collections with their own state, their own managers
and several global effects (kernel sysfs writes, `stop perfd`, iptables DNAT,
device spoofing, `pm.dexopt` */*). Null-ADB deliberately does **not** carry those
across:

- **Dropped: device spoofing.** MLBB's `ro.product.*` rewrite (posing as a
  Mi 11 Ultra) breaks Play Integrity and vendor apps.
- **Dropped: `stop perfd`, iptables DNAT, `pm.dexopt.*` overrides.** These are
  system-wide and survive a reboot on some ROMs; no honest "restore" exists.
- **Replaced: DNS set via iptables** → Private DNS (`private_dns_mode`), which is
  reversible through Android's own settings.
- **Replaced: kernel sysfs VM writes** (swappiness, min_free_kbytes,
  lowmemorykiller) → `device_config activity_manager` + `cmd activity` surfaces,
  which are backed up and restored per key.
- **Added: a backup contract.** Nothing in the merged module writes without
  recording the original first, which none of the originals did consistently.

See [`tests/run.sh`](../tests/run.sh) for the proof: for all 56 switches, on →
off leaves the device store byte-identical.
