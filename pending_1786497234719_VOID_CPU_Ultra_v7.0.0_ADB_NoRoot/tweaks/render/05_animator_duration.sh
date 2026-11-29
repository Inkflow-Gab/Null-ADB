#!/system/bin/sh
# Tweak: Render-05 - Animator duration 0.5x
# Animacoes do sistema 2x mais rapidas
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "animator_duration_scale" "0.5"
log_success "Animator duration = 0.5x"
