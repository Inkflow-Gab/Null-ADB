#!/system/bin/sh
# Null-ADB — resilient shell bridge
# Author & Developer: Gab
#
# Runs inside KernelSU / AxManager / Magisk's WebUI. The manager may start the
# script with a different shell than the one its shebang asks for, with no cwd,
# and after a reboot; so this file only uses POSIX constructs that dash, mksh,
# busybox ash, toybox sh and bash all accept — and it never lets a probe write
# into a read-only module directory.
#
# Usage: bridge.sh <command> [args ...]
#   status | device | backups | log
#   on|off|toggle <feature-id>
#   preset <balanced|performance|battery|gaming>
#   fps <hz> | fps-stop
#   games | gamescan | gamesadd <pkg...> | gamesdel <pkg...>
#   clean | trim | hzmax | restore | state

# This file lives in <module>/core/, so the module root is one level up from $0.
case "$0" in
  */*) _bridge_dir="${0%/*}" ;;
  *)   _bridge_dir="." ;;
esac
MODDIR=$(cd "$_bridge_dir/.." 2>/dev/null && pwd)
[ -n "$MODDIR" ] || MODDIR=$(pwd)
[ -f "$MODDIR/core/lib.sh" ] || MODDIR=$(pwd)
if [ ! -f "$MODDIR/core/lib.sh" ]; then
  old_ifs=$IFS
  IFS=:
  for p in $PATH; do
    q="${p%/system/bin}"
    if [ "$q" != "$p" ] && [ -f "$q/core/lib.sh" ]; then MODDIR="$q"; break; fi
  done
  IFS=$old_ifs
fi
if [ ! -f "$MODDIR/core/lib.sh" ]; then
  for d in "${AXERONDIR:-/nonexistent}/plugins/nulladb" \
           /data/user_de/0/com.android.shell/axeron/plugins/nulladb \
           /data/local/tmp/AxManager/plugins/nulladb \
           /data/adb/modules/nulladb; do
    if [ -f "$d/core/lib.sh" ]; then MODDIR="$d"; break; fi
  done
fi
if [ ! -f "$MODDIR/core/lib.sh" ]; then
  echo '{"ok":false,"error":"Null-ADB: core/lib.sh not found"}' >&2
  exit 2
fi

# The data dir lives outside the module on purpose: AxManager mounts plugins
# read-only, so state, backups and logs must never need the module directory.
NA_DATA_DIR="${NA_DATA_DIR:-/data/local/tmp/nulladb}"
NA_LIB_SOURCED=1
export NA_LIB_SOURCED NA_DATA_DIR
. "$MODDIR/core/lib.sh"

cmd="$1"
[ $# -gt 0 ] && shift

# Everything is delegated to the library. This is a case, not a function:
# inside a function "$@" would be the function's own args, not the script's.
case "$cmd" in
  status|json)  na_status_json ;;
  device)       na_device_json ;;
  backups)      na_backup_json ;;
  state)
    na_status_json > "$NA_HOME/status.json.new" 2>/dev/null &&
      mv "$NA_HOME/status.json.new" "$NA_HOME/status.json" 2>/dev/null
    # also refresh the copy the WebUI fetches first, when that dir is writable
    if [ -w "$MODDIR/webroot" ]; then
      cp "$NA_HOME/status.json" "$MODDIR/webroot/state.json" 2>/dev/null
    fi
    echo '{"ok":true}' ;;
  on)           na_feature_on "$1"   >/dev/null; na_status_json ;;
  off)          na_feature_off "$1"  >/dev/null; na_status_json ;;
  toggle)       na_feature_toggle "$1" ;;
  preset)       na_preset_apply "$1" ;;
  restore)      na_restore_all; echo '{"ok":true}' ;;
  games)        na_games_list ;;
  gamescan)     na_games_scan ;;
  gamesadd)     na_games_add "$@" ;;
  gamesdel)     na_games_del "$@" ;;
  fps)          if [ "$1" = "stop" ] || [ "$1" = "off" ]; then na_fps_stop; else na_fps_start "$1"; fi ;;
  fps-stop)     na_fps_stop ;;
  clean)        na_clean_now; echo '{"ok":true}' ;;
  trim)         na_trim_now; echo '{"ok":true}' ;;
  hzmax)        na_apply_hzmax; echo '{"ok":true}' ;;
  log)          tail -n "${1:-60}" "$NA_LOG" 2>/dev/null ;;
  na_*)
    # Generic pass-through so the WebUI can call lib.sh functions directly
    # (na_status_json, na_feature_on <id>, ...). Guarded: only names that
    # exist as functions in lib.sh are allowed, never arbitrary commands.
    case "$cmd" in
      *[!a-z0-9_]*) echo '{"ok":false,"error":"unknown command"}' >&2; exit 3 ;;
    esac
    if command -v "$cmd" >/dev/null 2>&1; then
      "$cmd" "$@"
    else
      echo '{"ok":false,"error":"unknown command"}' >&2; exit 3
    fi ;;
  *)            echo '{"ok":false,"error":"unknown command"}' >&2; exit 3 ;;
esac
exit $?
