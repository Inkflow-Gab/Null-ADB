#!/system/bin/sh
# Tweak: CPU-10 - Desativa app standby restrictions
# Apps nao sao restringidos pelo sistema
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "app_standby" "app_standby_enabled" "false"
log_success "App standby restrictions desativadas"
