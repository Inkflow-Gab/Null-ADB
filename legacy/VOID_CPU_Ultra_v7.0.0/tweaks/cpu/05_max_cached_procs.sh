#!/system/bin/sh
# Tweak: CPU-05 - Max cached processes = 64
# Aumenta limite de processos cached (apps abrem mais rapido)
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "activity_manager" "max_cached_processes" "64"
log_success "Max cached processes = 64"
