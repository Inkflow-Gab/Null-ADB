#!/system/bin/sh

DIRECT=$(cd "$(dirname "$0")" 2>/dev/null && pwd)

if [[ "$DIRECT" == */ ]]; then
    DIRECT="${DIRECT%/}"
fi

addons_path="$DIRECT/Addons/"

P='\e[1;35m'
C='\e[1;36m'
G='\e[1;32m'
D='\e[0;37m'
N='\e[0m'

SDK_VER=$(getprop ro.build.version.sdk)
spinny_path="$DIRECT/spinny.sh"
service_path="$DIRECT/service.sh"
config_file="$DIRECT/config.prop"
pulse_pid="/data/local/tmp/_amethyst_pulse.pid"
compact_enabled=0
spinny_enabled=0

load_config() {
    if [ -f "$config_file" ]; then
        compact_enabled=$(awk -F'=' '/compact_enabled=/{print $2}' "$config_file" 2>/dev/null)
        spinny_enabled=$(awk -F'=' '/spinny_enabled=/{print $2}' "$config_file" 2>/dev/null)
    fi
    compact_enabled="${compact_enabled:-0}"
    spinny_enabled="${spinny_enabled:-0}"
}

save_config() {
    printf 'compact_enabled=%s\nspinny_enabled=%s\n' "${compact_enabled:-0}" "${spinny_enabled:-0}" > "$config_file" 2>/dev/null
}

print_header() {
    local model ver
    model=$(getprop ro.product.model 2>/dev/null)
    ver=$(getprop ro.build.version.release 2>/dev/null)

    echo -e "\n${C}  · · · · · · · · · · · · · · ·${N}\n${P}        ✿ Amethyst RAM ✿${N}\n${D}         by @EnriqueBrach${N}\n${C}  · · · · · · · · · · · · · · ·${N}\n\n${C}┌─ SYSTEM INFORMATION${N}\n${C}├─${D} Device  : ${P}${model:-Android Device}${N}\n${C}└─${D} Android : ${P}v${ver:-11} (SDK $SDK_VER)${N}\n"
}

print_status() {
    local c_status s_status p_status pid
    [ "$compact_enabled" -eq 1 ] && c_status="${G}[Enabled]${N}" || c_status="${D}[Disabled]${N}"
    [ "$spinny_enabled" -eq 1 ] && s_status="${G}[Enabled]${N}" || s_status="${D}[Disabled]${N}"

    [ -f "$pulse_pid" ] && pid=$(cat "$pulse_pid" 2>/dev/null)
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
        p_status="${G}Active ${P}(PID: $pid)${N}"
    else
        pid=$(pgrep -f "spinny.sh" 2>/dev/null | head -n1)
        [ -n "$pid" ] && p_status="${G}Active ${P}(PID: $pid)${N}" || p_status="${D}Inactive${N}"
    fi

    echo -e "${C}┌─ CONFIGURATION STATUS${N}\n${C}├─${D} Auto RAM Compact     : ${c_status}\n${C}├─${D} Auto RAM Management  : ${s_status}\n${C}└─${D} Process Status       : ${p_status}\n"
}

