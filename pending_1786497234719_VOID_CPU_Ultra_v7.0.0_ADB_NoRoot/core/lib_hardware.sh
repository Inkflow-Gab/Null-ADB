#!/system/bin/sh
# ====================================================================
# VOID CPU v7.0.0 - HARDWARE DETECTION
# ====================================================================

CHIPSET=$(getprop ro.hardware.chipname 2>/dev/null)
[ -z "$CHIPSET" ] && CHIPSET=$(getprop ro.hardware 2>/dev/null)
[ -z "$CHIPSET" ] && CHIPSET=$(getprop ro.board.platform 2>/dev/null)
[ -z "$CHIPSET" ] && CHIPSET=$(getprop ro.mediatek.platform 2>/dev/null)
[ -z "$CHIPSET" ] && CHIPSET="unknown"

ANDROID_SDK=$(getprop ro.build.version.sdk 2>/dev/null)
[ -z "$ANDROID_SDK" ] && ANDROID_SDK="0"

ANDROID_VER=$(getprop ro.build.version.release 2>/dev/null)
[ -z "$ANDROID_VER" ] && ANDROID_VER="?"

BRAND=$(getprop ro.product.brand 2>/dev/null)
[ -z "$BRAND" ] && BRAND="?"

MODEL=$(getprop ro.product.model 2>/dev/null)
[ -z "$MODEL" ] && MODEL="?"

RAM_KB=$(grep -i 'memtotal' /proc/meminfo 2>/dev/null | awk '{print $2}')
if [ -n "$RAM_KB" ]; then
  RAM_MB=$((RAM_KB / 1024))
  RAM_GB=$(( (RAM_KB + 524288) / 1048576 ))
else
  RAM_MB=0; RAM_GB=0
fi

TOTAL_CORES=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)
[ -z "$TOTAL_CORES" ] && TOTAL_CORES=$(nproc 2>/dev/null)
[ -z "$TOTAL_CORES" ] && TOTAL_CORES="?"

# GPU detection
GPU_INFO=""
for gp in ro.hardware.egl ro.hardware.gpu; do
  _gv=$(getprop "$gp" 2>/dev/null)
  [ -n "$_gv" ] && GPU_INFO="$_gv" && break
done
[ -z "$GPU_INFO" ] && GPU_INFO=$(dumpsys SurfaceFlinger 2>/dev/null | grep -i 'GLES' | head -1 | sed 's/.*: //' 2>/dev/null)
[ -z "$GPU_INFO" ] && GPU_INFO="unknown"

# Vulkan
HAS_VULKAN="No"
[ -n "$(getprop ro.hardware.vulkan 2>/dev/null)" ] && HAS_VULKAN="Yes"

# Refresh rate
MAX_HZ=""
_peak=$(settings get system peak_refresh_rate 2>/dev/null)
if [ -n "$_peak" ] && [ "$_peak" != "null" ] && [ "$_peak" != "0.0" ]; then
  MAX_HZ=$(printf '%.0f' "$_peak" 2>/dev/null)
fi
if [ -z "$MAX_HZ" ] || [ "$MAX_HZ" = "0" ]; then
  _sf=$(dumpsys SurfaceFlinger 2>/dev/null | grep -oE 'fps=[0-9]+' | head -1 | sed 's/fps=//')
  [ -n "$_sf" ] && MAX_HZ="$_sf"
fi
if [ -z "$MAX_HZ" ] || [ "$MAX_HZ" = "0" ]; then
  _rr=$(dumpsys display 2>/dev/null | grep -oE 'refreshRate=[0-9]+' | head -1 | sed 's/refreshRate=//')
  [ -n "$_rr" ] && MAX_HZ="$_rr"
fi
[ -z "$MAX_HZ" ] || [ "$MAX_HZ" = "0" ] && MAX_HZ="60"
