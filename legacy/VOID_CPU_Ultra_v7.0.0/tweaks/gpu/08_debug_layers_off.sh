#!/system/bin/sh
# Tweak: GPU-08 - Desativa debug layers Vulkan/GLES
# Remove overhead de validacao de GPU
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_setprop "debug.vulkan.layers" ""
safe_setprop "debug.gles.layers" ""
safe_setprop "debug.enable.gpu.debuglayers" "0"
log_success "Debug layers GPU desativadas"
