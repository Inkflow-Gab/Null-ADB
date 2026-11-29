#!/system/bin/sh
# Tweak: GPU-02 - Transfere VSync para GPU
# GPU controla o VSync, reduz latencia de frame
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.hwc.force_gpu_vsync" "1"
log_success "VSync transferido para GPU"
