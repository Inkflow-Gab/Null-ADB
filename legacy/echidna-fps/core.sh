#!/system/bin/sh
# Echidna FPS v2.1 - core
# ONLY functions that raise, unlock or hold FPS. ADB only (shell uid), no root. 40 functions.
# Every change saves the original value once and restores it exactly when the function is turned
# off, the game leaves the screen, or the plugin is removed.
# Runs on busybox ash (AxManager / Magisk standalone), Android's own mksh + toybox, and dash.
# Game detection lives ONLY in VOID GPU Engine: Echidna reads its marker. Without VOID, it uses a
# manual list you pick yourself (no scanning for games) and a near-zero-cost foreground check
# (the game's own oom_score_adj, read with a shell builtin; no dumpsys while a game is on screen).
# Screen: only the refresh rate, only while a game is on screen, only modes of the CURRENT resolution.
# Game files: Android/data/<game>/ (+ its obb folder, text only, + a shared /sdcard folder named after
# the game if one exists), only while that game is closed; the original value of every key Echidna
# changed is kept in a manifest and written back.
MODDIR=${MODDIR:-${0%/*}}
MODID=echidna_fps
CFG=${ECH_CFG:-/data/local/tmp/echidna_fps}   # outside the plugin dir: survives updates
# missing tools: links to a busybox found on this phone (made by compat), used only as a fallback
[ -d "$CFG/bin" ] && PATH="$PATH:$CFG/bin"
. "$MODDIR/shared.sh"
VCFG=${ECH_VCFG:-/data/local/tmp/void_gpu_engine}   # VOID GPU Engine (read only)
SDDATA=${ECH_SDDATA:-/sdcard/Android/data}           # first candidate; sd_pick finds the one this shell can read
BATT=${ECH_BATT:-/sys/class/power_supply/battery/temp}
BK=$CFG/bk          # global backups (one file per key: type, original value, value Echidna wrote)
GBK=$CFG/gbk        # in-game backups (given back when the game leaves the screen)
FBK=$CFG/fbk        # v1.0 game-file backups (only read by the migration)
FX=$CFG/files       # game files: files/<pkg>/<id>.m manifest + <id>.orig first copy
RES=$CFG/res        # per game: result of the last file pass (shown in the WebUI sheet)
SET=$CFG/settings.conf
GAMES=$CFG/games.list   # manual game list (used only when VOID GPU Engine does not detect games)
PG=$CFG/pergame         # pkg target hz   (g = global)
RL=$CFG/restrict.list   # heavy apps restricted in background during a game
SL=$CFG/stop.list       # apps force-stopped once, 60 s after the game loaded
UUL=$CFG/uu.list        # games picked for the universal unlock (scope "pick")
LOG=$CFG/echidna.log
VERSION=2.1
TAB=$(printf '\t')
mkdir -p "$BK" "$GBK" "$FX" "$RES" "$CFG/fq" 2>/dev/null
DEFAULTS='enabled=0
universal_unlock=0
ue_engine=1
ue_vsync=1
ue_gus=1
gvas_fps=1
pubg_fps=1
mc_fps=1
json_fps=1
xml_fps=1
file_guard=1
boot_guard=1
target=120
uu_scope=all
nocap=1
hz_game=1
hz_floor=1
hz_samsung=1
hz_xiaomi=1
gm_nofps=1
gm_perf=1
oem_joyose=0
oem_gos=0
oem_cosa=0
nosaver=1
saver_hold=1
adaptive_saver=1
thermal_hint=0
fixedperf=0
hint_mgr=0
compile_speed=1
game_priority=1
freezer=0
cached_low=0
killall_late=1
trim_bg=1
nomsaa=1
gpu_debug_off=1
hwui_debug_off=1
noblur_game=1
restrict_list=1
stop_list=1
strict_off=1
hot_limit=44
lang=auto'
# v1.0 keys that are gone in v2.0 (not FPS functions)
OLD_KEYS='dnd_game headsup_off pause_store log_quiet preset charge_only_max hot_guard per_game ue_fps'

PUBG_PKGS='com.tencent.ig com.pubg.krmobile com.vng.pubgmobile com.rekoo.pubgm com.pubg.imobile'
MC_PKG=com.mojang.minecraftpe
STORE_PKGS='com.android.vending com.sec.android.app.samsungapps'

get() { grep -m1 "^$1=" "$SET" 2>/dev/null | cut -d= -f2-; }
put() {
  case "$1" in *[!a-z0-9_]*|'') return 1;; esac
  case "$2" in *[!A-Za-z0-9._-]*) return 1;; esac
  if grep -q "^$1=" "$SET"; then
    awk -v k="$1" -v v="$2" 'index($0, k "=") == 1 { print k "=" v; next } { print }' "$SET" > "$SET.p$$" && mv -f "$SET.p$$" "$SET"
  else echo "$1=$2" >> "$SET"; fi
}
on() { [ "$(get "$1")" = 1 ]; }
have() { command -v "$1" >/dev/null 2>&1; }
# sed -i makes a temp file + rename in the same folder: that can fail on the FUSE /sdcard. Write in place instead.
sedi() { # expr file
  sed "$1" "$2" > "$CFG/sedi.$$" 2>/dev/null && { cmp -s "$CFG/sedi.$$" "$2" 2>/dev/null || cat "$CFG/sedi.$$" > "$2"; }
  rm -f "$CFG/sedi.$$"
}
# byte-identical? (cmp, else md5sum, else cksum)
fsame() {
  if have cmp; then cmp -s "$1" "$2"; return; fi
  if have md5sum; then [ "$(md5sum < "$1")" = "$(md5sum < "$2")" ]; return; fi
  [ "$(cksum < "$1")" = "$(cksum < "$2")" ]
}
fsize() { local n; n=$(wc -c < "$1" 2>/dev/null | tr -d ' '); num "$n" && echo "$n" || echo 0; }
log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; [ "$(wc -l < "$LOG" 2>/dev/null)" -gt 400 ] 2>/dev/null && sedi '1,200d' "$LOG"; return 0; }
sdk() { [ -s "$CFG/sdk" ] || getprop ro.build.version.sdk > "$CFG/sdk"; cat "$CFG/sdk"; }
vpkg() { case "$1" in ''|*[!A-Za-z0-9._]*) return 1;; esac; return 0; }
num() { case "$1" in ''|*[!0-9]*) return 1;; esac; return 0; }
# background job that survives the caller (WebUI / action button): HUP ignored, no nohup applet needed
spawn() { ( trap '' HUP; exec "$@" ) </dev/null >/dev/null 2>&1 & }
# small numeric file read with a shell builtin (no cat/process)
tget() { local v=""; { read -r v < "$1"; } 2>/dev/null; num "$v" && echo "$v" || echo 0; }
inlist() { case " $2 " in *" $1 "*) return 0;; esac; return 1; }   # word in space separated list
now_s() { date +%s; }

# ---------------------------------------------------------------- processes (cheap, no dumpsys)
# oom_score_adj of a process: 0 = the app on screen, 100-199 visible, 200-299 perceptible (music, call,
# foreground service), >= 700 background / cached. Read with a builtin; tests can override per name.
adj_of() { # pid [name]
  local a=""
  if [ -n "$ECH_ADJ_DIR" ] && [ -n "$2" ] && [ -f "$ECH_ADJ_DIR/$2" ]; then { read -r a < "$ECH_ADJ_DIR/$2"; } 2>/dev/null
  else { read -r a < "/proc/$1/oom_score_adj"; } 2>/dev/null; fi
  case "$a" in -[0-9]*|[0-9]*) echo "$a";; *) echo "";; esac
}
alive() { [ -n "$1" ] && [ -d "/proc/$1" ]; }
# "pid name" of every process (toybox ps, busybox ps, or /proc as the last resort)
proc_list() {
  local o
  o=$(ps -A -o PID,NAME 2>/dev/null)
  if echo "$o" | head -1 | grep -q 'PID'; then echo "$o" | awk 'NR>1 && $1 ~ /^[0-9]+$/ {print $1, $2}'; return; fi
  o=$(ps -o pid,args 2>/dev/null)
  if echo "$o" | head -1 | grep -q 'PID'; then echo "$o" | awk 'NR>1 && $1 ~ /^[0-9]+$/ {n=$2; if (n ~ /^[{].*[}]$/ && NF >= 3) n=$3; sub(/.*\//, "", n); print $1, n}'; return; fi
  for o in /proc/[0-9]*; do [ -r "$o/cmdline" ] && echo "${o#/proc/} $(tr '\000' ' ' < "$o/cmdline" 2>/dev/null | cut -d' ' -f1)"; done
}
# main process of a package (exact name). pkg:sub processes are reported by g_running only when visible.
main_pid() {
  local x
  x=$(pidof "$1" 2>/dev/null) && { echo "${x%% *}"; return 0; }
  have pidof && return 1
  proc_list | awk -v p="$1" '$2==p{print $1; f=1; exit} END{exit !f}'
}
# is the game really running? its main process, or one of its pkg:xxx processes on screen
# (push / crash-handler services in the background are NOT the game running)
g_running() {
  local pid n a
  main_pid "$1" >/dev/null && return 0
  proc_list | awk -v p="$1:" 'index($2, p) == 1 {print $1, $2}' > "$CFG/gr.$$"
  while read -r pid n; do a=$(adj_of "$pid" "$n"); num "$a" && [ "$a" -le 100 ] && { rm -f "$CFG/gr.$$"; return 0; }; done < "$CFG/gr.$$"
  rm -f "$CFG/gr.$$"; return 1
}
# the game is on screen now (shared fg cache): sh_protected / sh_fg then need no dumpsys during a match
fg_publish() { echo "$(date +%s) $1" > "$SHD/fg.$$" 2>/dev/null && mv -f "$SHD/fg.$$" "$SHD/fg" 2>/dev/null; }

# ---------------------------------------------------------------- backup helpers
# type: s:<ns>:<key>  p:<prop>  d:<ns>:<key>  (shared with the other VOID_ADB modules through shared.sh)
#       b:saver  f:fixed  a:<pkg>:<APPOP>  e:<pkg> (deviceidle whitelist)  k:<pkg> (standby bucket)
#       v:adaptive (adaptive battery saver)  t:thermal (status override)  o:<pkg> (package enabled/disabled)
#       z:dnd  g:logd  (v1.0 only: kept so the migration can give them back)
_split() { local IFS=:; set -- $1; T0=$1; T1=$2; T2=$3; }
th_dump() { dumpsys thermalservice 2>/dev/null; }
_read() {
  local v; _split "$1"
  case "$T0" in
    s) settings get "$T1" "$T2" 2>/dev/null ;;
    p) getprop "$T1" ;;
    d) device_config get "$T1" "$T2" 2>/dev/null ;;
    b) settings get global low_power 2>/dev/null ;;
    f) [ -f "$SHD/fixed/echidna" ] && echo on || echo off ;;
    a) v=$(cmd appops get "$T1" "$T2" 2>/dev/null | grep -m1 "^$T2:" | sed 's/^[^:]*: *//; s/[;, ].*//'); echo "${v:-default}" ;;
    e) dumpsys deviceidle whitelist 2>/dev/null | grep -q ",$T1," && echo + || echo - ;;
    k) v=$(am get-standby-bucket "$T1" 2>/dev/null | tr -cd '0-9'); echo "${v:-0}" ;;
    v) dumpsys power 2>/dev/null | grep -m1 -oE 'adaptive=(true|false)' | cut -d= -f2 ;;
    t) th_dump | grep -q 'IsStatusOverride: *true' && echo other || echo none ;;
    o) pm list packages -d 2>/dev/null | grep -qx "package:$T1" && echo disabled || echo enabled ;;
    z) case "$(settings get global zen_mode 2>/dev/null)" in 1) echo priority;; 2) echo none;; 3) echo alarms;; *) echo off;; esac ;;
  esac
}
bucket_name() { case "$1" in 10) echo active;; 20) echo working_set;; 30) echo frequent;; 40) echo rare;; 45) echo restricted;; 50) echo never;; *) echo "$1";; esac; }
_write() { # $1 type, $2 value ("null"/"" means delete for settings)
  local v="$2" x b; _split "$1"
  case "$T0" in
    s) if [ "$v" = null ] || [ -z "$v" ]; then settings delete "$T1" "$T2"; else settings put "$T1" "$T2" "$v"; fi ;;
    p) setprop "$T1" "$v" ;;
    d) if [ "$v" = null ] || [ -z "$v" ]; then device_config delete "$T1" "$T2"; else device_config put "$T1" "$T2" "$v"; fi ;;
    b) case "$v" in 1) cmd power set-mode 1;; *) cmd power set-mode 0;; esac ;;
    f) if [ "$v" = on ]; then sh_fixed on echidna; else sh_fixed off echidna; fi ;;
    a) cmd appops set "$T1" "$T2" "${v:-default}" ;;
    e) case "$v" in +) dumpsys deviceidle whitelist "+$T1";; -) dumpsys deviceidle whitelist "-$T1";; esac ;;
    k) num "$v" && [ "$v" -gt 5 ] && am set-standby-bucket "$T1" "$(bucket_name "$v")" ;;
    v) case "$v" in true|false) cmd power set-adaptive-power-saver-enabled "$v";; esac ;;
    t) if [ "$v" = 0 ]; then cmd thermalservice override-status 0
       else # give it back only if the override is still ours (status 0): FROST may have taken over to cool
         x=$(th_dump)
         echo "$x" | grep -q 'IsStatusOverride: *true' && echo "$x" | grep -m1 'Thermal Status' | grep -qE ': *0 *$' && cmd thermalservice reset
       fi ;;
    o) case "$v" in disabled) pm disable-user --user 0 "$T1";; enabled) pm enable --user 0 "$T1";; esac ;;
    z) cmd notification set_dnd "${v:-off}" ;;
    g) case "$v" in   # "main=256K system=256K ..." (v1.0 log buffer sizes)
         *=*) for b in $v; do logcat -b "${b%%=*}" -G "${b#*=}"; done ;;
         [0-9]*K) logcat -G "$v" ;;
       esac ;;
  esac >/dev/null 2>&1
}
_fn() { echo "$1" | tr ':/' '__'; }
bset() { # dir type value (the original is written atomically, once)
  local f="$1/$(_fn "$2")"
  if [ -f "$f" ]; then
    # in-game keys: a value already written this session is not written again (no repeated settings put)
    [ "$1" = "$GBK" ] && [ "$(sed -n 3p "$f")" = "=$3" ] && return 0
  else printf '%s\n%s' "$2" "$(_read "$2")" > "$f.tmp" && mv -f "$f.tmp" "$f"; fi
  sh_shareable "$2" && sh_claim "$2" "$3" "${MODID}_${1##*/}"
  _write "$2" "$3"
  if [ "$1" = "$GBK" ]; then printf '%s\n%s\n=%s' "$(sed -n 1p "$f")" "$(sed -n 2p "$f")" "$3" > "$f.tmp" && mv -f "$f.tmp" "$f"; fi
  return 0
}
bhas() { [ -f "$1/$(_fn "$2")" ]; }
brestore() { # dir type (shared: if another module still wants this setting, its value comes back)
  local f="$1/$(_fn "$2")" v
  [ -f "$f" ] || return 0
  if sh_shareable "$2" && v=$(sh_release "$2" "${MODID}_${1##*/}"); then _write "$2" "$v"
  else _write "$2" "$(sed -n 2p "$f")"; fi
  rm -f "$f"
}
brestore_all() { # dir
  local f t v
  for f in "$1"/*; do
    [ -f "$f" ] || continue
    case "$f" in *.tmp) rm -f "$f"; continue;; esac
    t=$(sed -n 1p "$f")
    if sh_shareable "$t" && v=$(sh_release "$t" "${MODID}_${1##*/}"); then _write "$t" "$v"
    else _write "$t" "$(sed -n 2p "$f")"; fi
    rm -f "$f"
  done
}
bsync() { # dir pattern wanted(newline separated): restore what matches the pattern but is no longer wanted
  local f t
  for f in "$1"/*; do
    [ -f "$f" ] || continue
    t=$(sed -n 1p "$f")
    case "$t" in $2) printf '%s\n' "$3" | grep -qxF "$t" || brestore "$1" "$t" ;; esac
  done
}
# set only when the value differs from what we want ("clean if dirty"): nothing to claim otherwise
bset_dirty() { # dir type value
  local cv
  if bhas "$1" "$2"; then bset "$1" "$2" "$3"; return; fi
  cv=$(_read "$2")
  case "$cv" in ''|null|"$3") ;; *) bset "$1" "$2" "$3" ;; esac
}
# only when the key exists on this phone (maker keys)
bset_exists() { # dir type value
  local cv
  if bhas "$1" "$2"; then bset "$1" "$2" "$3"; return; fi
  cv=$(_read "$2"); case "$cv" in ''|null) return 0;; esac
  bset "$1" "$2" "$3"
}
glock() { # one lock for every writer of the backup dirs (loop, worker, CLI)
  local i=0
  while ! mkdir "$CFG/glock" 2>/dev/null; do
    if [ -n "$(find "$CFG/glock" -maxdepth 0 -mmin +3 2>/dev/null)" ] || [ $i -ge 90 ]; then
      rmdir "$CFG/glock" 2>/dev/null; i=0; continue
    fi
    i=$((i+1)); sleep 1
  done
}
gunlock() { rmdir "$CFG/glock" 2>/dev/null; }

# ---------------------------------------------------------------- settings file (+ one-time v1.0 -> v2.0 migration)
cfg_init() {
  local had=0 v2=0
  [ -f "$CFG/.init3" ] && [ -f "$SET" ] && return 0
  [ -f "$SET" ] && had=1
  [ -f "$CFG/.init2" ] && v2=1
  [ -f "$SET" ] || echo "$DEFAULTS" > "$SET"
  echo "$DEFAULTS" | while IFS='=' read -r k v; do grep -q "^$k=" "$SET" || echo "$k=$v" >> "$SET"; done
  touch "$GAMES" "$PG" "$RL" "$SL" "$UUL"
  if [ $had = 1 ]; then
    [ $v2 = 1 ] || migrate_v1
    migrate_v2
  fi
  rm -f "$CFG"/.init*; touch "$CFG/.init3"
  return 0
}
migrate_v2() { # v2.0 -> v2.1: the two levers that can LOWER FPS on many phones go back off (once)
  local k
  for k in fixedperf thermal_hint; do
    on "$k" && { put "$k" 0; log "v2.1: $k switched off (can lower peak FPS on many phones; turn it on again if it helps yours)"; }
  done
  # v2.0 toggled the boot-only freezer flag per match: give it back if a cut session left it
  glock; brestore "$GBK" d:activity_manager_native_boot:use_freezer; gunlock
  rm -f "$CFG/hz" "$CFG/hzres" "$CFG/pk3"
  return 0
}
migrate_v1() { # gives back everything the removed v1.0 functions changed, then drops their keys
  local d p k u=0
  glock
  # Do Not Disturb (kept if you changed it yourself during the match), heads-up, store pause, log buffers
  for d in "$GBK" "$BK"; do
    bhas "$d" z:dnd && [ "$(_read z:dnd)" != priority ] && rm -f "$d/$(_fn z:dnd)"
    brestore "$d" z:dnd
    brestore "$d" s:global:heads_up_notifications_enabled
    brestore "$d" g:logd
    for p in $STORE_PKGS; do brestore "$d" "a:$p:RUN_ANY_IN_BACKGROUND"; done
  done
  # v1.0 file unlocks: originals back (v2.0 re-applies them with its own manifest if you use them)
  for k in pubg_fps mc_fps ue_fps; do on "$k" && u=1; done
  mig_files
  if [ $u = 1 ]; then          # you had accepted game-file edits in v1.0: keep that choice
    put universal_unlock 1
    on ue_fps && put ue_engine 1
    if [ "$(src_now)" != void ]; then
      for p in $PUBG_PKGS $MC_PKG $(cat "$CFG/ue.list" 2>/dev/null); do vpkg "$p" && game_dir "$p" >/dev/null && list_add "$GAMES" "$p"; done
    fi
  fi
  # per-game: "Ajuste por jogo" off meant "ignore", 60 FPS and "Hz on" no longer exist
  if [ "$(get per_game)" = 0 ]; then : > "$PG"
  elif [ -s "$PG" ]; then
    awk 'NF==3{t=$2; h=$3; if (t !~ /^(90|120|144|max)$/) t="g"; if (h!="0") h="g"; if (t!="g" || h!="g") print $1, t, h}' "$PG" > "$PG.tmp"; mv -f "$PG.tmp" "$PG"
  fi
  for k in $OLD_KEYS; do sedi "/^$k=/d" "$SET"; done
  case "$(get target)" in 90|120|144|max) ;; *) put target 120;; esac
  rm -f "$CFG/preset.bak" "$CFG/ue.list" "$CFG/hot" "$CFG/s_temp" "$CFG/pscan" "$CFG/vc.files" "$CFG/charging"
  gunlock
  log "migrated from v1.0: DND, heads-up, store, log buffers and presets given back"
}
UE_B='; >>> Echidna FPS (do not edit this block)'
UE_E='; <<< Echidna FPS'
ue_strip() { awk -v B="$UE_B" -v E="$UE_E" '$0==B{skip=1; next} skip && $0==E{skip=0; next} !skip' "$1"; }
cut_last() { local sz; sz=$(wc -c < "$1"); [ "$sz" -gt 0 ] && { head -c $((sz-1)) "$1" > "$1.c"; mv -f "$1.c" "$1"; }; }
ends_nl() { [ ! -s "$1" ] || [ "$(tail -c1 "$1" | wc -l | tr -d ' ')" = 1 ]; }
mig_files() { # v1.0 formats: fbk/pubg@<pkg> (file + level list), fbk/mc (k=v), fbk/ue@<id> (file pkg existed nl)
  local b f o off v i ex nl k
  for b in "$FBK"/pubg@*; do
    [ -f "$b" ] || continue
    f=$(sed -n 1p "$b"); o=$(sed -n 2p "$b")
    if [ -f "$f" ]; then
      od -An -tx1 -v "$f" | awk -v W=fpslevel "$GV_SCAN" | awk -v o="$o" '{i++; n=split(o,a," "); v=(i<=n)?a[i]:a[1]; if (v ~ /^[0-9]+$/ && v<256) print $1, v}' > "$CFG/mig.w"
      while read -r off v; do printf "\\$(printf '%03o' "$v")" | dd of="$f" bs=1 seek="$off" count=1 conv=notrunc 2>/dev/null; done < "$CFG/mig.w"
      rm -f "$CFG/mig.w"
    fi
    rm -f "$b"
  done
  if [ -f "$FBK/mc" ]; then
    f="$(game_dir "$MC_PKG")/files/games/com.mojang/minecraftpe/options.txt"
    [ -f "$f" ] && while IFS='=' read -r k v; do
      case "$k" in gfx_vsync|gfx_max_framerate) ;; *) continue;; esac
      case "$v" in *[!0-9.-]*|'') continue;; esac
      sedi "s/^$k:.*/$k:$v/" "$f"
    done < "$FBK/mc"
    rm -f "$FBK/mc"
  fi
  for b in "$FBK"/ue@*; do
    [ -f "$b" ] || continue
    f=$(sed -n 1p "$b"); ex=$(sed -n 3p "$b"); nl=$(sed -n 4p "$b")
    if [ -f "$f" ]; then
      ue_strip "$f" > "$CFG/mig.u"
      if [ "$ex" = 0 ] && ! [ -s "$CFG/mig.u" ]; then rm -f "$f"
      else [ "$nl" = 0 ] && cut_last "$CFG/mig.u"; cat "$CFG/mig.u" > "$f"; fi
      rm -f "$CFG/mig.u"
    fi
    rm -f "$b"
  done
  rm -f "$FX"/*.Active.sav 2>/dev/null; rmdir "$FBK" 2>/dev/null; rm -rf "$FBK"
}

# ---------------------------------------------------------------- display modes (cached by compat)
# Only modes with the CURRENT resolution: picking a rate that exists only at another resolution would
# make Android switch resolution. Resolution = the active mode (mActiveModeId / "modeId N"), else the
# "real W x H" size, else wm size; unknown + mixed resolutions = refresh rate locked.
HZ_AWK='function val(s, key,   i, r) { i = index(s, key); if (!i) return ""; r = substr(s, i + length(key)); if (!match(r, /^[0-9.]+/)) return ""; return substr(r, 1, RLENGTH) }
{ line = $0
  if (!got && tolower(line) ~ /supportedmodes/) {
    rest = line
    while ((i = index(rest, "{id=")) > 0) {
      rest = substr(rest, i + 1); j = index(rest, "}"); m = (j ? substr(rest, 1, j) : rest)
      id = val(m, "id="); w = val(m, "width="); h = val(m, "height="); f = val(m, "fps=")
      if (id != "" && w != "" && h != "" && f != "") { n++; MI[n] = id; MW[n] = w + 0; MH[n] = h + 0; MF[n] = int(f + 0.5); got = 1 }
    }
  }
  if (act == "" && index(line, "mActiveModeId=")) act = val(line, "mActiveModeId=")
  if (act2 == "" && match(line, /[ ,{]modeId [0-9]+/)) { t = substr(line, RSTART, RLENGTH); sub(/.*modeId /, "", t); act2 = t }
  if (rw == "" && match(line, /real [0-9]+ x [0-9]+/)) { t = substr(line, RSTART + 5, RLENGTH - 5); split(t, rr, " x "); rw = rr[1] + 0; rh = rr[2] + 0 }
}
END {
  if (act == "") act = act2
  for (i = 1; i <= n; i++) if (MI[i] == act) { cw = MW[i]; ch = MH[i] }
  if (cw == "" && rw != "") { cw = rw; ch = rh }
  if (cw == "" && phys != "") { split(phys, pp, "x"); cw = pp[1] + 0; ch = pp[2] + 0 }
  if (cw == "") { for (i = 2; i <= n; i++) if (MW[i] != MW[1] || MH[i] != MH[1]) { print "RES ?"; exit } if (n) { cw = MW[1]; ch = MH[1] } }
  if (cw == "") { print "RES ?"; exit }
  print "RES " cw "x" ch
  for (i = 1; i <= n; i++) if (((MW[i] == cw && MH[i] == ch) || (MW[i] == ch && MH[i] == cw)) && MF[i] >= 24 && MF[i] <= 480) print MF[i]
}'
hz_scan() {
  local d ph=""
  d=$(dumpsys display 2>/dev/null)
  echo "$d" | grep -q 'mActiveModeId=\|modeId [0-9]\|real [0-9]' || ph=$(wm size 2>/dev/null | grep -i physical | grep -oE '[0-9]+x[0-9]+' | head -1)
  echo "$d" | awk -v phys="$ph" "$HZ_AWK" > "$CFG/hz.scan"
  sed -n 's/^RES //p' "$CFG/hz.scan" | head -1 > "$CFG/hzres"
  grep -v '^RES' "$CFG/hz.scan" | sort -un > "$CFG/hz"
  rm -f "$CFG/hz.scan"
}
hz_list() { [ -f "$CFG/hz" ] || hz_scan; cat "$CFG/hz" 2>/dev/null; }
hz_max() { hz_list | tail -1; }

# ---------------------------------------------------------------- tools: never assume busybox
# Missing applets are linked to a busybox found on this phone (Magisk/KernelSU/APatch/AxManager/system);
# the system's own tools (toybox) always come first in PATH.
tools_link() {
  local bb="" c t w
  for c in "$ECH_BB" /data/adb/magisk/busybox /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox \
           "${AXERONDIR:-/nonexistent}/bin/busybox" /data/local/tmp/AxManager/bin/busybox /system/xbin/busybox /system/bin/busybox; do
    [ -n "$c" ] && [ -x "$c" ] && "$c" true >/dev/null 2>&1 && { bb=$c; break; }
  done
  [ -n "$bb" ] || { c=$(command -v busybox 2>/dev/null); [ -n "$c" ] && case "$c" in "$CFG"/*) ;; *) bb=$c;; esac; }
  rm -rf "$CFG/bin"; mkdir -p "$CFG/bin"
  for t in awk od dd grep sed find head tail cut tr sort md5sum cmp cksum wc pidof xargs timeout; do
    w=$(command -v "$t" 2>/dev/null)
    [ -n "$w" ] && continue
    [ -n "$bb" ] && "$bb" --list 2>/dev/null | grep -qx "$t" && ln -s "$bb" "$CFG/bin/$t" 2>/dev/null
  done
  echo "$bb" > "$CFG/busybox"
  rmdir "$CFG/bin" 2>/dev/null   # nothing was missing
  return 0
}

# ---------------------------------------------------------------- Android/data: the path this shell can read
# Android 11+ hides Android/data behind FUSE; depending on the mount namespace the shell sees it through
# /sdcard, /storage/emulated/<user>, /storage/self/primary or /data/media/<user>. Use the first that lists.
sd_user() {
  local u
  [ -s "$CFG/user" ] && { tget "$CFG/user"; return; }
  u=$(am get-current-user 2>/dev/null | tr -cd '0-9'); num "$u" || u=$(cmd activity get-current-user 2>/dev/null | tr -cd '0-9')
  num "$u" || u=0; echo "$u" > "$CFG/user"; echo "$u"
}
sd_cands() {
  local u
  if [ -n "$ECH_SDDATA" ]; then echo "$ECH_SDDATA"; for u in $ECH_SDALT; do echo "$u"; done; return 0; fi
  u=$(sd_user)
  printf '%s\n' /sdcard/Android/data "/storage/emulated/$u/Android/data" /storage/self/primary/Android/data \
    "/data/media/$u/Android/data" "/mnt/user/$u/emulated/$u/Android/data"
}
sd_pick() { # -> $CFG/sd: line 1 ok|none, line 2 the readable Android/data folder
  local b st=none base=""
  for b in $(sd_cands); do
    [ -d "$b" ] || continue
    [ -n "$(ls "$b" 2>/dev/null | head -1)" ] && { base=$b; st=ok; break; }
  done
  printf '%s\n%s\n' "$st" "$base" > "$CFG/sd"
  [ "$st" = ok ]
}
sd_base() { [ -s "$CFG/sd" ] || sd_pick; sed -n 2p "$CFG/sd"; }
sd_ok() { [ -s "$CFG/sd" ] || sd_pick; [ "$(sed -n 1p "$CFG/sd")" = ok ]; }
game_dir() { # pkg -> its Android/data folder, through the first path where this shell sees it
  local b
  for b in $(sd_base) $(sd_cands); do [ -n "$b" ] && [ -d "$b/$1" ] && { echo "$b/$1"; return 0; }; done
  return 1
}
# OEM refresh keys: only those that already exist on this phone with a Hz-like value (read first)
OEM_HZ='s:system:miui_refresh_rate:hz s:system:user_refresh_rate:hz s:secure:user_refresh_rate:hz s:system:screen_refresh_rate:hz s:secure:screen_refresh_rate:hz s:global:screen_refresh_rate:hz s:secure:refresh_rate:hz s:system:display_refresh_rate:hz s:global:oneplus_screen_refresh_rate:op'

# ---------------------------------------------------------------- compatibility (locks what the phone refuses, with the reason)
compat() {
  local s out h mx p f v t k sdok gv
  s=$(getprop ro.build.version.sdk); num "$s" || s=0; echo "$s" > "$CFG/sdk"
  out=$CFG/compat.conf; : > "$out.tmp"; : > "$CFG/why.tmp"
  c() { echo "$1=$2" >> "$out.tmp"; [ "$2" = 0 ] && [ -n "$3" ] && echo "$1=$3" >> "$CFG/why.tmp"; return 0; }
  has() { grep -q "^$1=1" "$out.tmp"; }
  tools_link
  setprop debug.echidna.probe 1 2>/dev/null; [ "$(getprop debug.echidna.probe)" = 1 ] && c prop 1 || c prop 0 noprop
  setprop debug.echidna.probe "" 2>/dev/null
  settings get global window_animation_scale >/dev/null 2>&1 && c settings 1 || c settings 0 nosettings
  if [ "$s" -lt 29 ]; then c devcfg 0 sdk29
  elif device_config put echidna_probe k 1 >/dev/null 2>&1 && [ "$(device_config get echidna_probe k 2>/dev/null)" = 1 ]; then
    c devcfg 1; device_config delete echidna_probe k >/dev/null 2>&1; else c devcfg 0 nodevcfg; fi
  if [ "$s" -lt 34 ]; then c nocap 0 sdk34; elif has prop; then c nocap 1; else c nocap 0 noprop; fi
  rm -f "$CFG/hz"; mx=$(hz_max); num "$mx" || mx=0
  if [ "$s" -lt 29 ]; then c hz 0 sdk29
  elif [ "$(cat "$CFG/hzres" 2>/dev/null)" = "?" ]; then c hz 0 res
  elif [ "$mx" -le 60 ]; then c hz 0 hz60
  elif has settings; then c hz 1; else c hz 0 nosettings; fi
  if [ "$s" -lt 30 ]; then c hzmin 0 sdk30; elif has hz; then c hzmin 1; else c hzmin 0 "$(grep -m1 '^hz=' "$CFG/why.tmp" | cut -d= -f2)"; fi
  v=$(settings get secure refresh_rate_mode 2>/dev/null)
  if ! has hz; then c hzsam 0 "$(grep -m1 '^hz=' "$CFG/why.tmp" | cut -d= -f2)"
  elif bhas "$GBK" s:secure:refresh_rate_mode || { [ -n "$v" ] && [ "$v" != null ]; }; then c hzsam 1; else c hzsam 0 brand; fi
  : > "$CFG/hzkeys.tmp"
  for k in $OEM_HZ; do
    t=${k%:*}
    if bhas "$GBK" "$t"; then echo "$k" >> "$CFG/hzkeys.tmp"; continue; fi
    v=$(_read "$t"); case "$v" in ''|null) continue;; esac
    case "${k##*:}" in
      hz) v=${v%%.*}; num "$v" && [ "$v" -ge 30 ] && [ "$v" -le 240 ] && echo "$k" >> "$CFG/hzkeys.tmp" ;;
      op) case "$v" in 0|1|2) echo "$k" >> "$CFG/hzkeys.tmp";; esac ;;
    esac
  done
  mv -f "$CFG/hzkeys.tmp" "$CFG/hzkeys"
  if ! has hz; then c hzmi 0 "$(grep -m1 '^hz=' "$CFG/why.tmp" | cut -d= -f2)"; elif [ -s "$CFG/hzkeys" ]; then c hzmi 1; else c hzmi 0 brand; fi
  h=$(cmd game help 2>&1)
  if [ "$s" -lt 31 ]; then c gamemode 0 sdk31; elif echo "$h" | grep -qi 'mode'; then c gamemode 1; else c gamemode 0 nocmd; fi
  if [ "$s" -lt 33 ]; then c gameset 0 sdk33; elif echo "$h" | grep -q downscale; then c gameset 1; else c gameset 0 nocmd; fi
  h=$(pm list packages 2>/dev/null)
  echo "$h" | grep -qx 'package:com.xiaomi.joyose' && c joyose 1 || c joyose 0 brand
  echo "$h" | grep -qx 'package:com.samsung.android.game.gos' && c gos 1 || c gos 0 brand
  echo "$h" | grep -qx 'package:com.oplus.cosa' && c cosa 1 || c cosa 0 brand
  f=0; for p in $PUBG_PKGS; do echo "$h" | grep -qx "package:$p" && f=1; done
  sdok=0; sd_pick && sdok=1
  [ $sdok = 1 ] && c sdfiles 1 || c sdfiles 0 nofiles
  gv=0; have od && have dd && gv=1
  if [ $sdok = 0 ]; then c gvas 0 nofiles; elif [ $gv = 1 ]; then c gvas 1; else c gvas 0 notool; fi
  if ! has gvas; then c pubg 0 "$(grep -m1 '^gvas=' "$CFG/why.tmp" | cut -d= -f2)"; elif [ $f = 1 ]; then c pubg 1; else c pubg 0 noapp; fi
  if [ $sdok = 0 ]; then c mc 0 nofiles; elif echo "$h" | grep -qx "package:$MC_PKG"; then c mc 1; else c mc 0 noapp; fi
  h=$(cmd power help 2>&1)
  echo "$h" | grep -q fixed-performance && c fixedperf 1 || c fixedperf 0 nocmd
  echo "$h" | grep -q set-adaptive-power-saver-enabled && dumpsys power 2>/dev/null | grep -qE 'adaptive=(true|false)' && c adaptive 1 || c adaptive 0 nocmd
  echo "$h" | grep -q set-mode && c saver 1 || c saver 0 nocmd
  dumpsys thermalservice 2>/dev/null | grep -q 'Thermal Status' && cmd thermalservice help 2>&1 | grep -q override-status && c thermal 1 || c thermal 0 nocmd
  if [ "$s" -lt 33 ]; then c hint 0 sdk33; elif has prop; then c hint 1; else c hint 0 noprop; fi
  cmd package compile 2>&1 | grep -qiE 'compile|usage|error' && c compile 1 || c compile 0 nocmd
  h=$(am help 2>&1)
  echo "$h" | grep -q set-standby-bucket && c bucket 1 || c bucket 0 nocmd
  echo "$h" | grep -q send-trim-memory && c trim 1 || c trim 0 nocmd
  dumpsys deviceidle whitelist 2>&1 | grep -qiE 'permission|denied|security' && c idlewl 0 nocmd || { dumpsys deviceidle whitelist >/dev/null 2>&1 && c idlewl 1 || c idlewl 0 nocmd; }
  # freezer: only Settings.Global cached_apps_freezer, which Android 12+ applies at once (no reboot), only
  # when the kernel has the freezer cgroup, and not when this phone already freezes cached apps
  if [ "$s" -lt 31 ]; then c freezer 0 sdk31
  elif ! has settings; then c freezer 0 nosettings
  elif ! if [ -n "$ECH_FRZ" ]; then [ -e "$ECH_FRZ" ]; else [ -e /sys/fs/cgroup/uid_0/cgroup.freeze ] || [ -d /sys/fs/cgroup/freezer ] || ls /sys/fs/cgroup/*/cgroup.freeze >/dev/null 2>&1; fi; then c freezer 0 nofreezer
  elif ! bhas "$GBK" s:global:cached_apps_freezer && dumpsys activity settings 2>/dev/null | grep -q 'use_freezer=true'; then c freezer 0 already
  else c freezer 1; fi
  has devcfg && c cached 1 || c cached 0 "$(grep -m1 '^devcfg=' "$CFG/why.tmp" | cut -d= -f2)"
  cmd appops get android RUN_ANY_IN_BACKGROUND >/dev/null 2>&1 && c appops 1 || c appops 0 nocmd
  [ "$s" -ge 31 ] && c blur 1 || c blur 0 sdk31
  pm list packages --show-versioncode android 2>/dev/null | grep -q versionCode && c vcode 1 || c vcode 0
  # packages the phone refused to disable earlier stay locked
  for p in joyose gos cosa; do [ -f "$CFG/refused_$p" ] && { sedi "/^$p=/d" "$out.tmp"; c "$p" 0 refused; }; done
  mv -f "$out.tmp" "$out"; mv -f "$CFG/why.tmp" "$CFG/why.conf"
}
cok() { [ "$(grep -m1 "^$1=" "$CFG/compat.conf" 2>/dev/null | cut -d= -f2)" != 0 ]; }

