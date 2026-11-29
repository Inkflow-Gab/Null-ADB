#!/system/bin/sh
# Tweak: CPU-04 - Top-to-FGS grace period 60s
# Mantem prioridade alta do app em foreground por mais tempo
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "activity_manager" "top_to_fgs_grace_duration" "60000"
log_success "Top-to-FGS grace = 60s"
