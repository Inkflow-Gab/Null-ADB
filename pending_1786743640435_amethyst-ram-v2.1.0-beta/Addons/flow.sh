#!/system/bin/sh

pulse_period=1800
aura_low=25
aura_critical=12
oom_soft=100
oom_hard=50
rss_floor=3072
self=$$
script_file="$0"
pulse_pid="/data/local/tmp/_amethyst_pulse.pid"
SDK_VER=$(getprop ro.build.version.sdk 2>/dev/null || echo "0")

root_veil=0
[ "$(id -u 2>/dev/null)" = "0" ] && root_veil=1

if [ -f "$pulse_pid" ]; then
    prev_pid=$(cat "$pulse_pid" 2>/dev/null)
    if [ -n "$prev_pid" ] && [ "$prev_pid" != "$self" ]; then
        kill "$prev_pid" 2>/dev/null
        sleep 1
    fi
fi
echo "$self" > "$pulse_pid" 2>/dev/null

protected=" zygote zygote64 system_server servicemanager surfaceflinger audioserver cameraserver wpa_supplicant rild rild2 netd NetworkStack com.android.networkstack com.android.networkstack.inprocess com.google.android.networkstack com.google.android.networkstack.inprocess com.android.networkstack.tethering com.google.android.networkstack.tethering dnsmasq keystore keystore2 vold credstore inputflinger hwcomposer lmkd init ueventd logd adbd GmsCore gms.persistent finsky phonesky com.google.android.gms com.google.android.gsf com.google.android.gms.persistent moe.shizuku.privileged.api me.piebridge.brevent frb.axeron.manager com.sunprot.manager com.topjohnwu.magisk me.weishu.kernelsu io.github.tiann.kernelsu me.bmax.apatch sh bash toybox toolbox spinny service daemon busybox magiskd magisk su resetprop zygisk zygisk64 zygote32 thermal thermalservice thermald thermal-engine vendor.thermal mi.thermal sdm-thermal ths mtk_thermal android.hardware.thermal poweroffhandler powermanager android.hardware.power android.system.suspend android.hardware.health drmserver drm gatekeeperd installd mediaserver mediaextractor mediadrmserver media.extractor media.codec media.metrics media.swcodec media.cas tee_supplicant teecd teei_daemon linker fastbootd recovery ril-daemon rild3 cnd loc_launcher lowi-server xtra-daemon qmuxd qcrild port-bridge ipacm bridgemgrd netmgrd mpdecision perfd perfboostsvc vendor.qti.hardware.perf android.hardware.configstore android.hardware.graphics android.hardware.camera android.hidl android.hardware kworker migration watchdog mmcqd binder aidl_lazy "

renice 19 "$self" 2>/dev/null

_display_cache=""
_display_cache_ts=0

ram_level() {
    local r
    r=$(awk '/^MemTotal:/{t=$2}/^MemAvailable:/{a=$2}END{print (t>0)?int((a*100)/t):50}' /proc/meminfo 2>/dev/null)
    echo "${r:-50}"
}

top_focus() {
    local r
    r=$(dumpsys activity top 2>/dev/null | awk '/ACTIVITY/{print $2;exit}')
    [ -z "$r" ] && r=$(dumpsys window windows 2>/dev/null | awk '/mCurrentFocus/{print $3;exit}' | tr -d '}')
    echo "$r" | awk -F'/' '{print $1}' | tr -d ' \n'
}

is_safe() {
    case "$protected" in *" $1 "*) return 0 ;; esac
    return 1
}

is_display_active() {
    local now disp
    now=$(date +%s 2>/dev/null || echo 0)
    if [ -n "$_display_cache" ] && [ $(( now - _display_cache_ts )) -lt 30 ] 2>/dev/null; then
        [ "$_display_cache" = "1" ] && return 0 || return 1
    fi
    disp=$(dumpsys display 2>/dev/null | awk -F'=' '/mScreenState=/{print $2;exit}')
    if [ "$disp" = "ON" ]; then
        _display_cache="1"
    elif dumpsys power 2>/dev/null | grep -q "mHoldingDisplaySuspendBlocker=true"; then
        _display_cache="1"
    elif dumpsys input 2>/dev/null | grep -q "Brightness="; then
        _display_cache="1"
    else
        _display_cache="0"
    fi
    _display_cache_ts=$now
    [ "$_display_cache" = "1" ] && return 0 || return 1
}