print_optimize() {
    local avail_before avail_after freed_kb freed_mb avail_mb total_ram_kb avail_pct compact_str

    avail_before=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo 2>/dev/null)
    total_ram_kb=$(awk '/^MemTotal:/{print $2}' /proc/meminfo 2>/dev/null)

    if [ "${SDK_VER:-0}" -ge 30 ]; then
        compact_str="${G}[Active]${N}"
    else
        compact_str="[Skipped]"
    fi

    echo -e "${C}┌─ EXECUTING OPTIMIZATION${N}"
    sleep 0.2

    echo -e "${C}├─${D} Stopping background apps...${N}"
    for app in $(cmd package list packages -3 2>/dev/null | cut -f2 -d:); do
        case "$app" in
            frb.axeron.manager|com.sunprot.manager|com.topjohnwu.magisk|\
            me.weishu.kernelsu|io.github.tiann.kernelsu|me.bmax.apatch|\
            moe.shizuku.privileged.api|me.piebridge.brevent) ;;
            *)
                cmd activity force-stop "$app" >/dev/null 2>&1
                cmd activity kill "$app" >/dev/null 2>&1
                ;;
        esac
    done
    sleep 0.2

    echo -e "${C}├─${D} Trimming caches...${N}"
    cmd activity trim-caches >/dev/null 2>&1
    pm trim-caches 9999999999 >/dev/null 2>&1
    sleep 0.2

    echo -e "${C}├─${D} Clearing usage stats...${N}"
    dumpsys usagestats --reset >/dev/null 2>&1
    logcat -c >/dev/null 2>&1
    sleep 0.2

    echo -e "${C}├─${D} Compacting RAM... ${compact_str}"
    if [ "${SDK_VER:-0}" -ge 30 ]; then
        am compact-system >/dev/null 2>&1 || cmd activity compact-system >/dev/null 2>&1
    fi
    sleep 0.2

    echo -e "${C}└─${D} Synchronizing memory...${N}"
    sync >/dev/null 2>&1
    sleep 0.2

    avail_after=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo 2>/dev/null)
    freed_kb=$(( avail_after - avail_before ))
    [ "$freed_kb" -lt 0 ] && freed_kb=0
    freed_mb=$(( freed_kb / 1024 ))
    avail_mb=$(( avail_after / 1024 ))

    avail_pct=0
    if [ -n "$total_ram_kb" ] && [ "$total_ram_kb" -gt 0 ]; then
        avail_pct=$(( (avail_after * 100) / total_ram_kb ))
    fi

    echo -e "\n${C}┌─ OPTIMIZATION RESULT${N}\n${C}├─${D} Memory Released       : ${G}+${freed_mb} MB${N}\n${C}└─${D} Current Available RAM : ${P}${avail_mb} MB (${avail_pct}%)${N}\n\n${C}  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·${N}\n${P}       Memory Optimized  ✿${N}\n${C}  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·  ·${N}\n"
}

keyevent_wait() {
    getevent -l 2>&1 | while read -r LINE; do
        case "$LINE" in
            *KEY_VOLUMEUP*|*0073*)
                echo "up"
                pkill -f "getevent" 2>/dev/null
                break
                ;;
            *KEY_VOLUMEDOWN*|*0072*)
                echo "down"
                pkill -f "getevent" 2>/dev/null
                break
                ;;
            *Permission*denied*|*not*found*)
                echo "none"
                pkill -f "getevent" 2>/dev/null
                break
                ;;
        esac
    done
}

keyevent_timeout() {
    local seconds="$1" result="skip" tmp
    tmp="/data/local/tmp/_axev_${$}"
    rm -f "$tmp" 2>/dev/null

    getevent -l > "$tmp" 2>&1 &
    local gpid=$!

    local max_ticks=$(( seconds * 5 ))
    local tick=0

    while [ "$tick" -lt "$max_ticks" ]; do
        sleep 0.2
        tick=$(( tick + 1 ))

        if grep -qE 'KEY_VOLUMEUP|0073' "$tmp" 2>/dev/null; then
            result="up"; break
        elif grep -qE 'KEY_VOLUMEDOWN|0072' "$tmp" 2>/dev/null; then
            result="down"; break
        fi
    done

    kill "$gpid" 2>/dev/null
    wait "$gpid" 2>/dev/null
    rm -f "$tmp" 2>/dev/null
    echo "$result"
}

spinny_exec() {
    if [ ! -f "$spinny_path" ]; then
        cat "${addons_path}flow.sh" > "$spinny_path" 2>/dev/null || dd if="${addons_path}flow.sh" of="$spinny_path" 2>/dev/null
        chmod 777 "$spinny_path" 2>/dev/null
    fi
}

setup_service() {
    if [ ! -f "$service_path" ]; then
        cat "${addons_path}init.sh" > "$service_path" 2>/dev/null || dd if="${addons_path}init.sh" of="$service_path" 2>/dev/null
        chmod 777 "$service_path" 2>/dev/null
    fi
}

