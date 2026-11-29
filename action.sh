#!/system/bin/sh
# Null-ADB action button — one tap toggles the core profile
# Author & Developer: Gab
#
# Never assumes it was started from the module directory: managers differ, and
# some run the action from /. core/bridge.sh resolves the module itself.
_mod=${0%/*}
[ "$_mod" = "$0" ] && _mod=.
for _d in "$_mod" "$_mod/.." "$AXERONDIR/plugins/nulladb" \
          /data/user_de/0/com.android.shell/axeron/plugins/nulladb \
          /data/local/tmp/AxManager/plugins/nulladb /data/adb/modules/nulladb; do
  [ -f "$_d/core/lib.sh" ] && { MODDIR=$(cd "$_d" && pwd); break; }
done
[ -n "$MODDIR" ] || MODDIR=/data/adb/modules/nulladb

NA_LIB_SOURCED=1 NA_DATA_DIR=${NA_DATA_DIR:-/data/local/tmp/nulladb} . "$MODDIR/core/lib.sh" || {
  echo "Null-ADB: could not load core/lib.sh" >&2; exit 1; }

echo ""
echo "  Null-ADB · by Gab"
echo "  ─────────────────────────────────"
_was_off=1
if na_is_on perf.sustained || na_is_on ui.anim05; then
  _was_off=0
  na_feature_off perf.sustained
  na_feature_off ui.anim05
  na_feature_off ui.hzmax
  echo "  Profile: OFF — every original value restored"
else
  na_feature_on perf.sustained
  na_feature_on ui.anim05
  na_feature_on ui.hzmax
  echo "  Profile: ON — sustained perf, faster UI, max Hz"
fi
_n=$(printf '%s' "$(na_status_json)" | sed 's/.*"features":{//; s/},"games.*//' | tr ',' '\n' | grep -c ':true') 2>/dev/null || _n=0
echo "  $_n switches are on"
echo "  Open the WebUI for all 56 switches."
echo ""
