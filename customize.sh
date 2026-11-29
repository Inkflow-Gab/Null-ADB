#!/bin/sh
# Null-ADB installer — Author & Developer: Gab
SKIPUNZIP=0
MODID=nulladb

ui_print " "
ui_print "  ███╗   ██╗██╗   ██╗██╗     ██╗          █████╗ ██████╗ ██████╗ "
ui_print "  ████╗  ██║██║   ██║██║     ██║         ██╔══██╗██╔══██╗██╔══██╗"
ui_print "  ██╔██╗ ██║██║   ██║██║     ██║         ███████║██║  ██║██████╔╝"
ui_print "  ██║╚██╗██║██║   ██║██║     ██║         ██╔══██║██║  ██║██╔══██╗"
ui_print "  ██║ ╚████║╚██████╔╝███████╗███████╗    ██║  ██║██████╔╝██████╔╝"
ui_print "  ╚═╝  ╚═══╝ ╚═════╝ ╚══════╝╚══════╝    ╚═╝  ╚═╝╚═════╝ ╚═════╝ "
# Version comes from module.prop, never a literal: this banner said v1.0.2
# long after the module had moved on.
MODVER=$(sed -n 's/^version=//p' "${MODPATH:-.}/module.prop" 2>/dev/null | head -1)
[ -n "$MODVER" ] || MODVER=$(sed -n 's/^version=//p' module.prop 2>/dev/null | head -1)
[ -n "$MODVER" ] || MODVER="v?"
ui_print "              $MODVER  ·  by Gab"
ui_print " "

api=$(getprop ro.build.version.sdk)
[ "${api:-0}" -ge 29 ] 2>/dev/null || abort "  ! Android 10 (API 29) or newer is required"

ui_print "  ► Extracting module files"
unzip -o "$ZIPFILE" -x 'META-INF/*' -d "$MODPATH" >&2

# The WebUI gains a few px of polish when the host supports it, but it never
# needs the network: icons are inline SVG, fonts fall back to the system stack.
ui_print "  ► Setting permissions"
set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in customize.sh service.sh action.sh uninstall.sh core/lib.sh core/bridge.sh; do
  [ -f "$MODPATH/$f" ] && set_perm "$MODPATH/$f" 0 0 0755
done
for f in "$MODPATH"/system/bin/*; do [ -f "$f" ] && set_perm "$f" 0 0 0755; done

# Syntax-check the scripts we are about to run at boot. A broken service.sh
# means a phone that never finishes booting, so fail here instead.
ui_print "  ► Verifying scripts"
for f in "$MODPATH/core/lib.sh" "$MODPATH/core/bridge.sh" "$MODPATH/service.sh" "$MODPATH/action.sh" "$MODPATH/uninstall.sh"; do
  [ -f "$f" ] || continue
  sh -n "$f" 2>/dev/null || abort "  ✘ $f has a syntax error"
done
ui_print "  ✔ Scripts verified"

ui_print "  ► Probing this device (rootless-safe)"
DATA="${NA_DATA_DIR:-/data/local/tmp/nulladb}"
mkdir -p "$DATA" 2>/dev/null
(
  MODDIR=$MODPATH NA_DATA_DIR=$DATA NA_LIB_SOURCED=1 . "$MODPATH/core/lib.sh"
  na_device_json > "$DATA/device.json.new" 2>/dev/null && mv "$DATA/device.json.new" "$DATA/device.json"
  na_status_json > "$DATA/status.json.new" 2>/dev/null && mv "$DATA/status.json.new" "$DATA/status.json"
  na_status_json > "$MODPATH/webroot/state.json" 2>/dev/null
)
ui_print "  ✔ Device: $(getprop ro.product.model) · Android $(getprop ro.build.version.release)"
ROOT="shell"; [ "$(id -u 2>/dev/null)" = 0 ] && ROOT="root"
ui_print "  ✔ Mode: $ROOT — $([ "$ROOT" = root ] && echo "all features" || echo "settings + device_config features (props need root)")"

ui_print "  ► Migrating settings from separate modules, if present"
# Someone replacing Echidna FPS / VOID CPU / NexaCore keeps their toggles.
migrate=0
for old in /data/local/tmp/echidna_fps/settings.conf /data/adb/modules/void_cpu /data/adb/modules/nexa_core; do
  [ -e "$old" ] && migrate=1
done
[ "$migrate" = 1 ] && ui_print "  ✔ Found previous modules — originals are shared in /data/local/tmp/nulladb"
ui_print " "

ui_print "  ╔══════════════════════════════════════════╗"
ui_print "  ║           ► INSTALL COMPLETE ◄           ║"
ui_print "  ╠══════════════════════════════════════════╣"
ui_print "  ║  ◈ Reboot once to mount everything       ║"
ui_print "  ║  ◈ Then open the WebUI and tap ACTIVATE  ║"
ui_print "  ║  ◈ Or use the Action button to toggle    ║"
ui_print "  ║  ◈ Null-ADB by Gab · $MODVER"
ui_print "  ╚══════════════════════════════════════════╝"
ui_print " "
