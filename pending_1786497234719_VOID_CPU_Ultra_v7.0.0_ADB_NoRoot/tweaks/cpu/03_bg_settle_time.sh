#!/system/bin/sh
# Tweak: CPU-03 - Background settle time = 0
# Elimina delay no scheduler ao mover processos para background
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "activity_manager" "bg_settle_time" "0"
log_success "Background settle time = 0ms"
