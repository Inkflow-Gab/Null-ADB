#!/system/bin/sh
# Tweak: Game-01 - Game Mode API performance (Android 13+)
# Ativa modo game na API do sistema
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"
. "$SCRIPT_DIR/core/lib_hardware.sh"

if [ "$ANDROID_SDK" -ge 33 ] 2>/dev/null; then
  FG=$(dumpsys activity activities 2>/dev/null | grep -o 'mResumedActivity.*{[^}]*}' | grep -oE '[a-z][a-z0-9_.]+/[a-zA-Z0-9_.]+' | head -1 | cut -d/ -f1)
  if [ -n "$FG" ]; then
    cmd game mode performance "$FG" >/dev/null 2>&1 || true
    log_success "Game Mode performance ativado para $FG"
  fi
else
  log_info "Game Mode API requer Android 13+"
fi
