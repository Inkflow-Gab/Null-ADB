#!/system/bin/sh
MODDIR=${0%/*}; [ -f "$MODDIR/core.sh" ] || MODDIR=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
CFG=/data/local/tmp/echidna_fps
if grep -q '^enabled=1' "$CFG/settings.conf" 2>/dev/null; then
  MODDIR=$MODDIR sh "$MODDIR/core.sh" disable >/dev/null
  echo "Echidna FPS: OFF - everything given back"
else
  MODDIR=$MODDIR sh "$MODDIR/core.sh" enable >/dev/null
  echo "Echidna FPS: ON"
fi
echo "Open the WebUI for every function."
