#!/system/bin/sh
# Early stage - runs before SurfaceFlinger starts.
# SF reads its ro.* props only once at startup, so they have to land here.

MODDIR="${0%/*}"
BIN="$MODDIR/bin"

[ -f "$MODDIR/disable" ] && exit 0

case "$(getprop ro.product.cpu.abi)" in
    arm64*|aarch64)         ENGINE="$BIN/TouchEnhancer64" ;;
    armeabi*|armv7*|armv8l) ENGINE="$BIN/TouchEnhancer32" ;;
    *)
        # we only ship arm binaries
        log -p w -t TouchEnhancer "unsupported ABI $(getprop ro.product.cpu.abi)"
        exit 0
        ;;
esac

[ -f "$ENGINE" ] || exit 0
chmod 0755 "$ENGINE" 2>/dev/null

# Foreground on purpose. The engine kills itself after 6s,
# so it can never hold up the boot.
"$ENGINE" --early

exit 0
