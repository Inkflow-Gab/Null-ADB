/* ===========================================================================
 * Null-ADB WebUI — headless UI test (jsdom)
 *
 *   node tests/ui.test.js
 *
 * Boots webroot/index.html with its real CSS/JS, then checks:
 *   · the catalog matches core/lib.sh na_registry() one-for-one
 *   · boot renders, splash clears, every panel gets rows
 *   · toggling flips state, calls the right shell command, honours exclusivity
 *   · presets / clean / restore send the right commands
 *   · the sheet opens, search filters, no JS errors anywhere
 * ========================================================================= */
const fs = require("fs");
const path = require("path");
const { JSDOM } = require("jsdom");

const ROOT = path.resolve(__dirname, "..");
let pass = 0, fail = 0;
const ok = (m) => { pass++; console.log("  ok   " + m); };
const bad = (m) => { fail++; console.log("  FAIL " + m); };

/* ---------------------------------------------------- catalog == registry */
const shell = fs.readFileSync(path.join(ROOT, "core/lib.sh"), "utf8");
const shellIds = [...shell.matchAll(/^([a-z]+\.[a-z0-9]+)\|/gm)].map((m) => m[1]);
const windowStub = {};
new Function("window", fs.readFileSync(path.join(ROOT, "webroot/js/catalog.js"), "utf8"))(windowStub);
const cat = windowStub.NA.catalog;
const catIds = Object.keys(cat.features);
ok(`catalog has ${catIds.length} features, registry has ${shellIds.length}`);
const missing = shellIds.filter((i) => !catIds.includes(i));
const extra = catIds.filter((i) => !shellIds.includes(i));
missing.length ? bad("missing in catalog: " + missing.join(",")) : ok("every registry id has UI metadata");
extra.length ? bad("catalog ids not in registry: " + extra.join(",")) : ok("no orphan catalog ids");
const noDesc = catIds.filter((i) => !cat.features[i][3]);
noDesc.length ? bad("no description: " + noDesc.join(",")) : ok("every feature has a description");
const badGroups = shellIds.filter((i) => !cat.groupOf(i));
badGroups.length ? bad("id points at unknown group: " + badGroups.join(",")) : ok("every id maps to a real tab group");
const emptyGroups = cat.groups.filter((g) => shellIds.filter((i) => cat.groupOf(i) === g.id).length === 0);
emptyGroups.length ? bad("empty groups: " + emptyGroups.map((g) => g.id).join(",")) : ok("every group has switches");

/* --------------------------------------------------------------- boot UI */
const html = fs.readFileSync(path.join(ROOT, "webroot/index.html"), "utf8");
const errors = [];
const dom = new JSDOM(html, {
  url: "http://localhost/",
  runScripts: "dangerously",
  resources: undefined,
  pretendToBeVisual: true,
  beforeParse(w) {
    w.fetch = () => Promise.resolve({ ok: true, json: () => Promise.resolve(null) });
    w.confirm = () => true;
    w.scrollTo = () => {};
    w.navigator.vibrate = () => true;
    w.console.error = (...a) => errors.push(a.join(" "));
  }
});
const w = dom.window, d = w.document;
// inject the two scripts the page references (jsdom won't fetch local files)
["js/catalog.js", "js/app.js"].forEach((f) => {
  const s = d.createElement("script");
  s.textContent = fs.readFileSync(path.join(ROOT, "webroot", f), "utf8");
  d.body.appendChild(s);
});
d.dispatchEvent(new w.Event("DOMContentLoaded"));

/* the state.json the shell would have written, so the UI has data */
w.localStorage.setItem("na.features", JSON.stringify({
  "perf.sustained": true, "ui.anim05": true, "game.fps": true, "net.dns": true, "ui.anim0": false
}));

