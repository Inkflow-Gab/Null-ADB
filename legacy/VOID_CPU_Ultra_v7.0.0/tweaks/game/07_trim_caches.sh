#!/system/bin/sh
# Tweak: Game-07 - Trim PM caches
# Limpa caches do package manager
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

pm trim-caches 999999999999 >/dev/null 2>&1 || true
log_success "PM caches limpos"
