#!/system/bin/sh
# Null-ADB late-start service — Author & Developer: Gab
MODDIR=${0%/*}
[ -f "$MODDIR/core.sh" ] && MODDIR=$MODDIR
D=$MODDIR
[ -f "$D/core/lib.sh" ] || D=$(cd "$MODDIR/.." 2>/dev/null && pwd)
[ -f "$D/core/lib.sh" ] || D=$MODDIR

# wait for the system to settle (a phone that never boots is worse than no tweak)
i=0
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 2
  i=$((i + 1))
  [ $i -gt 90 ] && exit 0
done
sleep 8

# Re-apply only the switches the user left ON, then publish fresh state for the UI.
( NA_LIB_SOURCED=1 NA_DATA_DIR=${NA_DATA_DIR:-/data/local/tmp/nulladb} . "$D/core/lib.sh"
  for id in $(na_enabled_list | tr '|' ' '); do na_feature_on "$id" >/dev/null 2>&1; done
  na_status_json > "$D/webroot/state.json.new" 2>/dev/null && mv "$D/webroot/state.json.new" "$D/webroot/state.json"
) </dev/null >/dev/null 2>&1 &
exit 0