# ---------------------------------------------------------------- where games come from
# VOID GPU Engine is the only module that detects games. When it is installed, on and detecting,
# Echidna follows its sh_game_now. Otherwise: your manual list + a light foreground check.
void_installed() { [ -f "$VCFG/settings.conf" ] || ls "$SHD"/ingame@void_gpu_engine >/dev/null 2>&1; }
void_detects() {
  [ -f "$SHD/ingame@void_gpu_engine" ] && return 0
  [ -f "$VCFG/settings.conf" ] || return 1
  grep -q '^enabled=1' "$VCFG/settings.conf" && ! grep -q '^autodetect=0' "$VCFG/settings.conf"
}
src_now() { if void_detects; then echo void; elif void_installed; then echo void_off; else echo manual; fi; }
void_games() { awk 'NF && $1 ~ /^[A-Za-z0-9._]+$/{print $1}' "$VCFG/games.conf" 2>/dev/null; }
games_list() { # the games Echidna works with (per-game options, Game Mode, pickers)
  if [ "$(src_now)" = void ]; then void_games; else awk 'NF{print $1}' "$GAMES" 2>/dev/null; fi
}
list_has() { [ -f "$1" ] && grep -qxF "$2" "$1"; }
list_add() { vpkg "$2" || return 1; touch "$1"; list_has "$1" "$2" || echo "$2" >> "$1"; }
list_del() { [ -f "$1" ] || return 0; grep -vxF "$2" "$1" > "$1.tmp"; mv -f "$1.tmp" "$1"; }

