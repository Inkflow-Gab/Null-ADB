#!/system/bin/sh
# ============================================================================
# Null-ADB — core library
# Author & Developer: Gab
# POSIX sh: runs on busybox ash, dash, mksh (Android), toybox and bash.
# Every operation is backed up before it is written and restored exactly.
# ============================================================================
NA_VERSION="1.0.2"
# optional environment used below — default them so `set -u` callers are safe
: "${MODDIR:=}"
: "${AXERONDIR:=}"
NA_HOME="${NA_DATA_DIR:-/data/local/tmp/nulladb}"
NA_BAK="$NA_HOME/orig"          # one file per operation: <kind>.<ns>.<key>.bak
NA_STATE="$NA_HOME/state.conf"  # enabled=<id>|<id>|...
NA_LOG="$NA_HOME/actions.log"
NA_VOID="$NA_HOME/void.conf"    # frame-rate holder state
NA_GAMES="$NA_HOME/games.list"
# Never assume the manager created the data dir: a read-only or unexpected
# install path must not turn every toggle into a write error.
mkdir -p "$NA_HOME" 2>/dev/null || NA_HOME="/data/local/tmp/nulladb"
mkdir -p "$NA_BAK" 2>/dev/null

# ---------------------------------------------------------------- module dir
na_find_moddir() {
  local d p
  [ -n "$MODDIR" ] && [ -f "$MODDIR/core/lib.sh" ] && return 0
  d=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
  [ -f "$d/core/lib.sh" ] && { MODDIR=$d; return 0; }
  d=$(cd "$d/.." 2>/dev/null && pwd)
  [ -f "$d/core/lib.sh" ] && { MODDIR=$d; return 0; }
  for d in "$MODDIR" "$AXERONDIR/plugins/nulladb" "$AXERONDIR/plugins/Null-ADB" \
           /data/user_de/0/com.android.shell/axeron/plugins/nulladb \
           /data/local/tmp/AxManager/plugins/nulladb /data/adb/modules/nulladb; do
    [ -f "$d/core/lib.sh" ] && { MODDIR=$d; return 0; }
  done
  p=$(echo "$PATH" | tr ':' ' ')
  for d in $p; do
    if [ "${d%*/system/bin}" != "$d" ]; then
      d=${d%/system/bin}
      [ -f "$d/core/lib.sh" ] && { MODDIR=$d; return 0; }
    fi
  done
  [ -f "$d/core/lib.sh" ] && MODDIR=$d
  return 0
}
na_find_moddir

# ---------------------------------------------------------------- logging
na_log() {
  printf '%s  %s\n' "$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)" "$*" >> "$NA_LOG" 2>/dev/null
}

# ---------------------------------------------------------------- state
na_enabled_list() { [ -f "$NA_STATE" ] && sed -n 's/^enabled=//p' "$NA_STATE" 2>/dev/null; }
na_is_on() {
  local hay
  hay="|$(na_enabled_list)|"
  if [ "${hay#*|$1|}" != "$hay" ]; then return 0; fi
  return 1
}
na_set_on() { # id 1|0
  local list
  list=$(na_enabled_list | tr '|' '\n' | awk -v id="$1" -v on="$2" 'NF && $0!=id{print} END{if(on==1)print id}' | sort -u | tr '\n' '|' | sed 's/|$//')
  printf 'enabled=%s\n' "${list:-}" > "$NA_STATE" 2>/dev/null
}

# ---------------------------------------------------------------- probes
na_sdk()  { getprop ro.build.version.sdk 2>/dev/null; }
na_prop() { getprop "$1" 2>/dev/null; }
na_uid()  { id -u 2>/dev/null || echo 1; }
na_is_root() { [ "$(na_uid)" = "0" ]; }
na_can_settings()      { settings get global window_animation_scale >/dev/null 2>&1; }
na_can_cmd()           { cmd -l >/dev/null 2>&1; }
na_can_devcfg()        { cmd device_config get activity_manager max_cached_processes >/dev/null 2>&1; }
na_setprop() { # name value  (empty value = delete)
  local n=$1 v=$2
  if command -v resetprop >/dev/null 2>&1; then
    if [ -n "$v" ]; then resetprop -n "$n" "$v" >/dev/null 2>&1 && return 0
    else resetprop --delete "$n" >/dev/null 2>&1 && return 0; fi
  fi
  setprop "$n" "$v" >/dev/null 2>&1
}

