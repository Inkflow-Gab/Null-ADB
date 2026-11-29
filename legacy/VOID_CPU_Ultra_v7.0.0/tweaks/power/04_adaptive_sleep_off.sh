#!/system/bin/sh
# Tweak: Power-04 - Desativa adaptive/intelligent sleep
# Remove CPU wake/sleep adaptativo
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "secure" "adaptive_sleep" "0"
safe_settings "secure" "intelligent_sleep_mode" "0"
log_success "Adaptive sleep desativado"
