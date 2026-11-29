#!/system/bin/sh
# Tweak: GPU-09 - Desativa VR Flinger
# Evita overhead de modo VR em dispositivos nao-VR
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.hwc.use_vr_flinger" "0"
log_success "VR Flinger desativado"
