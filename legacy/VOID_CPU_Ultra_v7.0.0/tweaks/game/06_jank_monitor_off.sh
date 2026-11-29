#!/system/bin/sh
# Tweak: Game-06 - Desativa interaction jank monitor
# Remove overhead de monitoramento de jank
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "interaction_jank_monitor" "enabled" "false"
log_success "Jank monitor desativado"