# per game: target (g|90|120|144|max) and screen (g = follow the cards | 0 = never touch the refresh rate)
pg_field() { awk -v p="$1" -v i="$2" '$1==p{v=$i; exit} END{print (v=="" ? "g" : v)}' "$PG" 2>/dev/null; }
pg_set() {
  vpkg "$1" || return 1
  case "$2" in g|90|120|144|max) ;; *) return 1;; esac
  case "$3" in g|0) ;; *) return 1;; esac
  touch "$PG"; awk -v p="$1" '$1!=p' "$PG" > "$PG.tmp"
  { [ "$2" = g ] && [ "$3" = g ]; } || echo "$1 $2 $3" >> "$PG.tmp"
  mv -f "$PG.tmp" "$PG"
}
target_for() { local v; v=$(pg_field "$1" 2); [ "$v" = g ] && v=$(get target); case "$v" in 90|120|144|max) ;; *) v=120;; esac; echo "$v"; }
target_num() { # FPS number for the files: "max" = highest refresh rate of this screen
  local t mx; t=$(target_for "$1")
  if [ "$t" = max ]; then mx=$(hz_max); if num "$mx" && [ "$mx" -ge 60 ]; then t=$mx; else t=120; fi; fi
  echo "$t"
}
hz_for() { # refresh rate for this game: max, or the lowest supported rate >= its target
  local t mx; t=$(target_for "$1"); mx=$(hz_max)
  [ "$t" = max ] && { echo "$mx"; return; }
  hz_list | awk -v t="$t" -v m="$mx" '$1>=t{print; f=1; exit} END{if(!f) print m}'
}

# ---------------------------------------------------------------- battery / screen
bat_read() { # 1 = on charger
  local c
  c=$(dumpsys deviceidle get charging 2>/dev/null)
  case "$c" in true) c=1;; false) c=0;;
    *) c=$(dumpsys battery 2>/dev/null | awk -F': *' '/powered: true/{c=1} /^ *status:/{if($2==2||$2==5)c=1} END{print c+0}') ;;
  esac
  echo "$c" > "$CFG/charging"; echo "$c"
}
charging() {
  { [ -f "$CFG/charging" ] && [ -z "$(find "$CFG/charging" -mmin +1 2>/dev/null)" ]; } || bat_read >/dev/null
  [ "$(cat "$CFG/charging" 2>/dev/null)" = 1 ]
}
bat_temp() { # tenths of a degree C (builtin read of the battery node; dumpsys only if it is unreadable)
  local t=""; { read -r t < "$BATT"; } 2>/dev/null
  num "$t" || t=$(dumpsys battery 2>/dev/null | awk -F': *' '/^ *temperature:/{print $2; exit}' | tr -cd '0-9')
  num "$t" && echo "$t"
}
screen_on() {
  local s; s=$(dumpsys deviceidle get screen 2>/dev/null)
  case "$s" in true) return 0;; false) return 1;; esac
  dumpsys power 2>/dev/null | grep -q 'mWakefulness=Awake'
}

# ---------------------------------------------------------------- Game Mode (queued while the game runs)
# Never changed while the game process is alive (Android would restart the game): shared.sh queues it.
# When VOID GPU Engine is installed it owns Game Mode: Echidna asks for nothing.
gm_want() { # pkg -> "cmd game" lines
  local p=$1 w="" m=""
  on enabled || return 0
  void_installed && return 0
  if on gm_perf && cok gamemode; then m=2; fi
  if on gm_nofps && cok gameset; then
    if [ -n "$m" ]; then w="set --mode 2 --fps 0 --downscale disable $p<or>set --mode 2 --fps disable --downscale disable $p"
    else w="set --fps 0 --downscale disable $p<or>set --fps disable --downscale disable $p"; fi
  fi
  [ -n "$m" ] && w="${w:+$w|}mode performance $p"
  echo "$w"
}
gm_sync() {
  local p w now=""
  for p in $(games_list); do
    vpkg "$p" || continue
    w=$(gm_want "$p")
    if [ -n "$w" ]; then sh_gwant "$p" "$w"; now="$now $p"; fi
  done
  for p in $(cat "$CFG/gwanted" 2>/dev/null); do inlist "$p" "$now" || sh_gwant "$p" ""; done
  echo "$now" | tr ' ' '\n' | grep -v '^$' > "$CFG/gwanted"
}

# ---------------------------------------------------------------- OEM limiters (opt-in, package disable)
oem_one() { # setting compat pkg
  local t="o:$3"
  if on enabled && on "$1" && cok "$2"; then
    bhas "$BK" "$t" && return 0
    [ "$(_read "$t")" = disabled ] && return 0           # already off by you: nothing to undo
    bset "$BK" "$t" disabled
    if [ "$(_read "$t")" != disabled ]; then             # the phone refused: lock the card
      rm -f "$BK/$(_fn "$t")"; touch "$CFG/refused_$2"; put "$1" 0
      sedi "s/^$2=.*/$2=0/" "$CFG/compat.conf"; echo "$2=refused" >> "$CFG/why.conf"; log "$3: disable refused by the system"
    else log "$3 disabled"; fi
  else brestore "$BK" "$t"; fi
}

