#!/system/bin/sh
# Tweak: CPU-02 - Scheduler CPU max load 100%
# Permite uso total da CPU sem throttle
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "activity_manager" "power_check_max_cpu_load" "100"
log_success "CPU max load threshold = 100%"
