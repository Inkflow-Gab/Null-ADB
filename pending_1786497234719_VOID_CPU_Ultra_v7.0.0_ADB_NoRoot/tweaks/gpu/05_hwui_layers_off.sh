#!/system/bin/sh
# Tweak: GPU-05 - Desativa HWUI layer debug
# Remove overhead de debug visual
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.hwui.show_layers_updates" "0"
log_success "HWUI layer debug desativado"
