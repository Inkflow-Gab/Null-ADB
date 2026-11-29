#!/system/bin/sh
# Props reset on their own next boot. Only the refresh setting
# and the touch panel need putting back.

CACHE=/data/adb/TouchEnhancer.cache
PEAK_WAS="$(sed -n 's/^PEAK_WAS=//p' "$CACHE" 2>/dev/null)"

# restore whatever peak_refresh_rate was before we touched it
for S in settings "cmd settings"; do
    $S get system te_probe >/dev/null 2>&1 || continue
    case "$PEAK_WAS" in
        -1)          $S delete system peak_refresh_rate >/dev/null 2>&1 ;;  # was unset
        ''|*[!0-9]*) ;;                                                      # no record, leave it
        *)           $S put system peak_refresh_rate "$PEAK_WAS" >/dev/null 2>&1 ;;
    esac
    break
done

[ -w /proc/touchpanel/game_switch_enable ] && \
    echo 0 > /proc/touchpanel/game_switch_enable 2>/dev/null

rm -f "$CACHE" /data/local/tmp/TouchEnhancer.log 2>/dev/null
exit 0