# ================================================================ game files: universal FPS unlock
# Families (one card each): uu = INI/CFG/TXT/properties of any engine, ue_engine / ue_vsync / ue_gus =
# Unreal Saved/Config, gvas_fps = Unreal .sav properties, pubg_fps = PUBG FPSLevel, mc_fps = Minecraft,
# json_fps, xml_fps. All need universal_unlock (the master switch, opt-in) and only touch the games in
# the active list. A value is only raised (never lowered); vsync-type keys are only switched off.
# Manifest files/<pkg>/<id>.m:  "#path<TAB>file", "#orig<TAB>size<TAB>md5", then one record per key
#   fam<TAB>key<TAB>occurrence<TAB>original<TAB>echidna<TAB>type<TAB>name
# Turning off gives back ONLY those keys, and only while they still hold Echidna's value.
# normalized keys (lowercase; "_" "." "-" and spaces removed) -> class
#  n raise a frame-rate value (20..target)   z Minecraft-style, 0 = unlimited   r refresh rate (only 30..144)
#  h "high FPS" switch -> on   v VSync -> off   b bSmoothFrameRate -> False   m fps mode/level (30/45/60/90 only)
K_UU='fps:n maxfps:n fpslimit:n fpscap:n framerate:n framelimit:n frameratelimit:n targetframerate:n targetfps:n maxframerate:n frameratecap:n tmaxfps:n maxfpslimit:n fpsmax:n limitfps:n fpstarget:n gamefps:n preferredframerate:n gfxmaxframerate:z refreshrate:r highfps:h highframerate:h enablehighfps:h hfr:h is90fps:h is120fps:h enable90fps:h enable120fps:h highfpsmode:h highfpsenabled:h highframerateenabled:h ishighfps:h usehighfps:h enablehfr:h hfrenabled:h vsync:v usevsync:v busevsync:v gfxvsync:v rvsync:v vsyncenabled:v enablevsync:v verticalsync:v vsynccount:v bsmoothframerate:b fpsmode:m fpslevel:m frameratemode:m'
K_UEE='frameratelimit:n tmaxfps:n bsmoothframerate:b'
K_UEV='rvsync:v busevsync:v vsync:v'
K_GUS='frameratelimit:n busevsync:v'
K_MC='gfxmaxframerate:z gfxvsync:v'
GV_NAMES='maxfps frameratelimit targetfps targetframerate maxframerate fpslimit framerate'
# folders never read (caches, bundles, logs, shader caches): pruned for speed, not for safety
FX_SKIPRE='/(cache|Cache|code_cache|\.cache|Paks|paks|Logs|logs|Crashes|il2cpp|AssetBundles|UnityCache|ShaderCache|webview|WebView|Movies|Screenshots)/'
FX_KW='fps|frame|vsync|hfr|refresh'
FXW=$CFG/fx.w
# text / json / xml patcher. -v mode=apply|restore fmt=txt|json|xml K="key:class ..." T=target fam R=manifest O=records out
FX_AWK='
function norm(k,   l) { l = tolower(k); gsub(/[_. -]/, "", l); return l }
function isnum(v) { return v ~ /^-?[0-9]+(\.[0-9]+)?$/ }
function fmtnum(v, t,   d, s, j) { if (index(v, ".") == 0) return t ""; d = v; sub(/^[^.]*\./, "", d); s = t "."; for (j = 0; j < length(d); j++) s = s "0"; return s }
function offv(v) { if (v == "1") return "0"; if (v == "true") return "false"; if (v == "True") return "False"; if (v == "TRUE") return "FALSE"; if (v == "on") return "off"; if (v == "On") return "Off"; if (v == "ON") return "OFF"; return "" }
function onv(v) { if (v == "0") return "1"; if (v == "false") return "true"; if (v == "False") return "True"; if (v == "FALSE") return "TRUE"; if (v == "off") return "on"; if (v == "Off") return "On"; if (v == "OFF") return "ON"; return "" }
function fr(n) { return (n == 30 || n == 45 || n == 60 || n == 90) }
function modev(v,   n, pre, post) {
  if (isnum(v)) { if (index(v, ".") == 0 && fr(v + 0) && v + 0 < T + 0) return T ""; return "" }
  if (!match(v, /[0-9]+/)) return ""
  n = substr(v, RSTART, RLENGTH); pre = substr(v, 1, RSTART - 1); post = substr(v, RSTART + RLENGTH)
  if (tolower(pre) ~ /^(fps[_-]?)?$/ && tolower(post) ~ /^([_-]?fps)?$/ && (pre post) != "" && fr(n + 0) && n + 0 < T + 0) return pre T post
  return ""
}
function want(c, v) {
  if (c == "n") { if (isnum(v) && v + 0 >= 20 && v + 0 < T + 0) return fmtnum(v, T); return "" }
  if (c == "r") { if (isnum(v) && v + 0 >= 30 && v + 0 <= 144 && v + 0 < T + 0) return fmtnum(v, T); return "" }
  if (c == "z") { if (isnum(v) && v + 0 > 0 && v + 0 < T + 0) return "0"; return "" }
  if (c == "m") return modev(v)
  if (c == "h") return onv(v)
  if (c == "v" && v == "2") return "0"
  return offv(v)
}
function handle(k, v,   lk, id, mine, base, nv) {
  lk = norm(k); if (!(lk in cls)) return v
  occ[lk]++; id = lk SUBSEP occ[lk]; rk[id] = lk; rc[id] = occ[lk]; rd[id] = k
  mine = (id in has) && (v "") == (rn[id] "")
  if (mode == "restore") { if (mine) { chg++; return ro[id] } return v }
  base = mine ? ro[id] : v
  nv = want(cls[lk], base)
  if (nv == "") { if (mine) { chg++; return ro[id] } return v }
  keep[id] = 1; ko[id] = base; kn[id] = nv
  if ((nv "") != (v "")) chg++
  return nv
}
function do_txt(line,   s, i, j, kt, rest, lead, v, post, q, nv) {
  s = line; sub(/^[ \t]+/, "", s)
  if (s == "" || s ~ /^[;#\[]/ || s ~ /^\/\//) return line
  i = index(line, "="); j = index(line, ":")
  if (i == 0 || (j > 0 && j < i)) i = j
  if (i == 0) return line
  kt = substr(line, 1, i - 1); gsub(/^[ \t]+/, "", kt); gsub(/[ \t]+$/, "", kt)
  if (kt !~ /^[A-Za-z0-9_.][A-Za-z0-9_. -]*$/) return line
  rest = substr(line, i + 1)
  match(rest, /^[ \t]*/); lead = substr(rest, 1, RLENGTH); rest = substr(rest, RLENGTH + 1)
  q = ""; if (substr(rest, 1, 1) == "\"") { q = "\""; rest = substr(rest, 2) }
  match(rest, /^[^ \t\r;#",]*/); v = substr(rest, 1, RLENGTH); post = substr(rest, RLENGTH + 1)
  if (q != "" && substr(post, 1, 1) != "\"") return line
  nv = handle(kt, v)
  if ((nv "") == (v "")) return line
  return substr(line, 1, i) lead q nv post
}
function do_json(line,   out, s, m, k, p, vp, lead, v, nv, q) {
  out = ""; s = line
  while (match(s, /"[A-Za-z0-9_. -]+"[ \t]*:[ \t]*(-?[0-9]+(\.[0-9]+)?|true|false|"-?[0-9]+(\.[0-9]+)?"|"(true|false|True|False)")/)) {
    m = substr(s, RSTART, RLENGTH); out = out substr(s, 1, RSTART - 1); s = substr(s, RSTART + RLENGTH)
    if (substr(m, length(m), 1) != "\"" && s ~ /^[A-Za-z0-9_.]/) { out = out m; continue }
    k = substr(m, 2); k = substr(k, 1, index(k, "\"") - 1)
    p = index(substr(m, 2), "\"") + 1; p = p + index(substr(m, p + 1), ":")
    vp = substr(m, p + 1); match(vp, /^[ \t]*/); lead = substr(vp, 1, RLENGTH); v = substr(vp, RLENGTH + 1)
    q = ""; if (substr(v, 1, 1) == "\"") { q = "\""; v = substr(v, 2, length(v) - 2) }
    nv = handle(k, v); out = out substr(m, 1, p) lead q nv q
  }
  return out s
}
function do_xml(line,   out, s, m, k, p, a, v, nv, t2) {
  out = ""; s = line
  while (match(s, /(name|key)="[A-Za-z0-9_. -]+"[ \t]+value="[^"]*"/)) {
    m = substr(s, RSTART, RLENGTH); out = out substr(s, 1, RSTART - 1); s = substr(s, RSTART + RLENGTH)
    k = substr(m, index(m, "\"") + 1); k = substr(k, 1, index(k, "\"") - 1)
    p = index(m, "value=\""); v = substr(m, p + 7); v = substr(v, 1, length(v) - 1)
    nv = handle(k, v); out = out substr(m, 1, p + 6) nv "\""
  }
  s = out s; out = ""
  while (match(s, /name="[A-Za-z0-9_. -]+"[ \t]*>[^<]*</)) {
    m = substr(s, RSTART, RLENGTH); out = out substr(s, 1, RSTART - 1); s = substr(s, RSTART + RLENGTH)
    k = substr(m, 7); k = substr(k, 1, index(k, "\"") - 1)
    p = index(m, ">"); v = substr(m, p + 1, length(m) - p - 1)
    nv = handle(k, v); out = out substr(m, 1, p) nv "<"
  }
  s = out s; out = ""
  while (match(s, /<[A-Za-z0-9_.]+>[^<]*<\/[A-Za-z0-9_.]+>/)) {
    m = substr(s, RSTART, RLENGTH); out = out substr(s, 1, RSTART - 1); s = substr(s, RSTART + RLENGTH)
    k = substr(m, 2, index(m, ">") - 2); p = index(m, ">"); a = index(m, "</")
    t2 = substr(m, a + 2, length(m) - a - 2)
    if (t2 != k) { out = out m; continue }
    v = substr(m, p + 1, a - p - 1); nv = handle(k, v); out = out substr(m, 1, p) nv substr(m, a)
  }
  return out s
}
BEGIN {
  n = split(K, kk, " "); for (i = 1; i <= n; i++) { p = index(kk[i], ":"); cls[substr(kk[i], 1, p - 1)] = substr(kk[i], p + 1) }
  while ((getline l < R) > 0) { split(l, a, "\t"); if (a[1] != fam) continue; id = norm(a[2]) SUBSEP a[3]; ro[id] = a[4]; rn[id] = a[5]; has[id] = 1 }
  close(R); chg = 0
}
{ if (fmt == "json") print do_json($0); else if (fmt == "xml") print do_xml($0); else print do_txt($0) }
END {
  printf "" > O
  for (id in keep) printf "%s\t%s\t%s\t%s\t%s\ttxt\t%s\n", fam, rk[id], rc[id], ko[id], kn[id], rd[id] >> O
  printf "#changed %d\n", chg >> O
}'
# JSON shape check: quotes closed, braces/brackets balanced and matched (no full parser on the phone)
JSON_OK='BEGIN { d = 0; ins = 0; esc = 0; bad = 0; seen = 0; st = "" }
{ n = length($0)
  for (i = 1; i <= n; i++) { c = substr($0, i, 1)
    if (ins) { if (esc) esc = 0; else if (c == "\\") esc = 1; else if (c == "\"") ins = 0; continue }
    if (c == "\"") ins = 1
    else if (c == "{" || c == "[") { st = st c; d++; seen = 1 }
    else if (c == "}" || c == "]") { if (d == 0) { bad = 1; exit } o = substr(st, d, 1)
      if ((c == "}" && o != "{") || (c == "]" && o != "[")) { bad = 1; exit }
      st = substr(st, 1, d - 1); d-- }
  }
  if (ins) { bad = 1; exit } }
END { exit (bad || d != 0 || !seen) ? 1 : 0 }'
json_ok() { awk "$JSON_OK" "$1" 2>/dev/null; }
# GVAS (Unreal .sav) property finder over "od -tx1": FString name (len, chars, 0) + FString
# "IntProperty"/"FloatProperty" + int64 size 4 + guid flag 0 + 4 value bytes. Prints: offset name type hex
GV_SCAN='function hv(h) { return index("0123456789abcdef", substr(h, 1, 1)) * 16 + index("0123456789abcdef", substr(h, 2, 1)) - 17 }
BEGIN { n = split(W, w, " "); for (i = 1; i <= n; i++) ok[w[i]] = 1; for (i = 32; i < 127; i++) ch[sprintf("%02x", i)] = sprintf("%c", i)
  ni = split("0c 00 00 00 49 6e 74 50 72 6f 70 65 72 74 79 00", it, " "); nf = split("0e 00 00 00 46 6c 6f 61 74 50 72 6f 70 65 72 74 79 00", ft, " ") }
{ for (i = 1; i <= NF; i++) b[N++] = $i }
END {
  for (i = 0; i + 8 < N; i++) {
    if (b[i + 1] != "00" || b[i + 2] != "00" || b[i + 3] != "00") continue
    L = hv(b[i]); if (L < 4 || L > 40) continue
    if (b[i + 4 + L - 1] != "00") continue
    nm = ""; g = 1; for (j = 0; j < L - 1; j++) { c = b[i + 4 + j]; if (!(c in ch)) { g = 0; break } nm = nm ch[c] }
    if (!g || !(tolower(nm) in ok)) continue
    p = i + 4 + L; ty = ""
    m = 1; for (j = 1; j <= ni; j++) if (b[p + j - 1] != it[j]) { m = 0; break }
    if (m) { ty = "int"; q = p + ni } else { m = 1; for (j = 1; j <= nf; j++) if (b[p + j - 1] != ft[j]) { m = 0; break }; if (m) { ty = "float"; q = p + nf } }
    if (ty == "" || b[q] != "04") continue
    for (j = 1; j < 8; j++) if (b[q + j] != "00") { ty = ""; break }
    if (ty == "" || b[q + 8] != "00") continue
    v = q + 9; if (v + 3 >= N) continue
    print v, nm, ty, b[v] b[v + 1] b[v + 2] b[v + 3]
    i = v + 3
  }
}'
# decide what to write for each GVAS hit (-v mode fam T R O). Prints "offset octal-bytes"
GV_DECIDE='function hv(h) { return index("0123456789abcdef", substr(h, 1, 1)) * 16 + index("0123456789abcdef", substr(h, 2, 1)) - 17 }
function ival(x) { return hv(substr(x, 1, 2)) + hv(substr(x, 3, 2)) * 256 + hv(substr(x, 5, 2)) * 65536 + hv(substr(x, 7, 2)) * 16777216 }
function p2(n,   r) { r = 1; if (n >= 0) { while (n-- > 0) r *= 2 } else { while (n++ < 0) r /= 2 } return r }
function fval(x,   b0, b1, b2, b3, e, mt) { b0 = hv(substr(x, 1, 2)); b1 = hv(substr(x, 3, 2)); b2 = hv(substr(x, 5, 2)); b3 = hv(substr(x, 7, 2))
  if (b3 >= 128) return -1; e = (b3 % 128) * 2 + int(b2 / 128); mt = (b2 % 128) * 65536 + b1 * 256 + b0
  if (e == 0) return 0; if (e == 255) return -1; return (1 + mt / 8388608) * p2(e - 127) }
function ienc(v) { return sprintf("%02x%02x%02x%02x", v % 256, int(v / 256) % 256, int(v / 65536) % 256, int(v / 16777216) % 256) }
function fenc(v,   e, p, mt, ex) { e = 0; p = 1; while (p * 2 <= v) { p *= 2; e++ }; mt = (v / p - 1) * 8388608; ex = e + 127
  return sprintf("%02x%02x%02x%02x", mt % 256, int(mt / 256) % 256, (ex % 2) * 128 + int(mt / 65536), int(ex / 2)) }
function want(ty, x,   v) {
  if (ty == "int") { if (substr(x, 7, 2) >= "80") return ""; v = ival(x) } else v = fval(x)
  if (fam == "pubg_fps") { if (ty != "int" || v < 0 || v > 15 || v >= T + 0) return ""; return ienc(T) }
  if (v >= 20 && v < T + 0) return (ty == "int") ? ienc(T) : fenc(T); return "" }
function oct(h,   s, i) { s = ""; for (i = 1; i <= 7; i += 2) s = s sprintf("\\%03o", hv(substr(h, i, 2))); return s }
BEGIN { while ((getline l < R) > 0) { split(l, a, "\t"); if (a[1] != fam) continue; id = a[2] SUBSEP a[3]; ro[id] = a[4]; rn[id] = a[5]; has[id] = 1 }
  close(R); out = "" }
{ off = $1; nm = $2; ln = tolower(nm); ty = $3; x = $4; o[ln]++; id = ln SUBSEP o[ln]; mine = (id in has) && x == rn[id]
  if (mode == "restore") { if (mine) print off, oct(ro[id]); next }
  base = mine ? ro[id] : x; nw = want(ty, base)
  if (nw == "") { if (mine) print off, oct(ro[id]); next }
  if (nw != x) print off, oct(nw)
  out = out fam "\t" ln "\t" o[ln] "\t" base "\t" nw "\t" ty "\t" nm "\n" }
END { printf "%s", out > O }'

fx_id() {
  local h; h=$(printf '%s' "$1" | md5sum 2>/dev/null | cut -c1-12)
  [ -n "$h" ] || h=$(printf '%s' "$1" | cksum 2>/dev/null | tr -c '0-9\n' '_')
  [ -n "$h" ] || h=$(printf '%s\n' "$1" | awk '{ for (i = 1; i <= length($0); i++) h = (h * 31 + index(" abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/._-", substr($0, i, 1))) % 1000000007; printf "x%d", h }')
  echo "$h"
}
fx_merge() { # manifest fam newrecs: the family's records are replaced by the new ones
  { grep -v "^$2$TAB" "$1"; grep -v '^#changed' "$3" 2>/dev/null; } > "$1.t"; mv -f "$1.t" "$1"; rm -f "$3"
}
fx_drop() { grep -v "^$2$TAB" "$1" > "$1.t"; mv -f "$1.t" "$1"; }
fx_held() { grep -q "^$2$TAB" "$1" 2>/dev/null; }
pubg_level() { case "$(target_for "$1")" in 90) echo 6;; *) echo 7;; esac; }   # PUBG: 5 = 60, 6 = 90, 7 = 120
UUSET=""
uu_load() { # games whose files Echidna works on: your active list (all, or the ones you picked)
  local g p; UUSET=" "
  g=$(games_list)
  [ "$(get uu_scope)" = pick ] && g=$(echo "$g" | awk 'NR==FNR{k[$1]=1; next} ($1 in k)' "$UUL" -)
  for p in $g; do vpkg "$p" && UUSET="$UUSET$p "; done
  UUSET_OK=1
}
fwant() { # family pkg -> 0 if this unlock should be on for this game
  on enabled && on universal_unlock && cok sdfiles || return 1
  [ -n "$UUSET_OK" ] || uu_load
  inlist "$2" "$UUSET" || return 1
  case "$1" in
    uu) return 0 ;;
    pubg_fps) on pubg_fps && cok gvas && inlist "$2" "$PUBG_PKGS" ;;
    gvas_fps) on gvas_fps && cok gvas ;;
    mc_fps) on mc_fps && [ "$2" = "$MC_PKG" ] ;;
    *) on "$1" ;;
  esac
}
# shared /sdcard folder names a game may use: its last package word (5+ letters, not generic), the last
# two words joined, and its app name (from the WebUI); only top-level folders that already exist
fx_names() {
  local p=$1 out lab
  out=$(echo "$p" | tr 'A-Z' 'a-z' | awk -F. '{ g = " com net org android game games mobile app apps client global gp google main free lite pro hd online international en us gl release play studio studios inc ltd co io mobi tencent netease garena "
    l = $NF; v = (NF > 1) ? $(NF - 1) : ""
    if (length(l) >= 5 && index(g, " " l " ") == 0) printf "%s ", l
    if (v != "" && index(g, " " v l " ") == 0) printf "%s%s ", v, l }')
  lab=$(awk -F"$TAB" -v p="$p" '$1==p{print $2; exit}' "$CFG/labels" 2>/dev/null | tr 'A-Z' 'a-z' | tr -cd 'a-z0-9')
  [ ${#lab} -ge 5 ] && out="$out $lab"
  echo " $out "
}
FX_RESERVED=' android dcim download downloads pictures music movies documents alarms notifications ringtones podcasts audiobooks recordings '
fx_roots() { # pkg -> "depth<TAB>folder<TAB>short label" of every folder Echidna may read for this game
  local p=$1 gd base root d l k
  gd=$(game_dir "$p") && printf '8\t%s\tAndroid/data/%s\n' "$gd" "$p"
  if [ -n "$gd" ]; then base=${gd%/*}; else base=$(sd_base); fi
  root=""; case "$base" in */Android/data) root=${base%/Android/data};; esac
  [ -n "$ECH_SDROOT" ] && root=$ECH_SDROOT
  [ -n "$root" ] && [ -d "$root" ] || return 0
  [ -d "$root/Android/obb/$p" ] && printf '4\t%s\tAndroid/obb/%s\n' "$root/Android/obb/$p" "$p"
  k=$(fx_names "$p")
  ls "$root" 2>/dev/null | while IFS= read -r d; do
    l=$(printf '%s' "$d" | tr 'A-Z' 'a-z' | tr -cd 'a-z0-9')
    [ -n "$l" ] && inlist "$l" "$k" && ! inlist "$l" "$FX_RESERVED" && [ -d "$root/$d" ] && printf '4\t%s\t%s\n' "$root/$d" "$d"
  done
  return 0
}
# what a file really is: by its first bytes, never by its extension
fx_sniff() { # path -> sav (Unreal GVAS) | json | xml | txt | nothing (= skip)
  local f=$1 m n1 n2 x c
  m=$(head -c 8 "$f" 2>/dev/null)
  case "$m" in GVAS*) echo sav; return 0;; PK*|OggS*|RIFF*|UnityFS*|?PNG*|GIF8*|ID3*|fLaC*) return 0;; esac
  n1=$(head -c 4096 "$f" 2>/dev/null | wc -c | tr -d ' '); n2=$(head -c 4096 "$f" 2>/dev/null | tr -d '\000' | wc -c | tr -d ' ')
  num "$n1" && [ "$n1" -gt 0 ] && [ "$n1" = "$n2" ] || return 0                 # NUL in the first 4 KB = binary
  if have od; then x=$(head -c 3 "$f" | od -An -tx1 2>/dev/null | tr -d ' \n'); case "$x" in 1f8b*|ffd8ff*) return 0;; esac; fi
  c=$(head -c 512 "$f" | tr -d ' \t\r\n\357\273\277' | head -c 2)
  case "$c" in
    '{'*) echo json ;;
    '['*) case "${c#?}" in '{'*|'['*|'"'*|[0-9]*|']'*|-*) echo json;; *) echo txt;; esac ;;   # "[Section]" = INI
    '<'*) echo xml ;;
    *) echo txt ;;
  esac
}
fx_class() { # path sniffed -> class for fx_file (ue / mc by path, else the content type)
  local l
  l=$(printf '%s' "$1" | tr 'A-Z' 'a-z')
  case "$2" in
    txt) case "$l" in */saved/config/*.ini) echo ue;; */minecraftpe/options.txt) echo mc;; *) echo txt;; esac ;;
    *) echo "$2" ;;
  esac
}
fx_find() { # dir depth -> regular files <= 4 MB (cache/bundle/log folders and .obb packages skipped)
  find "$1" -maxdepth "$2" -type f -size -8193 2>/dev/null | grep -vE "$FX_SKIPRE" | grep -viE '\.obb$'
}
fx_grep() { # list file -> the files in it that contain an FPS word (one grep per batch where possible)
  local f
  if have xargs; then
    grep -v '[[:space:]"'"'"'\\]' "$1" | { if have timeout; then timeout "$FX_TBUDGET" xargs grep -l -i -E "$FX_KW"; else xargs grep -l -i -E "$FX_KW"; fi; } 2>/dev/null
    grep '[[:space:]"'"'"'\\]' "$1" | while IFS= read -r f; do grep -q -i -E "$FX_KW" "$f" 2>/dev/null && printf '%s\n' "$f"; done
  else
    while IFS= read -r f; do grep -q -i -E "$FX_KW" "$f" 2>/dev/null && printf '%s\n' "$f"; done < "$1"
  fi
  return 0
}
FX_MAXF=${ECH_MAXF:-3000}; FX_TBUDGET=${ECH_TBUDGET:-45}
fx_cands() { # pkg -> "class<TAB>path" (sets DIRS, SCN files looked at, HIT files with FPS words, GD)
  local p=$1 dep dir lab f c d
  DIRS=""; SCN=0; HIT=0; GD=""
  fwant uu "$p" || return 0
  GD=$(game_dir "$p")
  fx_roots "$p" > "$CFG/fx.roots"
  : > "$CFG/fx.all"
  while IFS="$TAB" read -r dep dir lab; do
    [ -d "$dir" ] || continue
    DIRS="${DIRS:+$DIRS, }$lab"
    fx_find "$dir" "$dep" >> "$CFG/fx.all"
  done < "$CFG/fx.roots"
  head -n "$FX_MAXF" "$CFG/fx.all" > "$CFG/fx.l"
  SCN=$(wc -l < "$CFG/fx.l" | tr -d ' ')
  fx_grep "$CFG/fx.l" | awk '!s[$0]++' > "$CFG/fx.hit"
  HIT=$(wc -l < "$CFG/fx.hit" | tr -d ' ')
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    c=$(fx_sniff "$f"); [ -n "$c" ] || continue
    printf '%s\t%s\n' "$(fx_class "$f" "$c")" "$f"
  done < "$CFG/fx.hit"
  # Unreal: Saved/Config/Android/Engine.ini always (the Echidna block adds the FPS keys it lacks; created if missing)
  [ -n "$GD" ] && find "$GD" -maxdepth 8 -type d -name Config 2>/dev/null | grep '/Saved/Config$' | while IFS= read -r d; do
    [ -d "$d/Android" ] && printf 'ue\t%s\n' "$d/Android/Engine.ini"
  done
  rm -f "$CFG/fx.roots" "$CFG/fx.all" "$CFG/fx.l" "$CFG/fx.hit"
  return 0
}
held_cands() { # pkg -> "class<TAB>path" of every file Echidna still holds keys in (to give back or keep)
  local f c
  cat "$FX/$1"/*.m 2>/dev/null | sed -n "s/^#path$TAB//p" | while IFS= read -r f; do
    if [ -f "$f" ]; then c=$(fx_sniff "$f"); [ -n "$c" ] || c=txt; printf '%s\t%s\n' "$(fx_class "$f" "$c")" "$f"
    else case "$(printf '%s' "$f" | tr 'A-Z' 'a-z')" in */saved/config/android/engine.ini) printf 'ue\t%s\n' "$f";; *) printf 'gone\t%s\n' "$f";; esac; fi
  done
}
fx_text() { # mode fam fmt keys manifest pkg  (edits the work copy $FXW)
  local mode=$1 fam=$2 fmt=$3 K=$4 m=$5 T n
  [ -s "$FXW" ] || return 0
  [ "$mode" = restore ] && ! fx_held "$m" "$fam" && return 0
  if [ "$mode" = apply ] && ! grep -qiE "$FX_KW" "$FXW"; then fx_drop "$m" "$fam"; return 0; fi
  if [ "$fmt" = json ]; then
    json_ok "$FXW" || { [ "$mode" = apply ] && log "json not valid, left untouched: ${FXF##*/}"; return 0; }
  fi
  T=$(target_num "$6")
  awk -v mode="$mode" -v fmt="$fmt" -v K="$K" -v T="$T" -v fam="$fam" -v R="$m" -v O="$CFG/fx.rec" "$FX_AWK" "$FXW" > "$CFG/fx.out" || { rm -f "$CFG/fx.out" "$CFG/fx.rec"; return 1; }
  ends_nl "$FXW" || cut_last "$CFG/fx.out"
  n=$(sed -n 's/^#changed //p' "$CFG/fx.rec"); num "$n" || n=0
  if [ "$n" -gt 0 ]; then
    if [ "$fmt" = json ] && ! json_ok "$CFG/fx.out"; then log "json check failed after edit, reverted: ${FXF##*/}"; rm -f "$CFG/fx.out" "$CFG/fx.rec"; return 1; fi
    cat "$CFG/fx.out" > "$FXW"
  fi
  rm -f "$CFG/fx.out"
  fx_merge "$m" "$fam" "$CFG/fx.rec"
}
fx_gvas() { # mode fam manifest pkg  (edits $FXW in place, 4 bytes per property)
  local mode=$1 fam=$2 m=$3 names T off o
  [ -s "$FXW" ] || return 0
  [ "$mode" = restore ] && ! fx_held "$m" "$fam" && return 0
  [ "$(head -c4 "$FXW")" = GVAS ] || return 0
  [ "$(fsize "$FXW")" -le 1048576 ] || return 0
  if [ "$fam" = pubg_fps ]; then names=fpslevel; T=$(pubg_level "$4"); else names=$GV_NAMES; T=$(target_num "$4"); fi
  if [ "$mode" = apply ] && ! grep -qiE "$(echo $names | tr ' ' '|')" "$FXW"; then fx_drop "$m" "$fam"; return 0; fi
  od -An -tx1 -v "$FXW" | awk -v W="$names" "$GV_SCAN" > "$CFG/gv.hits"
  awk -v mode="$mode" -v fam="$fam" -v T="$T" -v R="$m" -v O="$CFG/fx.rec" "$GV_DECIDE" "$CFG/gv.hits" > "$CFG/gv.w"
  while read -r off o; do printf "$o" | dd of="$FXW" bs=1 seek="$off" count=4 conv=notrunc 2>/dev/null; done < "$CFG/gv.w"
  rm -f "$CFG/gv.hits" "$CFG/gv.w"
  fx_merge "$m" "$fam" "$CFG/fx.rec"
}
UE_EX=1
ue_unblock() { # manifest: takes our Engine.ini block out of the work copy (remembering how it was)
  local r ex nl
  r=$(grep -m1 "^ue_engine$TAB@block$TAB" "$1")
  [ -n "$r" ] || return 0
  ex=$(echo "$r" | cut -f4); nl=$(echo "$r" | cut -f5)
  ue_strip "$FXW" > "$FXW.s"; [ "$nl" = 0 ] && cut_last "$FXW.s"; cat "$FXW.s" > "$FXW"; rm -f "$FXW.s"
  UE_EX=$ex; grep -v "^ue_engine$TAB@block$TAB" "$1" > "$1.t"; mv -f "$1.t" "$1"
}
ue_block() { # manifest pkg: add the marked block with the FPS keys this Engine.ini does not have yet
  local m=$1 T b="" s1="" s2="" nl=1
  T=$(target_num "$2")
  grep -qiE '^[[:blank:]]*bSmoothFrameRate[[:blank:]]*=' "$FXW" || s1="${s1}bSmoothFrameRate=False
"
  grep -qiE '^[[:blank:]]*FrameRateLimit[[:blank:]]*=' "$FXW" || s1="${s1}FrameRateLimit=$T.000000
"
  grep -qiE '^[[:blank:]]*t\.MaxFPS[[:blank:]]*=' "$FXW" || s2="${s2}t.MaxFPS=$T
"
  on ue_vsync && ! grep -qiE '^[[:blank:]]*r\.VSync[[:blank:]]*=' "$FXW" && s2="${s2}r.VSync=0
"
  [ -n "$s1$s2" ] || return 0
  [ -n "$s1" ] && b="[/Script/Engine.Engine]
$s1"
  [ -n "$s2" ] && b="$b[SystemSettings]
$s2"
  ends_nl "$FXW" || { nl=0; echo >> "$FXW"; }
  printf '%s\n%s%s\n' "$UE_B" "$b" "$UE_E" >> "$FXW"
  printf 'ue_engine\t@block\t0\t%s\t%s\tblk\tEngine.ini\n' "$UE_EX" "$nl" >> "$m"
}
fam_fmt() { case "$1" in json_fps) echo json;; xml_fps) echo xml;; pubg_fps|gvas_fps) echo gvas;; *) echo txt;; esac; }
fam_keys() { case "$1" in ue_engine) echo "$K_UEE";; ue_vsync) echo "$K_UEV";; ue_gus) echo "$K_GUS";; mc_fps) echo "$K_MC";; *) echo "$K_UU";; esac; }
fx_file() { # pkg class path: apply / give back every family of this file (game is closed)
  local p=$1 c=$2 f=$3 d id m b fams fam fmt mode any=0 isue=0 held x newm=0
  FXF=$f
  b=$(echo "${f##*/}" | tr 'A-Z' 'a-z')
  case "$c" in
    ue) case "$b" in engine.ini) fams="ue_engine ue_vsync"; isue=1;; gameusersettings.ini) fams=ue_gus;; *) fams=ue_vsync;; esac ;;
    mc) fams=mc_fps ;;
    txt) fams=uu ;;
    json) fams=json_fps ;;
    xml) fams=xml_fps ;;
    sav) fams=gvas_fps; inlist "$p" "$PUBG_PKGS" && [ "$b" = active.sav ] && fams="pubg_fps gvas_fps" ;;
    *) fams="" ;;
  esac
  d="$FX/$p"; id=$(fx_id "$f"); m="$d/$id.m"
  # families Echidna holds in this file but that no longer match its type: only given back
  held=""; [ -f "$m" ] && for x in $(grep -v '^#' "$m" | cut -f1 | awk '!s[$0]++'); do inlist "$x" "$fams" || held="$held $x"; done
  for fam in $fams; do fwant "$fam" "$p" && any=1; done
  [ $any = 0 ] && [ ! -f "$m" ] && return 0
  if [ -f "$f" ]; then cp -f "$f" "$FXW" 2>/dev/null || return 1; UE_EX=1
  else
    [ $isue = 1 ] && [ $any = 1 ] || { rm -f "$m" "$d/$id.orig"; rmdir "$d" 2>/dev/null; return 0; }   # file gone: nothing to give back
    : > "$FXW"; UE_EX=0
  fi
  mkdir -p "$d"; [ -f "$m" ] || { printf '#path\t%s\n' "$f" > "$m"; newm=1; }
  cp -f "$m" "$m.bak"
  [ $isue = 1 ] && ue_unblock "$m"
  for fam in $fams $held; do
    if inlist "$fam" "$held"; then mode=restore; elif fwant "$fam" "$p"; then mode=apply; else mode=restore; fi
    fmt=$(fam_fmt "$fam")
    case "$fmt" in
      gvas) fx_gvas $mode "$fam" "$m" "$p" ;;
      *) fx_text $mode "$fam" "$fmt" "$(fam_keys "$fam")" "$m" "$p" ;;
    esac
  done
  [ $isue = 1 ] && fwant ue_engine "$p" && ue_block "$m" "$p"
  if [ -f "$f" ]; then
    if ! fsame "$FXW" "$f"; then
      [ -f "$d/$id.orig" ] || { cp -f "$f" "$d/$id.orig"; printf '#orig\t%s\t%s\n' "$(fsize "$f")" "$(md5sum < "$f" 2>/dev/null | cut -c1-32)" >> "$m"; }
      if [ $isue = 1 ] && [ "$UE_EX" = 0 ] && [ ! -s "$FXW" ]; then rm -f "$f"
      elif ! { cat "$FXW" > "$f"; } 2>/dev/null || ! fsame "$FXW" "$f"; then
        # this shell can read but not write the file: keep the manifest as it was
        mv -f "$m.bak" "$m"; [ $newm = 1 ] && rm -f "$m" "$d/$id.orig"; rm -f "$FXW"; rmdir "$d" 2>/dev/null
        FX_RO=$((FX_RO+1)); return 1
      fi
      log "files $p: ${f##*/} ($(grep -vc '^#' "$m") keys held)"
    fi
  elif [ -s "$FXW" ]; then
    if { cat "$FXW" > "$f"; } 2>/dev/null; then log "files $p: ${f##*/} created (Echidna block)"
    else mv -f "$m.bak" "$m"; [ $newm = 1 ] && rm -f "$m"; FX_RO=$((FX_RO+1)); fi
  fi
  rm -f "$m.bak"
  [ -f "$m" ] && { grep -qv '^#' "$m" || rm -f "$m" "$d/$id.orig"; }
  rmdir "$d" 2>/dev/null
  rm -f "$FXW"
  return 0
}
# per game result of the last pass (the WebUI sheet shows it): st dirs n h e k t
res_put() { # pkg status
  local p=$1 e=0 k=0
  e=$(ls "$FX/$p"/*.m 2>/dev/null | wc -l | tr -d ' ')
  [ "$e" -gt 0 ] 2>/dev/null && k=$(cat "$FX/$p"/*.m 2>/dev/null | grep -vc '^#')
  printf 'st\t%s\ndirs\t%s\nn\t%s\nh\t%s\ne\t%s\nk\t%s\nt\t%s\n' "$2" "$DIRS" "${SCN:-0}" "${HIT:-0}" "$e" "${k:-0}" "$(date +%s)" > "$RES/$p.t" && mv -f "$RES/$p.t" "$RES/$p"
}
file_sync() { # pkg [force]: apply or give back every file unlock of this game (never while it runs)
  local p=$1 c f st dl ro=0 t0
  vpkg "$p" || return 1
  [ -n "$UUSET_OK" ] || uu_load
  DIRS=""; SCN=0; HIT=0; GD=""; FX_RO=0
  if [ "$2" != force ] && g_running "$p"; then touch "$CFG/fq/$p"; res_put "$p" running; return 0; fi
  t0=$(date +%s); dl=$((t0 + FX_TBUDGET + 15))
  fx_cands "$p" > "$CFG/fx.c.$p"; held_cands "$p" >> "$CFG/fx.c.$p"     # (not in a pipe: fx_cands sets DIRS/SCN/HIT/GD)
  awk -F"$TAB" '!s[$2]++' "$CFG/fx.c.$p" > "$CFG/fx.list.$p"; rm -f "$CFG/fx.c.$p"
  if [ -n "$GD" ] && fwant uu "$p"; then { : > "$GD/.echidna_w"; } 2>/dev/null && rm -f "$GD/.echidna_w" || ro=1; fi
  st=""
  while IFS="$TAB" read -r c f; do
    [ -n "$f" ] || continue
    if [ "$(date +%s)" -ge "$dl" ] && [ "$c" != gone ]; then st=budget; touch "$CFG/fq/$p"; break; fi
    fx_file "$p" "$c" "$f" </dev/null
  done < "$CFG/fx.list.$p"
  rm -f "$CFG/fx.list.$p"; [ "$st" = budget ] || rm -f "$CFG/fq/$p"; rmdir "$FX/$p" 2>/dev/null
  if [ -z "$st" ]; then
    if ! fwant uu "$p"; then st=off
    elif [ -z "$DIRS" ]; then st=nodir
    elif ls "$FX/$p"/*.m >/dev/null 2>&1; then st=ok
    elif [ $ro = 1 ] || [ "$FX_RO" -gt 0 ]; then st=ro
    else st=none; fi
  fi
  res_put "$p" "$st"
  return 0
}
file_pkgs() { # every game that has (or may need) a file unlock
  [ -n "$UUSET_OK" ] || uu_load
  { on enabled && on universal_unlock && echo "$UUSET" | tr ' ' '\n'
    for d in "$FX"/*/; do [ -d "$d" ] && { d=${d%/}; echo "${d##*/}"; }; done
  } | awk 'NF && $1 ~ /^[A-Za-z0-9._]+$/ && !s[$1]++'
}
game_on_screen() { [ -s "$CFG/ingame" ] || sh_any_ingame; }
sd_sync_compat() { # Android/data became readable (or stopped being): card lock follows
  local was now=0
  sd_pick && now=1
  was=$(grep -m1 '^sdfiles=' "$CFG/compat.conf" 2>/dev/null | cut -d= -f2)
  [ "$was" = "$now" ] && return 0
  [ -f "$CFG/compat.conf" ] || return 0
  sedi "s/^sdfiles=.*/sdfiles=$now/" "$CFG/compat.conf"
  if [ $now = 1 ]; then grep -v '^sdfiles=' "$CFG/why.conf" > "$CFG/why.t" 2>/dev/null; mv -f "$CFG/why.t" "$CFG/why.conf"
  else echo "sdfiles=nofiles" >> "$CFG/why.conf"; fi
}
file_sync_all() { # [force]: every selected game that is not running, right now
  local p
  UUSET_OK=""; uu_load
  sd_sync_compat
  # scanning game folders costs I/O: never while a game is on screen (done right after it closes)
  if [ "$1" != force ] && on enabled && on universal_unlock && game_on_screen; then
    for p in $(file_pkgs); do touch "$CFG/fq/$p"; DIRS=""; SCN=0; HIT=0; res_put "$p" ingame; done
    return 0
  fi
  for p in $(file_pkgs); do file_sync "$p" "$1"; done
  # results of games no longer in the list are dropped
  for p in "$RES"/*; do [ -f "$p" ] || continue; p=${p##*/}; case "$p" in *.t) continue;; esac
    inlist "$p" "$UUSET" || [ -d "$FX/$p" ] || rm -f "$RES/$p"; done
  return 0
}
file_flush() { local q; for q in "$CFG/fq/"*; do [ -f "$q" ] || continue; UUSET_OK=""; file_sync "${q##*/}"; done; }
pkg_stamps() { # "pkg stamp" for every game with file unlocks: versionCode (one pm call) + apk path (changes on update)
  local p vc pa
  if cok vcode; then pm list packages --show-versioncode 2>/dev/null | sed -n 's/^package:\([^ ]*\) versionCode:\([0-9]*\).*/\1 \2/p' > "$CFG/vc.all"; fi
  for p in $(file_pkgs); do
    vc=$(awk -v p="$p" '$1==p{print $2; exit}' "$CFG/vc.all" 2>/dev/null)
    [ -n "$vc" ] || vc=$(dumpsys package "$p" 2>/dev/null | grep -m2 -oE '(versionCode|lastUpdateTime)=[^ ]+( [0-9:]+)?' | tr '\n' ' ' | tr -d ' ')
    [ -n "$vc" ] || continue
    pa=$(pm path "$p" 2>/dev/null | head -1 | cksum 2>/dev/null | cut -d' ' -f1)
    echo "$p $vc:$pa"
  done
  rm -f "$CFG/vc.all"
}
file_update_check() { # file_guard: a game update (versionCode / apk path) resets its files -> patch again
  local p s old
  on enabled && on universal_unlock && on file_guard || return 0
  game_on_screen && return 0                       # only while no game is on screen
  touch "$CFG/stamps"; UUSET_OK=""
  pkg_stamps > "$CFG/stamps.new"
  while read -r p s; do
    old=$(awk -v p="$p" '$1==p{print $2; exit}' "$CFG/stamps")
    [ "$old" = "$s" ] && continue
    awk -v p="$p" '$1!=p' "$CFG/stamps" > "$CFG/stamps.t"; echo "$p $s" >> "$CFG/stamps.t"; mv -f "$CFG/stamps.t" "$CFG/stamps"
    [ -n "$old" ] && log "update: $p, game files checked again"
    file_sync "$p"
  done < "$CFG/stamps.new"
  rm -f "$CFG/stamps.new"
}
FRES_AWK='
function hv(h) { return index("0123456789abcdef", substr(h, 1, 1)) * 16 + index("0123456789abcdef", substr(h, 2, 1)) - 17 }
function ival(x) { return hv(substr(x, 1, 2)) + hv(substr(x, 3, 2)) * 256 + hv(substr(x, 5, 2)) * 65536 + hv(substr(x, 7, 2)) * 16777216 }
function p2(n,   r) { r = 1; if (n >= 0) { while (n-- > 0) r *= 2 } else { while (n++ < 0) r /= 2 } return r }
function fval(x,   b0, b1, b2, b3, e, mt) { b0 = hv(substr(x, 1, 2)); b1 = hv(substr(x, 3, 2)); b2 = hv(substr(x, 5, 2)); b3 = hv(substr(x, 7, 2))
  e = (b3 % 128) * 2 + int(b2 / 128); mt = (b2 % 128) * 65536 + b1 * 256 + b0; if (e == 0) return 0; return int((1 + mt / 8388608) * p2(e - 127) + 0.5) }