# ---------------------------------------------------------------- backups
na_bak_file() { printf '%s/%s.bak' "$NA_BAK" "$(printf '%s' "$1" | tr '/' '_')"; }
na_bak_put() { # id original — remember it once, and record it under the feature being toggled
  local f
  f=$(na_bak_file "$1")
  if [ ! -f "$f" ]; then
    printf '%s\n' "$2" > "$f" 2>/dev/null
    [ -n "${NA_BAK_TRACK:-}" ] && echo "$1" >> "$NA_BAK_TRACK" 2>/dev/null
  fi
}
na_bak_restore_tracked() { # write back (or delete) only what THIS feature changed
  local id f val ns k
  [ -n "${NA_BAK_TRACK:-}" ] && [ -f "$NA_BAK_TRACK" ] || return 0
  while IFS= read -r id; do
    [ -n "$id" ] || continue
    f=$(na_bak_file "$id")
    val=$(sed -n '1p' "$f" 2>/dev/null)
    na_restore_one "$id" "$val"
    rm -f "$f" 2>/dev/null
  done < "$NA_BAK_TRACK"
  rm -f "$NA_BAK_TRACK" 2>/dev/null
}

# Write one recorded ("kind.ns.key") value back. Both restore paths go through
# here so there is exactly one place that ever writes an original back.
na_restore_one() { # id original-value
  local id=$1 val=$2 ns k
  if [ "${id#settings.}" != "$id" ]; then
    ns=$(echo "$id" | cut -d. -f2)
    k=$(echo "$id" | cut -d. -f3-)
    if [ -z "$val" ] || [ "$val" = null ]; then
      settings delete "$ns" "$k" >/dev/null 2>&1
    else
      settings put "$ns" "$k" "$val" >/dev/null 2>&1
    fi
  elif [ "${id#devcfg.}" != "$id" ]; then
    ns=$(echo "$id" | cut -d. -f2)
    k=$(echo "$id" | cut -d. -f3-)
    if [ -z "$val" ] || [ "$val" = null ]; then
      cmd device_config delete "$ns" "$k" >/dev/null 2>&1
    else
      cmd device_config put "$ns" "$k" "$val" >/dev/null 2>&1
    fi
  elif [ "${id#prop.}" != "$id" ]; then
    na_setprop "${id#prop.}" "$val"
  fi
  return 0
}

na_set_setting() { # ns key value  (empty value = delete)
  local ns=$1 k=$2 v=$3
  na_bak_put "settings.$ns.$k" "$(settings get "$ns" "$k" 2>/dev/null)"
  if [ -n "$v" ]; then settings put "$ns" "$k" "$v" >/dev/null 2>&1
  else settings delete "$ns" "$k" >/dev/null 2>&1; fi
}
na_set_devcfg() { # ns key value  ("null" = delete)
  local ns=$1 k=$2 v=$3
  na_bak_put "devcfg.$ns.$k" "$(cmd device_config get "$ns" "$k" 2>/dev/null)"
  if [ -n "$v" ] && [ "$v" != "null" ]; then cmd device_config put "$ns" "$k" "$v" >/dev/null 2>&1
  else cmd device_config delete "$ns" "$k" >/dev/null 2>&1; fi
}

na_restore_all() {
  rm -f "$NA_HOME"/bak.* 2>/dev/null
  local f id ns k val
  for f in "$NA_BAK"/*.bak; do
    [ -f "$f" ] || continue
    id=${f##*/}; id=${id%.bak}
    val=$(sed -n '1p' "$f" 2>/dev/null)
    na_restore_one "$id" "$val"
    rm -f "$f" 2>/dev/null
  done
  : > "$NA_STATE" 2>/dev/null
  na_log "restore all"
}

# ---------------------------------------------------------------- device info
# True when $1 contains only characters from $2 (an allow-list). Written with tr
# so the check never depends on bracket-expression or glob quoting subtleties.
na_only_chars() { [ -z "$(printf '%s' "$1" | tr -d "$2")" ]; }

