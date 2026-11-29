#!/system/bin/sh
# Tweak: CPU-06 - USAP pool para launch rapido
# Pre-fork de processos para iniciar apps mais rapido
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "runtime_native_boot" "usap_pool_enabled" "true"
log_success "USAP pool ativado"
