#!/system/bin/sh
# Tweak: Game-04 - Kill cached processes
# Elimina processos cached em background
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

am kill-all >/dev/null 2>&1 || true
log_success "Processos cached eliminados"