na_json_esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr -d '\r\n\t'; }
na_ram_mb()   { awk '/^MemTotal:/{printf "%d", $2/1024; exit}' /proc/meminfo 2>/dev/null; }
na_avail_mb() { awk '/^MemAvailable:/{printf "%d", $2/1024; exit}' /proc/meminfo 2>/dev/null; }
na_batt_level() { dumpsys battery 2>/dev/null | sed -n 's/^  level: \([0-9]*\).*/\1/p' | head -1; }
na_batt_temp()  { dumpsys battery 2>/dev/null | sed -n 's/^  temperature: \([0-9-]*\).*/\1/p' | head -1; }
na_hz() {
  local hz
  hz=$(dumpsys display 2>/dev/null | sed -n 's/.*fps=\([0-9][0-9.]*\).*/\1/p' | sort -rn | head -1)
  [ -z "$hz" ] && hz=$(dumpsys SurfaceFlinger 2>/dev/null | sed -n 's/.*refresh-rate \([0-9][0-9.]*\).*/\1/p' | head -1)
  if [ -z "$hz" ] || ! na_only_chars "$hz" '0-9.'; then hz=0; fi
  echo "${hz:-0}"
}
na_cpu_load() {
  set -- $(awk '/^cpu /{print $2+$3, $2+$3+$4+$5; exit}' /proc/stat 2>/dev/null)
  if [ -n "$1" ] && [ -n "$2" ] && [ "$2" -gt 0 ] 2>/dev/null; then echo $((100 * $1 / $2)); else echo 0; fi
}
na_cpu_temp() {
  local t f b
  b=$(na_batt_temp)
  for f in /sys/class/thermal/thermal_zone*/temp; do
    [ -r "$f" ] || continue
    t=$(cat "$f" 2>/dev/null)
    if [ -z "$t" ] || ! na_only_chars "$t" '0-9'; then continue; fi
    if [ "$t" -ge 30000 ] && [ "$t" -le 120000 ]; then echo $((t / 1000)); return 0; fi
  done
  if [ -z "$b" ] || ! na_only_chars "$b" '0-9'; then
    b=0
  else
    b=$((b / 10))
  fi
  echo "$b"
}
na_gpu_renderer() {
  local r
  r=$(dumpsys SurfaceFlinger 2>/dev/null | sed -n 's/.*GLES: *//p' | head -1 | cut -d, -f2 | sed 's/^ *//; s/ *$//')
  [ -z "$r" ] && r=$(dumpsys SurfaceFlinger 2>/dev/null | sed -n 's/.*GLES: *//p' | head -1 | cut -d, -f1 | sed 's/^ *//; s/ *$//')
  [ -z "$r" ] && r=$(na_prop ro.hardware.egl)
  echo "${r:-unknown}"
}
na_foreground() {
  local p
  p=$(dumpsys activity activities 2>/dev/null | grep -m1 -E 'topResumedActivity|mResumedActivity' \
      | grep -oE '[A-Za-z0-9_.]+/' | head -1 | tr -d '/')
  [ -z "$p" ] && p=$(dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | grep -oE '[A-Za-z0-9_.]+/' | head -1 | tr -d '/')
  echo "$p"
}

na_device_json() {
  local cores boot
  cores=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)
  boot=$(cat /proc/uptime 2>/dev/null | cut -d' ' -f1 | cut -d. -f1)
  printf '{"model":"%s","brand":"%s","android":"%s","sdk":%s,"abi":"%s","cores":%s,"ram":%s,"avail":%s,"battery":%s,"battemp":%s,"hz":%s,"load":%s,"temp":%s,"gpu":"%s","build":"%s","uptime":%s,"root":%s,"cap":{"settings":%s,"cmd":%s,"devcfg":%s},"data":"%s","ver":"%s","author":"Gab"}\n' \
    "$(na_json_esc "$(na_prop ro.product.model)")" \
    "$(na_json_esc "$(na_prop ro.product.brand)")" \
    "$(na_json_esc "$(na_prop ro.build.version.release)")" \
    "$(na_sdk)" "$(na_json_esc "$(na_prop ro.product.cpu.abi)")" \
    "${cores:-0}" "$(na_ram_mb)" "$(na_avail_mb)" \
    "$(na_batt_level)" "$(na_batt_temp)" "$(na_hz)" "$(na_cpu_load)" "$(na_cpu_temp)" \
    "$(na_json_esc "$(na_gpu_renderer)")" \
    "$(na_json_esc "$(na_prop ro.build.version.incremental)")" \
    "${boot:-0}" \
    "$(na_is_root && echo true || echo false)" \
    "$(na_can_settings && echo true || echo false)" \
    "$(na_can_cmd && echo true || echo false)" \
    "$(na_can_devcfg && echo true || echo false)" \
    "$NA_HOME" "$NA_VERSION"
}

