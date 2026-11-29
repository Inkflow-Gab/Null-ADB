#!/system/bin/sh

pulse_pid="/data/local/tmp/_amethyst_pulse.pid"

if [ -f "$pulse_pid" ]; then
    pid=$(cat "$pulse_pid" 2>/dev/null)
    if [ -n "$pid" ]; then
        kill "$pid" 2>/dev/null || kill -9 "$pid" 2>/dev/null
    fi
    rm -f "$pulse_pid" 2>/dev/null
fi

pkill -f "spinny.sh" 2>/dev/null || kill -9 $(pgrep -f "spinny.sh" 2>/dev/null) 2>/dev/null

cmd device_config delete activity_manager use_compaction >/dev/null 2>&1
cmd device_config delete activity_manager oom_reaps >/dev/null 2>&1
cmd device_config delete activity_manager lmk_kill_heavy_task >/dev/null 2>&1
cmd device_config delete activity_manager max_cached_processes >/dev/null 2>&1
settings delete global activity_manager_constants >/dev/null 2>&1