function esc(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/[\001-\037]/, "", s); return s }
function flush() { if (nk) printf "%s{\"pkg\":\"%s\",\"f\":\"%s\",\"k\":[%s]}", (no++ ? "," : ""), esc(pk), esc(fn), ks; nk = 0; ks = "" }
BEGIN { printf "[" }
FNR == 1 { flush(); pk = FILENAME; sub(/\/[^\/]*$/, "", pk); sub(/.*\//, "", pk); fn = "" }
/^#path\t/ { fn = substr($0, 7); sub(/.*\//, "", fn); next }
/^#/ { next }
{ split($0, a, "\t")
  if (a[6] == "blk") s = "+ [Echidna] Engine.ini"
  else if (a[6] == "int") s = a[7] " " ival(a[4]) " → " ival(a[5])
  else if (a[6] == "float") s = a[7] " " fval(a[4]) " → " fval(a[5])
  else s = a[7] " " a[4] " → " a[5]
  if (nk < 30) ks = ks (nk ? "," : "") "\"" esc(s) "\""; nk++ }
END { flush(); printf "]" }'
fres_json() { # sheet: per game result of the last pass + which files / keys Echidna changed
  local l p
  [ -n "$UUSET_OK" ] || uu_load
  printf '{"sd":"%s","sdpath":"%s","games":[' "$(sd_ok && echo ok || echo none)" "$(sd_base | sed 's/["\\]//g')"
  { echo "$UUSET" | tr ' ' '\n'; for p in "$RES"/*; do [ -f "$p" ] && echo "${p##*/}"; done; } | awk 'NF && $1 ~ /^[A-Za-z0-9._]+$/ && !s[$1]++' | while read -r p; do
    awk -F"$TAB" -v p="$p" -v sel="$(inlist "$p" "$UUSET" && echo 1 || echo 0)" '
      function esc(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); gsub(/[\001-\037]/, "", s); return s }
      { v[$1] = $2 }
      END { printf "{\"pkg\":\"%s\",\"sel\":%d,\"st\":\"%s\",\"dirs\":\"%s\",\"n\":%d,\"h\":%d,\"e\":%d,\"k\":%d,\"t\":%d}\n", p, sel, (v["st"] == "" ? "wait" : esc(v["st"])), esc(v["dirs"]), v["n"] + 0, v["h"] + 0, v["e"] + 0, v["k"] + 0, v["t"] + 0 }' "$RES/$p" 2>/dev/null || printf '{"pkg":"%s","sel":1,"st":"wait","dirs":"","n":0,"h":0,"e":0,"k":0,"t":0}\n' "$p"
  done | awk '{ printf "%s%s", (NR > 1 ? "," : ""), $0 }'
  printf '],"files":'
  l=$(ls "$FX"/*/*.m 2>/dev/null)
  if [ -n "$l" ]; then awk -v T="$TAB" "$FRES_AWK" $l; else printf '[]'; fi
  printf '}\n'
}
fx_count() { ls "$FX"/*/*.m 2>/dev/null | wc -l | tr -d ' '; }

# ---------------------------------------------------------------- global functions (caller holds glock)
GPUDBG='s:global:enable_gpu_debug_layers=0 s:global:gpu_debug_app= s:global:gpu_debug_layers= s:global:gpu_debug_layers_gles= p:debug.vulkan.layers= p:debug.gles.layers='
HWUIDBG='p:debug.hwui.overdraw=false p:debug.hwui.profile=false p:debug.hwui.show_dirty_regions=false p:debug.hwui.show_layers_updates=false'
STRICT='s:system:pointer_location=0 s:system:show_touches=0 p:debug.layout=false'
apply_global() { # [nofiles]
  local en=0 k t v p rest
  on enabled && en=1
  # 12 Android 14+ game default frame rate (60 fps) off - read when a game comes to the top
  if [ $en = 1 ] && on nocap && cok nocap; then bset "$BK" p:debug.graphics.game_default_frame_rate.disabled true
  else brestore "$BK" p:debug.graphics.game_default_frame_rate.disabled; fi
  # 27 HWUI hint manager (ADPF sessions)
  if [ $en = 1 ] && on hint_mgr && cok hint; then bset "$BK" p:debug.hwui.use_hint_manager true; else brestore "$BK" p:debug.hwui.use_hint_manager; fi
  # 34 no forced MSAA
  if [ $en = 1 ] && on nomsaa && cok prop; then bset_dirty "$BK" p:debug.egl.force_msaa false; else brestore "$BK" p:debug.egl.force_msaa; fi
  # 35 GPU debug layers / 36 HWUI debug overlays left on by tools: cleared only if dirty
  for k in $GPUDBG; do t=${k%%=*}; v=${k#*=}
    if [ $en = 1 ] && on gpu_debug_off && cok settings; then bset_dirty "$BK" "$t" "$v"; else brestore "$BK" "$t"; fi; done
  for k in $HWUIDBG; do t=${k%%=*}; v=${k#*=}
    if [ $en = 1 ] && on hwui_debug_off && cok prop; then bset_dirty "$BK" "$t" "$v"; else brestore "$BK" "$t"; fi; done
  # 19-21 OEM limiters
  oem_one oem_joyose joyose com.xiaomi.joyose
  oem_one oem_gos gos com.samsung.android.game.gos
  oem_one oem_cosa cosa com.oplus.cosa
  # 17-18 Game Mode (queued while a game runs)
  gm_sync
  # 1-9 game files (never while that game runs)
  [ "$1" = nofiles ] || file_sync_all
  # a game is on screen: bring the in-game set in line with the switches
  if [ $en = 1 ] && [ -s "$CFG/ingame" ]; then read -r p rest < "$CFG/ingame"; vpkg "$p" && session_apply "$p"; fi
  return 0
}

# ---------------------------------------------------------------- in-game session (all in GBK)
# Everything here runs ONCE when the game opens (or when you change a switch). While the game is on
# screen the loop only reads a marker / the game's oom_score_adj with shell builtins every 5 s.
heavy_ok() { [ ! -f "$CFG/hot" ]; }      # heat safety: fixed performance + thermal hint pause when hot
low_cached() { # never below 16 (fewer cached apps = more cold restarts = more CPU during the match)
  local r; r=$(awk '/MemTotal/{printf "%d", ($2/1048576)+0.5}' /proc/meminfo 2>/dev/null); num "$r" || r=4
  if [ "$r" -le 4 ]; then echo 16; elif [ "$r" -le 8 ]; then echo 24; else echo 32; fi
}
void_keeps() { [ "$(src_now)" = void ] && grep -q '^gwhite=1' "$VCFG/settings.conf" 2>/dev/null; }
in_use() { # pkg: any of its processes visible / playing / in a call / foreground service (adj < 700)?
  local x a
  for x in $(pidof "$1" 2>/dev/null); do a=$(adj_of "$x" "$1"); num "$a" && [ "$a" -lt 700 ] && return 0; done
  return 1
}
session_apply() { # pkg (idempotent; caller holds glock)
  local p=$1 want q v hz="" k t
  # 13-16 refresh rate: only modes of the current resolution, once per session (bset skips repeats)
  if cok hz && [ "$(pg_field "$p" 3)" != 0 ]; then hz=$(hz_for "$p"); fi
  if num "$hz" && on hz_game; then bset "$GBK" s:system:peak_refresh_rate "$hz.0"; else brestore "$GBK" s:system:peak_refresh_rate; fi
  if num "$hz" && on hz_floor && cok hzmin; then bset "$GBK" s:system:min_refresh_rate "$hz.0"; else brestore "$GBK" s:system:min_refresh_rate; fi
  if num "$hz" && on hz_samsung && cok hzsam; then bset_exists "$GBK" s:secure:refresh_rate_mode 2; else brestore "$GBK" s:secure:refresh_rate_mode; fi
  # other makers: only keys that exist on this phone (found by compat), Hz-number keys get the rate,
  # OnePlus/OPPO/Realme oneplus_screen_refresh_rate 1 (= 60 Hz forced) becomes 0 (high)
  for k in $(cat "$CFG/hzkeys" 2>/dev/null) s:system:miui_refresh_rate:hz s:system:user_refresh_rate:hz; do
    t=${k%:*}
    if num "$hz" && on hz_xiaomi && cok hzmi && grep -qx "$k" "$CFG/hzkeys" 2>/dev/null; then
      case "${k##*:}" in
        hz) bset_exists "$GBK" "$t" "$hz" ;;
        op) if bhas "$GBK" "$t" || [ "$(_read "$t")" = 1 ]; then bset "$GBK" "$t" 0; fi ;;
      esac
    else brestore "$GBK" "$t"; fi
  done
  # 22 battery saver off during the game (only if it was on)
  if on nosaver && cok saver; then bhas "$GBK" b:saver || { [ "$(_read b:saver)" = 1 ] && bset "$GBK" b:saver 0; }
  else brestore "$GBK" b:saver; fi
  # 23 automatic battery saver can't switch itself on in the middle of a match
  if on saver_hold && cok settings; then
    bhas "$GBK" s:global:automatic_power_save_mode || { [ "$(_read s:global:automatic_power_save_mode)" = 1 ] && bset "$GBK" s:global:automatic_power_save_mode 0; }
    bhas "$GBK" s:global:low_power_trigger_level || { v=$(_read s:global:low_power_trigger_level); case "$v" in ''|null|0) ;; *) bset "$GBK" s:global:low_power_trigger_level 0;; esac; }
  else brestore "$GBK" s:global:automatic_power_save_mode; brestore "$GBK" s:global:low_power_trigger_level; fi
  # 24 adaptive battery saver off (only if it was on)
  if on adaptive_saver && cok adaptive; then bhas "$GBK" v:adaptive || { [ "$(_read v:adaptive)" = true ] && bset "$GBK" v:adaptive false; }
  else brestore "$GBK" v:adaptive; fi
  # 25 thermal hint / 26 fixed performance (both opt-in since v2.1; released by the heat safety)
  if on thermal_hint && cok thermal && heavy_ok; then
    bhas "$GBK" t:thermal || { [ "$(_read t:thermal)" = none ] && bset "$GBK" t:thermal 0; }
  else brestore "$GBK" t:thermal; fi
  if on fixedperf && cok fixedperf && heavy_ok; then bset "$GBK" f:fixed on; else brestore "$GBK" f:fixed; fi
  # 29 game priority: active standby bucket + battery optimisation whitelist (only if Echidna adds it)
  if on game_priority && cok bucket; then bhas "$GBK" "k:$p" || { v=$(_read "k:$p"); num "$v" && [ "$v" -gt 10 ] && bset "$GBK" "k:$p" 10; }
  else brestore "$GBK" "k:$p"; fi
  if on game_priority && cok idlewl && ! void_keeps; then bhas "$GBK" "e:$p" || { [ "$(_read "e:$p")" = - ] && bset "$GBK" "e:$p" +; }
  else brestore "$GBK" "e:$p"; fi
  # 30 cached apps freezer (runtime setting, Android 12+, only where the kernel supports it)
  brestore "$GBK" d:activity_manager_native_boot:use_freezer       # v2.0 leftover (boot-only flag)
  if on freezer && cok freezer; then bset "$GBK" s:global:cached_apps_freezer enabled; else brestore "$GBK" s:global:cached_apps_freezer; fi
  # 31 fewer cached processes (never below 16; shared claim with VOID GPU Engine)
  if on cached_low && cok cached; then bset "$GBK" d:activity_manager:max_cached_processes "$(low_cached)"; else brestore "$GBK" d:activity_manager:max_cached_processes; fi
  # 38 heavy apps of your list: no background running while playing (never the game, protected apps,
  #    or an app in use right now: music, voice call, foreground service)
  want=""
  if on restrict_list && cok appops && [ -s "$RL" ]; then
    for q in $(cat "$RL"); do
      vpkg "$q" || continue; [ "$q" = "$p" ] && continue; ech_protected "$q" "$p" && continue
      if ! bhas "$GBK" "a:$q:RUN_ANY_IN_BACKGROUND"; then in_use "$q" && continue; fi
      bset "$GBK" "a:$q:RUN_ANY_IN_BACKGROUND" ignore; want="$want
