#!/system/bin/sh
# Tweak: Power-07 - Mobile data sempre conectado
# Evita desconexoes que causam spikes de CPU ao reconectar
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "mobile_data_always_on" "1"
log_success "Mobile data sempre ativo"
