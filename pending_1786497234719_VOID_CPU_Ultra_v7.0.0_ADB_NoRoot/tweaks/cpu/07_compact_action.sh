#!/system/bin/sh
# Tweak: CPU-07 - Process compaction
# Ativa compactacao de processos (libera RAM sem matar)
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_device_config "activity_manager" "use_compaction" "true"
log_success "Process compaction ativada"
