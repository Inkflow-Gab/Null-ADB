#!/system/bin/sh
# Tweak: System-03 - Desativa smart selection
# Remove ML de selecao inteligente de texto
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "secure" "smart_selection_animation_enabled" "0"
log_success "Smart selection desativado"
