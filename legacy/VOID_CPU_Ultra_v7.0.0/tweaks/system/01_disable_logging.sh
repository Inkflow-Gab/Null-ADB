#!/system/bin/sh
# Tweak: System-01 - Reduz logging e telemetria
# Reduz tamanho dos buffers de log
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "persist.logd.size.crash" "64K"
safe_setprop "persist.logd.size.main" "64K"
safe_setprop "persist.logd.size" "64K"
safe_setprop "profiler.force_disable_ulog" "true"
safe_setprop "profiler.force_disable_err_rpt" "true"
log_success "Logging/telemetria reduzido"
