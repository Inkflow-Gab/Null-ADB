#!/system/bin/sh
# Tweak: System-08 - Desativa verificador de pacotes
# Remove verificacao de APK que usa CPU/rede
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"

safe_settings "global" "package_verifier_enable" "0"
safe_settings "global" "verifier_verify_adb_installs" "0"
log_success "Package verifier desativado"
