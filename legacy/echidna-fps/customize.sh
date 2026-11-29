SKIPUNZIP=0
ui_print " "
ui_print "   ███████╗ ██████╗██╗  ██╗██╗██████╗ ███╗   ██╗ █████╗ "
ui_print "   ██╔════╝██╔════╝██║  ██║██║██╔══██╗████╗  ██║██╔══██╗"
ui_print "   █████╗  ██║     ███████║██║██║  ██║██╔██╗ ██║███████║"
ui_print "   ██╔══╝  ██║     ██╔══██║██║██║  ██║██║╚██╗██║██╔══██║"
ui_print "   ███████╗╚██████╗██║  ██║██║██████╔╝██║ ╚████║██║  ██║"
ui_print "   ╚══════╝ ╚═════╝╚═╝  ╚═╝╚═╝╚═════╝ ╚═╝  ╚═══╝╚═╝  ╚═╝"
ui_print "               F P S   v2.1  ·  by VOID_ADB"
ui_print "       FPS only - 40 functions - ADB, no root"
ui_print " "
[ "${API:-0}" -lt 28 ] && abort "! Android 9 or newer is required"
ui_print "- Device : $(getprop ro.product.model) (Android $(getprop ro.build.version.release))"
for f in core.sh service.sh action.sh uninstall.sh system/bin/echidna; do
  [ -f "$MODPATH/$f" ] && chmod 0755 "$MODPATH/$f"
done
chmod 0644 "$MODPATH/shared.sh" 2>/dev/null
# stop the loop of the version being replaced (it would keep running old code until a restart)
CFG=/data/local/tmp/echidna_fps
if [ -f "$CFG/loop.pid" ]; then
  kill "$(cat "$CFG/loop.pid")" 2>/dev/null; rm -f "$CFG/loop.pid"; rmdir "$CFG/loop.lk" 2>/dev/null
  ui_print "- Previous Echidna loop stopped"
fi
ui_print "- Testing what this device accepts..."
MODDIR=$MODPATH sh "$MODPATH/core.sh" compat >/dev/null 2>&1
HZ=$(cat "$CFG/hz" 2>/dev/null | tail -1)
[ -n "$HZ" ] && ui_print "- Screen : up to $HZ Hz at the current resolution (only while a game is on screen)"
if [ "$(sed -n 1p "$CFG/sd" 2>/dev/null)" = ok ]; then ui_print "- Game files: $(sed -n 2p "$CFG/sd")"
else ui_print "- Game files: Android/data is not readable by the shell here (system functions still work)"; fi
if [ -f /data/local/tmp/void_gpu_engine/settings.conf ]; then
  ui_print "- VOID GPU Engine found: games come from its detection"
else
  ui_print "- VOID GPU Engine not found: pick your games in the WebUI"
fi
ui_print "- v2.1: fixed performance + thermal hint are now opt-in (they can lower FPS); your other choices are kept"
ui_print "- Done. Open the WebUI and tap ACTIVATE."
ui_print " "
