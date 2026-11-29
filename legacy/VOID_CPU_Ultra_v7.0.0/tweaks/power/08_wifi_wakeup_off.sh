#!/system/bin/sh
# Tweak: Power-08 - Desativa WiFi auto-wakeup
# Remove scans de WiFi que acordam CPU
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "wifi_wakeup_available" "0"
safe_settings "global" "wifi_wakeup_enabled" "0"
log_success "WiFi auto-wakeup desativado"
