#!/system/bin/sh
# Tweak: CPU-01 - Sustained Performance Mode
# Trava CPU/GPU em clocks altos e estaveis (Android 11+)
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"
. "$SCRIPT_DIR/core/lib_hardware.sh"

if [ "$ANDROID_SDK" -ge 30 ] 2>/dev/null; then
  cmd power set-fixed-performance-mode-enabled true 2>/dev/null || true
  safe_settings "global" "fixed_performance_mode" "1"
  log_success "Sustained Performance Mode ativado"
else
  log_warn "Sustained Perf Mode requer Android 11+ (SDK $ANDROID_SDK)"
fi
