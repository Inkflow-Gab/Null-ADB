#!/system/bin/sh
# Tweak: GPU-03 - Render engine multi-thread
# Usa multiplos threads para renderizacao
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.renderengine.multithread" "1"
log_success "Render engine multi-thread ativado"