tune_system_memory() {
    [ "${SDK_VER:-0}" -ge 30 ] 2>/dev/null || return 0

    cmd device_config put activity_manager oom_reaps true >/dev/null 2>&1
    cmd device_config put activity_manager lmk_kill_heavy_task true >/dev/null 2>&1
    cmd device_config put activity_manager max_cached_processes 24 >/dev/null 2>&1

    local flags="oom_reaps=true,lmk_kill_heavy_task=true,max_cached_processes=24"
    local cur
    cur=$(settings get global activity_manager_constants 2>/dev/null)

    if [ -z "$cur" ] || [ "$cur" = "null" ]; then
        settings put global activity_manager_constants "$flags" >/dev/null 2>&1 || true
    fi
}

trim_heavy_apps() {
    local oom_floor="$1" status_path pid uid oom pkg
    for status_path in /proc/[0-9]*/status; do
        [ -f "$status_path" ] || continue
        pid=${status_path%/status}
        pid=${pid##*/}
        [ "$pid" -le 1000 ] 2>/dev/null && continue
        [ "$pid" -eq "$self" ] 2>/dev/null && continue
        uid=$(awk '/^Uid:/{print $2;exit}' "$status_path" 2>/dev/null)
        [ -z "$uid" ] && continue
        [ "$uid" -lt 10000 ] 2>/dev/null && continue
        oom=$(cat "/proc/$pid/oom_score" 2>/dev/null)
        [ -z "$oom" ] && continue
        [ "$oom" -lt "$oom_floor" ] 2>/dev/null && continue
        pkg=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | cut -d' ' -f1 | cut -d: -f1)
        [ -z "$pkg" ] && continue
        is_safe "$pkg" && continue
        am send-trim-memory "$pkg" RUNNING_MODERATE >/dev/null 2>&1 || am send-trim-memory "$pkg" RUNNING_LOW >/dev/null 2>&1 || true
    done
}

whisper_sweep() {
    local oom_floor="$1" force_kill="${2:-0}" fg pid status uid rss name oom pkg _info

    is_display_active && fg=$(top_focus) || fg=""

    cmd activity trim-caches >/dev/null 2>&1 || pm trim-caches 9999999999 >/dev/null 2>&1 || true
    am kill-all >/dev/null 2>&1 || true
    cmd activity clear-exit-info >/dev/null 2>&1 || true

    trim_heavy_apps 500

    for status in /proc/[0-9]*/status; do
        [ -f "$status" ] || continue
        pid=${status%/status}
        pid=${pid##*/}
        [ "$pid" -le 1000 ] 2>/dev/null && continue
        [ "$pid" -eq "$self" ] 2>/dev/null && continue

        _info=$(awk '/^Uid:/{u=$2}/^VmRSS:/{r=$2}/^Name:/{n=$2}END{print u" "r" "n}' "$status" 2>/dev/null)
        uid=${_info%% *}
        _info=${_info#* }
        rss=${_info%% *}
        name=${_info#* }

        [ -z "$uid" ] && continue
        [ "$uid" -lt 10000 ] 2>/dev/null && continue

        oom=$(cat "/proc/$pid/oom_score" 2>/dev/null)
        [ -z "$oom" ] && continue
        [ "$oom" -lt "$oom_floor" ] 2>/dev/null && continue

        [ -z "$rss" ] && continue
        [ "$rss" -lt "$rss_floor" ] 2>/dev/null && continue

        [ -z "$name" ] && continue
        is_safe "$name" && continue

        pkg=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | cut -d' ' -f1 | cut -d: -f1)
        [ -n "$pkg" ] && is_safe "$pkg" && continue
        [ -n "$fg" ] && [ "$pkg" = "$fg" ] && continue

        if [ -n "$pkg" ]; then
            am send-trim-memory "$pkg" RUNNING_CRITICAL >/dev/null 2>&1 || am send-trim-memory "$pkg" RUNNING_LOW >/dev/null 2>&1 || true
        fi

        if [ "$force_kill" = "1" ] && [ "$root_veil" = "1" ]; then
            kill -9 "$pid" 2>/dev/null || kill -15 "$pid" 2>/dev/null || true
        fi
    done
}

elapsed=0
tune_system_memory

while true; do
    [ -f "$script_file" ] || exit 0
    pct=$(ram_level)

    if is_display_active; then
        nap=120
    else
        nap=180
    fi

    if [ "$pct" -lt "$aura_critical" ] 2>/dev/null; then
        whisper_sweep "$oom_hard" 1
        elapsed=0
        nap=90
    elif [ "$pct" -lt "$aura_low" ] 2>/dev/null && [ "$elapsed" -ge 300 ] 2>/dev/null; then
        whisper_sweep "$oom_soft" 0
        elapsed=0
    elif [ "$elapsed" -ge "$pulse_period" ] 2>/dev/null && [ "$pct" -lt 60 ] 2>/dev/null; then
        whisper_sweep "$oom_soft" 0
        elapsed=0
    fi

    sleep "$nap"
    elapsed=$(( elapsed + nap ))
done