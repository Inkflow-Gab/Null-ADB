#!/system/bin/sh
# Tweak: Power-06 - WiFi ativo durante sleep
# Mantem WiFi conectado (evita reconexoes que usam CPU)
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "wifi_sleep_policy" "2"
log_success "WiFi sempre ativo durante sleep"
