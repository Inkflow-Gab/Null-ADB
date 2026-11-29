#!/system/bin/sh

type ui_print >/dev/null 2>&1 || ui_print() { echo "$1"; }

[ -n "$MODPATH" ] && DIRECT="$MODPATH" || DIRECT="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"

if [[ "$DIRECT" == */ ]]; then
    DIRECT="${DIRECT%/}"
fi

service_path="$DIRECT/service.sh"
spinny_path="$DIRECT/spinny.sh"
addons_path="$DIRECT/Addons/"
config_file="$DIRECT/config.prop"
pulse_pid="/data/local/tmp/_amethyst_pulse.pid"
SDK_VERSION=$(getprop ro.build.version.sdk)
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

if [ "$AXERON" = "true" ]; then
    APP="AxManager"
elif [ "$SUNPROT" = "true" ]; then
    APP="SunProt"
elif [ "$KSU" = "true" ]; then
    APP="KernelSU"
elif [ "$APATCH" = "true" ] || [ -n "$APATCH_VER" ]; then
    APP="APatch"
elif [ -n "$MAGISK_VER" ] || [ -n "$MAGISK_VER_CODE" ] || [ "$MAGISK" = "true" ] || type magisk >/dev/null 2>&1; then
    APP="Magisk"
else
    APP="Unknown"
fi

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
    else
        if [ -f "$pulse_pid" ]; then
            pid=$(cat "$pulse_pid" 2>/dev/null)
            [ -n "$pid" ] && kill -9 "$pid" 2>/dev/null
            rm -f "$pulse_pid" 2>/dev/null
        fi
        [ -f "$spinny_path" ] && rm -f "$spinny_path" 2>/dev/null
    fi
}

keyevent() {
    while true; do
        LINE=$(getevent -lc 1 2>&1)
        case "$LINE" in
            *KEY_VOLUMEUP*|*0073*)
                "$1"
                break
                ;;
            *KEY_VOLUMEDOWN*|*0072*)
                "$2"
                break
                ;;
            *Permission*denied*|*not*found*)
                ui_print "│"
                ui_print "├─ Error attempting to get response."
                "$2"
                break
                ;;
        esac
    done
}

finish_install() {
    ui_print ""
    ui_print "=="
    ui_print "   Amethyst RAM Successfully Deployed & Active"
    ui_print "=="
    ui_print ""
}

enable_spinny() {
    spinny_enabled=1
    sync_state
    ui_print "│"
    ui_print "└─ Selected: Auto RAM Management [Enabled]"
    sleep 0.3
    finish_install
}

disable_spinny() {
    spinny_enabled=0
    sync_state
    ui_print "│"
    ui_print "└─ Selected: Auto RAM Management [Disabled]"
    sleep 0.3
    finish_install
}

ask_spinny() {
    ui_print ""
    ui_print "┌─ CONFIGURATION MENU"
    ui_print "├─ Option: Auto RAM Management"
    ui_print "│"
    ui_print "├─ [VOL +] Enable Feature"
    ui_print "└─ [VOL -] Disable Feature"
    keyevent enable_spinny disable_spinny
}

enable_compaction() {
    compact_enabled=1
    ui_print "│"
    ui_print "└─ Selected: Auto RAM Compact [Enabled]"
    sleep 0.3
    ask_spinny
}

disable_compaction() {
    compact_enabled=0
    ui_print "│"
    ui_print "└─ Selected: Auto RAM Compact [Disabled]"
    sleep 0.3
    ask_spinny
}

text() {
    ui_print ""
    ui_print "
╭━━━╮╱╱╱╱╱╭╮╭╮╱╱╱╱╱╱╱╱╭╮╱╭━━━┳━━━┳━╮╭━╮
┃╭━╮┃╱╱╱╱╭╯╰┫┃╱╱╱╱╱╱╱╭╯╰╮┃╭━╮┃╭━╮┃┃╰╯┃┃
┃┃╱┃┣╮╭┳━┻╮╭┫╰━┳╮╱╭┳━┻╮╭╯┃╰━╯┃┃╱┃┃╭╮╭╮┃
┃╰━╯┃╰╯┃┃━┫┃┃╭╮┃┃╱┃┃━━┫┃╱┃╭╮╭⫫╰━╯┃┃┃┃┃┃
┃╭━╮┃┃┃┃┃━┫╰┫┃┃┃╰━╯┣━━┃╰╮┃┃┃╰⫫╭━╮┃┃┃┃┃┃
╰╯╱╰┻┻┻┻━━┻━┻╯╰┻━╮╭┻━━┻━╯╰╯╰━┻╯╱╰┻╯╰╯╰╯
╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╭━╯┃
╱╱╱╱╱╱╱╱╱╱╱╱╱╱╱╰━━╯
"
    sleep 0.5
    ui_print "┌────────────────────────────┐"
    ui_print "          Amethyst RAM        "
    ui_print "└────────────────────────────┘"
    ui_print "  > Developer : @EnriqueBrach"
    ui_print "  > Credits   : @EnriqueBrach"
    ui_print ""
    ui_print "┌─ SYSTEM INFORMATION"
    ui_print "├─ Target App : $APP"
    ui_print "├─ Device     : $(getprop ro.product.model)"
    ui_print "├─ Android    : v$(getprop ro.build.version.release) (SDK$(getprop ro.build.version.sdk))"
    ui_print "└──────────────────────────────────────────────────"
    ui_print ""
    ui_print "┌─ INITIALIZING INSTALLATION"
    ui_print "│"
    sleep 0.3
    ui_print "├─ [■□□□□□□□□□] 10%"
    sleep 0.3
    ui_print "├─ [■■■□□□□□□□] 30%"
    sleep 0.3
    ui_print "├─ [■■■■■□□□□□] 50%"
    sleep 0.3
    ui_print "├─ [■■■■■■■□□□] 75%"
    sleep 0.3
    ui_print "└─ [■■■■■■■■■■] 100% Process finished"
    ui_print ""
    sleep 0.5
}

load_config

if [ "${SDK_VERSION:-0}" -ge 30 ]; then
    text
    cmd device_config put activity_manager use_compaction true > /dev/null 2>&1
    ui_print "┌─ CONFIGURATION MENU"
    ui_print "├─ Option: Auto RAM Compact"
    ui_print "│"
    ui_print "├─ [VOL +] Enable Feature"
    ui_print "└─ [VOL -] Disable Feature"
    keyevent enable_compaction disable_compaction
else
    text
    if [ -f "$pulse_pid" ]; then
        pid=$(cat "$pulse_pid" 2>/dev/null)
        [ -n "$pid" ] && kill -9 "$pid" 2>/dev/null
        rm -f "$pulse_pid" 2>/dev/null
    fi

    [ -f "$service_path" ] && { 
        pkill -f "$service_path" 2>/dev/null
        chmod -x "$service_path" 2>/dev/null
        chmod 666 "$service_path" 2>/dev/null
        rm -rf "$service_path" 2>/dev/null
    }
    
    [ -f "$spinny_path" ] && {
        pkill -f "$spinny_path" 2>/dev/null
        chmod -x "$spinny_path" 2>/dev/null
        rm -rf "$spinny_path" 2>/dev/null
    }
    
    [ -d "$addons_path" ] && rm -rf "$addons_path" 2>/dev/null
    [ -f "$config_file" ] && rm -f "$config_file" 2>/dev/null
    finish_install
fi