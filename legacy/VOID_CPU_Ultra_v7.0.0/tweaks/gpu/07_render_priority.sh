#!/system/bin/sh
# Tweak: GPU-07 - GPU render thread prioridade alta
# Eleva prioridade do thread de renderizacao
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "activity_manager" "render_thread_high_priority" "true"
log_success "GPU render thread prioridade alta"
