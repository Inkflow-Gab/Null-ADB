/* Echidna FPS - WebUI (KernelSU WebUI API, works in AxManager without root) */
(() => {
const ID = "echidna_fps";
/* Find the plugin folder: AxManager tells us (moduleInfo / PATH has <dir>/system/bin); fixed paths are only a fallback */
let MODDIR_JS = "";
try { if (window.ksu && ksu.moduleInfo) { const mi = JSON.parse(ksu.moduleInfo()); const md = mi.moduleDir || mi.dir || ""; MODDIR_JS = (md && typeof md === "object") ? String(md.path || md.absolutePath || "") : String(md); } } catch(e) {}
const CORE = `D='${MODDIR_JS}'; [ -f "$D/core.sh" ] || D=$(pwd); `
  + `if [ ! -f "$D/core.sh" ]; then OIFS=$IFS; IFS=:; for p in $PATH; do q=\${p%/system/bin}; [ "$q" != "$p" ] && [ -f "$q/core.sh" ] && { D=$q; break; }; done; IFS=$OIFS; fi; `
  + `[ -f "$D/core.sh" ] || for d in "$AXERONDIR/plugins/${ID}" /data/user_de/0/com.android.shell/axeron/plugins/${ID} /data/local/tmp/AxManager/plugins/${ID} /data/adb/modules/${ID}; do [ -f "$d/core.sh" ] && D=$d && break; done; `
  + `[ -f "$D/core.sh" ] || { echo "Echidna: pasta do plugin nao encontrada. PATH=\${PATH%%:*} D=$D" >&2; exit 2; }; `
  + `MODDIR=$D sh "$D/core.sh"`;
const HAS_API = typeof window.ksu !== "undefined" && typeof ksu.exec === "function";

/* ---------------- icons ---------------- */
const I = {
  system:'<rect x="4" y="4" width="16" height="16" rx="2"/><path d="M9 9h6v6H9zM9 2v2M15 2v2M9 20v2M15 20v2M2 9h2M2 15h2M20 9h2M20 15h2"/>',
  render:'<path d="M12 3l1.8 4.6L18 9l-4.2 1.4L12 15l-1.8-4.6L6 9l4.2-1.4z"/><path d="M19 15l.8 2 2 .8-2 .8-.8 2-.8-2-2-.8 2-.8z"/>',
  universal_unlock:'<path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4"/><path d="M9 15l2-4 2 3 2-2"/>',
  ue_engine:'<circle cx="12" cy="12" r="9"/><path d="M9 7v6a3 3 0 0 0 6 0V7"/>',
  ue_vsync:'<path d="M3 12h4l2-5 4 10 2-5h6"/><path d="M4 20L20 4"/>',
  ue_gus:'<path d="M4 6h10M18 6h2M4 12h4M12 12h8M4 18h12"/><circle cx="16" cy="6" r="2"/><circle cx="10" cy="12" r="2"/>',
  gvas_fps:'<rect x="4" y="3" width="16" height="18" rx="2"/><path d="M8 7h8M8 11h8M8 15h4"/>',
  json_fps:'<path d="M8 4c-2 0-2 2-2 4s-2 4-2 4 2 0 2 4 0 4 2 4M16 4c2 0 2 2 2 4s2 4 2 4-2 0-2 4 0 4-2 4"/>',
  xml_fps:'<path d="M8 7l-5 5 5 5M16 7l5 5-5 5M14 4l-4 16"/>',
  boot_guard:'<path d="M12 3v8"/><path d="M6.3 6.8a8 8 0 1 0 11.4 0"/>',
  hz_floor:'<rect x="3" y="4" width="18" height="13" rx="2"/><path d="M8 21h8M7 13h10"/>',
  hz_samsung:'<rect x="3" y="4" width="18" height="13" rx="2"/><path d="M14 8h-3a1.5 1.5 0 0 0 0 3h2a1.5 1.5 0 0 1 0 3h-3"/>',
  hz_xiaomi:'<rect x="3" y="4" width="18" height="13" rx="2"/><path d="M8 14V8h5a2 2 0 0 1 2 2v4M11.5 14v-3"/>',
  hwui_debug_off:'<rect x="3" y="3" width="18" height="18" rx="4"/><path d="M7 15v-3M11 15V9M15 15v-5"/><path d="M4 20L20 4"/>',
  strict_off:'<path d="M5 3l12 10h-6l3 7-2 1-3-7-4 4z"/>',
  unlock:'<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 7.5-2"/>',
  sustain:'<path d="M3 12h4l2-6 4 12 2-6h6"/>',
  nocap:'<path d="M4 18L20 6"/><path d="M4 6h6M14 18h6"/>',
  hz_game:'<rect x="3" y="4" width="18" height="13" rx="2"/><path d="M8 21h8M7 13l3-4 3 3 4-5"/>',
  gm_nofps:'<rect x="2" y="7" width="20" height="11" rx="5"/><path d="M7 11v3M5.5 12.5h3M14 10l4 5M18 10l-4 5"/>',
  gm_perf:'<rect x="2" y="7" width="20" height="11" rx="5"/><path d="M14 9l-2.5 3.5H15L12.5 16"/>',
  oem_joyose:'<circle cx="12" cy="12" r="9"/><path d="M8 8l8 8"/>',
  oem_gos:'<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8 8l8 8"/>',
  oem_cosa:'<rect x="4" y="4" width="16" height="16" rx="4"/><path d="M8 8l8 8"/>',
  nosaver:'<rect x="2" y="7" width="17" height="10" rx="2"/><path d="M22 11v2M9 9l-2 3h4l-2 3"/>',
  saver_hold:'<rect x="2" y="7" width="17" height="10" rx="2"/><path d="M22 11v2M6 12h9"/>',
  pubg_fps:'<path d="M4 20l6-6M14 4l6 6-8 8-6-6z"/>',
  mc_fps:'<rect x="4" y="4" width="16" height="16" rx="2"/><path d="M8 9h3v3H8zM13 9h3v3h-3zM10 12h4v4h-4z"/>',
  file_guard:'<path d="M6 3h8l4 4v14H6z"/><path d="M9 14l2 2 4-4"/>',
  fixedperf:'<path d="M4 18h16M6 18V9M10 18V5M14 18v-7M18 18V8"/>',
  thermal_hint:'<path d="M14 14.8V5a2 2 0 1 0-4 0v9.8a4 4 0 1 0 4 0z"/><path d="M17 4l3 3M20 4l-3 3"/>',
  hint_mgr:'<path d="M3 12h4l2-5 4 10 2-5h6"/>',
  adaptive_saver:'<path d="M12 3a9 9 0 1 0 9 9"/><path d="M12 7v5l3 2M21 3v5h-5"/>',
  compile_speed:'<path d="M8 6l-6 6 6 6M16 6l6 6-6 6M13 4l-2 16"/>',
  game_priority:'<path d="M12 2l2.4 6.9H21l-5.4 4 2 7-5.6-4.2L6.4 20l2-7L3 9h6.6z"/>',
  freezer:'<path d="M12 2v20M4 7l16 10M20 7L4 17"/>',
  cached_low:'<path d="M4 6h16M4 12h8M4 18h4"/><path d="M17 15l3 3-3 3"/>',
  killall_late:'<rect x="3" y="6" width="18" height="12" rx="2"/><path d="M8 10l8 4M16 10l-8 4"/>',
  trim_bg:'<path d="M6 4h12M6 20h12M8 4v4l4 4-4 4v4M16 4v4l-4 4 4 4v4"/>',
  restrict_list:'<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M8 12h8"/>',
  stop_list:'<circle cx="12" cy="12" r="9"/><path d="M9 9l6 6M15 9l-6 6"/>',
  nomsaa:'<path d="M4 20L20 4"/><rect x="4" y="4" width="16" height="16" rx="3"/>',
  gpu_debug_off:'<path d="M8 8l8 8M16 8l-8 8"/><rect x="3" y="3" width="18" height="18" rx="4"/>',
  noblur_game:'<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M2 12h2M20 12h2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>',
  restore:'<path d="M3 12a9 9 0 1 0 3-6.7L3 8"/><path d="M3 3v5h5"/>',
  source:'<path d="M4 12a8 8 0 0 1 16 0M8 12a4 4 0 0 1 8 0"/><circle cx="12" cy="12" r="1"/>',
  plus:'<path d="M12 5v14M5 12h14"/>', list:'<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
  chev:'<path d="M9 6l6 6-6 6"/>', checkall:'<path d="M3 12l4 4 8-8M11 16l1 1 9-9"/>', play:'<path d="M7 4l12 8-12 8z"/>', trash:'<path d="M3 6h18M8 6V4h8v2M6 6l1 14h10l1-14"/>',
  
};
const svg = k => `<svg viewBox="0 0 24 24">${I[k]||""}</svg>`;
const BFLY = '<svg viewBox="0 0 32 32"><path d="M16 15c-2-5-6-9-11-9-2 0-3 2-2 5 1 4 4 6 8 6-3 1-5 3-5 6 0 2 2 3 4 2 3-1 5-5 6-8 1 3 3 7 6 8 2 1 4 0 4-2 0-3-2-5-5-6 4 0 7-2 8-6 1-3 0-5-2-5-5 0-9 4-11 9z"/></svg>';

/* ---------------- functions ---------------- */
const TGT = [["90","90"],["120","120"],["144","144"],["max","max"]];
const SCOPE = [["all","all"],["pick","pick"]];
/* 40 functions, all FPS levers. dep: needs Desbloqueio Universal (the master switch for game files) */
const TABS = [
  { id:"unlock", sections:[
    { s:"games", custom:"games" },
    { s:"files", f:[ {id:"universal_unlock",c:"sdfiles",uu:1}, {id:"ue_engine",c:"sdfiles",dep:1}, {id:"ue_vsync",c:"sdfiles",dep:1}, {id:"ue_gus",c:"sdfiles",dep:1}, {id:"gvas_fps",c:"gvas",dep:1}, {id:"pubg_fps",c:"pubg",dep:1}, {id:"mc_fps",c:"mc",dep:1}, {id:"json_fps",c:"sdfiles",dep:1}, {id:"xml_fps",c:"sdfiles",dep:1} ] },
    { s:"guard", f:[ {id:"file_guard",c:"sdfiles",dep:1}, {id:"boot_guard",c:"sdfiles",dep:1} ] } ] },
  { id:"system", sections:[
    { s:"limits", f:[ {id:"nocap",c:"nocap"}, {id:"gm_nofps",c:"gameset",gm:1}, {id:"gm_perf",c:"gamemode",gm:1} ] },
    { s:"hz", f:[ {id:"hz_game",c:"hz"}, {id:"hz_floor",c:"hzmin"}, {id:"hz_samsung",c:"hzsam"}, {id:"hz_xiaomi",c:"hzmi"} ] },
    { s:"oem", f:[ {id:"oem_joyose",c:"joyose"}, {id:"oem_gos",c:"gos"}, {id:"oem_cosa",c:"cosa"} ] },
    { s:"power", f:[ {id:"nosaver",c:"saver"}, {id:"saver_hold",c:"settings"}, {id:"adaptive_saver",c:"adaptive"}, {id:"thermal_hint",c:"thermal"} ] } ] },
  { id:"sustain", sections:[
    { s:"clocks", f:[ {id:"fixedperf",c:"fixedperf"}, {id:"hint_mgr",c:"hint"}, {id:"compile_speed",c:"compile"} ] },
    { s:"app", f:[ {id:"game_priority",c:"bucket|idlewl"}, {id:"freezer",c:"freezer"}, {id:"cached_low",c:"cached"}, {id:"killall_late"}, {id:"trim_bg",c:"trim"} ] } ] },
  { id:"render", sections:[
    { s:"render", f:[ {id:"nomsaa",c:"prop"}, {id:"gpu_debug_off",c:"settings"}, {id:"hwui_debug_off",c:"prop"}, {id:"noblur_game",c:"blur"}, {id:"strict_off",c:"settings"} ] },
    { s:"bg", f:[ {id:"restrict_list",c:"appops",list:"rl"}, {id:"stop_list",list:"sl"} ] },
    { s:"tools", custom:"tools" } ] }
];
const ALLF = TABS.flatMap(x => x.sections).flatMap(s => s.f || []);
const COUNTED = ALLF.map(f => f.id);
window.ECH_CARDS = COUNTED;

const GAME_NAMES = {"com.tencent.ig":"PUBG Mobile","com.pubg.imobile":"BGMI","com.pubg.krmobile":"PUBG KR","com.vng.pubgmobile":"PUBG VN","com.rekoo.pubgm":"PUBG TW","com.mojang.minecraftpe":"Minecraft","com.dts.freefireth":"Free Fire","com.dts.freefiremax":"Free Fire MAX","com.activision.callofduty.shooter":"Call of Duty Mobile","com.garena.game.codm":"CODM Garena","com.mobile.legends":"Mobile Legends","com.riotgames.league.wildrift":"Wild Rift","com.levelinfinite.sgameGlobal":"Honor of Kings","com.supercell.brawlstars":"Brawl Stars","com.miHoYo.GenshinImpact":"Genshin Impact","com.HoYoverse.hkrpgoversea":"Honkai: Star Rail","com.kurogame.wutheringwaves.global":"Wuthering Waves","com.roblox.client":"Roblox","com.farlightgames.farlight84.gp":"Farlight 84","com.axlebolt.standoff2":"Standoff 2","com.garena.game.df":"Delta Force","com.blueteam.bloodstrike":"Blood Strike","com.netease.newspike":"Blood Strike","com.proximabeta.mf.uamo":"Arena Breakout"};
const LABELS = {};
const gname = p => LABELS[p] || GAME_NAMES[p] || (p.split(".").pop().replace(/^\w/, c => c.toUpperCase()));
const hue = s => { let h = 0; for (const c of s) h = (h * 31 + c.charCodeAt(0)) % 360; return h; };
const grad = p => `background:linear-gradient(135deg,hsl(${(hue(p)%60)+190},70%,45%),hsl(${(hue(p)%60)+240},75%,38%))`;

/* ---------------- app icons: ksu://icon -> icons/<pkg>.png (pulled from the APK by core.sh) -> initials ---------------- */
const ICON = { ksu: HAS_API && typeof ksu.listPackages === "function", q: new Set(), asked: new Set(), tm: null, v: Date.now() };
function appIcon(p, cls, style, letters) { return `<div class="${cls} aic" data-ip="${p}" style="${style || ""}"><span>${letters}</span><img alt="" decoding="async"></div>`; }
function hydrateIcons(root) {
  (root || document).querySelectorAll(".aic img:not([data-h])").forEach(img => {
    img.dataset.h = "1";
    const p = img.parentNode.dataset.ip;
    img.onload = () => { if (img.naturalWidth > 1) img.parentNode.classList.add("has"); };
    img.onerror = () => {
      const st = img.dataset.st;
      if (st === "k") { img.dataset.st = "f"; img.src = `icons/${p}.png?v=${ICON.v}`; }
      else if (st === "f") { img.dataset.st = "x"; askIcon(p); }
    };
    if (ICON.ksu) { img.dataset.st = "k"; img.src = "ksu://icon/" + p; }
    else { img.dataset.st = "f"; img.src = `icons/${p}.png?v=${ICON.v}`; }
  });
}
function askIcon(p) {
  if (!HAS_API || ICON.asked.has(p)) return;
  ICON.asked.add(p); ICON.q.add(p);
  clearTimeout(ICON.tm);
  ICON.tm = setTimeout(async () => {
    const list = [...ICON.q]; ICON.q.clear();
    await core(`icons ${list.join(" ")}`);
    [1200, 3500, 8000, 15000].forEach(d => setTimeout(() => retryIcons(list), d));
  }, 250);
}
function retryIcons(list) {
  ICON.v = Date.now();
  document.querySelectorAll(".aic:not(.has)").forEach(el => {
    if (!list.includes(el.dataset.ip)) return;
    const img = el.querySelector("img"); img.dataset.st = "r";
    img.onerror = null; img.src = `icons/${el.dataset.ip}.png?v=${ICON.v}`;
  });
}
function loadLabels(pkgs) {
  if (!HAS_API || typeof ksu.getPackagesInfo !== "function") return;
  const need = pkgs.filter(p => p && !LABELS[p]); if (!need.length) return;
  try { JSON.parse(ksu.getPackagesInfo(JSON.stringify(need))).forEach(i => { if (i && i.packageName && i.appLabel) LABELS[i.packageName] = i.appLabel; }); } catch(e) {}
}
if (typeof MutationObserver !== "undefined") new MutationObserver(() => hydrateIcons()).observe(document.documentElement, { childList:true, subtree:true });

/* ---------------- state ---------------- */
let S = { settings:{}, compat:{}, why:{}, sd:"ok", source:"manual", void:false, games:[], manual:[], pergame:[], rl:[], sl:[], uu:[], ingame:"", hzmax:"", hot:false, loop:false, files:0, backups:0 };
const store = { m:{}, get(k){ try { return localStorage.getItem(k); } catch(e) { return this.m[k] || null; } }, set(k, v){ this.m[k] = v; try { localStorage.setItem(k, v); } catch(e) {} } };
let L, LANG = "pt", TAB = store.get("ech_tab") || "unlock", busy = false;

/* ---------------- exec: one call at a time, after the UI painted; base64 so quotes never break ---------------- */
let cbn = 0, QUEUE = Promise.resolve();
const paint = () => new Promise(r => requestAnimationFrame(() => setTimeout(r, 20)));
function exec(cmd) { const p = QUEUE.then(paint).then(() => execNow(cmd)); QUEUE = p.catch(() => {}); return p; }
function execNow(cmd) {
  return new Promise(res => {
    if (!HAS_API) return res({ errno:0, stdout:demo(cmd), stderr:"" });
    const n = "__ech" + (cbn++) + "_" + Date.now();
    let done = false;
    const fin = r => { if (done) return; done = true; delete window[n]; res(r); };
    window[n] = (e, o, er) => fin({ errno:e, stdout:o || "", stderr:er || "" });
    setTimeout(() => fin({ errno:124, stdout:"", stderr:"timeout" }), 150000);
    const b64 = btoa(unescape(encodeURIComponent(cmd)));
    try { ksu.exec("echo " + b64 + " | base64 -d | sh", MODDIR_JS ? JSON.stringify({cwd: MODDIR_JS}) : "{}", n); } catch (x) { fin({ errno:1, stdout:"", stderr:String(x) }); }
  });
}
let LASTERR = "";
async function core(args) { const r = await exec(`${CORE} ${args}`); LASTERR = r.stderr || (r.errno ? "exit " + r.errno : ""); return r.stdout || ""; }
async function coreJ(args) {
  const out = await core(args);
  const a = out.indexOf("{"), b = out.lastIndexOf("}");
  try { const j = JSON.parse(out.slice(a, b + 1)); if (j.settings) S = j; return j; }
  catch (e) { toast("⚠ " + (LASTERR || out || "no output").toString().slice(0, 140)); return null; }
}

/* ---------------- i18n ---------------- */
function pickLang() {
  const saved = store.get("ech_lang"); if (saved && I18N[saved]) return saved;
  const n = (navigator.language || "en").toLowerCase();
  if (n.startsWith("pt")) return "pt"; if (n.startsWith("es")) return "es";
  if (n.startsWith("id") || n.startsWith("in")) return "id"; return "en";
}
const t = (k, v) => { let s = k.split(".").reduce((o, p) => o && o[p], L) ?? k; if (v) for (const x in v) s = s.replace("{" + x + "}", v[x]); return s; };
function applyLang() {
  L = I18N[LANG]; document.documentElement.lang = LANG;
  $("langCode").textContent = LANG.toUpperCase();
  document.querySelectorAll("[data-t]").forEach(e => e.textContent = t(e.dataset.t));
}

/* ---------------- ui helpers ---------------- */
const $ = id => document.getElementById(id);
function toast(m) {
  if (HAS_API && ksu.toast) { try { ksu.toast(m); return; } catch(e){} }
  const el = $("toast"); el.textContent = m; el.classList.add("on");
  clearTimeout(toast.h); toast.h = setTimeout(() => el.classList.remove("on"), 2200);
}
function sheet(html) { $("sheetBody").innerHTML = html; $("sheet").classList.add("on"); $("scrim").classList.add("on"); $("sheet").scrollTop = 0; }
function closeSheet() { $("sheet").classList.remove("on"); $("scrim").classList.remove("on"); }
$("scrim").onclick = closeSheet;
const vib = () => { try { navigator.vibrate && navigator.vibrate(12); } catch(e){} };
const okc = c => !c || c.split("|").some(k => S.compat[k] !== 0);
/* why a card is locked (Android version, maker, missing command...) instead of a generic "not supported" */
const lockWhy = c => { for (const k of (c || "").split("|")) { const w = (S.why || {})[k]; if (w && L.lockr && L.lockr[w]) return L.lockr[w]; } return t("locked"); };
const gmCtl = f => f.gm && S.void;   /* Game Mode belongs to VOID GPU Engine when it is installed */
const segLabel = l => ({ max:t("max"), off:t("off"), g:t("global"), on:t("on"), all:t("scope_all"), pick:t("scope_pick"), never:t("hz_never") }[l] || l);
const esc = s => String(s).replace(/[&<>"]/g, c => ({ "&":"&amp;", "<":"&lt;", ">":"&gt;", '"':"&quot;" }[c]));
const okPkg = p => /^[A-Za-z0-9._]+$/.test(p || "");

function explain(id) {
  const f = L.f[id]; if (!f) return;
  sheet(`<div class="sh-ic">${svg(id)}</div><h3>${f[0]}</h3><div class="lead">${f[1]}</div>
    <div class="lbl">${t("why")}</div><p>${f[2]}</p>${f[3] ? `<div class="tipbox"><b>${t("tip")}</b>${f[3]}</div>` : ""}`);
}
function longPress(el, fn) {
  let tm;
  el.addEventListener("touchstart", () => { tm = setTimeout(() => { vib(); fn(); el.dataset.lp = 1; }, 480); }, { passive:true });
  el.addEventListener("touchmove", () => clearTimeout(tm), { passive:true });
  el.addEventListener("touchend", () => clearTimeout(tm));
  el.addEventListener("contextmenu", e => { e.preventDefault(); fn(); });
}

/* ---------------- render ---------------- */
function renderTabs() {
  $("tabs").innerHTML = TABS.map(x => `<button class="tab ${x.id === TAB ? "on" : ""}" data-tab="${x.id}">${svg(x.id)}${t("tabs." + x.id)}</button>`).join("");
  $("tabs").querySelectorAll(".tab").forEach(b => b.onclick = () => { TAB = b.dataset.tab; store.set("ech_tab", TAB); renderTabs(); renderPanels(true); window.scrollTo({ top: $("tabs").offsetTop - 70, behavior:"smooth" }); });
}
function segHtml(k, arr, v) { return `<div class="seg">${arr.map(([val, lab]) => `<button data-k="${k}" data-v="${val}" class="${v === val ? "on" : ""}">${segLabel(lab)}</button>`).join("")}</div>`; }
function fnRow(f) {
  const v = S.settings[f.id], ok = okc(f.c), ctl = gmCtl(f), tx = L.f[f.id] || [f.id, "", "", ""];
  const dep = f.dep && S.settings.universal_unlock !== "1";
  const lit = v === "1";
  let col = "", extra = "";
  const ctrl = `<div class="sw ${lit ? "on" : ""}" data-k="${f.id}"></div>`;
  if (f.uu) {
    col = " col";
    extra += `<div class="subrow"><small>${t("sub.target")}</small>${segHtml("target", TGT, S.settings.target)}</div>`;
    extra += `<div class="subrow"><small>${t("sub.uu_scope")}</small>${segHtml("uu_scope", SCOPE, S.settings.uu_scope)}</div>`;
    extra += `<div class="subrow"><div class="btnrow">${S.settings.uu_scope === "pick" ? `<button class="btn ghost listbtn" data-list="uu">${svg("list")}${t("list_edit", { n:(S.uu || []).length })}</button>` : ""}<button class="btn ghost" id="bRes">${svg("gvas_fps")}${t("fres_btn", { n:S.files || 0 })}</button></div></div>`;
    extra += `<div class="subrow"><button class="btn full${APPLYING ? " busy" : ""}" id="bApply">${svg("play")}${APPLYING ? t("applying_now") : t("apply_now")}</button></div>`;
    if (S.sd === "none") extra += `<div class="subrow"><small class="warnline">⚠ ${t("sd_none")}</small></div>`;
  }
  if (f.list) { const n = (S[f.list] || []).length; col = " col"; extra += `<div class="subrow"><button class="btn ghost listbtn" data-list="${f.list}">${svg("list")}${t("list_edit", { n })}</button></div>`; }
  const small = !ok ? "🔒 " + lockWhy(f.c) : ctl ? "◆ " + t("by_void") : dep ? "◇ " + t("needs_uu") : tx[1];
  return `<div class="fn${col}${lit && ok && !ctl && !dep ? " lit" : ""}${ok ? "" : " locked"}${ctl ? " ctl" : ""}${dep && ok ? " dep" : ""}" data-fn="${f.id}">
    <div class="fi">${svg(f.id)}</div>
    <div class="ft"><b>${tx[0]} <span class="info" data-i="${f.id}">i</span></b><small>${small}</small></div>
    ${ctrl}${extra}</div>`;
}
const pgOf = p => (S.pergame || []).find(x => x.pkg === p) || { t:"g", hz:"g" };
function gamesBlock() {
  const isVoid = S.source === "void";
  const srcT = isVoid ? t("src_void") : S.source === "void_off" ? t("src_void_off") : t("src_manual");
  const srcS = isVoid ? t("src_void_s") : S.source === "void_off" ? t("src_void_off_s") : t("src_manual_s");
  const g = S.games || [];
  const list = g.length ? g.map(p => {
    const pg = pgOf(p), live = S.ingame === p, tags = [];
    if (live) tags.push(`<span class="gtag live">● ${t("st_game")}</span>`);
    tags.push(`<span class="gtag">${pg.t === "g" ? t("global") : segLabel(pg.t) + (pg.t === "max" ? "" : " FPS")}${pg.t === "g" ? "" : " ★"}</span>`);
    if (pg.hz === "0") tags.push(`<span class="gtag v">${t("hz_off")} ★</span>`);
    return `<div class="game" data-g="${p}">${appIcon(p, "gav", grad(p), esc(gname(p).slice(0,2).toUpperCase()))}
      <div class="gt"><b>${esc(gname(p))}</b><small>${p}</small><div class="gtags">${tags.join("")}</div></div><span class="chev">${svg("chev")}</span></div>`;
  }).join("") : `<div class="empty">${isVoid ? t("no_void_games") : t("no_games")}</div>`;
  return `<div class="group"><div class="srcbox"><i class="srcdot ${isVoid ? "void" : ""}"></i><div><b>${srcT}</b><small>${srcS}</small></div><span class="info" data-i="source">i</span></div></div>
    <div class="group" style="margin-top:10px">${list}</div>
    ${isVoid ? `<div class="note">${t("void_list_note")}</div>` : `<div class="btnrow"><button class="btn" id="bAdd">${svg("plus")}${t("add")}</button></div>`}`;
}
function toolsBlock() {
  return `<div class="group"><div class="fn col" data-fn="restore"><div class="fi">${svg("restore")}</div>
      <div class="ft"><b>${L.f.restore[0]} <span class="info" data-i="restore">i</span></b><small>${t("backups", { n:(S.backups || 0) + (S.files || 0) })}</small></div>
      <div style="flex-basis:100%;margin-top:8px"><button class="btn danger full" id="bRestore">${svg("restore")}${t("restore_all")}</button></div></div></div>`;
}
function renderPanels(anim) {
  const tab = TABS.find(x => x.id === TAB) || TABS[0];
  let h = "";
  for (const s of tab.sections) {
    h += `<div class="sec">${t("sec." + s.s)}</div>`;
    if (s.f) h += `<div class="group">${s.f.map(fnRow).join("")}</div>`;
    if (s.custom === "games") h += gamesBlock();
    if (s.custom === "tools") h += toolsBlock();
  }
  const p = $("panels"); p.innerHTML = `<div class="panel on${anim ? " anim" : ""}">${h}</div>`;
  bindPanel(p);
}
/* quick taps: the switch flips at once, the shell call is debounced per key (last value wins) */
const SETQ = {}, WANT = {};
let pending = 0;
function setKey(k, v, row) {
  S.settings[k] = v; WANT[k] = v;
  if (!SETQ[k]) pending++;
  clearTimeout(SETQ[k]);
  SETQ[k] = setTimeout(async () => {
    const val = WANT[k];
    await coreJ(`set ${k} ${val}`);
    if (WANT[k] === val) { delete SETQ[k]; delete WANT[k]; pending = Math.max(0, pending - 1); }
    for (const x in WANT) S.settings[x] = WANT[x];
    if (row && !SETQ[k]) syncRow(row, k);
    renderHero();
  }, 250);
}
function syncRow(row, k) {
  const v = S.settings[k];
  const sw = row.querySelector(`.sw[data-k="${k}"]`);
  if (sw) { sw.classList.toggle("on", v === "1"); row.classList.toggle("lit", v === "1"); }
  row.querySelectorAll(`.seg button[data-k="${k}"]`).forEach(b => b.classList.toggle("on", b.dataset.v === v));
}
const WARN = { universal_unlock:"warn_files", oem_gos:"warn_gos", oem_joyose:"warn_oem", oem_cosa:"warn_oem", thermal_hint:"warn_thermal" };
function confirmOn(k, go) {
  if (!WARN[k]) return go();
  sheet(`<div class="sh-ic" style="background:linear-gradient(135deg,#ffc25c,#c9752a)">${svg(k)}</div><h3>${L.f[k][0]}</h3><p>${t(WARN[k])}</p>
    <div class="btnrow" style="margin-top:18px"><button class="btn ghost" id="wNo">${t("cancel")}</button><button class="btn" id="wYes">${t("turn_on")}</button></div>`);
  $("wNo").onclick = closeSheet; $("wYes").onclick = () => { closeSheet(); go(); };
}
function bindPanel(p) {
  p.querySelectorAll(".info").forEach(e => e.onclick = ev => { ev.stopPropagation(); explain(e.dataset.i); });
  p.querySelectorAll(".fn").forEach(e => longPress(e, () => explain(e.dataset.fn)));
  p.querySelectorAll(".sw").forEach(e => e.onclick = ev => {
    ev.stopPropagation();
    const row = e.closest(".fn");
    if (row.classList.contains("locked")) { toast(t("locked")); return; }
    if (row.classList.contains("ctl")) { toast(t("by_void")); return; }
    if (row.dataset.lp) { delete row.dataset.lp; return; }
    const k = e.dataset.k, nv = e.classList.contains("on") ? "0" : "1";
    const go = () => { vib(); e.classList.toggle("on", nv === "1"); row.classList.toggle("lit", nv === "1"); setKey(k, nv, row); renderHero(); };
    if (nv === "1") confirmOn(k, go); else go();
  });
  p.querySelectorAll(".fn .seg button").forEach(b => b.onclick = ev => {
    ev.stopPropagation();
    const row = b.closest(".fn"); if (row.classList.contains("locked")) { toast(t("locked")); return; }
    if (!b.dataset.k) return;
    if (b.dataset.k === "uu_scope" || b.dataset.k === "target") { vib(); setKey(b.dataset.k, b.dataset.v, row); setTimeout(refresh, 300); return; }
    vib(); b.parentNode.querySelectorAll("button").forEach(x => x.classList.remove("on")); b.classList.add("on");
    setKey(b.dataset.k, b.dataset.v, row); renderHero();
  });
  p.querySelectorAll(".listbtn[data-list]").forEach(b => b.onclick = ev => { ev.stopPropagation(); listSheet(b.dataset.list); });
  p.querySelectorAll(".game").forEach(g => g.onclick = () => gameSheet(g.dataset.g));
  const on = (id, fn) => { const e = $(id); if (e) e.onclick = fn; };
  on("bAdd", () => listSheet("gm"));
  on("bApply", ev => { ev.stopPropagation(); applyNow(); });
  on("bRes", ev => { ev.stopPropagation(); resSheet(); });
  on("bRestore", () => {
    sheet(`<div class="sh-ic" style="background:linear-gradient(135deg,#ff6b88,#9a2c55)">${svg("restore")}</div><h3>${t("restore_all")}</h3><p>${t("restore_q")}</p>
      <div class="btnrow" style="margin-top:18px"><button class="btn ghost" id="rNo">${t("cancel")}</button><button class="btn danger" id="rYes">${t("yes")}</button></div>`);
    $("rNo").onclick = closeSheet;
    $("rYes").onclick = async () => { closeSheet(); await coreJ("restore"); refresh(); toast(t("restore_ok")); };
  });
}
function gameSheet(pkg) {
  const pg = pgOf(pkg), cur = { t:pg.t, hz:pg.hz };
  const segs = (arr, key) => `<div class="seg" data-key="${key}">${arr.map(([v, l]) => `<button data-v="${v}" class="${cur[key] === v ? "on" : ""}">${segLabel(l)}</button>`).join("")}</div>`;
  const manual = S.source !== "void";
  sheet(`${appIcon(pkg, "sh-ic", grad(pkg) + ";font-weight:800;font-size:18px", esc(gname(pkg).slice(0,2).toUpperCase()))}
    <h3>${esc(gname(pkg))}</h3><div class="lead">${pkg} · ${t("per_game_lbl")}</div>
    <div class="lbl">${t("tgt_lbl")}</div>${segs([["g","g"],["90","90"],["120","120"],["144","144"],["max","max"]], "t")}
    <div class="lbl">${t("hz_lbl")}</div>${segs([["g","g"],["0","never"]], "hz")}
    <div class="tipbox" style="margin-top:12px"><b>${t("tip")}</b>${t("pg_tip")}</div>
    <div class="btnrow" style="margin-top:20px">${manual ? `<button class="btn danger" id="gDel">${svg("trash")}${t("remove")}</button>` : ""}<button class="btn" id="gSave">${t("save")}</button></div>`);
  document.querySelectorAll("#sheetBody .seg").forEach(sg => sg.querySelectorAll("button").forEach(b => b.onclick = () => {
    sg.querySelectorAll("button").forEach(x => x.classList.remove("on")); b.classList.add("on"); cur[sg.dataset.key] = b.dataset.v;
  }));
  $("gSave").onclick = async () => { closeSheet(); await coreJ(`pg ${pkg} ${cur.t} ${cur.hz}`); refresh(); toast(t("saved")); };
  const d = $("gDel"); if (d) d.onclick = async () => { closeSheet(); await coreJ(`gdel ${pkg}`); refresh(); };
}
let APPS = null;
async function loadApps() {
  if (APPS) return APPS;
  try { APPS = JSON.parse((await core("apps")).trim()).filter(okPkg); } catch(e) { APPS = []; }
  return APPS;
}
const appRow = p => `<button class="arow" data-p="${p}">${appIcon(p, "ai", grad(p), esc(gname(p).slice(0,2).toUpperCase()))}<div class="tx2"><b>${esc(gname(p))}</b><small>${p}</small></div></button>`;
/* every app picker: gm = your manual game list, rl = restricted in background, sl = stopped after load,
   uu = games picked for the universal unlock. "Selecionar todos" adds every app the search shows,
   "Limpar" removes every listed app the search shows (all of them when the search is empty). */
const LISTF = { rl:"restrict_list", sl:"stop_list", uu:"universal_unlock", gm:"" };
async function listSheet(kind) {
  const fid = LISTF[kind];
  const title = kind === "gm" ? t("gm_title") : L.f[fid][0];
  const lead = t(kind === "uu" ? "uu_lead" : kind === "gm" ? "add_lead" : "list_lead");
  sheet(`<div class="sh-ic">${svg(fid || "plus")}</div><h3>${title}</h3><div class="lead">${lead}</div>
    <div class="group" id="cur" style="margin-bottom:12px"></div>
    <input class="searchbox" id="q" placeholder="${t("search")}">
    <div class="btnrow selrow"><button class="btn ghost" id="selAll">${svg("checkall")}${t("sel_all")}</button><button class="btn ghost" id="selClr">${svg("trash")}${t("sel_clear")}</button></div>
    <div class="applist" id="al"><div class="empty">${t("loading")}</div></div>`);
  let q = "", working = false;
  const listOf = () => (kind === "gm" ? S.manual : S[kind]) || [];
  const match = p => !q || p.toLowerCase().includes(q) || gname(p).toLowerCase().includes(q);
  const run = async (args, msg) => {
    if (working) return; working = true;
    await coreJ(`blist ${kind} ${args}`);
    working = false; drawCur(); draw(); refresh(); if (msg) toast(msg);
  };
  const drawCur = () => {
    const cur = listOf(); loadLabels(cur);
    $("cur").innerHTML = cur.length ? cur.map(p => `<div class="game">${appIcon(p, "gav", grad(p), esc(gname(p).slice(0,2).toUpperCase()))}<div class="gt"><b>${esc(gname(p))}</b><small>${p}</small></div><button class="btn danger" data-del="${p}" style="padding:8px 10px">${svg("trash")}</button></div>`).join("") : `<div class="empty">${kind === "gm" ? t("no_games") : t("list_empty")}</div>`;
    $("cur").querySelectorAll("[data-del]").forEach(b => b.onclick = () => run(`del ${b.dataset.del}`));
  };
  let apps;
  if (kind === "uu") apps = (S.games || []).filter(okPkg);
  else apps = await loadApps();
  const visible = () => {
    const cur = new Set(listOf()), games = new Set(S.games || []);
    return apps.filter(p => !cur.has(p) && (kind === "uu" || kind === "gm" || !games.has(p)) && match(p));
  };
  const draw = () => {
    const list = visible().slice(0, 150);
    loadLabels(list);
    $("al").innerHTML = list.map(appRow).join("") || `<div class="empty">${kind === "uu" ? t("no_games") : "—"}</div>`;
    $("al").querySelectorAll("button").forEach(b => b.onclick = () => run(`add ${b.dataset.p}`, t("saved")));
  };
  $("selAll").onclick = () => { const v = visible().filter(okPkg); if (!v.length) return toast(t("nothing_sel")); vib(); run(`add ${v.join(" ")}`, t("added_n", { n:v.length })); };
  $("selClr").onclick = () => {
    const v = listOf().filter(p => okPkg(p) && match(p)); if (!v.length) return toast(t("nothing_sel")); vib();
    run(q ? `del ${v.join(" ")}` : "clear", t("removed_n", { n:v.length }));
  };
  drawCur(); draw(); $("q").oninput = e => { q = e.target.value.toLowerCase().trim(); draw(); };
}
/* "Aplicar agora": edits every selected game that is not running, now; the sheet then shows each game's result */
let APPLYING = false;
const sleep = ms => new Promise(r => setTimeout(r, ms));
async function applyNow() {
  if (APPLYING) return;
  if (S.settings.enabled !== "1" || S.settings.universal_unlock !== "1") { toast(t("apply_need")); return; }
  APPLYING = true; vib(); toast(t("applying_now")); renderPanels();
  await coreJ("applynow");
  for (let i = 0; i < 80; i++) { await sleep(2000); if (!HAS_API || ((await pullState()) && !S.applying)) break; }
  APPLYING = false; refresh(); resSheet();
}
async function resSheet() {
  sheet(`<div class="sh-ic">${svg("universal_unlock")}</div><h3>${t("fres_t")}</h3><div class="lead">${t("fres_lead")}</div><div id="rl"><div class="empty">${t("loading")}</div></div>`);
  let r = {}; try { r = JSON.parse((await core("fres")).trim()); } catch(e) {}
  if (Array.isArray(r)) r = { files:r, games:[] };
  const files = r.files || [], games = (r.games || []).filter(g => okPkg(g.pkg));
  const by = {}; files.forEach(x => { if (okPkg(x.pkg)) (by[x.pkg] = by[x.pkg] || []).push(x); });
  const pk = [...new Set(games.map(g => g.pkg).concat(Object.keys(by)))]; loadLabels(pk);
  const gi = {}; games.forEach(g => gi[g.pkg] = g);
  let h = r.sd === "none" ? `<div class="tipbox warn"><b>⚠</b>${t("sd_none")}</div>` : "";
  h += pk.map(p => {
    const g = gi[p] || { st:(by[p] ? "ok" : "wait"), dirs:"", n:0, h:0, e:(by[p] || []).length, k:0 };
    const line = t("rs." + (L.rs && L.rs[g.st] ? g.st : "wait"), { dirs:esc(g.dirs || "—"), n:g.n, h:g.h, e:g.e, k:g.k });
    const fl = (by[p] || []).map(x => `<div class="fn col"><div class="ft"><b>${esc(x.f)}</b><small>${x.k.map(esc).join(" · ")}</small></div></div>`).join("");
    return `<div class="lbl">${esc(gname(p))}</div><div class="group"><div class="fn col rs ${g.st}"><div class="ft"><small>${line}</small></div></div>${fl}</div>`;
  }).join("");
  $("rl").innerHTML = (h || `<div class="empty">${t("fres_none")}</div>`) +
    `<div class="btnrow" style="margin-top:16px"><button class="btn full" id="rApply">${svg("play")}${t("apply_now")}</button></div>`;
  $("rApply").onclick = () => { closeSheet(); applyNow(); };
}
/* app names help find a shared /sdcard folder named after the game (sent once, ASCII only) */
function sendLabels() {
  if (!HAS_API) return;
  const a = (S.games || []).filter(p => LABELS[p]).map(p => p + "=" + LABELS[p].normalize("NFD").replace(/[^A-Za-z0-9 ]/g, "").trim().replace(/ +/g, "_")).filter(x => !/=$/.test(x));
  const key = a.join(" "); if (!a.length || store.get("ech_labels") === key) return;
  store.set("ech_labels", key); core(`labels ${key}`);
}
function langSheet() {
  sheet(`<div class="sh-ic"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3.5 3 14.5 0 18M12 3c-3 3.5-3 14.5 0 18"/></svg></div><h3>${t("lang")}</h3>
    <div class="langs" style="margin-top:12px">${Object.keys(I18N).map(k => `<button data-l="${k}" class="${k === LANG ? "on" : ""}">${I18N[k]._name}</button>`).join("")}</div>`);
  document.querySelectorAll(".langs button").forEach(b => b.onclick = () => { LANG = b.dataset.l; store.set("ech_lang", LANG); core(`setq lang ${LANG}`); closeSheet(); applyLang(); renderTabs(); refresh(); });
}
$("langBtn").onclick = langSheet;

/* ---------------- hero ---------------- */
function renderHero() {
  const on = S.settings.enabled === "1";
  const p = $("power"); p.classList.toggle("on", on); p.classList.toggle("busy", busy);
  $("powerTxt").textContent = busy ? "···" : (on ? t("active") : t("activate"));
  const n = COUNTED.filter(k => { const f = ALLF.find(x => x.id === k); return S.settings[k] === "1" && (!f || (okc(f.c) && !gmCtl(f))); }).length;
  $("powerSub").textContent = busy ? t("activating") : !on ? t("sub_off") : S.ingame ? (S.hot ? t("sub_hot", { g:gname(S.ingame) }) : t("sub_game", { g:gname(S.ingame) })) : t("sub_on", { n });
  const pill = $("pill"); pill.className = "pill" + (on ? (S.ingame ? (S.hot ? " hot" : " game") : " on") : "");
  $("pillTxt").textContent = !HAS_API ? t("st_noapi") : !on ? t("st_off") : S.ingame ? (S.hot ? t("st_hot") : t("st_game")) : t("st_on");
  const tg = S.ingame && pgOf(S.ingame).t !== "g" ? pgOf(S.ingame).t : S.settings.target;
  $("sTarget").textContent = tg ? (tg === "max" ? t("max") : tg) : "—";
  $("sFiles").textContent = String(S.files || 0);
  $("sSrc").textContent = S.source === "void" ? "VOID" : t("manual_short");
  $("bkCount").textContent = t("backups", { n:S.backups || 0 });
}
$("power").onclick = async () => {
  if (busy) return; busy = true; vib(); renderHero();
  const guard = setTimeout(() => { busy = false; renderHero(); }, 45000);
  await coreJ(S.settings.enabled === "1" ? "disable" : "enable");
  clearTimeout(guard); busy = false; refresh();
};
function refresh() { renderHero(); renderPanels(); }

/* ---------------- butterflies ---------------- */
(function flies() {
  const box = $("flies"); if (!box) return;
  const cols = ["#7FD8FF", "#3FA9F5", "#9B7BFF", "#bfe9ff"];
  let h = "";
  for (let i = 0; i < 7; i++) {
    const left = 6 + (i * 37) % 88, dur = 16 + (i * 7) % 12, delay = -(i * 3.3), dx = ((i % 2) ? 1 : -1) * (20 + (i * 13) % 40), sz = 12 + (i * 5) % 12;
    h += `<div class="fly" style="left:${left}%;bottom:-30px;width:${sz}px;height:${sz}px;color:${cols[i % 4]};animation-duration:${dur}s;animation-delay:${delay}s;--dx:${dx}px">${BFLY}</div>`;
  }
  box.innerHTML = h;
})();

/* ---------------- demo (browser preview) ---------------- */
let DM = null;
function demo(cmd) {
  if (!DM) {
    const st = {}; ALLF.forEach(f => st[f.id] = "1");
    Object.assign(st, { enabled:"1", universal_unlock:"1", target:"120", uu_scope:"all", hot_limit:"44", oem_joyose:"0", oem_gos:"0", oem_cosa:"0", thermal_hint:"0", hint_mgr:"0", freezer:"0", cached_low:"0", lang:"auto" });
    const cp = {}; ["prop","settings","devcfg","nocap","hz","hzsam","hzmi","gamemode","gameset","joyose","gos","cosa","sdfiles","pubg","mc","fixedperf","adaptive","saver","thermal","hint","compile","bucket","trim","idlewl","freezer","cached","appops","blur","vcode"].forEach(k => cp[k] = 1);
    cp.gos = 0; cp.cosa = 0; cp.mc = 0; cp.hzmi = 0;
    DM = { ver:"2.1", why:{gos:"brand",cosa:"brand",mc:"noapp",hzmi:"brand"}, sd:"ok", settings:st, compat:cp, source:"manual", void:false, games:["com.tencent.ig","com.dts.freefireth"], manual:["com.tencent.ig","com.dts.freefireth"],
      pergame:[{pkg:"com.tencent.ig",t:"90",hz:"g"}], rl:["com.facebook.katana"], sl:[], uu:[], hzmax:"120", ingame:"com.tencent.ig", hot:false, loop:true, files:3, backups:21 };
  }
  const a = cmd.split('core.sh" ').pop() || "";
  const [c, k, v, w] = a.split(" ");
  if (c === "apps") return JSON.stringify(["com.tencent.ig","com.dts.freefireth","com.supercell.brawlstars","com.whatsapp","com.facebook.katana","com.spotify.music"]);
  if (c === "fres") return JSON.stringify({ sd:"ok", games:[{pkg:"com.tencent.ig",sel:1,st:"ok",dirs:"Android/data/com.tencent.ig",n:412,h:9,e:2,k:3,t:0},{pkg:"com.dts.freefireth",sel:1,st:"none",dirs:"Android/data/com.dts.freefireth",n:96,h:0,e:0,k:0,t:0}],
    files:[{pkg:"com.tencent.ig",f:"Active.sav",k:["FPSLevel 4 → 7"]},{pkg:"com.tencent.ig",f:"Engine.ini",k:["FrameRateLimit 60 → 120","+ [Echidna] Engine.ini"]}] });
  if (c === "log") return "";
  if (c === "set") DM.settings[k] = v;
  if (c === "enable") DM.settings.enabled = "1"; if (c === "disable") DM.settings.enabled = "0";
  if (c === "gadd") { DM.manual.push(k); DM.games.push(k); }
  if (c === "gdel") { DM.manual = DM.manual.filter(x => x !== k); DM.games = DM.games.filter(x => x !== k); }
  if (c === "pg") { DM.pergame = DM.pergame.filter(x => x.pkg !== k); if (v !== "g" || w !== "g") DM.pergame.push({ pkg:k, t:v, hz:w }); }
  if (c === "blist") { const key = k === "gm" ? "manual" : k, ps = a.split(" ").slice(3), l = DM[key] || [];
    if (v === "add") ps.forEach(p => { if (!l.includes(p)) l.push(p); }); DM[key] = v === "clear" ? [] : v === "del" ? l.filter(x => !ps.includes(x)) : l;
    if (k === "gm") DM.games = DM.manual.slice(); }
  return JSON.stringify(DM);
}

window.__ech = { listSheet, resSheet, applyNow, state:() => S, demo:() => DM };   /* test hooks (no effect on the UI) */
/* status is published by core.sh as a file in webroot: fetch() never blocks the page */
async function fetchJ(name) {
  if (!HAS_API) return null;
  try { const r = await fetch(name + "?t=" + Date.now(), { cache:"no-store" }); if (!r.ok) return null; return JSON.parse(await r.text()); } catch(e) { return null; }
}
async function pullState() { const j = await fetchJ("state.json"); if (j && j.settings) { S = j; return true; } return false; }

/* ---------------- boot ---------------- */
(async () => {
  if (HAS_API && ksu.fullScreen) { try { ksu.fullScreen(true); } catch(e){} }
  LANG = pickLang(); applyLang(); renderTabs();
  if (!(await pullState())) await coreJ("status");
  if (S.settings.lang && S.settings.lang !== "auto" && I18N[S.settings.lang] && !store.get("ech_lang")) { LANG = S.settings.lang; applyLang(); renderTabs(); }
  loadLabels((S.games || []).concat(S.rl || [], S.sl || [], S.uu || []));
  refresh();
  sendLabels();
  if (HAS_API && S.settings.enabled === "1" && !S.loop) core("ensure");
  let miss = 0;
  setInterval(async () => {
    if (busy || pending || document.hidden || $("sheet").classList.contains("on")) return;
    const old = S.ingame + "|" + S.hot + "|" + S.source + "|" + (S.games || []).length;
    if (await pullState()) miss = 0; else if (++miss % 4 === 0) await coreJ("status"); else return;
    renderHero(); if (old !== S.ingame + "|" + S.hot + "|" + S.source + "|" + (S.games || []).length) renderPanels();
  }, 3000);
})();
})();
