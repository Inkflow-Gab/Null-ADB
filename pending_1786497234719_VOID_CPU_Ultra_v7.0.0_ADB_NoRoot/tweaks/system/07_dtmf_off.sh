#!/system/bin/sh
# Tweak: System-07 - Desativa tons DTMF
# Remove processamento de audio de toques
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "system" "dtmf_tone" "0"
safe_settings "system" "sound_effects_enabled" "0"
log_success "Tons DTMF e efeitos sonoros desativados"
