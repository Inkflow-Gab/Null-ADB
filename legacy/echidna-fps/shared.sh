#!/system/bin/sh
# VOID_ADB shared layer v3.1 - used by APO Performance, FROST GUARD, G-PHANTOM and VOID GPU Engine
# so the four can run together without fighting each other (and without breaking game launch).
#  1. one owner per setting: the original value is saved once for ALL modules; when one module lets
#     go of a setting, the value wanted by the module still holding it comes back (or the original).
#  2. Game Mode (cmd game) is never touched while the game process is alive: changing downscale/fps/
#     mode on a running game forces Android to restart it (that is what closed the game on launch).
#     The wanted config is queued and applied the moment the game is really closed.
#     Priority when several modules want something: FROST (heat) > VOID (your per-game config) > ECHIDNA FPS > APO.
#  3. RAM clean ("am kill-all") never runs while a game is loading: once per session, 45 s after it
#     opened, and only one module does it.
#  4. one foreground-app read shared by all loops (less CPU while the game starts).
#  5. only VOID GPU Engine detects games; the others only read sh_game_now (to stay out of the way).
#  6. no module changes the screen (resolution, density, refresh rate, brightness, dark mode, timeout).
# Needs: MODID set and _read/_write defined by the module before use.

SHD=${VOID_SHARED:-/data/local/tmp/void_shared}
mkdir -p "$SHD/orig" "$SHD/hold" "$SHD/gwant" "$SHD/gq" "$SHD/gapplied" "$SHD/fixed" 2>/dev/null

# ---------------------------------------------------------------- 4. foreground app (cached 3 s)
sh_fg() {
  local f="$SHD/fg" now t p
  now=$(date +%s)
  if [ -f "$f" ]; then
    read -r t p < "$f" 2>/dev/null
    case "$t" in ''|*[!0-9]*) t=0;; esac
    [ $((now - t)) -lt 3 ] && { echo "$p"; return 0; }
  fi
  p=$(dumpsys activity activities 2>/dev/null | grep -m1 -E 'topResumedActivity|mResumedActivity' \
      | grep -oE '[A-Za-z0-9_.]+/' | head -1 | tr -d '/')
  [ -n "$p" ] || p=$(dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | grep -oE '[A-Za-z0-9_.]+/' | head -1 | tr -d '/')
  echo "$now $p" > "$f.$$" 2>/dev/null && mv -f "$f.$$" "$f" 2>/dev/null
  echo "$p"
}
# apps that pop up on top of a game for a moment (Google/Facebook login, Play, permission dialogs):
# seeing one of these is NOT "the game closed"
sh_passthru() {
  case "$1" in
    ''|android|com.android.systemui|com.google.android.gms|com.google.android.gsf|com.android.vending|\
    com.google.android.play.games|com.facebook.katana|com.facebook.lite|com.facebook.orca|\
    com.google.android.permissioncontroller|com.android.permissioncontroller|com.google.android.webview|\
    com.android.webview|com.android.chrome|com.google.android.packageinstaller|com.android.packageinstaller|\
    com.android.intentresolver|com.google.android.inputmethod.latin|com.samsung.android.game.gametools|\
    com.samsung.android.game.gos|com.miui.securitycenter|com.xiaomi.joyose) return 0 ;;
  esac
  return 1
}
sh_running() { [ -n "$1" ] && pidof "$1" >/dev/null 2>&1; }
sh_ingame() { # pkg | "" : the game owner (VOID GPU Engine) tells the other modules a game is on screen
  if [ -n "$1" ]; then echo "$1" > "$SHD/ingame@$MODID"; else rm -f "$SHD/ingame@$MODID"; fi
}
# game on screen right now (published only by the game owner). A marker whose game process died is
# stale (module killed, phone rebooted) and is removed; a long session never expires while it runs.
sh_game_now() {
  local f p
  for f in "$SHD"/ingame@*; do
    [ -f "$f" ] || continue
    read -r p < "$f" 2>/dev/null
    if [ -n "$p" ] && sh_running "$p"; then echo "$p"; return 0; fi
    rm -f "$f"
  done
  return 1
}
sh_any_ingame() { sh_game_now >/dev/null; }
# never touch these from a background cleaner: the game, the screen app, keyboard, launcher, the manager
sh_protected() { # pkg
  case "$1" in ''|*axeron*|*shizuku*|frb.*|com.android.systemui|android) return 0 ;; esac
  [ "$1" = "$(sh_game_now)" ] && return 0
  [ "$1" = "$(sh_fg)" ] && return 0
  [ -s "$SHD/ime" ] && [ -z "$(find "$SHD/ime" -mmin +60 2>/dev/null)" ] || \
    settings get secure default_input_method 2>/dev/null | cut -d/ -f1 > "$SHD/ime"
  [ "$1" = "$(cat "$SHD/ime" 2>/dev/null)" ] && return 0
  [ -s "$SHD/home" ] && [ -z "$(find "$SHD/home" -mmin +60 2>/dev/null)" ] || \
    cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME 2>/dev/null | tail -1 | cut -d/ -f1 > "$SHD/home"
  [ "$1" = "$(cat "$SHD/home" 2>/dev/null)" ] && return 0
  return 1
}