a:$q:RUN_ANY_IN_BACKGROUND"
    done
  fi
  bsync "$GBK" 'a:*' "$want"
  # 37 no window blur / 40 developer overlays (pointer location, touches, layout bounds) off while playing
  if on noblur_game && cok blur; then bset "$GBK" s:global:disable_window_blurs 1; else brestore "$GBK" s:global:disable_window_blurs; fi
  for k in $STRICT; do t=${k%%=*}; v=${k#*=}
    if on strict_off && cok settings; then bset_dirty "$GBK" "$t" "$v"; else brestore "$GBK" "$t"; fi; done
  return 0
}
# never touched by a background cleaner: the game and all its processes, Google Play services / Games /
# Store, keyboard, launcher, SystemUI, AxManager/Shizuku, Bluetooth (shared.sh sh_protected + these)
ech_protected() { # pkg game
  local q=${1%%:*}
  [ "$q" = "$2" ] && return 0
  case "$q" in com.google.android.gms|com.google.android.gms.*|com.google.android.gsf|com.google.android.play.games|\
    com.android.vending|com.android.systemui|com.android.bluetooth|com.android.phone|*axeron*|*shizuku*|*AxManager*) return 0 ;; esac
  sh_protected "$q"
}
game_enter() { # pkg [pid]
  local p="$1" pid="$2"
  [ -n "$pid" ] || pid=$(main_pid "$p")
  glock
  echo "$p $(date +%s) ${pid:-0}" > "$CFG/ingame"
  [ "$(src_now)" = void ] || sh_ingame "$p"     # manual list: tell the other modules a game is on screen
  rm -f "$CFG/hot" "$CFG/s_temp"
  { on fixedperf || on thermal_hint; } && hot_check
  fg_publish "$p"
  log "game on: $p"
  session_apply "$p"
  gunlock
  state
}
game_exit() {
  local p rest
  [ -s "$CFG/ingame" ] || { [ "$(src_now)" = void ] || sh_ingame ""; return 0; }
  read -r p rest < "$CFG/ingame"
  glock
  log "game off: $p"
  # battery saver you switched back on yourself during the match stays on
  bhas "$GBK" b:saver && [ "$(_read b:saver)" = 1 ] && rm -f "$GBK/$(_fn b:saver)"
  brestore_all "$GBK"
  rm -f "$CFG/ingame" "$CFG/hot"
  [ "$(src_now)" = void ] || sh_ingame ""
  gunlock
  if vpkg "$p" && on enabled; then
    on compile_speed && cok compile && { touch "$CFG/cq"; grep -qx "$p" "$CFG/cq" || echo "$p" >> "$CFG/cq"; }
    on universal_unlock && on file_guard && touch "$CFG/fq/$p"   # re-applied as soon as the process is really gone
  fi
  state
}
# ---------------------------------------------------------------- once per match, 60 s after load, spread out
# 39 stop list, 33 trim memory, 32 close cached apps. Only third-party apps, never protected ones, never
# an app in use (adj < 700: on screen, music, call, foreground service). am kill only ends background
# processes (no "am kill-all": that also hit Play services and made everything restart during the match).
bg_jobs() { # pkg session-start
  local p=$1 st=$2 q a n=0 cur rest x k ls
  mkdir "$CFG/bg.lk" 2>/dev/null || return 0
  live() { cur=""; ls=""; { read -r cur ls rest < "$CFG/ingame"; } 2>/dev/null; [ "$cur" = "$p" ] && [ "$ls" = "$st" ]; }
  live || { rmdir "$CFG/bg.lk"; return 0; }
  fg_publish "$p"
  # "pkg lowest-adj" of every running third-party app (the package list is cached outside the match)
  if [ -s "$CFG/pk3" ]; then
    proc_list | while read -r x q; do
      q=${q%%:*}; case "$q" in *.*) ;; *) continue;; esac
      a=$(adj_of "$x" "$q"); num "$a" || a=0
      echo "$q $a"
    done | awk 'NR==FNR{k[$1]=1; next} ($1 in k){ if (!($1 in m) || $2 < m[$1]) m[$1] = $2 } END{for (q in m) print q, m[q]}' "$CFG/pk3" - > "$CFG/bg.pl"
  else : > "$CFG/bg.pl"; fi
  if on stop_list && [ -s "$SL" ]; then
    for q in $(cat "$SL"); do
      live || break
      vpkg "$q" || continue; ech_protected "$q" "$p" && continue
      a=$(awk -v q="$q" '$1==q{print $2; exit}' "$CFG/bg.pl"); [ -n "$a" ] || { main_pid "$q" >/dev/null || continue; a=$(adj_of "$(main_pid "$q")" "$q"); }
      num "$a" && [ "$a" -lt 700 ] && continue
      am force-stop "$q" >/dev/null 2>&1 && n=$((n+1)); sleep 1
    done
  fi
  if on trim_bg && cok trim; then
    k=0
    for q in $(awk '$2 >= 700 {print $1}' "$CFG/bg.pl"); do
      live || break; [ $k -ge 12 ] && break
      ech_protected "$q" "$p" && continue
      am send-trim-memory "$q" MODERATE >/dev/null 2>&1; k=$((k+1)); [ $((k % 3)) = 0 ] && sleep 1
    done
  fi
  if on killall_late; then
    k=0
    for q in $(awk '$2 >= 900 {print $1}' "$CFG/bg.pl"); do
      live || break; [ $k -ge 20 ] && break
      ech_protected "$q" "$p" && continue
      am kill "$q" >/dev/null 2>&1; k=$((k+1)); [ $((k % 4)) = 0 ] && sleep 1
    done
  fi
  rm -f "$CFG/bg.pl"; rmdir "$CFG/bg.lk" 2>/dev/null
  return 0
}
hot_check() { # sets / clears the hot flag; 0 = changed
  local t lim
  t=$(bat_temp); num "$t" || return 1
  lim=$(get hot_limit); num "$lim" && [ "$lim" -ge 38 ] && [ "$lim" -le 50 ] || lim=44
  if [ ! -f "$CFG/hot" ] && [ "$t" -ge $((lim*10)) ]; then touch "$CFG/hot"; log "heat: $((t/10)) C, fixed performance / thermal hint released"; return 0
  elif [ -f "$CFG/hot" ] && [ "$t" -le $(((lim-3)*10)) ]; then rm -f "$CFG/hot"; log "heat: $((t/10)) C, back"; return 0; fi
  return 1
}
hot_tick() { # heat safety (not a card): battery temp every 30 s while playing, only if fixedperf / thermal hint is on
  local q rest
  hot_check || return 0
  q=""; { read -r q rest < "$CFG/ingame"; } 2>/dev/null; vpkg "$q" && { glock; session_apply "$q"; gunlock; state; }
  return 0
}

