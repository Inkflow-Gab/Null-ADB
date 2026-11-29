#!/system/bin/sh
# VOID CPU v7.0.0 - Boot Service (passive)
LOG_DIR="/sdcard/VOID_CPU/v7"
mkdir -p "$LOG_DIR" 2>/dev/null
echo "$(date) - VOID CPU v7.0.0 boot (passive)" >> "$LOG_DIR/void_cpu_v7.log" 2>/dev/null
