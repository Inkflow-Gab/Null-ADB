#!/system/bin/sh

DIRECT=$(cd "$(dirname "$0")" 2>/dev/null && pwd)

if [[ "$DIRECT" == */ ]]; then
    DIRECT="${DIRECT%/}"
fi

spinny_path="$DIRECT/spinny.sh"

if [ "$(getprop sys.boot_completed)" != "1" ]; then
    while [ "$(getprop sys.boot_completed)" != "1" ]; do
        sleep 2
    done
    until [ -d "/sdcard/Android" ] || [ -d "/storage/emulated/0/Android" ]; do
        sleep 1
    done
    sleep 2
fi

if [ -f "$spinny_path" ]; then
    chmod 777 "$spinny_path" 2>/dev/null
    nohup sh "$spinny_path" >/dev/null 2>&1 &
fi

compact_butterfly() {
    LIMIT_PERCENTAGE=60

    TOTAL_RAM_KB=$(awk '/MemTotal:/ {print $2}' /proc/meminfo)
    AVAIL_RAM_KB=$(awk '/MemAvailable:/ {print $2}' /proc/meminfo)

    if [ -z "$TOTAL_RAM_KB" ] || [ -z "$AVAIL_RAM_KB" ] || [ "$TOTAL_RAM_KB" -eq 0 ]; then
        return 1
    fi

    USED_RAM_KB=$(( TOTAL_RAM_KB - AVAIL_RAM_KB ))
    STANDARD_THRESHOLD=$(( (TOTAL_RAM_KB * LIMIT_PERCENTAGE) / 100 ))

    if [ "$USED_RAM_KB" -ge "$STANDARD_THRESHOLD" ]; then
        cmd device_config put activity_manager use_compaction true >/dev/null 2>&1
        am compact-system 2>/dev/null || cmd activity compact-system 2>/dev/null
        cmd notification post -S bigtext -t 'Amethyst RAM | Compact' AmethystRAM 'RAM successfully compacted and optimized. @EnriqueBrach' >/dev/null 2>&1
    fi
} 