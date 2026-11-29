#!/bin/sh
# Null-ADB — build an installable module zip
# Author & Developer: Gab
#   sh build.sh            -> nulladb-v<version>.zip
set -eu
cd "$(dirname "$0")"
VER=$(sed -n 's/^version=//p' module.prop)
OUT="nulladb-${VER}.zip"
[ -d node_modules ] && echo "note: node_modules is excluded automatically"
rm -f "$OUT"
if command -v zip >/dev/null 2>&1; then
  zip -r9 "$OUT" \
    META-INF module.prop customize.sh service.sh action.sh uninstall.sh post-fs-data.sh \
    core system webroot banner.png \
    -x 'webroot/state.json' '*.DS_Store' >/dev/null
else
  echo "zip not found — falling back to python" >&2
  python3 - "$OUT" <<'PY'
import sys, zipfile, os
out = sys.argv[1]
items = ["META-INF", "module.prop", "customize.sh", "service.sh", "action.sh",
         "uninstall.sh", "post-fs-data.sh", "core", "system", "webroot", "banner.png"]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for it in items:
        if os.path.isfile(it):
            z.write(it, it)
        elif os.path.isdir(it):
            for root, _, files in os.walk(it):
                for f in files:
                    p = os.path.join(root, f)
                    if p.endswith("state.json"):
                        continue
                    z.write(p, p)
PY
fi
printf 'built %s (%s)\n' "$OUT" "$(du -h "$OUT" | cut -f1)"
