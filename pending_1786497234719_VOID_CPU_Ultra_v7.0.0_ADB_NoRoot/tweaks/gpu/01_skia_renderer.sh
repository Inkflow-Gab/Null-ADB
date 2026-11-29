#!/system/bin/sh
# Tweak: GPU-01 - Forca Skia GL renderer
# Melhor performance de renderizacao na GPU
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.hwui.renderer" "skiagl"
log_success "Renderer Skia GL forcado"
