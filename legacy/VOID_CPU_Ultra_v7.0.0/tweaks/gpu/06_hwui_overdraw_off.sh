#!/system/bin/sh
# Tweak: GPU-06 - Desativa HWUI overdraw debug
# Remove overlay de debug de overdraw
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.hwui.show_overdraw" "false"
log_success "HWUI overdraw debug desativado"
