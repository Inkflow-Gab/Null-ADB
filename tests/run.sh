#!/bin/sh
# Null-ADB core test suite — runs on dash and busybox ash. No phone needed.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PASS=0; FAIL=0; VERBOSE=0
[ "${1:-}" = "-v" ] && VERBOSE=1
ok()  { PASS=$((PASS+1)); if [ $VERBOSE = 1 ]; then echo "  ok   $1"; fi; return 0; }
bad() { FAIL=$((FAIL+1)); echo "  FAIL $1"; return 0; }
say() { echo "== $1"; }
SHELL_BIN=${SHELL_BIN:-dash}

newenv() {
  MOCK_STATE=$(mktemp -d); NA_DATA_DIR=$MOCK_STATE/data; mkdir -p "$NA_DATA_DIR"
  export MOCK_STATE NA_DATA_DIR
  PATH="$ROOT/tests/mock/bin:/usr/bin:/bin"; export PATH
  export MOCK_UID="${MOCK_UID:-0}"
}
# r '<snippet>'  -> runs snippet in a fresh shell, prints stdout, returns exit code
r() { NA_LIB_PATH="$ROOT" MOCK_STATE="$MOCK_STATE" NA_DATA_DIR="$NA_DATA_DIR" \
      MOCK_UID="${MOCK_UID:-0}" PATH="$PATH" $SHELL_BIN "$ROOT/tests/driver.sh" "$1"; }
s() { cat "$MOCK_STATE/settings/$1" 2>/dev/null; }   # read a mock setting
# snapshot of the *device* store only — Null-ADB's own data dir is expected to change
snap() { (cd "$MOCK_STATE" && find . -path ./data -prune -o -name 'log' -prune -o -type f -print | sort \
  | while read -r f; do v=$(cat "$f"); case "$v" in null|"") continue;; esac; printf '%s=%s\n' "$f" "$v"; done); }

