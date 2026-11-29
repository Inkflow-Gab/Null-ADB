#!/system/bin/sh
# Null-ADB uninstall — put every original value back
# Author & Developer: Gab
D=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
[ -f "$D/core/lib.sh" ] && {
  NA_LIB_SOURCED=1 NA_DATA_DIR=${NA_DATA_DIR:-/data/local/tmp/nulladb} . "$D/core/lib.sh"
  [ -f "$NA_HOME/fps.pid" ] && kill "$(cat "$NA_HOME/fps.pid")" 2>/dev/null
  na_restore_all
}
# the tweak log is user data, but the state is meaningless without the module
rm -f "$NA_STATE" "$NA_VOID" "$NA_HOME"/*.pid 2>/dev/null
exit 0
