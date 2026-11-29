#!/system/bin/sh
# Tweak: Game-02 - Global game optimization
# Ativa otimizacao global de jogos
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "game_overlay" "global_game_mode_enabled" "true"
log_success "Game optimization global ativa"
