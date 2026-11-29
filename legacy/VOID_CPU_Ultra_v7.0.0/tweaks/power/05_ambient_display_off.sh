#!/system/bin/sh
# Tweak: Power-05 - Desativa ambient display
# Reduz CPU wakeups de lift-to-wake e tap-to-check
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "secure" "doze_always_on" "0"
safe_settings "secure" "doze_pulse_on_pick_up" "0"
safe_settings "secure" "doze_tap_gesture" "0"
log_success "Ambient display desativado"
