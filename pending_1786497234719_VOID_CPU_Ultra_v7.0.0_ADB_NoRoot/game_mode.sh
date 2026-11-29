#!/system/bin/sh
# VOID CPU v7.0.0 - Game Mode por app
# Uso: sh game_mode.sh <pacote>

C_RESET="\033[0m"
C_GREEN="\033[1;32m"
C_RED="\033[1;31m"
C_CYAN="\033[1;36m"

if [ -z "$1" ]; then
  echo "${C_CYAN}VOID CPU v7.0.0 - Game Mode${C_RESET}"
  echo "Uso: sh game_mode.sh <pacote>"
  echo "Exemplo: sh game_mode.sh com.mobile.legends"
  exit 1
fi

SDK=$(getprop ro.build.version.sdk 2>/dev/null)
if [ -n "$SDK" ] && [ "$SDK" -ge 33 ] 2>/dev/null; then
  cmd game mode performance "$1" >/dev/null 2>&1
  if [ $? -eq 0 ]; then
    echo "${C_GREEN}[OK]${C_RESET} Game Mode ativado: $1"
  else
    echo "${C_RED}[FAIL]${C_RESET} Falha ao ativar Game Mode: $1"
  fi
else
  echo "${C_RED}[FAIL]${C_RESET} Requer Android 13+ (SDK 33+). Seu SDK: $SDK"
fi
