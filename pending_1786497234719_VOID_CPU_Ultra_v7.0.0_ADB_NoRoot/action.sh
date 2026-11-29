#!/system/bin/sh
# ====================================================================
# VOID CPU v7.0.0 - NO-ROOT / ADB EDITION - AXMANAGER ACTION BUTTON
# 50 tweaks reais em 6 categorias
# ====================================================================
SCRIPT_DIR="/data/adb/modules/void_cpu"
if [ ! -d "$SCRIPT_DIR" ]; then
  SCRIPT_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
fi
. "$SCRIPT_DIR/core/lib_common.sh"
. "$SCRIPT_DIR/core/lib_hardware.sh"

# Reset log e backup
> "$LOG_FILE" 2>/dev/null
> "$BACKUP_DIR/settings.bak" 2>/dev/null

echo ""
echo "${C_CYAN}==================================================================${C_RESET}"
echo "${C_BOLD}${C_GREEN}   VOID CPU v7.0.0 - OTIMIZADOR CPU/GPU (SEM ROOT / ADB)${C_RESET}"
echo "${C_CYAN}==================================================================${C_RESET}"
echo "${C_PURPLE} Chipset: $CHIPSET | SDK: $ANDROID_SDK | RAM: ${RAM_MB}MB | Cores: $TOTAL_CORES | GPU: $GPU_INFO${C_RESET}"
echo "${C_PURPLE} Android: $ANDROID_VER | $BRAND $MODEL | Display: ${MAX_HZ}Hz | Vulkan: $HAS_VULKAN${C_RESET}"
echo ""

# 1. LIMPEZA RAPIDA
echo "${C_YELLOW}[1/3] Limpeza e preparacao...${C_RESET}"
am kill-all >/dev/null 2>&1 || true
pm trim-caches 999999999999 >/dev/null 2>&1 || true
echo "      ${C_GREEN}[OK] Limpeza concluida!${C_RESET}"

# 2. APLICAR TWEAKS POR CATEGORIA
echo "${C_YELLOW}[2/3] Aplicando tweaks CPU/GPU...${C_RESET}"
TWEAKS_BASE="$SCRIPT_DIR/tweaks"
CATEGORIES="cpu gpu render game power system"
TOTAL_COUNT=0
CAT_COUNTS=""

for cat in $CATEGORIES; do
  _cat_count=0
  if [ -d "$TWEAKS_BASE/$cat" ]; then
    for script in "$TWEAKS_BASE/$cat"/*.sh; do
      if [ -f "$script" ]; then
        sh "$script" >/dev/null 2>&1 || true
        TOTAL_COUNT=$((TOTAL_COUNT + 1))
        _cat_count=$((_cat_count + 1))
      fi
    done
  fi
  CAT_COUNTS="$CAT_COUNTS $cat=$_cat_count"
done

echo "      ${C_GREEN}[OK] $TOTAL_COUNT tweaks aplicados!${C_RESET}"
echo ""
echo "${C_WHITE}      Detalhes por categoria:${C_RESET}"
for entry in $CAT_COUNTS; do
  _cname=$(echo "$entry" | cut -d= -f1)
  _ccount=$(echo "$entry" | cut -d= -f2)
  case "$_cname" in
    cpu)    _clabel="CPU Performance" ;;
    gpu)    _clabel="GPU Rendering" ;;
    render) _clabel="Display/Animation" ;;
    game)   _clabel="Game Performance" ;;
    power)  _clabel="Power/Thermal" ;;
    system) _clabel="System Cleanup" ;;
    *)      _clabel="$_cname" ;;
  esac
  echo "        ${C_CYAN}$_clabel:${C_RESET} $_ccount tweaks"
done

# 3. NOTA DE PERSISTENCIA
echo ""
echo "${C_YELLOW}[3/3] Nota de persistencia...${C_RESET}"
echo "      ${C_WHITE}setprop: reaplicar o Action apos reiniciar.${C_RESET}"
echo "      ${C_WHITE}settings/device_config: persistentes (ja aplicados).${C_RESET}"

echo ""
echo "${C_CYAN}==================================================================${C_RESET}"
echo "${C_BOLD}${C_GREEN}  VOID CPU v7.0.0 CONCLUIDO!${C_RESET}"
echo "${C_CYAN}==================================================================${C_RESET}"
echo ""
echo "  ${C_WHITE}Backup:${C_RESET} $BACKUP_DIR/settings.bak"
echo "  ${C_WHITE}Log:${C_RESET}    $LOG_FILE"
echo ""
