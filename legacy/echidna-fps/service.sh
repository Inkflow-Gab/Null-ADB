#!/system/bin/sh
MODDIR=${0%/*}; [ -f "$MODDIR/core.sh" ] || MODDIR=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
# wait for the system to settle after boot / AxManager start
until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
sleep 10
( trap "" HUP; MODDIR=$MODDIR exec sh "$MODDIR/core.sh" boot ) </dev/null >/dev/null 2>&1 &
