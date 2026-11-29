#!/system/bin/sh
# Tweak: Render-07 - Desativa notification bubbles
# Remove overhead de rendering de bolhas flutuantes
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "secure" "notification_bubbles" "0"
log_success "Notification bubbles desativadas"
