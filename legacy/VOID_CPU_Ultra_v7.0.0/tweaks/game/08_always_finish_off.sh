#!/system/bin/sh
# Tweak: Game-08 - Manter atividades em memoria
# Nao destruir activities em background
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "always_finish_activities" "0"
log_success "Activities mantidas em memoria"
