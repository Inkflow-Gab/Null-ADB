SKIPMOUNT=false
PROPFILE=false
POSTFSDATA=true
LATESTARTSERVICE=true

# =====================================================
# TouchEnhancer V5 Installer
# Author: @RAAJK20Pro
# =====================================================

print_modname() {
  ui_print ""
  ui_print "  ╔══════════════════════════════════════╗"
  ui_print "  ║      ► 𝐓𝐎𝐔𝐂𝐇 𝐄𝐍𝐇𝐀𝐍𝐂𝐄𝐑  V5 ◄         ║"
  ui_print "  ╠══════════════════════════════════════╣"
  ui_print "  ║   Universal Touch & UI Optimizer    ║"
  ui_print "  ║   Signed build · RAAJK20Pro         ║"
  ui_print "  ╚══════════════════════════════════════╝"
  ui_print ""

  ui_print "  ╔══════════════════════════════════════╗"
  ui_print "  ║        ► 𝐃𝐄𝐕𝐈𝐂𝐄 𝐈𝐍𝐅𝐎 ◄             ║"
  ui_print "  ╠══════════════════════════════════════╣"
  ui_print "  ║  ● Device  → $(getprop ro.product.model)"
  ui_print "  ║  ● Brand   → $(getprop ro.product.manufacturer)"
  ui_print "  ║  ● Android → $(getprop ro.build.version.release) (SDK $(getprop ro.build.version.sdk))"
  ui_print "  ║  ● ABI     → $(getprop ro.product.cpu.abi)"
  ui_print "  ║  ● Kernel  → $(uname -r)"
  ui_print "  ║  ● SELinux → $(getenforce 2>/dev/null)"
  ui_print "  ╚══════════════════════════════════════╝"
  ui_print ""
}

# arm64 / arm32 only
pick_engine() {
  case "$(getprop ro.product.cpu.abi)" in
    arm64*|aarch64)         ENGINE="$MODPATH/bin/TouchEnhancer64" ;;
    armeabi*|armv7*|armv8l) ENGINE="$MODPATH/bin/TouchEnhancer32" ;;
    *) ENGINE="" ;;
  esac
}

# Signature first (so the manifest can be trusted), then every file's hash.
verify_integrity() {
  MANIFEST="$MODPATH/manifest.sha256"
  SIGFILE="$MODPATH/RAAJK20Pro.signed"

  if [ ! -f "$MANIFEST" ] || [ ! -f "$SIGFILE" ]; then
    ui_print "  ✘ manifest missing - this is not an official package"
    abort "  Download from @KernelEnhancer"
  fi

  pick_engine
  if [ -n "$ENGINE" ] && [ -f "$ENGINE" ]; then
    chmod 0755 "$ENGINE" 2>/dev/null
    if "$ENGINE" --verify-sig "$MANIFEST" "$SIGFILE"; then
      ui_print "  ✔ Signature valid (Ed25519, RAAJK20Pro)"
    else
      ui_print "  ✘ Signature check FAILED"
      ui_print "    The package was modified or is not official."
      abort "  Download from @KernelEnhancer"
    fi
  else
    ui_print "  ! No engine for this ABI - signature not checked"
  fi

  BAD=0
  while read -r SUM FILE; do
    [ -z "$SUM" ] && continue
    [ -f "$MODPATH/$FILE" ] || { ui_print "  ✘ missing: $FILE"; BAD=1; continue; }
    GOT="$(sha256sum "$MODPATH/$FILE" 2>/dev/null)"
    GOT="${GOT%% *}"
    [ "$GOT" = "$SUM" ] || { ui_print "  ✘ modified: $FILE"; BAD=1; }
  done < "$MANIFEST"

  [ "$BAD" = 0 ] || abort "  Integrity check failed - download from @KernelEnhancer"
  ui_print "  ✔ All files verified (SHA-256)"
}

on_install() {
  ui_print "  ► Extracting"
  unzip -o "$ZIPFILE" -x 'META-INF/*' -d "$MODPATH" >&2
  ui_print "  ✔ Files extracted"

  verify_integrity

  pick_engine
  [ -n "$ENGINE" ] || abort "  ✘ Unsupported ABI: $(getprop ro.product.cpu.abi)"

  # a broken post-fs-data script = broken boot, so catch it here
  for S in post-fs-data.sh service.sh uninstall.sh; do
    sh -n "$MODPATH/$S" 2>/dev/null || abort "  ✘ $S has a syntax error"
  done
  ui_print "  ✔ Scripts verified"

  # leftover from older modules - V5 cleans it up on boot
  if [ "$(getprop debug.sf.use_phase_offsets_as_durations)" = "true" ] &&
     [ -n "$(getprop ro.surface_flinger.vsync_event_phase_offset_ns)" ]; then
    ui_print ""
    ui_print "  ! VSync phase offsets are set and SurfaceFlinger is in"
    ui_print "    duration mode, where they are fatal. V5 clears them"
    ui_print "    on the next boot."
    ui_print ""
  fi
}

set_permissions() {
  set_perm_recursive "$MODPATH" 0 0 0755 0644
  for F in post-fs-data.sh service.sh uninstall.sh \
           bin/TouchEnhancer32 bin/TouchEnhancer64; do
    [ -f "$MODPATH/$F" ] && set_perm "$MODPATH/$F" 0 0 0755
  done
  ui_print "  ✔ Permissions set"
}

print_modname
on_install
set_permissions

ui_print ""
ui_print "  ╔══════════════════════════════════════╗"
ui_print "  ║    ► 𝐈𝐍𝐒𝐓𝐀𝐋𝐋 𝐂𝐎𝐌𝐏𝐋𝐄𝐓𝐄 ◄            ║"
ui_print "  ╠══════════════════════════════════════╣"
ui_print "  ║  ◈ Reboot to apply                  ║"
ui_print "  ║  ◈ Log: /data/local/tmp/            ║"
ui_print "  ║         TouchEnhancer.log           ║"
ui_print "  ║  ◈ Android 10-16  ·  arm64 / arm32  ║"
ui_print "  ╚══════════════════════════════════════╝"
ui_print ""
