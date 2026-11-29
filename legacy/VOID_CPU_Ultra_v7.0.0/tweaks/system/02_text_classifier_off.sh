#!/system/bin/sh
# Tweak: System-02 - Desativa text classifier ML
# Remove processamento ML que consome CPU
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "secure" "text_classifier_constants" ""
log_success "Text classifier ML desativado"
