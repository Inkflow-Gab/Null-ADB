/* ===========================================================================
 * Null-ADB WebUI — Author & Developer: Gab
 *
 * Runs inside the KernelSU / AxManager / Magisk WebUI shell (or a browser for
 * preview). Everything degrades gracefully:
 *   · no ksu.exec  -> tour mode, switches still animate but nothing is written
 *   · no state.json -> live probe of core.lib.sh, then a local cache
 *   · no network    -> inline SVG only, system font stack, no external fetch
 * ========================================================================= */
(function () {
  "use strict";

  var C = window.NA.catalog;
  var KSU = window.ksu;
  var HAS_KSU = !!KSU && typeof KSU.exec === "function";
  var MODDIR = "";
  var DATA = "/data/local/tmp/nulladb";
  var VER = "v1.0.2";

  /* ---------------------------------------------------------------- helpers */
  function $(s, r) { return (r || document).querySelector(s); }
  function $$(s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); }
  function el(tag, cls, html) {
    var n = document.createElement(tag);
    if (cls) n.className = cls;
    if (html != null) n.innerHTML = html;
    return n;
  }
  function icon(name, cls) {
    var d = C.icons[name] || C.icons.bolt;
    return '<svg viewBox="0 0 24 24" class="' + (cls || "") + '" aria-hidden="true">' + d + "</svg>";
  }
  function esc(s) {
    return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
    });
  }
  function haptic(ms) { try { if (navigator.vibrate) navigator.vibrate(ms || 8); } catch (e) {} }

  var toastTimer;
  function toast(msg, isErr) {
    var t = $("#toast");
    $("#toastText").textContent = msg;
    t.classList.toggle("err", !!isErr);
    t.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () { t.classList.remove("show"); }, 2400);
  }

  /* ------------------------------------------------------------ shell bridge */
  var cbId = 0;
  function exec(cmd) {
    return new Promise(function (resolve) {
      if (!HAS_KSU) { setTimeout(function () { resolve({ errno: 0, stdout: "", stderr: "" }); }, 120); return; }
      var name = "na_cb_" + Date.now() + "_" + (cbId++);
      window[name] = function (errno, stdout, stderr) {
        delete window[name];
        resolve({ errno: errno, stdout: stdout || "", stderr: stderr || "" });
      };
      try {
        KSU.exec(cmd, JSON.stringify({ cwd: MODDIR || "/" }), name);
      } catch (e) {
        delete window[name];
        resolve({ errno: 1, stdout: "", stderr: String(e) });
      }
    });
  }

  /* Two ways to reach the module, tried in order:
     1. core/bridge.sh — one stable, dash/mksh-safe entry point (v1.0.2+)
     2. the inline bootstrap — keeps v1.0.0 installs working during an update */
  var DATA_DIR = "/data/local/tmp/nulladb";
  // Remember the module dir the manager reported: every command re-uses it, so
  // the bridge is found even when the WebUI runs from a different cwd.
  var MODDIR_HINT = "";
  var DATA = DATA_DIR;                       // kept as an alias for older paths
  // Build the bridge invocation. The shell snippet is assembled from arrays so
  // quoting can never drift: every JS escape here is deliberate and flat.
  // Bridge snippet: pick the first existing core/bridge.sh, THEN exec it once
  // with the caller's arguments. (Executing inside the loop would hand the
  // bridge "$@" before core() has appended the command.)
  var BRIDGE_CANDIDATES = [
    '\"$D/core/bridge.sh\"',
    '\"$D/../core/bridge.sh\"',
    '\"$(pwd)/core/bridge.sh\"',
    '/data/adb/modules/nulladb/core/bridge.sh',
    '\"$AXERONDIR/plugins/nulladb/core/bridge.sh\"',
    '/data/local/tmp/AxManager/plugins/nulladb/core/bridge.sh'
  ].join(" ");
  // Both snippets are built per call, because DATA_DIR and MODDIR_HINT are only
  // known after the first na_status_json answer arrives.
  function bridgeCmd() {
    return 'D=\"' + (MODDIR_HINT || "${MODDIR_PLACEHOLDER}") + '\"; nc=; for c in ' + BRIDGE_CANDIDATES + '; do ' +
      '[ -f \"$c\" ] && { nc=\"$c\"; break; }; done; ' +
      '[ -n \"$nc\" ] || { echo \"Null-ADB: bridge not found\" >&2; exit 2; }; ' +
      'NA_DATA_DIR=\"' + DATA_DIR + '\" exec sh \"$nc\"';
  }

  function coreCmd() {
    return 'D=\"' + (MODDIR_HINT || "${MODDIR_PLACEHOLDER}") + '\"; ' +
    '[ -f "$D/core/lib.sh" ] || D=$(pwd); ' +
    'if [ ! -f "$D/core/lib.sh" ]; then OIFS=$IFS; IFS=:; for p in $PATH; do q=${p%/system/bin}; ' +
    '[ "$q" != "$p" ] && [ -f "$q/core/lib.sh" ] && { D=$q; break; }; done; IFS=$OIFS; fi; ' +
    '[ -f "$D/core/lib.sh" ] || for d in "$AXERONDIR/plugins/nulladb" /data/user_de/0/com.android.shell/axeron/plugins/nulladb ' +
    '/data/local/tmp/AxManager/plugins/nulladb /data/adb/modules/nulladb; do [ -f "$d/core/lib.sh" ] && D=$d && break; done; ' +
    '[ -f "$D/core/lib.sh" ] || { echo "Null-ADB: module not found" >&2; exit 2; }; ' +
    // MODDIR must be set: the file is sourced, so lib.sh cannot use $0 to find
    // the module (that would be the caller's shell snippet, not lib.sh).
    'MODDIR="$D" NA_LIB_SOURCED=1 NA_DATA_DIR="' + DATA_DIR + '" . "$D/core/lib.sh"; ';
  }

  function core(args) {
    return exec(bridgeCmd() + " " + args).then(function (r) {
      if (!r.errno) return r.stdout;
      // fallback: older layout without core/bridge.sh
      return exec(coreCmd() + args).then(function (r2) {
        if (r2.errno) throw new Error(String(r2.stderr || r.stderr || "exit " + r2.errno).trim());
        return r2.stdout;
      });
    });
  }
  function readJson(text) {
    var s = String(text || "").replace(/^\s+/, "");
    var i = s.indexOf("{"), j = s.indexOf("[");
    if (i < 0 || (j >= 0 && j < i)) i = j;
    if (i < 0) return null;
    try { return JSON.parse(s.slice(i)); } catch (e) { return null; }
  }

  /* --------------------------------------------------------------- app state */
  var S = {
    features: {},          // id -> bool
    device: null,
    games: [],
    activeTab: "home",
    recent: [],
    busy: {},
    lastSync: 0
  };

  try {
    MODDIR = (function () {
      var mi = KSU && KSU.moduleInfo ? KSU.moduleInfo() : null;
      if (!mi) return "";
      if (typeof mi === "string") { try { mi = JSON.parse(mi); } catch (e) { return ""; } }
      var d = mi.moduleDir || mi.dir || "";
      return typeof d === "object" ? String(d.path || d.absolutePath || "") : String(d || "");
    })();
    // bridgeCmd()/coreCmd() read this instead of a template placeholder
    MODDIR_HINT = MODDIR || "";
  } catch (e) {}

  /* ------------------------------------------------------------ persistence */
  function saveLocal() {
    try { localStorage.setItem("na.features", JSON.stringify(S.features)); } catch (e) {}
    try { localStorage.setItem("na.recent", JSON.stringify(S.recent)); } catch (e) {}
  }
  function loadLocal() {
    try {
      var f = JSON.parse(localStorage.getItem("na.features") || "{}");
      if (f && typeof f === "object") S.features = f;
    } catch (e) {}
    try { var r = JSON.parse(localStorage.getItem("na.recent") || "[]"); if (r instanceof Array) S.recent = r; } catch (e) {}
  }

  /* -------------------------------------------------------------- data pull */
  function applyStatus(st) {
    if (!st) return false;
    if (st.features && typeof st.features === "object") S.features = st.features;
    if (st.games instanceof Array) S.games = st.games;
    if (st.version) { VER = "v" + st.version; }
    if (st.data) { DATA = st.data; DATA_DIR = st.data; }
    S.lastSync = Date.now();
    saveLocal();
    return true;
  }

  function syncAll(showSpin) {
    if (showSpin === undefined) showSpin = true;
    var btn = $("#syncBtn");
    if (showSpin && btn) btn.classList.add("spinning");
    var jobs = [];

    // 1) instant: the state.json core.sh keeps fresh
    jobs.push(fetch("state.json", { cache: "no-store" })
      .then(function (r) { return r.ok ? r.json() : null; })
      .then(function (j) { applyStatus(j); })
      .catch(function () {}));

    // 2) authoritative: ask the core directly
    jobs.push(core("na_status_json").then(function (o) { applyStatus(readJson(o)); }).catch(function () {}));
    jobs.push(core("na_device_json").then(function (o) {
      var d = readJson(o);
      if (d) { S.device = d; if (d.ver) VER = "v" + d.ver; if (d.data) { DATA = d.data; DATA_DIR = d.data; } }
    }).catch(function () {}));
    jobs.push(core("na_games_list").then(function (o) {
      var g = String(o || "").split("\n").filter(Boolean);
      if (g.length) S.games = g;
    }).catch(function () {}));

    return Promise.all(jobs).then(function () {
      if (btn) btn.classList.remove("spinning");
      S.lastSync = Date.now();
      renderAll();
      return true;
    });
  }

  function syncDevice() {
    return core("na_device_json").then(function (o) {
      var d = readJson(o);
      if (d) { S.device = d; renderHero(); renderDevice(); }
    }).catch(function () {});
  }

  /* ------------------------------------------------------------------ toggles */
  function exclusivePartners(id) {
    var out = [];
    C.exclusive.forEach(function (pair) {
      if (pair[0] === id) out.push(pair[1]);
      if (pair[1] === id) out.push(pair[0]);
    });
    return out;
  }

  function setFeature(id, on, silent) {
    if (S.busy[id]) return Promise.resolve();
    S.busy[id] = true;
    paintRow(id, on);              // optimistic
    haptic(10);
    if (!HAS_KSU) {
      S.features[id] = !!on;
      touchRecent(id);
      delete S.busy[id];
      saveLocal();
      renderAll();
      if (!silent) toast(on ? C.info(id).label + " on (preview)" : C.info(id).label + " off (preview)");
      return Promise.resolve();
    }
    return core((on ? "na_feature_on " : "na_feature_off ") + id)
      .then(function () {
        S.features[id] = !!on;
        if (on) {
          var partners = exclusivePartners(id);
          var chain = Promise.resolve();
          partners.forEach(function (p) {
            if (S.features[p]) {
              chain = chain.then(function () {
                return core("na_feature_off " + p).then(function () { S.features[p] = false; });
              });
            }
          });
          return chain;
        }
      })
      .then(function () {
        touchRecent(id);
        S.busy[id] = false;
        saveLocal();
        if (!silent) toast(on ? C.info(id).label + " enabled" : C.info(id).label + " disabled");
        renderAll();
      })
      .catch(function (e) {
        S.busy[id] = false;
        S.features[id] = !on;    // roll back
        paintRow(id, !on);
        renderAll();
        var msg = String(e && e.message || e).replace(/\s+/g, " ").trim();
        if (/needs root|exit 2|permission/i.test(msg)) toast("This switch needs root", true);
        else if (/not found|No such file/i.test(msg)) toast("Module files missing — reinstall Null-ADB", true);
        else toast("Failed: " + (msg.slice(0, 80) || "unknown error"), true);
        if (window.console && console.warn) console.warn("[Null-ADB]", msg);
      });
  }

  function touchRecent(id) {
    S.recent = [id].concat(S.recent.filter(function (x) { return x !== id; })).slice(0, 4);
    saveLocal();
  }

  /* ------------------------------------------------------------------ presets */
  function applyPreset(name) {
    haptic(18);
    if (!HAS_KSU) {
      toast("Preset " + name + " (preview)");
      return;
    }
    toast("Applying " + name + "…");
    core("na_preset_apply " + name)
      .then(function () { return syncAll(false); })
      .then(function () { toast(name.charAt(0).toUpperCase() + name.slice(1) + " profile applied"); })
      .catch(function (e) { toast("Preset failed: " + (e.message || e), true); });
  }

  function oneShot(label, script) {
    haptic(14);
    if (!HAS_KSU) { toast(label + " (preview)"); return; }
    toast(label + "…");
    core(script).then(function () { return syncAll(false); })
      .then(function () { toast(label + " done"); })
      .catch(function (e) { toast(label + " failed", true); });
  }

  function restoreAll() {
    if (!confirm("Restore every value Null-ADB touched back to its original?\n\nAll switches turn off.")) return;
    haptic(24);
    if (!HAS_KSU) { S.features = {}; renderAll(); toast("Restored (preview)"); return; }
    $("#restoreBtn").disabled = true;
    core("na_restore_all")
      .then(function () { S.features = {}; saveLocal(); return syncAll(false); })
      .then(function () { $("#restoreBtn").disabled = false; toast("Everything restored"); })
      .catch(function () { $("#restoreBtn").disabled = false; toast("Restore failed", true); });
  }

  /* ------------------------------------------------------------- rendering: hero */
  function pct(a, b) { return b > 0 ? Math.round((a / b) * 100) : 0; }

  function renderHero() {
    if (!S.device && !HAS_KSU) S.device = demoDevice();
    var d = S.device || {};
    var onCount = Object.keys(S.features).filter(function (k) { return S.features[k]; }).length;
    var pill = $("#statusPill"), txt = $("#statusText");

    if (onCount > 0) { pill.classList.add("on"); txt.textContent = "Active · " + onCount + " on"; }
    else { pill.classList.remove("on"); txt.textContent = "Standby"; }
    pill.classList.remove("busy");
    $("#hero").classList.toggle("is-live", onCount > 0);
    $("#heroMode").textContent = d.root ? "ROOT" : (d.cap && d.cap.settings ? "SHELL" : "LIMITED");

    // memory ring
    var ram = +d.ram || 0, avail = +d.avail || 0;
    var used = Math.max(0, ram - avail);
    var usedPct = pct(used, ram);
    var arc = $("#ramArc");
    if (arc) arc.setAttribute("stroke-dasharray", Math.min(100, usedPct) + " 100");
    $("#ramValue").innerHTML = (ram ? usedPct : "—") + "<small>" + (ram ? "%" : "") + "</small>";
    $("#ramSub").textContent = ram ? (avail / 1024).toFixed(1) + " GB free of " + (ram / 1024).toFixed(1) + " GB" : "reading memory…";

    $("#statCpu").textContent = d.load != null ? d.load + "%" : "—";
    var tcell = $('.hstat[data-k="temp"]');
    $("#statTemp").textContent = d.temp ? d.temp + "°" : "—";
    tcell.classList.toggle("hot", (+d.temp || 0) >= 42);
    $("#statHz").textContent = d.hz ? Math.round(d.hz) + "Hz" : "—";
    var bcell = $('.hstat[data-k="bat"]');
    $("#statBat").textContent = d.battery != null && d.battery !== "" ? d.battery + "%" : "—";
    bcell.classList.toggle("low", (+d.battery || 100) <= 20);

    $("#devModel").textContent = d.model ? d.brand + " " + d.model : "Device";
    $("#devAndroid").textContent = d.android ? "Android " + d.android + " · API " + d.sdk : "—";

    $("#verText").textContent = VER;
    $("#footVer").textContent = VER;
    $("#aboutVer").textContent = VER;
  }

  /* Sakura petals in the hero — the animated banner's motion, carried into the
     WebUI. Deliberately few (8) and transform-only so a mid-range phone holds
     frame rate. Skipped entirely when the user asks for reduced motion. */
  function renderPetals() {
    var box = $("#heroSakura");
    if (!box || box.childNodes.length) return;
    var calm = false;
    try {
      calm = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    } catch (e) {}
    if (calm) { box.style.display = "none"; return; }
    var html = "";
    for (var i = 0; i < 8; i++) {
      var dur = 9 + (i % 4) * 3.2;                 // 9 – 18.6 s
      var delay = "-" + (1.4 + i * 2.15).toFixed(2);   // start mid-flight
      var left = 6 + (i * 11.8) % 88;              // spread across the card
      var size = i % 3 === 0 ? 1.25 : (i % 3 === 1 ? 1 : 0.8);
      html += '<i style="left:' + left.toFixed(1) + "%;animation-duration:" + dur.toFixed(1) +
        "s;animation-delay:" + delay + "s;transform:scale(" + size + ")";
      if (i % 2) html += ";filter:hue-rotate(-12deg)";
      html += '"></i>';
    }
    box.innerHTML = html;
  }

  function renderTicks() {
    var g = $("#coreTicks");
    if (!g || g.childNodes.length) return;
    var cx = 110, cy = 110, r1 = 86, r2 = 90, html = "";
    for (var i = 0; i < 60; i++) {
      var a = (i / 60) * Math.PI * 2 - Math.PI / 2;
      var long = i % 5 === 0;
      html += '<line x1="' + (cx + Math.cos(a) * r1).toFixed(1) + '" y1="' + (cy + Math.sin(a) * r1).toFixed(1) +
        '" x2="' + (cx + Math.cos(a) * r2).toFixed(1) + '" y2="' + (cy + Math.sin(a) * r2).toFixed(1) +
        '"' + (long ? ' style="stroke:rgba(122,150,205,.45)"' : "") + "/>";
    }
    g.innerHTML = html;
  }

  /* ---------------------------------------------------- rendering: feature rows */
  function featureRow(id) {
    var f = C.info(id);
    var rootNeeded = /^gpu\.|^sys\.log$|^sys\.dither$|^sys\.tuning$/.test(id);
    var row = el("div", "row risk" + f.risk + (S.features[id] ? " on" : ""));
    row.dataset.id = id;
    row.innerHTML =
      '<div class="row-icon">' + icon(f.icon) + "</div>" +
      '<div class="row-text"><div class="row-title">' + esc(f.label) +
      (rootNeeded ? ' <span class="badge-root">ROOT</span>' : "") + "</div>" +
      '<div class="row-desc">' + esc(f.desc || "") + "</div></div>" +
      '<button class="row-info" aria-label="Details">i</button>' +
      '<button class="sw' + (S.features[id] ? " on" : "") + '" role="switch" aria-checked="' + !!S.features[id] +
      '" aria-label="' + esc(f.label) + '"><i></i></button>';

    $(".sw", row).addEventListener("click", function (e) {
      e.stopPropagation();
      setFeature(id, !S.features[id]);
    });
    $(".row-info", row).addEventListener("click", function (e) { e.stopPropagation(); openSheet(id); });
    row.addEventListener("click", function () { openSheet(id); });
    return row;
  }

  function paintRow(id, on) {
    var rows = $$('.row[data-id="' + id + '"]');
    rows.forEach(function (row) {
      row.classList.toggle("on", !!on);
      var sw = $(".sw", row);
      if (sw) {
        sw.classList.toggle("on", !!on);
        sw.setAttribute("aria-checked", !!on);
        sw.classList.add("busy");
        setTimeout(function () { sw.classList.remove("busy"); }, 420);
      }
    });
  }

  function actionRow(id, label, iconName, runLabel, fn) {
    var row = el("div", "row action");
    row.innerHTML = '<div class="row-icon">' + icon(iconName) + "</div>" +
      '<div class="row-text"><div class="row-title">' + esc(label) + "</div>" +
      '<div class="row-desc">' + esc(C.info(id).desc || "") + "</div></div>" +
      '<button class="go">' + esc(runLabel) + "</button>";
    $(".go", row).addEventListener("click", function (e) { e.stopPropagation(); fn(); });
    return row;
  }

  function idsInGroup(groupId) {
    return Object.keys(C.features).filter(function (id) { return C.groupOf(id) === groupId; });
  }

  /* ---------------------------------------------------- rendering: panels */
  function renderPanel(panelId, groupId) {
    var panel = $("#panel-" + panelId);
    if (!panel) return;
    var g = C.groups.filter(function (x) { return x.id === groupId; })[0];
    if (!g || !groupId) return;              // device / home panels are static markup
    var ids = idsInGroup(groupId);
    var on = ids.filter(function (i) { return S.features[i]; }).length;

    panel.innerHTML = "";
    var head = el("div", "section-head");
    head.innerHTML = "<h2>" + esc(g.label) + "</h2><span class='section-sub'>" + on + " / " + ids.length + " active</span>";
    panel.appendChild(head);

    var blurb = el("p", "prose");
    blurb.style.margin = "0 2px 14px";
    blurb.textContent = g.blurb + (groupId === "graphics" ? " — these need root; without it they are skipped cleanly." : "");
    panel.appendChild(blurb);

    var list = el("div", "rows");
    ids.forEach(function (id) { list.appendChild(featureRow(id)); });
    panel.appendChild(list);

    // one-shot actions live at the bottom of their group
    var extras = el("div", "rows");
    extras.style.marginTop = "12px";
    if (groupId === "gaming") {
      extras.appendChild(actionRow("game.fps", "Clean caches", "trim", "Run", function () {
        oneShot("Memory clean", "na_trim_now; echo ok");
      }));
      extras.appendChild(gameFpsRow());
    }
    if (groupId === "system") {
      extras.appendChild(actionRow("sys.trim", "Deep clean", "disc", "Run", function () {
        oneShot("Deep clean", "na_clean_now; echo ok");
      }));
    }
    if (groupId === "interface") {
      extras.appendChild(actionRow("ui.hzmax", "Lock max refresh", "hz", "Run", function () {
        oneShot("Max refresh", "na_apply_hzmax; echo ok");
      }));
    }
    if (extras.childNodes.length) panel.appendChild(extras);
  }

  function gameFpsRow() {
    var row = el("div", "row action");
    var on = !!S.features["game.fps"];
    row.innerHTML = '<div class="row-icon">' + icon("fps") + "</div>" +
      '<div class="row-text"><div class="row-title">Frame-rate holder</div>' +
      '<div class="row-desc">' + (on ? "Running — re-asserts Game Mode while a game is open." : "Start the loop that holds your target FPS in game.") + "</div></div>" +
      '<button class="go">' + (on ? "Stop" : "Start") + "</button>";
    $(".go", row).addEventListener("click", function () {
      setFeature("game.fps", !on);
    });
    return row;
  }

  /* ---------------------------------------------------- rendering: overview */
  // preview-only snapshot so the dashboard is meaningful without a shell
  function demoDevice() {
    return { model: "Pixel 8 Pro", brand: "Google", android: "14", sdk: 34, abi: "arm64-v8a",
      cores: 9, ram: 12288, avail: 4812, battery: 76, battemp: 305, hz: 120, load: 23, temp: 38,
      gpu: "Immortalis-G715", build: "UQ1A.240205.002", uptime: 83821, root: false,
      cap: { settings: true, cmd: true, devcfg: true }, data: DATA, ver: "1.0.1" };
  }
  function renderOverview() {
    var ids = Object.keys(C.features);
    var on = ids.filter(function (i) { return S.features[i]; }).length;
    $("#overviewCount").textContent = on + " / " + ids.length + " active";

    var wrap = $("#groupProgress");
    wrap.innerHTML = "";
    C.groups.forEach(function (g) {
      var gids = idsInGroup(g.id);
      var gon = gids.filter(function (i) { return S.features[i]; }).length;
      var cell = el("div", "gprog " + g.id);
      cell.innerHTML = '<div class="gprog-top"><span class="gprog-name">' + icon(g.icon) + esc(g.label) +
        '</span><span class="gprog-count">' + gon + "/" + gids.length + "</span></div>" +
        '<div class="gprog-bar"><i></i></div>';
      $(".gprog-bar i", cell).style.width = (gids.length ? (gon / gids.length) * 100 : 0) + "%";
      cell.addEventListener("click", function () {
        var tab = C.allTabs().filter(function (t) { return t.panel === g.id; })[0];
        if (tab) go(tab.id);
      });
      wrap.appendChild(cell);
    });

    var quickRows = $("#quickRows");
    if (quickRows) {
      quickRows.innerHTML = "";
      ["ui.anim05", "ui.hzmax", "game.mode", "net.dns"].forEach(function (id) {
        quickRows.appendChild(featureRow(id));
      });
    }

    var recent = $("#recentList");
    recent.innerHTML = "";
    if (!S.recent.length) {
      recent.appendChild(el("p", "empty", "Nothing yet — flip a switch below."));
    } else {
      S.recent.forEach(function (id) {
        if (!C.features[id]) return;
        recent.appendChild(featureRow(id));
      });
    }
  }

  /* ---------------------------------------------------- rendering: device tab */
  function renderBackups() {
    var box = $("#backupList");
    if (!box) return;
    core("na_backup_json").then(function (o) {
      var b = readJson(o);
      if (!b) return;
      box.innerHTML = '<div class="kv"><span>Recorded originals</span><b>' + b.count + "</b></div>" +
        '<div class="kv"><span>Store</span><code>' + esc(b.dir) + "</code></div>" +
        (b.keys && b.keys.length
          ? '<div class="cap-list" style="margin-top:10px">' + b.keys.slice(0, 8).map(function (k) {
              return '<div class="cap"><span>' + esc(k) + "</span></div>";
            }).join("") + (b.keys.length > 8 ? '<div class="cap"><span>+' + (b.keys.length - 8) + " more</span></div>" : "") + "</div>"
          : '<p class="empty">Nothing changed yet — every original is still in place.</p>');
    }).catch(function () {});
  }

  function renderDevice() {
    if (!S.device && !HAS_KSU) S.device = demoDevice();
    var d = S.device || {};
    var grid = $("#deviceGrid");
    if (!grid) return;
    var cells = [
      ["Model", (d.brand ? d.brand + " " : "") + (d.model || "—")],
      ["Android", d.android ? d.android + " · API " + d.sdk : "—"],
      ["Chipset ABI", d.abi || "—"],
      ["CPU cores", d.cores || "—"],
      ["RAM", d.ram ? (d.ram / 1024).toFixed(1) + " GB" : "—"],
      ["Free", d.avail ? (d.avail / 1024).toFixed(1) + " GB" : "—"],
      ["Refresh", d.hz ? Math.round(d.hz) + " Hz" : "—"],
      ["GPU", d.gpu || "—"],
      ["Battery", d.battery != null ? d.battery + "% · " + (d.battemp ? (d.battemp / 10).toFixed(1) + "°C" : "") : "—"],
      ["Build", d.build || "—"]
    ];
    grid.innerHTML = cells.map(function (c) {
      return '<div class="dcell"><span>' + esc(c[0]) + "</span><b>" + esc(c[1]) + "</b></div>";
    }).join("");

    var cap = $("#capList");
    var caps = [["Root", d.root], ["settings", d.cap && d.cap.settings], ["cmd", d.cap && d.cap.cmd], ["device_config", d.cap && d.cap.devcfg]];
    cap.innerHTML = caps.map(function (c) {
      return '<div class="cap"><span>' + esc(c[0]) + "</span><b class='" + (c[1] ? "yes" : "no") + "'>" +
        (c[1] ? "available" : "unavailable") + "</b></div>";
    }).join("");
    $("#devMode").textContent = d.root ? "root mode" : "shell mode";
  }

  /* ------------------------------------------------------------------ search */
  function runSearch(q) {
    var box = $("#searchResults");
    q = (q || "").trim().toLowerCase();
    if (!q) { box.hidden = true; return; }
    box.hidden = false;
    var ids = Object.keys(C.features).filter(function (id) {
      var f = C.info(id);
      return (f.label + " " + f.desc + " " + id).toLowerCase().indexOf(q) >= 0;
    });
    box.innerHTML = '<div class="sr-label">' + ids.length + " match" + (ids.length === 1 ? "" : "es") + "</div>";
    if (!ids.length) { box.appendChild(el("div", "sr-none", "Nothing matches “" + esc(q) + "”")); return; }
    var list = el("div", "rows");
    ids.slice(0, 30).forEach(function (id) { list.appendChild(featureRow(id)); });
    box.appendChild(list);
  }

  /* -------------------------------------------------------------------- sheet */
  function openSheet(id) {
    var f = C.info(id);
    var row = C.features[id] || [f.label, f.icon, 0, ""];
    var rootNeeded = /^gpu\.|^sys\.log$|^sys\.dither$|^sys\.tuning$/.test(id);
    var states = ["Safe · reversible", "Notable · changes behaviour", "Advanced · test per device"];
    var body = $("#sheetBody");
    var on = !!S.features[id];

    body.innerHTML =
      '<div class="sheet-head"><div class="sheet-icon">' + icon(f.icon) + "</div>" +
      '<div><div class="sheet-title">' + esc(f.label) + '</div><div class="sheet-id">' + esc(id) + "</div></div></div>" +
      '<p class="sheet-desc">' + esc(f.desc || "No description.") + "</p>" +
      '<div class="kv"><span>Status</span><b class="' + (on ? "yes" : "no") + '">' + (on ? "Enabled" : "Disabled") + "</b></div>" +
      '<div class="kv"><span>Risk</span><span class="riskbar">' +
        [0, 1, 2].map(function (i) { return '<i class="' + (i <= f.risk ? "on" : "") + '"></i>'; }).join("") +
        "</span></div>" +
      '<div class="kv"><span>Level</span><b>' + states[f.risk] + "</b></div>" +
      '<div class="kv"><span>Root</span><b class="' + (rootNeeded ? "no" : "yes") + '">' + (rootNeeded ? "required" : "not required") + "</b></div>" +
      (id === "game.fps" ? fpsPicker() : "") +
      '<div class="sheet-actions"><button class="btn ghost" id="sheetClose">Close</button>' +
      '<button class="btn ' + (on ? "danger" : "primary") + '" id="sheetToggle">' + (on ? "Turn off" : "Turn on") + "</button></div>" +
      (rootNeeded ? '<div class="sheet-note"><b>Heads up</b> — property switches need root. In shell mode Null-ADB skips them and tells you, instead of failing silently.</div>' : "");

    $("#sheetClose").addEventListener("click", closeSheet);
    $("#sheetToggle").addEventListener("click", function () {
      setFeature(id, !S.features[id]);
      closeSheet();
    });
    if (id === "game.fps") wireFpsPicker();

    $("#sheet").classList.add("open");
    $("#sheet").setAttribute("aria-hidden", "false");
    $("#sheetScrim").classList.add("open");
  }
  function closeSheet() {
    $("#sheet").classList.remove("open");
    $("#sheet").setAttribute("aria-hidden", "true");
    $("#sheetScrim").classList.remove("open");
  }

  function fpsPicker() {
    var targets = [60, 90, 120, 144];
    var cur = 120;
    return '<div class="seg" id="fpsSeg">' + targets.map(function (t) {
      return '<button data-t="' + t + '"' + (t === cur ? ' class="on"' : "") + ">" + t + " Hz</button>";
    }).join("") + "</div>";
  }
  function wireFpsPicker() {
    $$("#fpsSeg button").forEach(function (b) {
      b.addEventListener("click", function () {
        $$("#fpsSeg button").forEach(function (x) { x.classList.remove("on"); });
        b.classList.add("on");
        var t = b.dataset.t;
        haptic(12);
        core("na_fps_start " + t).then(function () { toast("Frame-rate target " + t + " Hz"); }).catch(function () { toast("Could not set target", true); });
      });
    });
  }

  /* -------------------------------------------------------------------- tabs */
  function go(tabId, silent) {
    var tab = C.allTabs().filter(function (t) { return t.id === tabId; })[0];
    if (!tab) return;
    if (tabId === "more") { openMore(); markTab("more"); if (!silent) haptic(6); return; }
    S.activeTab = tabId;
    if (!silent) haptic(6);
    $$(".tab-panel").forEach(function (p) { p.classList.remove("is-active"); });
    var panel = $("#panel-" + tabId);
    if (panel) {
      panel.classList.add("is-active");
      // one-shot entrance: re-rendering after a toggle must not replay it
      panel.classList.add("just-in");
      clearTimeout(panel._justIn);
      panel._justIn = setTimeout(function () { panel.classList.remove("just-in"); }, 640);
    }
    markTab(tabId);
    closeMore();
    $("#searchResults").hidden = true;
    $("#searchbar").hidden = true;
    if (!silent) window.scrollTo({ top: 0, behavior: "smooth" });
  }

  function markTab(tabId) {
    // a panel opened from the More sheet keeps "More" lit
    var inMore = C.moreTabs.some(function (t) { return t.id === tabId; });
    $$(".tabbtn").forEach(function (b) {
      b.classList.toggle("on", b.dataset.tab === (inMore ? "more" : tabId));
    });
  }

  function openMore() {
    var ids = C.moreTabs;
    var body = $("#sheetBody");
    body.innerHTML = '<div class="sheet-head"><div class="sheet-icon">' + icon("layers") + "</div>" +
      '<div><div class="sheet-title">More tools</div><div class="sheet-id">' + ids.length +
      " sections · " + Object.keys(C.features).length + " switches</div></div></div>" +
      '<div class="rows" id="moreRows">' + ids.map(function (t) {
        var n = idsInGroup(t.panel).length;
        var on = idsInGroup(t.panel).filter(function (i) { return S.features[i]; }).length;
        return '<button class="row more-row" data-goto="' + t.id + '">' +
          '<div class="row-icon">' + icon(t.icon) + "</div>" +
          '<div class="row-text"><div class="row-title">' + esc(t.label) + "</div>" +
          '<div class="row-desc">' + esc(t.hint) + "</div></div>" +
          '<span class="more-count">' + on + "/" + n + "</span></button>";
      }).join("") + "</div>";
    $$("#moreRows [data-goto]").forEach(function (b) {
      b.addEventListener("click", function () { go(b.dataset.goto); });
    });
    $("#sheet").classList.add("open");
    $("#sheet").setAttribute("aria-hidden", "false");
    $("#sheetScrim").classList.add("open");
  }
  function closeMore() {
    if ($("#sheet").classList.contains("open") && $("#moreRows")) closeSheet();
  }

  function renderTabbar() {
    var bar = $("#tabbar");
    bar.innerHTML = "";
    C.tabs.forEach(function (t) {
      var b = el("button", "tabbtn" + (t.id === S.activeTab ? " on" : ""));
      b.dataset.tab = t.id;
      b.innerHTML = icon(t.icon) + "<span>" + esc(t.label) + "</span>";
      b.addEventListener("click", function () { go(t.id); });
      bar.appendChild(b);
    });
  }

  /* ------------------------------------------------------------------- render */
  function renderAll() {
    renderHero();
    renderOverview();
    C.allTabs().forEach(function (tab) {
      if (tab.panel) renderPanel(tab.id, tab.panel);
    });
    renderDevice();
    if (S.activeTab === "device") renderBackups();
    var q = $("#searchInput").value;
    if (!$("#searchResults").hidden && q) runSearch(q);
  }

  /* --------------------------------------------------------------- bootstrap */
  function wireChrome() {
    $("#searchBtn").addEventListener("click", function () {
      var bar = $("#searchbar");
      bar.hidden = !bar.hidden;
      if (!bar.hidden) setTimeout(function () { $("#searchInput").focus(); }, 60);
      else { $("#searchResults").hidden = true; }
    });
    $("#searchClose").addEventListener("click", function () {
      $("#searchbar").hidden = true;
      $("#searchResults").hidden = true;
      $("#searchInput").value = "";
    });
    $("#searchInput").addEventListener("input", function (e) { runSearch(e.target.value); });
    $("#syncBtn").addEventListener("click", function () { syncAll(true).then(function () { toast("Synced"); }); });
    $("#restoreBtn").addEventListener("click", restoreAll);
    $("#sheetScrim").addEventListener("click", closeSheet);
    $("#logoBtn").addEventListener("click", function () {
      haptic(6);
      toast("Null-ADB " + VER + " · by Gab");
    });

    $$(".quick-btn").forEach(function (b) {
      b.addEventListener("click", function () {
        var act = b.dataset.act;
        if (act === "preset") applyPreset(b.dataset.preset);
        if (act === "clean") oneShot("Memory clean", "na_trim_now; na_clean_now; echo ok");
      });
    });
    $$("[data-jump]").forEach(function (b) {
      b.addEventListener("click", function () { go("perf"); });
    });

    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape") { closeSheet(); $("#searchbar").hidden = true; $("#searchResults").hidden = true; }
    });

    // pause ambient animation when the WebUI is backgrounded
    document.addEventListener("visibilitychange", function () {
      document.body.classList.toggle("is-idle", document.hidden);
    });
  }

  function demoStates() {
    var demo = {};
    ["perf.sustained", "perf.usap", "perf.compaction", "perf.cached", "ui.anim05", "ui.blur",
     "ui.hzmax", "ui.touch", "game.mode", "game.fps", "game.jank", "bat.adaptive", "bat.wifi",
     "net.wifi", "net.dns", "sys.trim"].forEach(function (k) { demo[k] = true; });
    return demo;
  }

  function boot() {
    renderTicks();
    renderPetals();
    loadLocal();
    if (/[?&]demo(=|&|$)/.test(location.search)) {
      S.features = demoStates();
      S.recent = ["ui.anim05", "game.fps", "net.dns", "ui.hzmax"];
    }
    if (/[?&]tab=([a-z]+)/.test(location.search)) {
      var m = location.search.match(/[?&]tab=([a-z]+)/);
      if (m && C.allTabs().some(function (t) { return t.id === m[1]; })) S.activeTab = m[1];
    }
    wireChrome();
    renderTabbar();
    go(S.activeTab, true);
    renderAll();
    syncAll(false).then(function () {
      renderAll();
      if (!HAS_KSU) {
        var sub = $("#splashSub");
        if (sub) sub.textContent = "preview mode · no shell attached";
        setTimeout(function () { toast("Preview mode — switches are not written"); }, 1500);
      }
    });
    setTimeout(function () {
      $("#splash").classList.add("gone");
      setTimeout(function () { var s = $("#splash"); if (s && s.parentNode) s.parentNode.removeChild(s); }, 700);
    }, HAS_KSU ? 700 : 1100);

    // live stats: refresh while visible, slow down when hidden
    setInterval(function () {
      if (document.hidden) return;
      if (S.activeTab === "home" || S.activeTab === "device") syncDevice();
    }, 5000);
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", boot);
  else boot();
})();
