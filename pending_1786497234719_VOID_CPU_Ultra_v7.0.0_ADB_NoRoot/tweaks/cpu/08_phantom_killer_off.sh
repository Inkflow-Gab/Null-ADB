#!/system/bin/sh
# Tweak: CPU-08 - Desativa phantom process killer
# Permite mais processos em background sem ser mortos
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "activity_manager" "max_phantom_processes" "2147483647"
log_success "Phantom process killer desativado"
