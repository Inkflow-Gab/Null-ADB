#!/system/bin/sh
# Tweak: GPU-04 - Desativa GPU tracing
# Remove overhead de tracing EGL
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.egl.traceGpuCompletion" "0"
log_success "GPU tracing desativado"
