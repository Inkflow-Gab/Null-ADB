#!/system/bin/sh
# Tweak: Power-01 - Desativa adaptive battery
# Remove throttle de CPU pela bateria adaptativa
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "battery_saver" "adaptive_battery_management_enabled" "false"
safe_settings "global" "adaptive_battery_management_enabled" "0"
log_success "Adaptive battery desativada"
