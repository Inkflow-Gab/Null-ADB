#!/system/bin/sh
# Tweak: CPU-09 - Desativa CPU profiling/tracing
# Remove overhead de tracing do kernel
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.atrace.tags.enableflags" "0"
log_success "CPU profiling/tracing desativado"