for SH in dash "busybox ash"; do
  say "syntax ($SH)"
  for f in "$ROOT"/core/*.sh "$ROOT"/*.sh "$ROOT"/system/bin/* "$ROOT"/tests/*.sh; do
    [ -f "$f" ] || continue
    $SH -n "$f" 2>/dev/null || bad "$SH -n ${f#$ROOT/}"
  done
  ok "$SH parses every script"
done

say "registry"
newenv
C=$(r 'feature_ids | grep -c .')
[ "$C" -ge 55 ] && ok "$C features registered" || bad "only $C features"
[ -z "$(r 'feature_ids | sort | uniq -d')" ] && ok "ids unique" || bad "duplicate ids"
[ -z "$(r "na_registry | awk -F'|' 'NF!=6'")" ] && ok "6 fields per row" || bad "malformed rows"
[ -z "$(r 'for i in $(feature_ids); do [ -n "$(feature_row $i)" ] || echo $i; done')" ] && ok "every id resolves" || bad "unresolvable ids"
BADID=$(r "feature_ids | grep -vE '^[a-z0-9]+(\.[a-z0-9]+)+$'")
[ -z "$BADID" ] && ok "ids namespaced" || bad "bad ids: $BADID"

say "device snapshot"
newenv
D=$(r 'na_device_json')
case "$D" in *'"model":"Mock Phone 5G"'*) ok "model";; *) bad "model: $D";; esac
case "$D" in *'"hz":120'*) ok "hz";; *) bad "hz: $D";; esac
case "$D" in *'"author":"Gab"'*) ok "author";; *) bad "author";; esac
case "$D" in *'"root":true'*) ok "root detected";; *) bad "root: $D";; esac
case "$D" in *'"battemp":312'*) ok "battery temp";; *) bad "battemp missing";; esac
case "$D" in *'"gpu":"Adreno (TM) 740"'*) ok "gpu renderer";; *) bad "gpu renderer missing";; esac

say "status json"
newenv
r 'na_status_json' > "$MOCK_STATE/status.json"
if command -v node >/dev/null 2>&1; then
  node -e "const j=require('fs').readFileSync(process.argv[1],'utf8');const o=JSON.parse(j);const n=Object.keys(o.features).length;if(n<55)process.exit(3);if(o.author!=='Gab')process.exit(4);console.log('   parsed, features='+n)" "$MOCK_STATE/status.json" \
    && ok "status JSON valid, features counted" || bad "status JSON invalid"
else
  grep -q '"features":{' "$MOCK_STATE/status.json" && ok "status shape" || bad "status shape"
fi

say "features: ON writes / OFF restores exactly"
FAILED_IDS=""
for id in $(r 'feature_ids'); do
  newenv
  BEFORE=$(snap)
  r "na_feature_on $id" >/dev/null 2>&1
  [ "$(r "na_is_on $id && echo y")" = y ] || { bad "$id state on"; FAILED_IDS="$FAILED_IDS $id"; continue; }
  r "na_feature_off $id" >/dev/null 2>&1
  [ "$(r "na_is_on $id && echo y")" = y ] && { bad "$id state off"; FAILED_IDS="$FAILED_IDS $id"; continue; }
  [ "$BEFORE" = "$(snap)" ] || { bad "$id restore"; FAILED_IDS="$FAILED_IDS $id"; continue; }
  ok "$id"
done
[ -z "$FAILED_IDS" ] && ok "every feature toggles and restores" || echo "   failed:$FAILED_IDS"

say "toggle + preset + restore"
newenv
r "na_feature_toggle ui.anim0" >/dev/null
[ "$(r 'na_is_on ui.anim0 && echo y')" = y ] && ok "toggle on" || bad "toggle on"
r "na_feature_toggle ui.anim0" >/dev/null
[ "$(r 'na_is_on ui.anim0 && echo y')" = y ] && bad "toggle off" || ok "toggle off"
r "na_preset_apply performance" >/dev/null
N=$(r 'na_enabled_list | tr "|" "\n" | grep -c .')
[ "$N" -ge 8 ] 2>/dev/null && ok "preset enabled $N" || bad "preset enabled $N"
r "na_restore_all" >/dev/null
[ -z "$(r 'na_enabled_list')" ] && ok "restore clears state" || bad "state not cleared"

say "rootless guard"
newenv; MOCK_UID=1000
[ "$(r 'na_feature_on gpu.renderer; echo rc=$?' | tail -1)" = "rc=2" ] && ok "prop feature refused (exit 2)" || bad "rootless prop guard"
[ "$(r 'na_feature_on ui.anim05; echo rc=$?' | tail -1)" = "rc=0" ] && ok "settings feature allowed" || bad "rootless setting blocked"
MOCK_UID=0

say "injection safety"
newenv
OUT=$(r 'na_games_add "com.x;reboot" "com.ok.game"; na_games_list')
case "$OUT" in *reboot*) bad "unsafe pkg accepted";; *) ok "unsafe pkg rejected";; esac
case "$OUT" in *com.ok.game*) ok "valid pkg accepted";; *) bad "valid pkg rejected: $OUT";; esac
[ "$(r 'na_feature_on "ui.anim05;reboot"; echo rc=$?' | tail -1)" = "rc=1" ] && ok "unknown id rejected" || bad "unknown id ran"

say "empty / malformed ids"
newenv
[ -z "$(r 'feature_ids | grep "^$"')" ] && ok "feature_ids emits no blank lines" || bad "feature_ids has blanks"
[ "$(r 'na_feature_on ""; echo rc=$?' | tail -1)" = "rc=1" ] && ok "empty id refused" || bad "empty id accepted"
[ "$(r 'na_feature_off ""; echo rc=$?' | tail -1)" = "rc=1" ] && ok "empty off refused" || bad "empty off accepted"
[ ! -s "$NA_DATA_DIR/state.conf" ] || [ -z "$(grep -o 'enabled=.*' "$NA_DATA_DIR/state.conf" 2>/dev/null | sed 's/enabled=//')" ] && ok "no empty entry written to state" || bad "state polluted: $(cat "$NA_DATA_DIR/state.conf" 2>/dev/null)"

say "json escaping"
newenv
GOT=$(r 'na_json_esc "a\"b\\c"')
EXP='a\"b\\c'
[ "$GOT" = "$EXP" ] && ok "quotes and backslashes escaped" || bad "escape gave: [$GOT] want [$EXP]"

say "hzmax + dns"
newenv
r 'na_apply_hzmax' >/dev/null
[ "$(s system.peak_refresh_rate)" = 120 ] && ok "hzmax uses detected 120" || bad "hzmax: $(s system.peak_refresh_rate)"
r 'na_dns 1dot1dot1dot1.cloudflare-dns.com' >/dev/null
[ "$(s global.private_dns_specifier)" = "1dot1dot1dot1.cloudflare-dns.com" ] && ok "dns set" || bad "dns set"
r 'na_dns reset' >/dev/null
[ "$(s global.private_dns_mode)" = off ] && ok "dns reset" || bad "dns reset"

echo; echo "  PASS: $PASS   FAIL: $FAIL"; [ "$FAIL" = 0 ]
