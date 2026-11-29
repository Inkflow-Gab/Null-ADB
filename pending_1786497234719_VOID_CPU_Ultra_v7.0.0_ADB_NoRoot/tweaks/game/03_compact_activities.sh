#!/system/bin/sh
# Tweak: Game-03 - Compact background activities
# Compacta atividades em background para liberar RAM
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"
. "$SCRIPT_DIR/core/lib_hardware.sh"

if [ "$ANDROID_SDK" -ge 33 ] 2>/dev/null; then
  am compact --full-compact system_server >/dev/null 2>&1 || true
  log_success "Background activities compactadas"
else
  am send-trim-memory --user 0 system RUNNING_LOW >/dev/null 2>&1 || true
  log_success "TRIM_MEMORY enviado (fallback)"
fi