# ---------------------------------------------------------------- 1. one owner per setting
sh_key() { echo "$1" | tr ':/' '__'; }
sh_shareable() { case "$1" in s:*|p:*|d:*) return 0;; esac; return 1; }
sh_claim() { # type value holder
  local k h; k=$(sh_key "$1"); h="$SHD/hold/$k@$3"
  [ -f "$SHD/orig/$k" ] || printf '%s\n%s\n' "$1" "$(_read "$1")" > "$SHD/orig/$k"
  [ -f "$h" ] && [ "$(sed -n 2p "$h")" = "$2" ] && return 0
  printf '%s\n%s\n%s\n' "$1" "$2" "$(date +%s)" > "$h"
}
sh_release() { # type holder -> prints the value to put back; status 1 = unknown (use own backup)
  local k f best="" bt=-1 t; k=$(sh_key "$1")
  rm -f "$SHD/hold/$k@$2"
  for f in "$SHD/hold/$k@"*; do
    [ -f "$f" ] || continue
    t=$(sed -n 3p "$f"); case "$t" in ''|*[!0-9]*) t=0;; esac
    [ "$t" -ge "$bt" ] && { bt=$t; best=$f; }
  done
  if [ -n "$best" ]; then sed -n 2p "$best"; return 0; fi
  if [ -f "$SHD/orig/$k" ]; then sed -n 2p "$SHD/orig/$k"; rm -f "$SHD/orig/$k"; return 0; fi
  return 1
}

# fixed performance mode: on while ANY module wants it
sh_fixed() { # on|off holder
  if [ "$1" = on ]; then
    touch "$SHD/fixed/$2"; cmd power set-fixed-performance-mode-enabled true >/dev/null 2>&1
  else
    rm -f "$SHD/fixed/$2"
    [ -n "$(ls "$SHD/fixed" 2>/dev/null)" ] || cmd power set-fixed-performance-mode-enabled false >/dev/null 2>&1
  fi
}

# ---------------------------------------------------------------- 2. Game Mode, safely
# want lines are "cmd game" arguments separated by "|"; "A<or>B" = try A, if it fails B
sh_gwant() { # pkg "lines" ("" = this module wants nothing for this game)
  case "$1" in *[!A-Za-z0-9._]*|'') return 1;; esac
  if [ -z "$2" ]; then rm -f "$SHD/gwant/$1@$MODID"; else echo "$2" > "$SHD/gwant/$1@$MODID"; fi
  sh_gsync "$1"
}
sh_gsync() { # compose what the modules want and apply it only when the game is closed
  local p=$1 m w="" l a b
  for m in frost_guard void_gpu_engine echidna_fps apo_performance; do
    [ -s "$SHD/gwant/$p@$m" ] && { w=$(cat "$SHD/gwant/$p@$m"); break; }
  done
  [ -z "$w" ] && w="reset $p|mode standard $p"
  [ "$(cat "$SHD/gapplied/$p" 2>/dev/null)" = "$w" ] && { rm -f "$SHD/gq/$p"; return 0; }
  if sh_running "$p"; then touch "$SHD/gq/$p"; return 0; fi
  echo "$w" | tr '|' '\n' | while read -r l; do
    [ -n "$l" ] || continue
    a=$(echo "$l" | sed 's/<or>.*//'); b=$(echo "$l" | sed -n 's/.*<or>//p')
    cmd game $a >/dev/null 2>&1 || { [ -n "$b" ] && cmd game $b >/dev/null 2>&1; }
  done
  echo "$w" > "$SHD/gapplied/$p"; rm -f "$SHD/gq/$p"
}
sh_gflush() { local q; for q in "$SHD/gq/"*; do [ -f "$q" ] || continue; sh_gsync "${q##*/}"; done; }

# ---------------------------------------------------------------- 3. RAM clean after the game loaded
sh_killall_late() { # pkg
  local p=$1
  ( sleep 45
    [ "$(sh_fg)" = "$p" ] || exit 0
    pid=$(pidof "$p" 2>/dev/null | awk '{print $1}'); [ -n "$pid" ] || exit 0
    mkdir "$SHD/killed.$p.$pid" 2>/dev/null || exit 0
    for d in "$SHD/killed.$p."*; do [ "$d" = "$SHD/killed.$p.$pid" ] || rm -rf "$d"; done
    am kill-all >/dev/null 2>&1
  ) </dev/null >/dev/null 2>&1 &
}
