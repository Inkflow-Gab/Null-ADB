#!/system/bin/sh
# Tweak: System-06 - Desativa LED de notificacao
# Remove interrupcoes de hardware do LED
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "system" "notification_light_pulse" "0"
log_success "LED de notificacao desativado"
