#!/system/bin/sh
# Tweak: Game-05 - TRIM_MEMORY para apps idle
# Libera memoria de apps em segundo plano
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

_trimmed=0
for pkg in $(pm list packages -3 2>/dev/null | cut -d: -f2 | head -20); do
  am send-trim-memory "$pkg" RUNNING_CRITICAL >/dev/null 2>&1 && _trimmed=$((_trimmed+1))
done
log_success "TRIM_MEMORY enviado para $_trimmed apps"