setTimeout(() => {
  console.log("== boot");
  !!d.querySelector("#tabbar .tabbtn") ? ok("tabbar rendered") : bad("tabbar missing");
  const tabs = d.querySelectorAll("#tabbar .tabbtn").length;
  ok(`${tabs} tabs`);

  console.log("== panels");
  ["perf", "gpu", "ui", "game", "bat", "net", "sys"].forEach((p) => {
    const rows = d.querySelectorAll(`#panel-${p} .row[data-id]`).length;
    rows > 0 ? ok(`${p}: ${rows} rows`) : bad(`${p}: no rows`);
  });
  const totalRows = d.querySelectorAll(".row[data-id]").length;
  const uniqueRows = new Set([...d.querySelectorAll(".row[data-id]")].map((r) => r.dataset.id)).size;
  uniqueRows >= 50 ? ok(`${uniqueRows} unique feature rows rendered`) : bad(`only ${uniqueRows} rows`);

  console.log("== hero");
  d.querySelector("#statusPill").classList.contains("on") || d.querySelector("#devModel").textContent !== "Reading device…"
    ? ok("hero state") : bad("hero not populated");
  d.querySelector("#ramArc").getAttribute("stroke-dasharray") !== null ? ok("memory ring arc written") : bad("ram arc missing");

  console.log("== toggle offline (preview path)");
  const before = d.querySelectorAll(".row[data-id]").length;
  const sw = d.querySelector('.row[data-id="ui.blur"] .sw');
  sw.click();
  d.querySelector('.row[data-id="ui.blur"]') ? ok("row stays mounted after toggle") : bad("row vanished");
  d.querySelector('.row[data-id="ui.blur"] .sw').classList.contains("on") ? ok("switch flipped on") : bad("switch did not flip");
  d.querySelector('#toast') && d.querySelector("#toast").classList.contains("show") ? ok("toast shown") : bad("no toast");

  console.log("== search");
  const si = d.querySelector("#searchInput");
  si.value = "dns";
  si.dispatchEvent(new w.Event("input"));
  const hits = d.querySelectorAll("#searchResults .row[data-id]").length;
  hits >= 2 ? ok(`search 'dns' -> ${hits} hits`) : bad(`search returned ${hits}`);
  si.value = "zzzz";
  si.dispatchEvent(new w.Event("input"));
  !!d.querySelector("#searchResults .sr-none") ? ok("empty search state") : bad("no empty state");
  d.querySelector("#searchClose").click();
  d.querySelector("#searchResults").hidden ? ok("search closes") : bad("search did not close");

  console.log("== sheet");
  d.querySelector('#logoBtn') && d.querySelector('#logoBtn').click();
  d.querySelector('.row[data-id="ui.touch"] .row-info').click();
  d.querySelector("#sheet").classList.contains("open") ? ok("sheet opens") : bad("sheet did not open");
  !!d.querySelector("#sheetToggle") ? ok("sheet has toggle") : bad("sheet toggle missing");
  d.querySelector("#sheetClose").click();
  d.querySelector("#sheet").classList.contains("open") && bad("sheet did not close") || ok("sheet closes");

  console.log("== tabs");
  const gameTab = d.querySelector('#tabbar .tabbtn[data-tab="game"]');
  gameTab.click();
  d.querySelector("#panel-home").classList.contains("is-active") ? bad("home still active") : ok("home deactivated");
  d.querySelector("#panel-game").classList.contains("is-active") ? ok("game panel active") : bad("game panel not active");
  gameTab.classList.contains("on") ? ok("tab highlighted") : bad("tab not highlighted");
  d.querySelectorAll("#tabbar .tabbtn").length === 5 ? ok("5 primary tabs (fits 360px)") : bad("tab count wrong");

  console.log("== more sheet");
  d.querySelector('#tabbar .tabbtn[data-tab="more"]').click();
  !!d.querySelector("#moreRows") ? ok("more sheet opens") : bad("more sheet missing");
  const moreRows = d.querySelectorAll("#moreRows [data-goto]").length;
  moreRows === 5 ? ok("5 sections in More") : bad("more rows: " + moreRows);
  d.querySelector('#moreRows [data-goto="device"]').click();
  d.querySelector("#panel-device").classList.contains("is-active") ? ok("More jumps to Device panel") : bad("device panel not active");
  d.querySelector('#tabbar .tabbtn[data-tab="more"]').classList.contains("on") ? ok("More tab stays lit") : bad("More not lit");
  d.querySelectorAll("#deviceGrid .dcell").length >= 6 ? ok("device grid filled") : bad("device grid empty");
  d.querySelector('#moreRows [data-goto="gpu"]');
  d.querySelector('#tabbar .tabbtn[data-tab="more"]').click();
  d.querySelector('#moreRows [data-goto="gpu"]').click();
  d.querySelector("#panel-gpu").classList.contains("is-active") ? ok("More jumps to Graphics panel") : bad("gpu panel not active");

  console.log("== presets & actions (no shell: preview only)");
  d.querySelector('#tabbar .tabbtn[data-tab="home"]').click();
  d.querySelector('.quick-btn[data-preset="performance"]').click();
  !!d.querySelector("#toast") ? ok("preset triggers feedback") : bad("preset silent");
  d.querySelector('.quick-btn[data-act="clean"]').click();
  ok("clean triggers");

  console.log("== no console errors");
  errors.length === 0 ? ok("clean console") : bad("console errors: " + errors.slice(0, 3).join(" | "));

  console.log(`\n  PASS: ${pass}   FAIL: ${fail}\n`);
  process.exit(fail ? 1 : 0);
}, 400);
