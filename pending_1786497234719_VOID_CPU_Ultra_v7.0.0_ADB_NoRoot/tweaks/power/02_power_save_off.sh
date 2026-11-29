#!/system/bin/sh
# Tweak: Power-02 - Desativa power save mode
# Remove restricoes de economia de energia
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "low_power" "0"
safe_settings "global" "low_power_trigger_level" "0"
log_success "Power save mode desativado"