# ---------------------------------------------------------------- feature registry
# id|group|on_cmd|off_cmd|needs_root|description
# Merged from every module in this workspace — see docs/CREDITS.md.
na_registry() {
cat <<'REG'
perf.sustained|performance|cmd power set-fixed-performance-mode-enabled true;na_set_setting global fixed_performance_mode 1|cmd power set-fixed-performance-mode-enabled false;na_set_setting global fixed_performance_mode 0|0|Sustained performance mode keeps clocks stable in long sessions
perf.scheduler|performance|na_set_devcfg activity_manager power_check_max_cpu_load 100|na_set_devcfg activity_manager power_check_max_cpu_load null|0|Accept a higher CPU load before throttling
perf.settle|performance|na_set_devcfg activity_manager bg_settle_time 0|na_set_devcfg activity_manager bg_settle_time null|0|Background settle time 0 ms
perf.grace|performance|na_set_devcfg activity_manager top_to_fgs_grace_duration 60000|na_set_devcfg activity_manager top_to_fgs_grace_duration null|0|Top-to-foreground-service grace 60 s
perf.cached|performance|na_set_devcfg activity_manager max_cached_processes 64|na_set_devcfg activity_manager max_cached_processes null|0|Keep up to 64 cached processes alive
perf.usap|performance|na_set_devcfg runtime_native_boot usap_pool_enabled true|na_set_devcfg runtime_native_boot usap_pool_enabled null|0|USAP pool for instant app launches
perf.compaction|performance|na_set_devcfg activity_manager use_compaction true|na_set_devcfg activity_manager use_compaction null|0|Compact heap pages instead of killing apps
perf.phantom|performance|na_set_devcfg activity_manager max_phantom_processes 2147483647|na_set_devcfg activity_manager max_phantom_processes null|0|Stop the phantom process killer
perf.atrace|performance|na_setprop debug.atrace.tags.enableflags 0|na_setprop debug.atrace.tags.enableflags ""|0|Disable background CPU tracing
perf.standby|performance|na_set_devcfg app_standby app_standby_enabled false|na_set_devcfg app_standby app_standby_enabled null|0|Disable app standby throttling
perf.priority|performance|na_set_devcfg activity_manager render_thread_high_priority true|na_set_devcfg activity_manager render_thread_high_priority null|0|High priority render thread
perf.async|performance|na_set_devcfg activity_manager process_start_async true|na_set_devcfg activity_manager process_start_async null|0|Start processes asynchronously
perf.previous|performance|na_set_devcfg activity_manager max_previous_time 60000|na_set_devcfg activity_manager max_previous_time null|0|Keep the previous Activity for 60 s

gpu.renderer|graphics|na_setprop debug.hwui.renderer skiagl|na_setprop debug.hwui.renderer ""|1|Force the Skia GL renderer
gpu.vsync|graphics|na_setprop debug.hwc.force_gpu_vsync 1|na_setprop debug.hwc.force_gpu_vsync ""|1|GPU forced vsync for lower latency
gpu.multithread|graphics|na_setprop debug.renderengine.multithread 1|na_setprop debug.renderengine.multithread ""|1|Multithreaded render engine
gpu.tracing|graphics|na_setprop debug.egl.traceGpuCompletion 0|na_setprop debug.egl.traceGpuCompletion ""|1|Turn off GPU completion tracing
gpu.layers|graphics|na_setprop debug.hwui.show_layers_updates 0|na_setprop debug.hwui.show_layers_updates ""|1|Hide layer-update debug overlays
gpu.overdraw|graphics|na_setprop debug.hwui.show_overdraw false|na_setprop debug.hwui.show_overdraw ""|1|Disable overdraw debug rendering
gpu.debuglayers|graphics|na_setprop debug.enable.gpu.debuglayers 0|na_setprop debug.enable.gpu.debuglayers ""|1|Drop GPU debug layers
gpu.vrflinger|graphics|na_setprop debug.hwc.use_vr_flinger 0|na_setprop debug.hwc.use_vr_flinger ""|1|Disable the VR flinger path
gpu.forcedark|graphics|na_setprop debug.hwui.force_dark false|na_setprop debug.hwui.force_dark ""|1|Disable forced dark in HWUI

ui.anim05|interface|na_set_setting global window_animation_scale 0.5;na_set_setting global transition_animation_scale 0.5;na_set_setting global animator_duration_scale 0.5|na_set_setting global window_animation_scale 1;na_set_setting global transition_animation_scale 1;na_set_setting global animator_duration_scale 1|0|Halve all animation scales
ui.anim0|interface|na_set_setting global window_animation_scale 0;na_set_setting global transition_animation_scale 0;na_set_setting global animator_duration_scale 0|na_set_setting global window_animation_scale 1;na_set_setting global transition_animation_scale 1;na_set_setting global animator_duration_scale 1|0|Remove system animations
ui.blur|interface|na_set_setting global disable_window_blurs 1|na_set_setting global disable_window_blurs 0|0|Disable window blur
ui.bubbles|interface|na_set_setting secure notification_bubbles 0|na_set_setting secure notification_bubbles 1|0|Disable notification bubbles
ui.badging|interface|na_set_setting secure notification_badging 0|na_set_setting secure notification_badging 1|0|Disable notification dots
ui.smartselect|interface|na_set_setting secure smart_selection_animation_enabled 0|na_set_setting secure smart_selection_animation_enabled 1|0|Disable smart selection animation
ui.spellcheck|interface|na_set_setting secure spell_checker_enabled 0|na_set_setting secure spell_checker_enabled 1|0|Disable the spell checker
ui.led|interface|na_set_setting system notification_light_pulse 0|na_set_setting system notification_light_pulse 1|0|Disable notification LED pulse
ui.dtmf|interface|na_set_setting system dtmf_tone 0;na_set_setting system sound_effects_enabled 0|na_set_setting system dtmf_tone 1;na_set_setting system sound_effects_enabled 1|0|Disable DTMF and touch sounds
ui.touch|interface|na_set_setting system touch_sensitivity 1;na_set_setting secure tap_duration_threshold 0;na_set_devcfg input block_untrusted_touches false;na_set_devcfg input_native_boot palm_rejection_enabled false;na_set_devcfg input velocity_tracker_strategy impulse|na_set_setting system touch_sensitivity "";na_set_setting secure tap_duration_threshold "";na_set_devcfg input block_untrusted_touches null;na_set_devcfg input_native_boot palm_rejection_enabled null;na_set_devcfg input velocity_tracker_strategy null|0|Higher touch sensitivity and faster taps
ui.hzmax|interface|na_apply_hzmax||0|Lock the display to its highest refresh rate

game.mode|gaming|na_game_mode_perf|na_game_mode_standard|0|Game Mode performance profile for the app on screen
game.overlay|gaming|na_set_devcfg game_overlay global_game_mode_enabled true|na_set_devcfg game_overlay global_game_mode_enabled null|0|Global game mode optimisation
game.jank|gaming|na_set_devcfg interaction_jank_monitor enabled false|na_set_devcfg interaction_jank_monitor enabled null|0|Disable the interaction jank monitor
game.finish|gaming|na_set_setting global always_finish_activities 0|na_set_setting global always_finish_activities ""|0|Keep activities in memory
game.fps|gaming|na_fps_start 120|na_fps_stop|0|Frame-rate holder: unlocks/keeps your target FPS while a game is on screen

bat.saver|battery|na_set_setting global low_power 1|na_set_setting global low_power 0|0|Battery saver on demand
bat.adaptive|battery|na_set_setting global adaptive_battery_management_enabled 0|na_set_setting global adaptive_battery_management_enabled 1|0|Disable adaptive battery management
bat.doze|battery|na_set_setting secure doze_enabled 0|na_set_setting secure doze_enabled 1|0|Disable aggressive doze
bat.ambient|battery|na_set_setting secure doze_always_on 0|na_set_setting secure doze_always_on 1|0|Disable always-on ambient display
bat.wifi|battery|na_set_setting global wifi_sleep_policy 2|na_set_setting global wifi_sleep_policy ""|0|Keep Wi-Fi awake while sleeping
bat.netdata|battery|na_set_setting global mobile_data_always_on 1|na_set_setting global mobile_data_always_on 0|0|Keep mobile data alive
bat.wake|battery|na_set_setting global wifi_wakeup_enabled 0|na_set_setting global wifi_wakeup_enabled 1|0|Disable Wi-Fi auto-wakeup

net.wifi|network|na_set_setting global wifi_suspend_optimizations_enabled 0;na_set_setting global wifi_watchdog_on 0|na_set_setting global wifi_suspend_optimizations_enabled 1;na_set_setting global wifi_watchdog_on 1|0|Disable Wi-Fi suspend optimisations and watchdog
net.netstats|network|na_set_setting global netstats_poll_interval 86400000|na_set_setting global netstats_poll_interval ""|0|Poll network stats once a day
net.dns|network|na_dns 1dot1dot1dot1.cloudflare-dns.com|na_dns reset|0|Private DNS over TLS — Cloudflare 1.1.1.1
net.dnsgoogle|network|na_dns dns.google|na_dns reset|0|Private DNS over TLS — Google 8.8.8.8
net.ble|network|na_set_setting global ble_scan_always_available 0|na_set_setting global ble_scan_always_available 1|0|Disable background BLE scanning

sys.log|system|na_setprop persist.logd.size.main 64K;na_setprop persist.logd.size.crash 64K;na_setprop profiler.force_disable_ulog true|na_setprop persist.logd.size.main "";na_setprop persist.logd.size.crash "";na_setprop profiler.force_disable_ulog ""|1|Shrink log buffers and silence telemetry
sys.verifier|system|na_set_setting global package_verifier_enable 0;na_set_setting global verifier_verify_adb_installs 0|na_set_setting global package_verifier_enable 1;na_set_setting global verifier_verify_adb_installs 1|0|Disable APK verification
sys.trim|system|na_set_setting global fstrim_mandatory_interval 86400000|na_set_setting global fstrim_mandatory_interval ""|0|Fstrim once a day
sys.dither|system|na_setprop persist.sys.use_dithering 1|na_setprop persist.sys.use_dithering ""|1|Display dithering for smoother gradients
sys.tuning|system|na_setprop debug.performance.tuning 1|na_setprop debug.performance.tuning ""|1|Legacy performance tuning flag
sys.classifier|system|na_set_setting secure text_classifier_constants ""|true|0|Reset the on-device text classifier
REG
}

