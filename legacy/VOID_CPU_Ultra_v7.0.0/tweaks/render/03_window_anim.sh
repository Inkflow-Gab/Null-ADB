#!/system/bin/sh
# Tweak: Render-03 - Window animation 0.5x
# Animacoes de janela 2x mais rapidas
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "window_animation_scale" "0.5"
log_success "Window animation = 0.5x"
