#!/system/bin/sh
# Null-ADB early stage — nothing here touches the boot path except a log rotate
# Author & Developer: Gab
D=$(cd "$(dirname "$0")" 2>/dev/null && pwd)
LOG="${NA_DATA_DIR:-/data/local/tmp/nulladb}/actions.log"
[ -f "$LOG" ] && [ "$(wc -l < "$LOG" 2>/dev/null)" -gt 500 ] 2>/dev/null && {
  tail -n 200 "$LOG" > "$LOG.t" 2>/dev/null && mv "$LOG.t" "$LOG"
}
exit 0
