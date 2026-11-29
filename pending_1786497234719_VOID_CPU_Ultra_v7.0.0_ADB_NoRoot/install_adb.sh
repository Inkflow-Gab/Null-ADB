#!/system/bin/sh
# VOID CPU v7.0.0 - Instalacao ADB

MODPATH="${MODPATH:-$(dirname "$0")}"

echo ""
echo "VOID CPU v7.0.0 - Instalacao ADB"
echo ""

if [ ! -f "$MODPATH/action.sh" ]; then
  echo "[ERRO] Arquivos do modulo nao encontrados!"
  exit 1
fi

chmod 755 "$MODPATH"/*.sh 2>/dev/null
chmod 755 "$MODPATH/core"/*.sh 2>/dev/null
chmod 755 "$MODPATH/tweaks"/*/*.sh 2>/dev/null

echo "[OK] Permissoes configuradas."
echo "[OK] Executando otimizacoes..."
echo ""
sh "$MODPATH/action.sh"
