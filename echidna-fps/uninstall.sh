#!/system/bin/sh
MODDIR=${0%/*}; [ -f "$MODDIR/core.sh" ] || MODDIR=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
# stop the loop, give back every setting, refresh rate, maker app and game file, then delete the data
MODDIR=$MODDIR sh "$MODDIR/core.sh" wipe >/dev/null 2>&1