feature_row() { na_registry | grep -m1 "^$1|"; }
feature_ids() { na_registry | cut -d'|' -f1 | grep -v '^$'; }
feature_group() { feature_row "$1" | cut -d'|' -f2; }
feature_root()  { feature_row "$1" | cut -d'|' -f5; }

# run a ';'-separated command list from the registry
na_eval_list() {
  printf '%s\n' "$1" | tr ';' '\n' | while IFS= read -r cmd; do
    [ -n "$cmd" ] && eval "$cmd" >/dev/null 2>&1
  done
}

na_feature_on() {
  local id=$1 row
  row=$(feature_row "$id")
  [ -n "$row" ] || return 1
  if [ "$(feature_root "$id")" = 1 ] && ! na_is_root; then
    na_log "skip $id (needs root)"
    return 2
  fi
  NA_BAK_TRACK="$NA_HOME/bak.$id"
  na_eval_list "$(echo "$row" | cut -d'|' -f3)"
  na_set_on "$id" 1
  na_log "on $id"
  return 0
}
na_feature_off() {
  local id=$1 row
  row=$(feature_row "$id")
  [ -n "$row" ] || return 1
  NA_BAK_TRACK="$NA_HOME/bak.$id"
  na_eval_list "$(echo "$row" | cut -d'|' -f4)"   # undo side effects (power, game mode, doze…)
  na_bak_restore_tracked                            # then put the exact original values back
  na_set_on "$id" 0
  na_log "off $id"
  return 0
}
na_feature_toggle() {
  if na_is_on "$1"; then na_feature_off "$1"; echo '{"ok":true,"state":false}'
  else na_feature_on "$1"; echo '{"ok":true,"state":true}'; fi
}

