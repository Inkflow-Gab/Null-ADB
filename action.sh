#!/system/bin/sh
# Null-ADB action button — one tap toggles the core profile
# Author & Developer: Gab
MODDIR=${0%/*}
D=$MODDIR
[ -f "$D/core/lib.sh" ] || D=$(cd "$MODDIR/.." 2>/dev/null && pwd)

NA_LIB_SOURCED=1 NA_DATA_DIR=${NA_DATA_DIR:-/data/local/tmp/nulladb} . "$D/core/lib.sh"

echo ""
echo "  Null-ADB · by Gab"
echo "  ─────────────────────────────────"
if na_is_on perf.sustained || na_is_on ui.anim05; then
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
printf '  %s\n' "$(na_status_json | sed 's/.*"features":{//; s/},"games.*//' | tr ',' '\n' | grep -c ':true') switches are on"
echo "  Open the WebUI for all 60+ switches."
echo ""
