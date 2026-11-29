#!/system/bin/sh
# Tweak: Render-06 - Desativa force dark mode debug
# Remove overhead de conversao de tema
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.hwui.force_dark" "false"
log_success "Force dark debug desativado"
