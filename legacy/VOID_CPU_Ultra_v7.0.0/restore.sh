#!/system/bin/sh
# VOID CPU v7.0.0 - Restaurar configuracoes originais
BACKUP_FILE="/sdcard/VOID_CPU/v7/backup/settings.bak"

C_RESET="\033[0m"
C_GREEN="\033[1;32m"
C_YELLOW="\033[1;33m"
C_RED="\033[1;31m"
C_CYAN="\033[1;36m"

echo "${C_CYAN}VOID CPU v7.0.0 - Restaurando configuracoes...${C_RESET}"

if [ ! -f "$BACKUP_FILE" ]; then
  echo "${C_RED}Backup nao encontrado: $BACKUP_FILE${C_RESET}"
  exit 1
fi

_restored=0
while read -r line; do
  [ -z "$line" ] && continue
  _type=$(echo "$line" | awk '{print $1}')
  case "$_type" in
    settings)
      _ns=$(echo "$line" | awk '{print $2}')
      _key=$(echo "$line" | awk '{print $3}')
      _val=$(echo "$line" | awk '{print $4}')
      if [ "$_val" = "null" ] || [ -z "$_val" ]; then
        settings delete "$_ns" "$_key" >/dev/null 2>&1 || true
      else
        settings put "$_ns" "$_key" "$_val" >/dev/null 2>&1 || true
      fi
      _restored=$((_restored+1))
      echo "  ${C_GREEN}[OK]${C_RESET} $_ns/$_key -> $_val"
      ;;
    device_config)
      _ns=$(echo "$line" | awk '{print $2}')
      _key=$(echo "$line" | awk '{print $3}')
      _val=$(echo "$line" | awk '{print $4}')
      if [ "$_val" = "null" ] || [ -z "$_val" ]; then
        cmd device_config delete "$_ns" "$_key" >/dev/null 2>&1 || true
      else
        cmd device_config put "$_ns" "$_key" "$_val" >/dev/null 2>&1 || true
      fi
      _restored=$((_restored+1))
      echo "  ${C_GREEN}[OK]${C_RESET} dc:$_ns/$_key -> $_val"
      ;;
    setprop)
      _key=$(echo "$line" | awk '{print $2}')
      _val=$(echo "$line" | awk '{print $3}')
      setprop "$_key" "$_val" >/dev/null 2>&1 || true
      _restored=$((_restored+1))
      echo "  ${C_GREEN}[OK]${C_RESET} prop/$_key -> $_val"
      ;;
  esac
done < "$BACKUP_FILE"

echo ""
echo "${C_GREEN}Restauracao concluida: $_restored settings restaurados${C_RESET}"