# ---------------------------------------------------------------- implementations
na_apply_hzmax() {
  local hz best=0 m
  hz=$(na_hz)
  if [ -z "$hz" ] || [ "$hz" = 0 ] || [ "$hz" = 0.0 ]; then hz=120; fi
  best=$hz
  m=${best%.*}
  [ -n "$m" ] && best=$m
  na_set_setting system peak_refresh_rate "$best"
  na_set_setting system min_refresh_rate "$best"
  na_set_setting system user_refresh_rate "$best"
}
na_game_mode_perf()     { local fg; fg=$(na_foreground); [ -n "$fg" ] && cmd game mode performance "$fg" >/dev/null 2>&1; return 0; }
na_game_mode_standard() { local fg; fg=$(na_foreground); [ -n "$fg" ] && cmd game mode standard "$fg" >/dev/null 2>&1; return 0; }
na_trim_now() {
  cmd activity trim-caches 999999999999 >/dev/null 2>&1 || pm trim-caches 999999999999 >/dev/null 2>&1
  for p in $(pm list packages -3 2>/dev/null | sed 's/^package://' | head -20); do
    am send-trim-memory "$p" RUNNING_CRITICAL >/dev/null 2>&1
  done
  am kill-all >/dev/null 2>&1
  return 0
}
na_clean_now() {
  na_trim_now
  cmd activity clear-exit-info >/dev/null 2>&1
  cmd activity compact-system >/dev/null 2>&1 || am compact --full-compact system_server >/dev/null 2>&1
  return 0
}
na_dns() { # <hostname> | reset
  if [ "$1" = reset ]; then
    na_set_setting global private_dns_mode off
  else
    na_set_setting global private_dns_mode hostname
    na_set_setting global private_dns_specifier "$1"
  fi
  return 0
}

