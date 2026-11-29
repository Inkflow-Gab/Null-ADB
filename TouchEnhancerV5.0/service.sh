#!/system/bin/sh
# Late stage - hwui props, refresh rate and touch panel.
# None of these need a reboot.

MODDIR="${0%/*}"
BIN="$MODDIR/bin"

[ -f "$MODDIR/disable" ] && exit 0

ABI="$(getprop ro.product.cpu.abi)"
case "$ABI" in
    arm64*|aarch64)         ENGINE="$BIN/TouchEnhancer64" ;;
    armeabi*|armv7*|armv8l) ENGINE="$BIN/TouchEnhancer32" ;;
    *)
        log -p w -t TouchEnhancer "unsupported ABI $ABI"
        exit 0
        ;;
esac

[ -f "$ENGINE" ] || { log -p e -t TouchEnhancer "engine missing for $ABI"; exit 0; }
chmod 0755 "$ENGINE" 2>/dev/null

# Backgrounded so boot never waits on us. The engine waits for
# boot_completed itself and runs at low priority behind the UI.
nohup "$ENGINE" --late >/dev/null 2>&1 &

exit 0
