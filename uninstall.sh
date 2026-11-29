#!/system/bin/sh
# Null-ADB uninstall — put every original value back
# Author & Developer: Gab
#
# This is the last chance to undo a tweak: the module directory may already be
# partially removed by the time it runs, so look for lib.sh in every location a
# manager uses before giving up.
NA_DATA_DIR=${NA_DATA_DIR:-/data/local/tmp/nulladb}

_mod=${0%/*}
[ "$_mod" = "$0" ] && _mod=.
D=
for d in "$_mod" "$_mod/.." "$AXERONDIR/plugins/nulladb" \
         /data/user_de/0/com.android.shell/axeron/plugins/nulladb \
         /data/local/tmp/AxManager/plugins/nulladb /data/adb/modules/nulladb; do
  [ -f "$d/core/lib.sh" ] && { D=$d; break; }
done

if [ -n "$D" ]; then
  MODDIR=$D NA_LIB_SOURCED=1 NA_DATA_DIR=$NA_DATA_DIR . "$D/core/lib.sh" 2>/dev/null
  if command -v na_restore_all >/dev/null 2>&1; then
    [ -f "$NA_HOME/fps.pid" ] && kill "$(cat "$NA_HOME/fps.pid")" 2>/dev/null
    na_restore_all
  fi
fi

# the tweak log is user data, but the state is meaningless without the module
rm -f "$NA_DATA_DIR/state.conf" "$NA_DATA_DIR/void.conf" 2>/dev/null
rm -f "$NA_DATA_DIR"/*.pid 2>/dev/null
exit 0
