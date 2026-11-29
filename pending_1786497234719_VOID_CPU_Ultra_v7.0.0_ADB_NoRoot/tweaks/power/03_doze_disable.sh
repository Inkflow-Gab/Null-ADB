#!/system/bin/sh
# Tweak: Power-03 - Desativa Doze agressivo
# Remove restricoes de Doze que limitam CPU
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "secure" "doze_enabled" "0"
dumpsys deviceidle disable >/dev/null 2>&1 || true
log_success "Doze agressivo desativado"