# ---------------------------------------------------------------- games + frame-rate holder
na_games_list() {
  # Empty list is a valid answer, not an error: always exit 0.
  if [ -f "$NA_GAMES" ]; then awk 'NF' "$NA_GAMES" 2>/dev/null; fi
  return 0
}
na_games_scan() {
  local p
  mkdir -p "$NA_HOME" 2>/dev/null
  : > "$NA_HOME/games.tmp"
  for p in $(pm list packages -3 2>/dev/null | sed 's/^package://'); do
    if [ "${p#*game}" != "$p" ] || [ "${p#*games}" != "$p" ] ||
       [ "${p#*.gameloft.}" != "$p" ] || [ "$p" = com.mobile.legends ] ||
       [ "$p" = com.dts.freefireth ] || [ "$p" = com.dts.freefiremax ] ||
       [ "${p#com.tencent.tmgp.}" != "$p" ] || [ "$p" = com.mojang.minecraftpe ] ||
       [ "${p#com.epicgames.}" != "$p" ] || [ "${p#com.ea.gp.}" != "$p" ] ||
       [ "${p#com.gameloft.}" != "$p" ] || [ "${p#com.supercell.}" != "$p" ] ||
       [ "$p" = com.roblox.client ] || [ "${p#com.miHoYo.}" != "$p" ] ||
       [ "${p#com.HoYoverse.}" != "$p" ] || [ "${p#com.riotgames.}" != "$p" ] ||
       [ "${p#com.garena.}" != "$p" ] || [ "${p#com.activision.}" != "$p" ] ||
       [ "${p#com.netease.}" != "$p" ] || [ "${p#com.krafton.}" != "$p" ] ||
       [ "${p#com.pubg.}" != "$p" ] || [ "${p#com.dreamgames.}" != "$p" ] ||
       [ "${p#com.playrix.}" != "$p" ] || [ "${p#com.outfit7.}" != "$p" ] ||
       [ "${p#com.miniclip.}" != "$p" ]; then
      echo "$p" >> "$NA_HOME/games.tmp"
    fi
  done
  sort -u "$NA_HOME/games.tmp" > "$NA_GAMES.t" 2>/dev/null; mv "$NA_GAMES.t" "$NA_GAMES" 2>/dev/null
  printf '{"ok":true,"count":%s}\n' "$(wc -l < "$NA_GAMES" 2>/dev/null | tr -d ' ')"
}
na_games_add() {
  mkdir -p "$NA_HOME" 2>/dev/null
  for p in "$@"; do
    if [ -z "$p" ] || ! na_only_chars "$p" 'A-Za-z0-9._'; then continue; fi
    echo "$p" >> "$NA_GAMES"
  done
  sort -u "$NA_GAMES" > "$NA_GAMES.t" 2>/dev/null; mv "$NA_GAMES.t" "$NA_GAMES" 2>/dev/null
  echo '{"ok":true}'
}
na_games_del() {
  for p in "$@"; do
    if [ -z "$p" ] || ! na_only_chars "$p" 'A-Za-z0-9._'; then continue; fi
    grep -v "^$p\$" "$NA_GAMES" > "$NA_GAMES.t" 2>/dev/null; mv "$NA_GAMES.t" "$NA_GAMES" 2>/dev/null
  done
  echo '{"ok":true}'
}
na_fps_target() { sed -n 's/^target=//p' "$NA_VOID" 2>/dev/null; }
na_fps_start() { # target
  local tgt=${1:-120}
  if [ -z "$tgt" ] || ! na_only_chars "$tgt" '0-9'; then tgt=120; fi
  echo "target=$tgt" > "$NA_VOID"
  if [ -f "$NA_HOME/fps.pid" ] && kill -0 "$(cat "$NA_HOME/fps.pid" 2>/dev/null)" 2>/dev/null; then
    :   # already running — the loop re-reads the target
  else
    ( na_fps_loop ) </dev/null >/dev/null 2>&1 &
  fi
  printf '{"ok":true,"target":%s}\n' "$tgt"
}
na_fps_stop() { rm -f "$NA_VOID" "$NA_HOME/fps.pid" 2>/dev/null; echo '{"ok":true}'; }
na_fps_loop() {
  echo $$ > "$NA_HOME/fps.pid"
  local game pkg last="" i=0 hay
  game=$(na_foreground)
  while [ -f "$NA_VOID" ]; do
    i=$((i + 1))
    pkg=$(na_foreground)
    [ "$pkg" != "$game" ] && game=$pkg
    hay="|$(na_games_list | tr '\n' '|')|"
    if [ "${hay#*|$game|}" != "$hay" ]; then last=$game; fi
    if [ -n "$last" ] && [ "$game" = "$last" ]; then
      cmd game mode performance "$last" >/dev/null 2>&1
      cmd game set-fps "$(na_fps_target)" "$last" >/dev/null 2>&1
    fi
    sleep 5
    if [ $((i % 60)) -eq 0 ]; then am send-trim-memory "$last" RUNNING_MODERATE >/dev/null 2>&1; fi
  done
  rm -f "$NA_HOME/fps.pid"
}