# ---------------------------------------------------------------- 28 compile (after the game closed)
vcode() {
  if cok vcode; then pm list packages --show-versioncode "$1" 2>/dev/null | awk -v p="package:$1" '$1==p{sub("versionCode:","",$2); print $2; exit}'
  else dumpsys package "$1" 2>/dev/null | grep -m1 -oE 'versionCode=[0-9]+' | cut -d= -f2; fi
}
compile_tick() { # one job at a time, only with the screen off and no game open (a running dexopt can't be stopped)
  local p vc
  [ -s "$CFG/cq" ] || return 0
  if [ -d "$CFG/compiling" ]; then
    [ -n "$(find "$CFG/compiling" -maxdepth 0 -mmin +40 2>/dev/null)" ] && rmdir "$CFG/compiling" 2>/dev/null
    return 0
  fi
  sh_any_ingame && return 0
  screen_on && return 0
  for p in $(cat "$CFG/cq"); do vpkg "$p" && ! sh_running "$p" && break; p=""; done
  [ -n "$p" ] || return 0
  grep -vxF "$p" "$CFG/cq" > "$CFG/cq.tmp"; mv -f "$CFG/cq.tmp" "$CFG/cq"
  vc=$(vcode "$p"); [ -n "$vc" ] || return 0
  grep -qx "$p $vc" "$CFG/compiled" 2>/dev/null && return 0
  grep -qx "$p $vc speed" "$VCFG/compiled" 2>/dev/null && return 0   # VOID GPU Engine already did it
  mkdir "$CFG/compiling" 2>/dev/null || return 0
  ( cmd package compile -m speed -f "$p" >/dev/null 2>&1
    if [ $? = 0 ]; then touch "$CFG/compiled"; awk -v p="$p" '$1!=p' "$CFG/compiled" > "$CFG/compiled.tmp"; echo "$p $vc" >> "$CFG/compiled.tmp"; mv -f "$CFG/compiled.tmp" "$CFG/compiled"; log "compiled $p (speed)"; fi
    rmdir "$CFG/compiling" 2>/dev/null
  ) </dev/null >/dev/null 2>&1 &
}

# ---------------------------------------------------------------- loop
housekeep() { # every ~60 s while no game is on screen (all the heavier reads live here, never in a match)
  local now=$1
  sh_gflush
  [ -n "$(ls "$CFG/fq" 2>/dev/null)" ] && { glock; file_flush; gunlock; state; }
  on enabled || return 0
  compile_tick
  [ $((now - $(tget "$CFG/t_upd"))) -ge 600 ] && { echo "$now" > "$CFG/t_upd"; glock; file_update_check; gunlock; }
  # caches the match needs (third-party apps, keyboard, launcher), refreshed outside the match
  if [ ! -s "$CFG/pk3" ] || [ -n "$(find "$CFG/pk3" -mmin +360 2>/dev/null)" ]; then
    pm list packages -3 2>/dev/null | sed -n 's/^package://p' > "$CFG/pk3.t" && mv -f "$CFG/pk3.t" "$CFG/pk3"
  fi
  [ $((now - $(tget "$CFG/t_prot"))) -ge 1800 ] && { echo "$now" > "$CFG/t_prot"; sh_protected com.echidna.warmup >/dev/null 2>&1; }
  # display modes of the current resolution: re-read every 10 min outside a match (you may change resolution)
  [ $((now - $(tget "$CFG/t_hz"))) -ge 600 ] && { echo "$now" > "$CFG/t_hz"; screen_on && hz_scan; }
  return 0
}
nap() { sleep "$1" & wait $!; }   # a TERM is handled at once (not after the sleep ends)
idle_pick() { # manual list: a listed game on screen? -> PICK="pkg pid" (one pidof, then builtin reads)
  local e x a g fb=0
  PICK=""
  IP=$(pidof $GL 2>/dev/null) || { IP=""; return 1; }
  if [ "$IP" != "$IPL" ]; then         # which pid is which game: rebuilt only when the pid set changes
    IPM=""; for g in $GL; do for x in $(pidof "$g" 2>/dev/null); do IPM="$IPM $x:$g"; done; done; IPL=$IP
  fi
  for e in $IPM; do
    x=${e%%:*}; g=${e#*:}; a=$(adj_of "$x" "$g")
    if [ -z "$a" ]; then fb=1; continue; fi
    [ "$a" -le 50 ] 2>/dev/null && { PICK="$g $x"; return 0; }
  done
  if [ $fb = 1 ]; then                 # /proc not readable on this phone: one foreground read
    g=$(sh_fg); case " $GL " in *" $g "*) [ -n "$g" ] && { PICK="$g"; return 0; } ;; esac
  fi
  return 1
}
loop() {
  if ! mkdir "$CFG/loop.lk" 2>/dev/null; then loop_running && return 0; fi
  echo $$ > "$CFG/loop.pid"
  trap 'rm -f "$CFG/loop.pid"; rmdir "$CFG/loop.lk" 2>/dev/null; exit 0' TERM INT
  local cur="" pid="" tick=0 away=0 soff=0 hk=0 now g a fg EN=0 ten=0 src="" last="" tsrc=0 GL="" sl=4 vm="" nop=0 r ht=0 tgl=0
  IP=""; IPL=""; IPM=""; PICK=""
  [ -s "$CFG/ingame" ] && game_exit       # stale session left by a killed loop / reboot
  while :; do
    if [ -n "$cur" ]; then
      # ---- in game: builtin reads only (marker / /proc), one tiny process at most
      tick=$((tick+1))
      if [ "$src" = void ]; then
        vm=""; { read -r vm < "$SHD/ingame@void_gpu_engine"; } 2>/dev/null
        if [ "$vm" != "$cur" ]; then game_exit; cur=""; continue; fi
      fi
      if [ $nop = 1 ] || ! alive "$pid"; then
        g=$(main_pid "$cur")
        if [ -z "$g" ]; then game_exit; cur=""; continue; fi
        [ "$g" = "$pid" ] && nop=1; pid=$g          # same pid but no /proc: keep using pidof
      fi
      if [ "$src" != void ]; then
        a=$(adj_of "$pid" "$cur")
        if [ -n "$a" ]; then
          if [ "$a" -ge 600 ] 2>/dev/null; then away=$((away+1)); else away=0; fi
        else                                    # no readable oom_score_adj: foreground read (fallback)
          fg=$(sh_fg)
          if [ -z "$fg" ] || [ "$fg" = "$cur" ] || sh_passthru "$fg"; then away=0; else away=$((away+1)); fi
        fi
        [ $away -ge 2 ] && { game_exit; cur=""; away=0; continue; }
        if [ $((tick % 12)) = 0 ]; then        # one light screen read a minute; off twice in a row: the match is over
          if screen_on; then soff=0; else soff=$((soff+1)); [ $soff -ge 2 ] && { game_exit; cur=""; soff=0; continue; }; fi
        fi
      fi
      if [ $((tick % 12)) = 0 ]; then
        on enabled || { game_exit; cur=""; continue; }
        ht=0; { on fixedperf || on thermal_hint; } && ht=1
      fi
      if [ $tick = 12 ]; then a=""; { read -r g a r < "$CFG/ingame"; } 2>/dev/null; MODDIR=$MODDIR spawn sh "$MODDIR/core.sh" bgjobs "$cur" "$a"; fi
      [ $ht = 1 ] && [ $((tick % 6)) = 3 ] && hot_tick
      nap 5
      continue
    fi
    # ---- no game on screen
    now=$(date +%s)
    if [ "$SET" -nt "$CFG/.en" ] || [ $((now - ten)) -ge 60 ]; then touch "$CFG/.en"; ten=$now; on enabled && EN=1 || EN=0; fi
    if [ $EN = 0 ]; then
      [ $((now - hk)) -ge 60 ] && { housekeep "$now"; hk=$now; }
      nap 15; continue
    fi
    if [ $((now - tsrc)) -ge 30 ] || [ -z "$src" ]; then src=$(src_now); tsrc=$now; fi
    if [ "$src" != "$last" ]; then          # source changed (VOID installed / removed / switched)
      [ -n "$last" ] && log "game source: $src"
      sh_ingame ""; last=$src
      glock; gm_sync; gunlock
    fi
    if [ "$src" != void ] && { [ $((now - tgl)) -ge 60 ] || [ "$GAMES" -nt "$CFG/.gl" ]; }; then
      touch "$CFG/.gl"; tgl=$now; GL=$(awk 'NF{print $1}' "$GAMES" | tr '\n' ' '); IPL=""
    fi
    if screen_on; then
      sl=4
      if [ "$src" = void ]; then
        g=""; { read -r g < "$SHD/ingame@void_gpu_engine"; } 2>/dev/null
        if vpkg "$g" && pid=$(main_pid "$g"); then cur=$g; tick=0; away=0; soff=0; nop=0; ht=0; { on fixedperf || on thermal_hint; } && ht=1; game_enter "$g" "$pid"; continue; fi
      elif [ -n "${GL# }" ] && idle_pick; then
        set -- $PICK; cur=$1; pid=$2; tick=0; away=0; soff=0; nop=0; ht=0; { on fixedperf || on thermal_hint; } && ht=1; game_enter "$cur" "$pid"; continue
      fi
    else sl=30; fi
    [ $((now - hk)) -ge 60 ] && { housekeep "$now"; hk=$now; }
    nap $sl
  done
}
loop_running() {
  local pid; pid=$(cat "$CFG/loop.pid" 2>/dev/null); num "$pid" || return 1
  kill -0 "$pid" 2>/dev/null && grep -q core.sh "/proc/$pid/cmdline" 2>/dev/null
}
loop_start() { loop_running || MODDIR=$MODDIR spawn sh "$MODDIR/core.sh" loop; }
loop_stop() { # stop and wait (max 5 s) so a new loop can start right away
  local pid i=0; pid=$(cat "$CFG/loop.pid" 2>/dev/null)
  if num "$pid"; then kill "$pid" 2>/dev/null; while loop_running && [ $i -lt 10 ]; do sleep 0.5; i=$((i+1)); done; fi
  rm -f "$CFG/loop.pid"; rmdir "$CFG/loop.lk" 2>/dev/null
}

