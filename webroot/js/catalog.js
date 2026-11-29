/* ===========================================================================
 * Null-ADB — feature catalog (presentation layer)
 * Author & Developer: Gab
 *
 * One entry per id in core/lib.sh na_registry(). The shell remains the single
 * source of truth for *what* a switch does; this file only decides how it is
 * presented, grouped and ordered. Missing entries fall back to the raw id.
 * ========================================================================= */
(function (w) {
  "use strict";

  // 24×24 outline glyphs — stroke uses currentColor, no network needed
  var I = {
    bolt:     '<path d="M13 2L4.5 13.5H11L10 22l8.5-11.5H12z"/>',
    gauge:    '<path d="M12 14l4-4"/><path d="M3.5 17a9 9 0 1 1 17 0"/><circle cx="12" cy="17" r="1.4"/>',
    clock:    '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3.2 2"/>',
    window:   '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 9h18"/>',
    layers:   '<path d="M12 3l9 5-9 5-9-5z"/><path d="M3 13l9 5 9-5"/>',
    memory:   '<rect x="3" y="6" width="18" height="12" rx="2"/><path d="M7 6V3M12 6V3M17 6V3M7 21v-3M12 21v-3M17 21v-3"/>',
    compact:  '<path d="M4 12h16M8 8l-4 4 4 4M16 8l4 4-4 4"/>',
    ghost:    '<path d="M5 21V9a7 7 0 0 1 14 0v12l-3.5-2.5L12 21l-3.5-2.5z"/>',
    trace:    '<path d="M3 18l5-6 4 3 6-9"/><circle cx="21" cy="6" r="1.6"/>',
    standby:  '<path d="M20 14.5A8 8 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5z"/>',
    gears:    '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M19.1 4.9L17 7M7 17l-2.1 2.1"/>',
    async:    '<path d="M4 7h9M4 12h13M4 17h6"/><path d="M17 15l3 3-3 3"/>',
    previous: '<path d="M6 4v16"/><path d="M20 5l-9 7 9 7z"/>',
    renderer: '<path d="M12 3l2 5 5 2-5 2-2 5-2-5-5-2 5-2z"/><path d="M19 16l.8 2 2 .8-2 .8-.8 2-.8-2-2-.8 2-.8z"/>',
    vsync:    '<path d="M3 12h4l2-5 4 10 2-5h6"/>',
    threads:  '<path d="M4 6h16M4 12h10M4 18h16"/><circle cx="18" cy="12" r="2"/>',
    tracing:  '<path d="M4 20L20 4"/><rect x="4" y="4" width="16" height="16" rx="3" opacity=".55"/>',
    overlay:  '<rect x="3" y="3" width="18" height="18" rx="3"/><path d="M7 15l3-3 2.5 2L17 9"/>',
    debug:    '<path d="M4 20L20 4"/><path d="M9 15v-3M13 15V9M17 15v-4"/>',
    vr:       '<rect x="2" y="7" width="20" height="10" rx="4"/><circle cx="8" cy="12" r="2"/><circle cx="16" cy="12" r="2"/>',
    dark:     '<path d="M20 14.5A8 8 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5z"/><path d="M15 3l.7 1.8 1.8.7-1.8.7L15 8l-.7-1.8-1.8-.7 1.8-.7z"/>',
    anim:     '<path d="M3 12a9 9 0 1 0 3-6.7"/><path d="M3 3v5h5"/><circle cx="12" cy="12" r="2.4"/>',
    anim0:    '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M8 9l4 3-4 3z"/>',
    blur:     '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.5 1.5M17.5 17.5L19 19M19 5l-1.5 1.5M6.5 17.5L5 19"/>',
    bubble:   '<circle cx="9" cy="10" r="5"/><circle cx="16" cy="15" r="4"/>',
    dot:      '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="6.5" r="1.2" fill="currentColor" stroke="none"/>',
    select:   '<path d="M4 4l7 16 2-6 6-2z"/>',
    spell:    '<path d="M4 17l5-9 5 9M6 14h6"/><path d="M15 7l1.2 2.4L19 10l-2.2 1.2L15 14l-1.2-2.8L11.5 10l2.3-.6z"/>',
    led:      '<circle cx="12" cy="12" r="4"/><path d="M12 2v3M12 19v3M4 12H1M23 12h-3M5.6 5.6L7.8 7.8M16.2 16.2l2.2 2.2M18.4 5.6l-2.2 2.2M7.8 16.2l-2.2 2.2"/>',
    sound:    '<path d="M4 10v4h3l5 4V6L7 10z"/><path d="M16 9a4 4 0 0 1 0 6"/>',
    touch:    '<path d="M9 11V5.5a1.8 1.8 0 0 1 3.6 0V11"/><path d="M12.6 11V9.2a1.8 1.8 0 0 1 3.6 0V12"/><path d="M16.2 12v-1a1.8 1.8 0 0 1 3.6 0v4.5A6.5 6.5 0 0 1 13.3 22H12a6 6 0 0 1-5.2-3L4.5 15a1.9 1.9 0 0 1 3.2-2L9 15"/>',
    hz:       '<rect x="3" y="4" width="18" height="13" rx="2"/><path d="M8 21h8M7 13l3-4 3 3 4-6"/>',
    gamepad:  '<rect x="2" y="7" width="20" height="11" rx="5"/><path d="M7 11v3M5.5 12.5h3M15 11l3 3M18 11l-3 3"/>',
    joystick: '<circle cx="12" cy="8" r="3"/><path d="M12 11v6M8 21h8M9 17h6"/>',
    jank:     '<path d="M3 12h4l2 4 3-9 2 6 2-3h5"/>',
    finish:   '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M8 12h8"/>',
    fps:      '<path d="M12 3a9 9 0 1 0 9 9"/><path d="M12 12l5-5"/><path d="M21 3v5h-5"/>',
    scan:     '<path d="M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3"/><path d="M4 12h16"/>',
    battery:  '<rect x="2" y="7" width="17" height="10" rx="2"/><path d="M22 11v2"/><rect x="5" y="10" width="5" height="4" rx="1" fill="currentColor" stroke="none"/>',
    leaf:     '<path d="M20 4c-9 0-14 4-14 10a6 6 0 0 0 6 6c6 0 8-7 8-16z"/><path d="M4 21c1-5 4-8 8-10"/>',
    moon:     '<path d="M20 14.5A8 8 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5z"/>',
    eye:      '<path d="M2 12s3.5-6 10-6 10 6 10 6-3.5 6-10 6-10-6-10-6z"/><circle cx="12" cy="12" r="2.6"/>',
    wifi:     '<path d="M2.5 9a14 14 0 0 1 19 0M6 12.5a9 9 0 0 1 12 0M9.5 16a4.5 4.5 0 0 1 5 0"/><circle cx="12" cy="19.5" r="1.1" fill="currentColor" stroke="none"/>',
    chart:    '<path d="M4 20V8M10 20V4M16 20v-7M22 20H2"/>',
    dns:      '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3.5 3 14.5 0 18M12 3c-3 3.5-3 14.5 0 18"/>',
    ble:      '<path d="M7 7l10 10-5 4V3l5 4z"/>',
    logs:     '<path d="M4 5h16M4 10h10M4 15h16M4 20h7"/><path d="M18 10l2 2-2 2"/>',
    verify:   '<path d="M12 3l7 3v6c0 5-3.5 8-7 9-3.5-1-7-4-7-9V6z"/><path d="M9 12l2 2 4-4"/>',
    disc:     '<ellipse cx="12" cy="6" rx="8" ry="3"/><path d="M4 6v6c0 1.7 3.6 3 8 3s8-1.3 8-3V6"/><path d="M4 12v6c0 1.7 3.6 3 8 3s8-1.3 8-3v-6"/>',
    dither:   '<circle cx="12" cy="12" r="8"/><path d="M6 8h.01M10 6h.01M14 6h.01M18 8h.01M18 16h.01M14 18h.01M10 18h.01M6 16h.01"/>',
    tuning:   '<path d="M4 6h10M18 6h2M4 12h4M12 12h8M4 18h12M20 18h0"/><circle cx="16" cy="6" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="18" cy="18" r="2"/>',
    text:     '<path d="M5 6h14M12 6v13M9 19h6"/>',
    shield:   '<path d="M12 3l7 3v6c0 5-3.5 8-7 9-3.5-1-7-4-7-9V6z"/>',
    rocket:   '<path d="M5 15c-1 3 0 5 0 5s2 1 5 0"/><path d="M14 4c3 0 6 3 6 6-3 5-9 9-11 9l-4-4C7 13 11 7 14 4z"/><circle cx="14.5" cy="9.5" r="1.6"/>'
  };

  // prefix = the namespace used by core/lib.sh na_registry() ids
  var GROUPS = [
    { id: "performance", prefix: "perf", label: "Performance", icon: "gauge",    blurb: "Scheduler, memory & process behaviour" },
    { id: "graphics",    prefix: "gpu",  label: "Graphics",    icon: "renderer", blurb: "Renderer & GPU pipelines (needs root)" },
    { id: "interface",   prefix: "ui",   label: "Interface",   icon: "window",   blurb: "Animations, blur & touch response" },
    { id: "gaming",      prefix: "game", label: "Gaming",      icon: "gamepad",  blurb: "Game Mode, frame-rate holder & jank" },
    { id: "battery",     prefix: "bat",  label: "Battery",     icon: "battery",  blurb: "Doze, adaptive battery & radio sleep" },
    { id: "network",     prefix: "net",  label: "Network",     icon: "wifi",     blurb: "Wi-Fi, private DNS & radio scans" },
    { id: "system",      prefix: "sys",  label: "System",      icon: "gears",    blurb: "Logging, verifier & tuning flags" }
  ];
  var PREFIX = {};
  GROUPS.forEach(function (g) { PREFIX[g.prefix] = g.id; });

  // id: [label, icon, risk(0 safe · 1 notable · 2 advanced), root(optional override)]
  var F = {
    "perf.sustained":  ["Sustained performance",   "bolt",     1, "Holds CPU clocks steady instead of throttling after a few minutes of load."],
    "perf.scheduler":  ["CPU load threshold",      "gauge",    0, "Lets the scheduler push harder before it starts migrating work away."],
    "perf.settle":     ["Background settle 0ms",   "clock",    0, "Removes the delay Android waits before backgrounding an app."],
    "perf.grace":      ["FGS grace window",        "window",   0, "Gives foreground services a full minute before they are demoted."],
    "perf.cached":     ["Keep 64 cached apps",     "layers",   0, "Keeps more apps warm in the background so switching back is instant."],
    "perf.usap":       ["USAP process pool",       "memory",   0, "Pre-forks processes so app launches skip the slow fork step."],
    "perf.compaction": ["Heap compaction",         "compact",  0, "Reclaims heap pages in place instead of killing and restarting apps."],
    "perf.phantom":    ["No phantom killer",       "ghost",    0, "Stops Android 12+ from killing child processes of your apps."],
    "perf.atrace":     ["Disable CPU tracing",     "trace",    0, "Turns off tracing that quietly costs CPU in the background."],
    "perf.standby":    ["App standby off",         "standby",  0, "App standby normally starves background apps — this disables it."],
    "perf.priority":   ["Render thread priority",  "threads",  0, "Gives the render thread a high-priority scheduling class."],
    "perf.async":      ["Async process start",     "async",    0, "Starts new processes asynchronously during app launch."],
    "perf.previous":   ["Keep previous activity",  "previous", 0, "Keeps the previous activity alive longer so back is instant."],

    "gpu.renderer":    ["Force Skia GL",           "renderer", 2, "Forces Skia GL instead of the Vulkan path. Devices vary — test it."],
    "gpu.vsync":       ["GPU forced vsync",        "vsync",    2, "Moves vsync handling to the GPU. Lower latency, but can tear on some panels."],
    "gpu.multithread": ["Multithread render",      "threads",  2, "Splits render-engine work across threads. Advanced."],
    "gpu.tracing":     ["GPU tracing off",         "tracing",  1, "Disables GPU completion tracing used by debugging tools."],
    "gpu.layers":      ["Hide layer debug",        "overlay",  1, "Hides the HWUI layer-update rectangles used by developers."],
    "gpu.overdraw":    ["Overdraw debug off",      "debug",    1, "Disables overdraw debug rendering (pink/green/blue overlays)."],
    "gpu.debuglayers": ["GPU debug layers off",    "debug",    1, "Drops Vulkan/GLES debug layers that slow down every frame."],
    "gpu.vrflinger":   ["VR flinger off",          "vr",       2, "Disables the VR flinger path — useful on phones with broken VR hooks."],
    "gpu.forcedark":   ["Force dark off",          "dark",     1, "Stops HWUI from force-inverting colors in apps without dark mode."],

    "ui.anim05":       ["Halve animations",        "anim",     0, "Window, transition and animator scale 0.5× — feels twice as fast."],
    "ui.anim0":        ["No animations",           "anim0",    0, "All three scales 0 — instant transitions, zero animation frames."],
    "ui.blur":         ["Window blur off",         "blur",     0, "Removes window blur, and the GPU cost that comes with it."],
    "ui.bubbles":      ["Notification bubbles off","bubble",   0, "Turns off chat-head style notification bubbles."],
    "ui.badging":      ["Notification dots off",   "dot",      0, "Disables notification dots on launcher icons."],
    "ui.smartselect":  ["Smart select off",        "select",   0, "Disables the animated text-selection popup."],
    "ui.spellcheck":   ["Spell checker off",       "spell",    0, "Turns off the background spell-check service."],
    "ui.led":          ["Notification LED off",    "led",      0, "Stops the notification LED from pulsing."],
    "ui.dtmf":         ["Tones & touch sounds off","sound",    0, "Silences dial-pad tones and touch sounds."],
    "ui.touch":        ["Hyper touch response",    "touch",    1, "Raises touch sensitivity, shortens tap delay and switches to the impulse velocity tracker."],
    "ui.hzmax":        ["Max refresh rate lock",   "hz",       1, "Pins peak/min/user refresh rate to the panel's highest detected mode."],

    "game.mode":       ["Game Mode: performance",  "gamepad",  1, "Asks Android's Game Mode service for the performance profile."],
    "game.overlay":    ["Global game opt",         "joystick", 0, "Enables the global game-mode optimisation overlay."],
    "game.jank":       ["Jank monitor off",        "jank",     0, "Stops the system jank monitor from sampling every frame."],
    "game.finish":     ["Keep game in memory",     "finish",   0, "Stops Android from finishing activities as soon as you leave them."],
    "game.fps":        ["Frame-rate holder",       "fps",      1, "Background loop that re-asserts Game Mode and your target FPS while a game is on screen."],

    "bat.saver":   ["Battery saver",           "battery",  0, "Enables battery saver immediately — good on long calls or travel."],
    "bat.adaptive":["Adaptive battery off",    "leaf",     0, "Stops Android from learning and restricting your habits."],
    "bat.doze":    ["Aggressive doze off",     "moon",     1, "Disables aggressive doze so background tasks keep their schedule."],
    "bat.ambient": ["Ambient display off",     "eye",      0, "Turns off always-on ambient display."],
    "bat.wifi":    ["Wi-Fi awake on sleep",    "wifi",     0, "Keeps Wi-Fi awake while the screen sleeps."],
    "bat.netdata": ["Keep mobile data",        "chart",    0, "Keeps mobile data connected through sleep."],
    "bat.wake":    ["Wi-Fi auto-wake off",     "ble",      0, "Disables Wi-Fi auto-wakeup scanning bursts."],

    "net.wifi":        ["Wi-Fi suspend off",       "wifi",     0, "Disables Wi-Fi suspend optimisations and the connectivity watchdog."],
    "net.netstats":    ["Slow netstats polling",   "chart",    0, "Network stats are polled once a day instead of constantly."],
    "net.dns":         ["Private DNS · Cloudflare","dns",      0, "Private DNS over TLS via Cloudflare — faster, encrypted lookups."],
    "net.dnsgoogle":   ["Private DNS · Google",    "dns",      0, "Private DNS over TLS via Google 8.8.8.8."],
    "net.ble":         ["BLE scan off",            "ble",      0, "Stops background Bluetooth LE scanning."],

    "sys.log":         ["Shrink log buffers",      "logs",     2, "Shrinks the logd buffers to 64K to save RAM and I/O."],
    "sys.verifier":    ["APK verifier off",        "verify",   1, "Skips APK verification — installs finish faster, less safe."],
    "sys.trim":        ["Daily fstrim",            "disc",     1, "Runs fstrim once a day instead of whenever Android feels like it."],
    "sys.dither":      ["Display dithering",       "dither",   2, "Enables display dithering for smoother gradients."],
    "sys.tuning":      ["Legacy tuning flag",      "tuning",   2, "A legacy debug.performance.tuning flag some OEMs still read."],
    "sys.classifier":  ["Reset text classifier",   "text",     0, "Clears the on-device text classifier config used by smart reply."]
  };

  // mutually exclusive switches (data-model keeps both, UI enforces one)
  var EXCLUSIVE = [
    ["ui.anim05", "ui.anim0"],
    ["net.dns", "net.dnsgoogle"]
  ];

  // primary tabs: 5 fixed-width slots, then the overflow lives in a "More" sheet
  var TABS = [
    { id: "home",   label: "Home",  icon: "rocket" },
    { id: "perf",   label: "Perf",  icon: "bolt",   panel: "performance" },
    { id: "game",   label: "Game",  icon: "gamepad",panel: "gaming" },
    { id: "ui",     label: "Tune",  icon: "window", panel: "interface" },
    { id: "more",   label: "More",  icon: "layers" }
  ];
  // tabs reachable from the More sheet (and the quick-jump grid on Home)
  var MORE_TABS = [
    { id: "gpu",    label: "Graphics",  icon: "renderer", panel: "graphics",  hint: "Renderer & GPU pipelines" },
    { id: "bat",    label: "Battery",   icon: "battery",  panel: "battery",   hint: "Doze & adaptive battery" },
    { id: "net",    label: "Network",   icon: "wifi",     panel: "network",   hint: "Wi-Fi, DNS & radios" },
    { id: "sys",    label: "System",    icon: "gears",    panel: "system",    hint: "Logging & system flags" },
    { id: "device", label: "Device",    icon: "shield",   panel: "device",    hint: "Hardware & capabilities" }
  ];

  function info(id) {
    var row = F[id];
    if (!row) return { id: id, label: id, icon: "bolt", risk: 0, desc: "" };
    return { id: id, label: row[0], icon: row[1], risk: row[2], desc: row[3] || "" };
  }

  w.NA = w.NA || {};
  function groupOf(id) { return PREFIX[String(id).split(".")[0]] || ""; }

  function allTabs() { return TABS.concat(MORE_TABS); }

  w.NA.catalog = { icons: I, groups: GROUPS, prefix: PREFIX, groupOf: groupOf,
                   features: F, exclusive: EXCLUSIVE, tabs: TABS, moreTabs: MORE_TABS,
                   allTabs: allTabs, info: info };
})(window);
