#!/system/bin/sh
# ====================================================================
# VOID CPU v7.0.0 - COMMON HELPERS (NO-ROOT / ADB EDITION)
# ====================================================================

# Cores ANSI
C_RESET="\033[0m"
C_RED="\033[1;31m"
C_GREEN="\033[1;32m"
C_YELLOW="\033[1;33m"
C_BLUE="\033[1;34m"
C_PURPLE="\033[1;35m"
C_CYAN="\033[1;36m"
C_WHITE="\033[1;37m"
C_BOLD="\033[1m"

# Diretorios
SCRIPT_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
TMP_PATH="/data/local/tmp"
LOG_FILE="$TMP_PATH/void_cpu_v7.log"
BACKUP_DIR="/sdcard/VOID_CPU/v7/backup"

mkdir -p "$BACKUP_DIR" 2>/dev/null || true
mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || true

# ---- Logging ----
log_info() {
  _ts=$(date "+%H:%M:%S" 2>/dev/null)
  echo "[INFO] [$_ts] $1" >> "$LOG_FILE" 2>/dev/null
}

log_success() {
  _ts=$(date "+%H:%M:%S" 2>/dev/null)
  echo "[OK] [$_ts] $1" >> "$LOG_FILE" 2>/dev/null
}

log_warn() {
  _ts=$(date "+%H:%M:%S" 2>/dev/null)
  echo "[WARN] [$_ts] $1" >> "$LOG_FILE" 2>/dev/null
}

log_error() {
  _ts=$(date "+%H:%M:%S" 2>/dev/null)
  echo "[ERROR] [$_ts] $1" >> "$LOG_FILE" 2>/dev/null
}

# ---- Backup ----
backup_settings() {
  _bns="$1"; _bkey="$2"
  _bcur=$(settings get "$_bns" "$_bkey" 2>/dev/null) || true
  if [ -n "$_bcur" ]; then
    echo "settings $_bns $_bkey $_bcur" >> "$BACKUP_DIR/settings.bak" 2>/dev/null
  fi
}

backup_device_config() {
  _bns="$1"; _bkey="$2"
  _bcur=$(cmd device_config get "$_bns" "$_bkey" 2>/dev/null) || true
  if [ -n "$_bcur" ] && [ "$_bcur" != "null" ]; then
    echo "device_config $_bns $_bkey $_bcur" >> "$BACKUP_DIR/settings.bak" 2>/dev/null
  fi
}

backup_setprop() {
  _bkey="$1"
  _bcur=$(getprop "$_bkey" 2>/dev/null) || true
  if [ -n "$_bcur" ]; then
    echo "setprop $_bkey $_bcur" >> "$BACKUP_DIR/settings.bak" 2>/dev/null
  fi
}

# ---- Safe write helpers ----
safe_settings() {
  _ns="$1"; _key="$2"; _val="$3"
  backup_settings "$_ns" "$_key"
  settings put "$_ns" "$_key" "$_val" >/dev/null 2>&1 || true
  log_success "settings put $_ns $_key $_val"
}

safe_device_config() {
  _ns="$1"; _key="$2"; _val="$3"
  backup_device_config "$_ns" "$_key"
  cmd device_config put "$_ns" "$_key" "$_val" >/dev/null 2>&1 || true
  log_success "device_config $_ns $_key $_val"
}

safe_setprop() {
  _key="$1"; _val="$2"
  backup_setprop "$_key"
  setprop "$_key" "$_val" >/dev/null 2>&1 || true
  log_success "setprop $_key $_val"
}

safe_cmd() {
  "$@" >/dev/null 2>&1 || true
  log_info "cmd: $*"
}