# ---------------------------------------------------------------- background apply (WebUI never waits)
FILE_KEYS='universal_unlock ue_engine ue_vsync ue_gus gvas_fps pubg_fps mc_fps json_fps xml_fps file_guard boot_guard target uu_scope'
apply_bg() { # [files]: game files are only re-scanned when something about them changed
  [ "$1" = files ] && touch "$CFG/pending.files"
  touch "$CFG/pending"
  [ -d "$CFG/lock" ] && [ -n "$(find "$CFG/lock" -maxdepth 0 -mmin +3 2>/dev/null)" ] && rmdir "$CFG/lock" 2>/dev/null
  if [ "$ECH_SYNC" = 1 ]; then worker; else MODDIR=$MODDIR spawn sh "$MODDIR/core.sh" worker; fi
}
worker() {
  mkdir "$CFG/lock" 2>/dev/null || return 0
  local fl
  while [ -f "$CFG/pending" ]; do
    rm -f "$CFG/pending"; fl=nofiles; [ -f "$CFG/pending.files" ] && { rm -f "$CFG/pending.files"; fl=""; }
    glock; UUSET_OK=""; apply_global $fl; gunlock
  done
  rmdir "$CFG/lock" 2>/dev/null
  state
}
restore_all() { # [force]: force also gives back game files of a game that is running (uninstall)
  local p
  put enabled 0
  game_exit
  glock
  brestore_all "$GBK"
  apply_global                       # enabled=0: every function gives its keys and files back
  brestore_all "$BK"
  for p in $(cat "$CFG/gwanted" 2>/dev/null); do sh_gwant "$p" ""; done; rm -f "$CFG/gwanted"
  [ "$1" = force ] && file_sync_all force
  sh_fixed off echidna
  rm -f "$CFG/hot" "$CFG/cq"
  gunlock
  log "restore all"
}
migrate_boot() { # a session cut by a reboot: give everything back (refresh rate included)
  sh_ingame ""; rm -f "$CFG/ingame" "$CFG/hot"
  rmdir "$CFG/glock" "$CFG/lock" "$CFG/compiling" "$CFG/bg.lk" 2>/dev/null
  rm -f "$CFG/user" "$CFG/sd"                          # user / storage path are found again after a reboot
  glock; brestore_all "$GBK"; gunlock
}

# ---------------------------------------------------------------- json out
state() {
  local w="$MODDIR/webroot"
  [ -d "$w" ] || return 0
  status_json > "$w/.state.$$" 2>/dev/null && mv -f "$w/.state.$$" "$w/state.json"
}
jlist() { [ -f "$1" ] && awk 'NF && $1 ~ /^[A-Za-z0-9._]+$/{printf "%s\"%s\"", (n++?",":""), $1}' "$1"; }
jwords() { echo "$1" | tr ' ' '\n' | awk 'NF && $1 ~ /^[A-Za-z0-9._]+$/{printf "%s\"%s\"", (n++?",":""), $1}'; }
status_json() {
  local ig="" src vi=false
  [ -s "$CFG/ingame" ] && ig=$(awk '{print $1; exit}' "$CFG/ingame"); vpkg "$ig" || ig=""
  src=$(src_now); void_installed && vi=true
  printf '{"ver":"%s","settings":{' "$VERSION"
  awk 'index($0,"=")>1{k=substr($0,1,index($0,"=")-1); v=substr($0,index($0,"=")+1); if (k !~ /^[a-z0-9_]+$/) next; gsub(/\\/,"\\\\",v); gsub(/"/,"\\\"",v); printf "%s\"%s\":\"%s\"", (n++?",":""), k, v}' "$SET"
  printf '},"compat":{'
  awk -F= 'NF>=2 && $1 ~ /^[a-z0-9_]+$/{printf "%s\"%s\":%d", (n++?",":""), $1, $2+0}' "$CFG/compat.conf" 2>/dev/null
  printf '},"why":{'
  awk -F= 'NF>=2 && $1 ~ /^[a-z0-9_]+$/ && $2 ~ /^[a-z0-9]+$/ && !s[$1]++ {printf "%s\"%s\":\"%s\"", (n++?",":""), $1, $2}' "$CFG/why.conf" 2>/dev/null
  printf '},"sd":"%s","source":"%s","void":%s,"games":[' "$( [ -s "$CFG/sd" ] && sed -n 1p "$CFG/sd" || echo ok)" "$src" "$vi"
  jwords "$(games_list | tr '\n' ' ')"
  printf '],"manual":['; jlist "$GAMES"
  printf '],"pergame":['
  awk 'NF==3 && $1 ~ /^[A-Za-z0-9._]+$/ && $2 ~ /^[a-z0-9]+$/ && $3 ~ /^[g0]$/{printf "%s{\"pkg\":\"%s\",\"t\":\"%s\",\"hz\":\"%s\"}", (n++?",":""), $1, $2, $3}' "$PG" 2>/dev/null
  printf '],"rl":['; jlist "$RL"; printf '],"sl":['; jlist "$SL"; printf '],"uu":['; jlist "$UUL"
  printf '],"hzmax":"%s","applying":%s,"ingame":"%s","hot":%s,"loop":%s,"files":%s,"backups":%s}\n' \
    "$(hz_max | tr -cd 0-9)" "$( [ -d "$CFG/lock" ] && echo true || echo false)" "$ig" \
    "$( [ -f "$CFG/hot" ] && echo true || echo false)" \
    "$(loop_running && echo true || echo false)" "$(fx_count)" \
    "$(ls "$BK" "$GBK" 2>/dev/null | grep -vc -e '^$' -e ':$')"
}
apps_json() { # picker: every third-party app (no game detection here: that is VOID GPU Engine's job)
  pm list packages -3 2>/dev/null | sed -n 's/^package://p' | sort | awk 'BEGIN{printf "["} $1 ~ /^[A-Za-z0-9._]+$/{printf "%s\"%s\"", (n++?",":""), $1} END{print "]"}'
}

# ---------------------------------------------------------------- app icons (fallback when ksu://icon is missing)
ICDIR="$MODDIR/webroot/icons"
icon_one() {
  local p apk ent out
  p=$1; vpkg "$p" || return 1
  out="$ICDIR/$p.png"; [ -s "$out" ] && return 0
  [ -f "$ICDIR/$p.none" ] && return 1
  apk=$(pm path "$p" 2>/dev/null | sed -n 's/^package://p'); apk=$(echo "$apk" | grep -m1 'base\.apk$' || echo "$apk" | head -1)
  [ -n "$apk" ] && [ -r "$apk" ] || { : > "$ICDIR/$p.none"; return 1; }
  ent=$(unzip -l "$apk" 2>/dev/null | awk '{print $NF}' | grep -E '^res/(mipmap|drawable)[^/]*/[A-Za-z0-9_]+\.(png|webp)$' | awk '
    { n=$0; sub(/.*\//,"",n); sub(/\.[a-z]+$/,"",n); r=-1
      if (n=="ic_launcher") r=60; else if (n=="app_icon") r=58; else if (n=="ic_launcher_round") r=55
      else if (n ~ /^(icon|app_logo|ic_app|launcher_icon|ic_launcher_app|logo|ic_logo)$/) r=45
      else if (n ~ /launcher/ && n !~ /background|monochrome|banner/) r=35
      else if (n=="ic_launcher_foreground") r=25
      if (r < 0) next
      d=0; if ($0 ~ /xxxhdpi/) d=6; else if ($0 ~ /xxhdpi/) d=5; else if ($0 ~ /xhdpi/) d=4; else if ($0 ~ /hdpi/) d=3; else if ($0 ~ /mdpi/) d=2
      print r+d, $0 }' | sort -rn | head -1 | cut -d' ' -f2)
  [ -n "$ent" ] && unzip -p "$apk" "$ent" > "$out.tmp" 2>/dev/null
  if [ -s "$out.tmp" ]; then mv "$out.tmp" "$out"; chmod 644 "$out" 2>/dev/null; return 0; fi
  rm -f "$out.tmp"; : > "$ICDIR/$p.none"; return 1
}
icons_bg() { mkdir -p "$ICDIR"; for p in "$@"; do icon_one "$p"; done; date +%s > "$ICDIR/.stamp"; }

# ---------------------------------------------------------------- cli
cfg_init
[ -f "$CFG/compat.conf" ] || case "$1" in compat|boot|wipe) ;; *) compat ;; esac
case "$1" in
  status) status_json ;;
  apps) apps_json ;;
  fres) fres_json ;;
  icons) shift; MODDIR=$MODDIR spawn sh "$MODDIR/core.sh" icons_bg "$@"; echo '{"ok":true}' ;;
  icons_bg) shift; icons_bg "$@" ;;
  set) echo "$DEFAULTS" | grep -q "^$2=" && [ "$2" != enabled ] && put "$2" "$3" && { log "set $2=$3"; if inlist "$2" "$FILE_KEYS"; then apply_bg files; else apply_bg; fi; } ;;
  setq) put "$2" "$3" ;;
  apply) glock; apply_global; gunlock; status_json ;;
  worker) worker ;;
  enable) put enabled 1; log "enable"; apply_bg files; loop_start ;;
  disable) put enabled 0; log "disable"; game_exit; sh_fixed off echidna; apply_bg files ;;
  gadd) shift; for p in "$@"; do vpkg "$p" && list_add "$GAMES" "$p"; done; apply_bg files ;;
  gdel) shift; for p in "$@"; do vpkg "$p" && { list_del "$GAMES" "$p"; list_del "$UUL" "$p"; sh_gwant "$p" ""; }; done; apply_bg files ;;
  pg) pg_set "$2" "$3" "$4" && { log "per-game $2 $3 $4"; apply_bg files; } ;;
  blist) # blist rl|sl|uu|gm add|del pkg... | blist rl|sl|uu|gm clear
         K=$2; A=$3; if [ $# -ge 3 ]; then shift 3; else shift $#; fi
         case "$K" in rl) L=$RL;; sl) L=$SL;; uu) L=$UUL;; gm) L=$GAMES;; *) L="";; esac
         if [ -n "$L" ]; then
           case "$A" in
             add) for p in "$@"; do vpkg "$p" && list_add "$L" "$p"; done ;;
             del) for p in "$@"; do vpkg "$p" || continue; list_del "$L" "$p"; [ "$K" = gm ] && { list_del "$UUL" "$p"; sh_gwant "$p" ""; }; done ;;
             clear) if [ "$K" = gm ]; then for p in $(cat "$GAMES" 2>/dev/null); do list_del "$UUL" "$p"; vpkg "$p" && sh_gwant "$p" ""; done; fi; : > "$L" ;;
           esac
           if [ "$K" = uu ] || [ "$K" = gm ]; then apply_bg files; elif [ -s "$CFG/ingame" ]; then apply_bg; fi
         fi ;;
  labels) shift; touch "$CFG/labels"   # labels pkg=App_Name ... (from the WebUI: finds shared /sdcard folders named after the game)
          for a in "$@"; do p=${a%%=*}; l=${a#*=}; vpkg "$p" || continue; case "$l" in ''|*[!A-Za-z0-9_]*) continue;; esac
            awk -F"$TAB" -v p="$p" '$1!=p' "$CFG/labels" > "$CFG/labels.t"; printf '%s\t%s\n' "$p" "$(echo "$l" | tr '_' ' ')" >> "$CFG/labels.t"; mv -f "$CFG/labels.t" "$CFG/labels"; done
          echo '{"ok":true}' ;;
  applynow) log "apply now"; apply_bg files; echo '{"ok":true}' ;;   # Aplicar agora: every selected game that is not running
  filesync) glock; file_sync_all; gunlock; echo '{"ok":true}' ;;
  guard) glock; file_update_check; gunlock; echo '{"ok":true}' ;;
  bgjobs) bg_jobs "$2" "$3" ;;
  compat) compat ;;
  restore) restore_all ;;
  wipe) loop_stop; restore_all force >/dev/null 2>&1; sh_ingame ""; rm -rf "$CFG" ;;
  reset) restore_all >/dev/null 2>&1; echo "$DEFAULTS" > "$SET" ;;
  log) tail -n 60 "$LOG" 2>/dev/null ;;
  loop) loop_running && exit 0; loop ;;
  boot) [ -f "$CFG/compat.conf" ] && [ "$(getprop ro.build.version.sdk)" = "$(cat "$CFG/sdk" 2>/dev/null)" ] || compat
        loop_stop                                   # an old loop (plugin update) would keep running old code
        migrate_boot
        if on enabled; then
          glock; apply_global nofiles
          on universal_unlock && on boot_guard && file_sync_all   # 11 files reset while the phone was off
          gunlock
        fi
        state
        loop ;;
  state) state; echo '{"ok":true}' ;;
  ensure) on enabled && loop_start; state; echo '{"ok":true}' ;;
  *) echo "usage: core.sh status|ensure|enable|disable|set k v|gadd p..|gdel p..|pg p target hz|blist rl|sl|uu|gm add|del p..|blist rl|sl|uu|gm clear|applynow|filesync|guard|fres|restore|compat|log" ;;
esac
case "$1" in set|enable|disable|gadd|gdel|pg|blist|compat|restore|reset|applynow) state; cat "$MODDIR/webroot/state.json" 2>/dev/null || status_json ;; setq) state ;; esac
