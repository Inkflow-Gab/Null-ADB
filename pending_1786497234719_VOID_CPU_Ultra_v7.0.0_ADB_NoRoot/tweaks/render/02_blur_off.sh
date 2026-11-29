#!/system/bin/sh
# Tweak: Render-02 - Desativa blur de janelas
# Reduz carga GPU removendo efeitos de blur
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "disable_window_blurs" "1"
log_success "Window blur desativado"
