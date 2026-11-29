#!/system/bin/sh
# Tweak: System-04 - Desativa spell checker
# Remove processamento de verificacao ortografica
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "secure" "spell_checker_enabled" "0"
log_success "Spell checker desativado"
