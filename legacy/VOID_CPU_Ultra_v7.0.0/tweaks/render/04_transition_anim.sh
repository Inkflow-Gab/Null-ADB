#!/system/bin/sh
# Tweak: Render-04 - Transition animation 0.5x
# Transicoes 2x mais rapidas
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "transition_animation_scale" "0.5"
log_success "Transition animation = 0.5x"
