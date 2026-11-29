#!/system/bin/sh
# Tweak: Render-01 - Trava refresh rate no maximo
# Forca peak, min e user refresh rate no valor maximo detectado
SCRIPT_DIR="$(cd "$(dirname "$0")/../.." 2>/dev/null && pwd)"
. "$SCRIPT_DIR/core/lib_common.sh"
. "$SCRIPT_DIR/core/lib_hardware.sh"

if [ "$MAX_HZ" != "60" ] && [ "$MAX_HZ" != "0" ] && [ -n "$MAX_HZ" ]; then
  safe_settings "system" "peak_refresh_rate" "${MAX_HZ}.0"
  safe_settings "system" "min_refresh_rate" "${MAX_HZ}.0"
  safe_settings "system" "user_refresh_rate" "${MAX_HZ}.0"
  log_success "Refresh rate travado em ${MAX_HZ}Hz"
else
  log_info "Display 60Hz, sem ajuste de refresh rate"
fi
