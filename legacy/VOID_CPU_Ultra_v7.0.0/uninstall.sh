#!/system/bin/sh
# VOID CPU v7.0.0 - Desinstalacao
MODPATH="${MODPATH:-$(dirname "$0")}"

echo "VOID CPU v7.0.0 - Desinstalando..."

if [ -f "$MODPATH/restore.sh" ]; then
  sh "$MODPATH/restore.sh"
fi

rm -f /data/local/tmp/void_cpu_v7.log 2>/dev/null
rm -f /sdcard/VOID_CPU/v7/void_cpu_v7.log 2>/dev/null

echo "Desinstalacao concluida."
