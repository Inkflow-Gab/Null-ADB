#!/system/bin/sh
# Tweak: System-05 - Desativa notification dots
# Remove overhead de rendering de badges
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "secure" "notification_badging" "0"
log_success "Notification dots desativados"