sync_state() {
    save_config
    if [ "$compact_enabled" -eq 1 ] || [ "$spinny_enabled" -eq 1 ]; then
        setup_service
        if [ "$compact_enabled" -eq 1 ]; then
            grep -qF "compact_butterfly >" "$service_path" 2>/dev/null || printf '\ncompact_butterfly >/dev/null 2>&1\n' >> "$service_path"
            [ -f "$service_path" ] && sh "$service_path" >/dev/null 2>&1 &
        else
            if [ -f "$service_path" ]; then
                grep -vF "compact_butterfly >" "$service_path" > "${service_path}.tmp" 2>/dev/null
                mv "${service_path}.tmp" "$service_path" 2>/dev/null
            fi
        fi
    else
        [ -f "$service_path" ] && rm -f "$service_path" 2>/dev/null
    fi

    if [ "$spinny_enabled" -eq 1 ]; then
        spinny_exec
        if [ -f "$pulse_pid" ]; then
            pid=$(cat "$pulse_pid" 2>/dev/null)
            [ -n "$pid" ] && kill -9 "$pid" 2>/dev/null
            rm -f "$pulse_pid" 2>/dev/null
        fi
        chmod 755 "$spinny_path" 2>/dev/null
        nohup sh "$spinny_path" >/dev/null 2>&1 &
    else
        if [ -f "$pulse_pid" ]; then
            pid=$(cat "$pulse_pid" 2>/dev/null)
            [ -n "$pid" ] && kill -9 "$pid" 2>/dev/null
            rm -f "$pulse_pid" 2>/dev/null
        fi
        pkill -f "$spinny_path" 2>/dev/null
        pkill -f "spinny.sh" 2>/dev/null
        [ -f "$spinny_path" ] && rm -f "$spinny_path" 2>/dev/null
    fi
}

enable_compaction() {
    compact_enabled=1
    echo -e "${C}├─${D} Auto RAM Compact     : ${G}[Enabled]${N}"
}

disable_compaction() {
    compact_enabled=0
    echo -e "${C}├─${D} Auto RAM Compact     : ${D}[Disabled]${N}"
}

enable_spinny() {    
    spinny_enabled=1
    echo -e "${C}└─${D} Auto RAM Management  : ${G}[Enabled]${N}"
}

disable_spinny() {
    spinny_enabled=0
    echo -e "${C}└─${D} Auto RAM Management  : ${D}[Disabled]${N}"
}

menu_compaction() {
    echo -e "${C}┌─ AUTO RAM COMPACT MENU${N}\n${C}├─ Option :${P} Auto RAM Compact${N}\n${C}├─${P} [VOL +]${N} Enable\n${C}├─${P} [VOL -]${N} Disable\n${C}└─${D} Wait 10s to skip${N}"

    key=$(keyevent_timeout 10)
    case "$key" in
        up)   enable_compaction ;;
        down) disable_compaction ;;
        skip) echo -e "${C}├─${D} Auto RAM Compact     : ${D}[Skipped]${N}" ;;
    esac
    echo ""
}

menu_spinny() {
    echo -e "${C}┌─ AUTO RAM MANAGEMENT MENU${N}\n${C}├─ Option :${P} Auto RAM Management${N}\n${C}├─${P} [VOL +]${N} Enable\n${C}├─${P} [VOL -]${N} Disable\n${C}└─${D} Wait 10s to skip${N}"

    key=$(keyevent_timeout 10)
    case "$key" in
        up)   enable_spinny ;;
        down) disable_spinny ;;
        skip) echo -e "${C}└─${D} Auto RAM Management  : ${D}[Skipped]${N}" ;;
    esac
    echo ""
}

main_menu() {
    echo -e "\n${C}┌─ ACTION MENU${N}\n${C}├─${P} [VOL +]${N} Configuration\n${C}└─${P} [VOL -]${N} Optimize Now\n"

    key=$(keyevent_wait)
    case "$key" in
        up)
            echo ""
            print_status
            menu_compaction
            menu_spinny
            sync_state
            echo ""
            print_status
            echo -e "${C}  · · · · · · · · · · · · · ·${N}\n${P}   Configuration saved  ✿${N}\n${C}  · · · · · · · · · · · · · ·${N}\n"
            ;;
        down|none)
            print_optimize
            ;;
    esac
}

print_header
load_config

if [ "${SDK_VER:-0}" -ge 30 ]; then
    main_menu
else
    print_optimize
fi