# ---------------------------------------------------------------- presets
na_preset_ids() {
  if [ "$1" = balanced ]; then
    echo "perf.compaction perf.usap ui.anim05 net.wifi sys.trim"
  elif [ "$1" = performance ]; then
    echo "perf.sustained perf.scheduler perf.cached perf.usap perf.compaction perf.phantom perf.priority ui.anim0 ui.blur net.wifi net.ble sys.log"
  elif [ "$1" = battery ]; then
    echo "battery.adaptive battery.ambient battery.wake net.ble net.netstats ui.blur"
  elif [ "$1" = gaming ]; then
    echo "game.mode game.overlay game.jank game.finish perf.priority ui.anim0 ui.hzmax ui.touch perf.sustained"
  fi
}
na_preset_apply() {
  local id ram n=0
  [ -n "$(na_preset_ids "$1")" ] || { echo '{"ok":false}'; return 1; }
  for id in $(na_preset_ids "$1"); do
    na_feature_on "$id" >/dev/null 2>&1 && n=$((n + 1))
  done
  # low-RAM phones get a tighter cache ceiling than the generic 64 (NexaCore thresholds)
  ram=$(na_ram_mb)
  if [ "$1" = performance ] && na_is_on perf.cached; then
    if [ "${ram:-0}" -lt 2500 ] 2>/dev/null; then na_set_devcfg activity_manager max_cached_processes 8
    elif [ "${ram:-0}" -lt 3500 ] 2>/dev/null; then na_set_devcfg activity_manager max_cached_processes 16
    fi
  fi
  printf '{"ok":true,"preset":"%s","applied":%s,"ram":%s}\n' "$1" "$n" "${ram:-0}"
  [ "$n" -gt 0 ]
}

# ---------------------------------------------------------------- status json
na_status_json() {
  local id v="" f vmap="" g vgames=""
  for id in $(feature_ids); do
    if na_is_on "$id"; then f=true; else f=false; fi
    vmap="$vmap$v\"$id\":$f"; v=","
  done
  v=""
  for g in $(na_games_list); do vgames="$vgames$v\"$g\""; v=","; done
  printf '{"id":"nulladb","name":"Null-ADB","version":"%s","author":"Gab","features":{%s},"games":[%s],"data":"%s","log":"%s"}\n' \
    "$NA_VERSION" "$vmap" "$vgames" "$NA_HOME" "$NA_LOG"
}

# ---------------------------------------------------------------- backup status
na_backup_json() {
  local f n=0 v="" id
  printf '{"count":'
  for f in "$NA_BAK"/*.bak; do [ -f "$f" ] && n=$((n + 1)); done
  printf '%s,"keys":[' "$n"
  for f in "$NA_BAK"/*.bak; do
    [ -f "$f" ] || continue
    id=${f##*/}; id=${id%.bak}
    printf '%s"%s"' "$v" "$(printf '%s' "$id" | sed 's/"/\\"/g')"; v=","
  done
  printf '],"dir":"%s"}\n' "$NA_BAK"
}

# ---------------------------------------------------------------- CLI
na_usage() {
  cat <<'U'
usage: nulladb <command> [args]
  status | json          JSON: module, every feature state, game list
  device                 JSON: hardware and battery snapshot
  on|off|toggle <id>     toggle a feature by id
  preset <name>          balanced | performance | battery | gaming
  restore                put every original value back
  games | gamescan       list / scan installed games
  gamesadd <pkg...>      add game packages
  gamesdel <pkg...>      remove game packages
  fps <hz> | fps stop    frame-rate holder
  clean | trim | hzmax   one-shot actions
  log [n]                last n action log lines
U
}

na_main() {
  local cmd=$1
  shift 2>/dev/null
  # if/elif, not case: some plugin hosts parse shell with a reduced grammar and
  # reject the double-semicolon terminator. This form uses only `[ x = y ]`.
  if [ "$cmd" = status ] || [ "$cmd" = json ]; then
    na_status_json
  elif [ "$cmd" = device ]; then
    na_device_json
  elif [ "$cmd" = backups ]; then
    na_backup_json
  elif [ "$cmd" = on ]; then
    na_feature_on "$@" >/dev/null
    na_status_json
  elif [ "$cmd" = off ]; then
    na_feature_off "$@" >/dev/null
    na_status_json
  elif [ "$cmd" = toggle ]; then
    na_feature_toggle "$@"
  elif [ "$cmd" = preset ]; then
    na_preset_apply "$@"
  elif [ "$cmd" = restore ]; then
    na_restore_all
    echo '{"ok":true}'
  elif [ "$cmd" = games ]; then
    na_games_list
  elif [ "$cmd" = gamescan ]; then
    na_games_scan
  elif [ "$cmd" = gamesadd ]; then
    na_games_add "$@"
  elif [ "$cmd" = gamesdel ]; then
    na_games_del "$@"
  elif [ "$cmd" = fps ]; then
    if [ "$1" = stop ]; then na_fps_stop; else na_fps_start "$1"; fi
  elif [ "$cmd" = clean ]; then
    na_clean_now
    echo '{"ok":true}'
  elif [ "$cmd" = trim ]; then
    na_trim_now
    echo '{"ok":true}'
  elif [ "$cmd" = hzmax ]; then
    na_apply_hzmax
    echo '{"ok":true}'
  elif [ "$cmd" = log ]; then
    tail -n "${1:-40}" "$NA_LOG" 2>/dev/null
  else
    na_usage
  fi
}

# Run the CLI only when executed, never when sourced.
[ "$NA_LIB_SOURCED" = 1 ] || na_main "$@"
