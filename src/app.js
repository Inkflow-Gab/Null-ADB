import './style.css';
import { AXMANAGER, DIRECTORY, REPOSITORY, categories, community, diagnostics, entries, featured, selectEntries, snapshotDate } from './catalog.js';
import { getBridge, runDiagnostic } from './bridge.js';
import { icon } from './icons.js';

const insideHost = Boolean(getBridge());
if (insideHost) {
  // Let the host fit the WebView to system bars rather than using overlapping insets.
  try { globalThis.ksu?.enableInsets?.(false); } catch { /* Older bridge */ }
}
const byId = new Map(entries.map(entry => [entry.id, entry]));
const pages = { overview: 'Overview', explore: 'Explore plugins', saved: 'Saved plugins', diagnostics: 'Diagnostics' };
const itemText = count => `${count} ${count === 1 ? 'plugin' : 'plugins'}`;
const escapeHtml = input => String(input).replace(/[&<>"']/g, char => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);
const pageFromHash = () => Object.hasOwn(pages, location.hash.slice(1)) ? location.hash.slice(1) : 'overview';
const state = { page: pageFromHash(), query: '', category: 'All', sort: 'default', limit: 12, saved: loadSaved() };
let modalSequence = 0;
let toastTimer;

function loadSaved() {
  try {
    const stored = JSON.parse(localStorage.getItem('null-adb:saved') ?? '[]');
    return new Set(Array.isArray(stored) ? stored.filter(id => byId.has(id)) : []);
  } catch { return new Set(); }
}

const shortcut = navigator.platform?.toLowerCase().includes('mac') ? '⌘ K' : 'Ctrl K';
const $ = selector => document.querySelector(selector);
const navLink = (page, glyph) => `<a class="nav-link" data-route="${page}" href="#${page}">${icon(glyph, 18)}<span>${pages[page]}</span>${page === 'saved' ? '<span class="nav-count" id="saved-count"></span>' : ''}</a>`;
const externalTarget = insideHost ? '' : ' target="_blank"';
const ext = (href, label, className = '', glyph = 'diagonal') => `<a class="${className}" href="${href}"${externalTarget} rel="noopener noreferrer">${label}${icon(glyph, 15)}</a>`;

$('#app').innerHTML = `
  <a class="skip" href="#main">Skip to content</a>
  <aside class="sidebar" id="sidebar" aria-label="Main menu">
    <a class="brand" data-route="overview" href="#overview">
      <img src="./mark.svg" width="42" height="42" alt="" />
      <span><strong>Null-ADB<span class="brand-period">.</span></strong><small>PLUGIN WORKSPACE</small></span>
    </a>
    <nav class="main-nav" aria-label="Workspace">
      <p class="nav-label">WORKSPACE</p>
      ${navLink('overview', 'grid')}
      ${navLink('explore', 'blocks')}
      ${navLink('saved', 'bookmark')}
      ${navLink('diagnostics', 'activity')}
      <p class="nav-label resources">RESOURCES</p>
      <button class="nav-link" type="button" data-action="setup">${icon('help', 18)}<span>Setup guide</span></button>
      <a class="nav-link" href="${REPOSITORY}"${externalTarget} rel="noopener noreferrer">${icon('code', 18)}<span>Source code</span>${icon('diagonal', 14)}</a>
    </nav>
    <div class="sidebar-bottom">
      <button type="button" class="host-card" data-action="setup">
        <span class="host-icon">${icon('plug', 17)}</span>
        <span><strong>${insideHost ? 'AxManager WebUI' : 'Browser preview'}</strong><small><i class="status-dot"></i>${insideHost ? 'Bridge available' : 'No device connected'}</small></span>
        ${icon('chevron', 15)}
      </button>
      <div class="sidebar-version"><span>NULL-ADB / v0.1.0</span><span>BUILD 001</span></div>
    </div>
  </aside>
  <button class="drawer-scrim" type="button" data-action="menu" aria-label="Close navigation" tabindex="-1"></button>
  <div class="workspace" id="workspace">
    <header class="topbar">
      <button type="button" class="icon-button menu-toggle" data-action="menu" aria-expanded="false" aria-controls="sidebar" aria-label="Toggle menu">${icon('menu', 21)}</button>
      <div class="breadcrumb">${icon('terminal', 17)}<span>Workspace</span>${icon('chevron', 14)}<strong id="breadcrumb"></strong></div>
      <div class="top-controls">
        <div class="search-box" role="search">
          ${icon('search', 17)}<input type="search" id="search" placeholder="Search plugins…" aria-label="Search plugins" autocomplete="off" />
          <kbd aria-hidden="true">${shortcut}</kbd>
        </div>
        <button type="button" class="button button-download" data-action="setup">${icon(insideHost ? 'plug' : 'download', 16)}<span>${insideHost ? 'Device setup' : 'Get Null-ADB'}</span></button>
      </div>
    </header>
    <main id="main" tabindex="-1"></main>
    <footer class="footer"><span><b>Null-ADB</b> <span class="foot-dot">·</span> Built for the AxManager community.</span>${ext(DIRECTORY, 'Magisk Module directory')}</footer>
  </div>
  <dialog id="modal" aria-labelledby="modal-title"><div id="modal-inner"></div></dialog>
  <div id="toast" role="status" aria-live="polite" class="toast"></div>
`;

function updateNav() {
  for (const link of document.querySelectorAll('.main-nav [data-route]')) {
    if (link.dataset.route === state.page) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  }
  $('#breadcrumb').textContent = pages[state.page];
  $('#saved-count').textContent = state.saved.size || '';
  document.title = `Null-ADB — ${state.page === 'overview' ? 'Plugin Hub' : pages[state.page]}`;
}

function render(animate = true) {
  updateNav();
  const main = $('#main');
  main.innerHTML = `<div class="page${animate ? ' page-in' : ''}">${state.page === 'overview' ? overview() : listing()}</div>`;
  if (state.page !== 'overview') renderResults();
}

function heading(title, description, action = '') {
  return `<section class="page-heading"><div><p class="eyebrow"><span class="eyebrow-line"></span> ANDROID TOOLKIT</p><h1>${title}</h1><p class="page-description">${description}</p></div>${action}</section>`;
}

function overview() {
  const stats = [
    { glyph: 'blocks', tone: 'mint', label: 'Community listings', number: community.length, page: 'explore' },
    { glyph: 'grid', tone: 'purple', label: 'Categories', number: Object.keys(categories).length, action: 'categories' },
    { glyph: 'activity', tone: 'blue', label: 'Built-in diagnostics', number: diagnostics.length, page: 'diagnostics' },
    { glyph: 'bookmark', tone: 'amber', label: 'Saved plugins', number: state.saved.size, page: 'saved', id: 'saved-stat' },
  ];
  return `
    ${heading('Plugin Hub', 'Discover tools to make Android work the way you want.', ext(DIRECTORY, 'Upstream directory', 'button button-outline upstream'))}
    <section class="hero" aria-labelledby="hero-title">
      <div class="hero-art" aria-hidden="true"></div>
      <div class="hero-content">
        <div class="hero-pill"><i class="status-dot"></i> BUILT FOR AXMANAGER</div>
        <h2 id="hero-title">Take control of<br><em>your Android.</em></h2>
        <p>Explore community plugins and run on-device diagnostics from one clean, rootless workspace.</p>
        <div class="hero-actions">
          <a href="#explore" data-route="explore" class="button button-primary">${icon('blocks', 16)} Explore plugins ${icon('arrow', 16)}</a>
          <button type="button" class="button button-hero" data-action="setup">${icon('help', 16)} Setup guide</button>
        </div>
      </div>
      <div class="hero-index" aria-hidden="true"><span></span> NULL-ADB / CORE</div>
    </section>
    <section class="stats" aria-label="Workspace shortcuts">
      ${stats.map(({ glyph, tone, label, number, page, action, id }) => `<a class="stat" ${action ? `data-action="${action}"` : `data-route="${page}"`} href="#${page ?? 'explore'}"><span class="stat-icon tone-${tone}">${icon(glyph, 20)}</span><span class="stat-text"><b${id ? ` id="${id}"` : ''}>${number}</b><small>${label}</small></span></a>`).join('')}
    </section>
    <section class="featured" aria-labelledby="featured-title">
      <div class="section-heading"><div><h2 id="featured-title">Featured plugins</h2><p>Meet a few standouts from the AxManager community.</p></div><a class="text-link" data-route="explore" href="#explore">View all plugins ${icon('arrow', 17)}</a></div>
      <div class="cards">${featured.map(card).join('')}</div>
    </section>
  `;
}

function card(entry) {
  const { icon: defaultIcon, tone } = categories[entry.category] || { icon: 'blocks', tone: 'mint' };
  const saved = state.saved.has(entry.id);
  return `<article class="plugin-card">
    <div class="card-top"><span class="plugin-icon tone-${tone}">${icon(entry.icon ?? defaultIcon, 23)}</span>
    <span class="category tone-${tone}">${entry.category}</span>
    <button class="icon-button bookmark${saved ? ' marked' : ''}" type="button" data-action="save" data-id="${entry.id}" aria-pressed="${saved}" aria-label="${saved ? 'Remove' : 'Save'} ${escapeHtml(entry.name)}">${icon('bookmark', 18)}</button></div>
    <h3>${escapeHtml(entry.name)}</h3>
    <p class="author">${entry.bundled ? 'Built in · Read-only' : `by @${escapeHtml(entry.author)}`}</p>
    <p class="card-description">${escapeHtml(entry.description)}</p>
    <div class="card-foot"><span class="version">v${escapeHtml(entry.version)}</span><button type="button" class="card-link" data-action="details" data-id="${entry.id}">${entry.bundled ? 'Open tool' : 'View details'} ${icon(entry.bundled ? 'arrow' : 'diagonal', 15)}</button></div>
  </article>`;
}

const listingCopy = {
  explore: ['Explore plugins', 'Search community releases, compare categories, and save your shortlist.'],
  saved: ['Saved plugins', 'Keep the plugins and tools you want to revisit in one place.'],
  diagnostics: ['Diagnostics', 'Read live device information in AxManager without changing system settings.'],
};

function listing() {
  return `${heading(...listingCopy[state.page], state.page === 'explore' ? ext(DIRECTORY, 'Full upstream directory', 'button button-outline upstream') : '')}
    ${state.page === 'diagnostics' ? `<aside class="notice">${icon(insideHost ? 'shield' : 'plug', 20)}<div><strong>${insideHost ? 'Read-only tools' : 'You’re in browser preview'}</strong><p>${insideHost ? 'These tools only read from your Android device. Nothing is uploaded.' : 'You can inspect sample output here. Install the Null-ADB ZIP in AxManager for live device data.'}</p></div>${!insideHost ? `<button data-action="setup" type="button" class="text-link">Setup guide ${icon('arrow', 16)}</button>` : ''}</aside>` : ''}
    <div class="filters" role="group" aria-label="Plugin categories">
      ${['All', ...Object.keys(categories)].map(category => `<button type="button" class="filter-chip" aria-pressed="${state.category === category}" data-action="filter" data-category="${category}">${category === 'All' ? icon('blocks', 15) : icon(categories[category].icon, 15)}${category === 'All' ? 'All plugins' : category}</button>`).join('')}
    </div>
    <div class="results-heading"><p id="results-count" role="status"></p><label class="sort">${icon('filter', 16)}<span class="sr-only">Sort plugins</span><select id="sort"><option value="default">${state.page === 'explore' ? 'Directory order' : 'Default order'}</option><option value="name">Name A–Z</option><option value="category">Category</option></select>${icon('down', 14)}</label></div>
    <div id="results"></div>
    ${state.page === 'explore' ? `<p class="snapshot-note">Directory snapshot: <time datetime="${snapshotDate}">${snapshotDate}</time>. Follow upstream links for current releases and compatibility.</p>` : ''}`;
}

function renderResults() {
  const base = state.page === 'saved' ? [...state.saved].map(id => byId.get(id)) : state.page === 'diagnostics' ? diagnostics : community;
  const items = selectEntries(base, state);
  $('#sort').value = state.sort;
  $('#results-count').textContent = `${itemText(items.length)}${state.query ? ` matching “${state.query}”` : ''}`;
  if (!items.length) {
    const noSaved = state.page === 'saved' && state.saved.size === 0;
    $('#results').innerHTML = `<div class="empty"><div class="stat-icon tone-mint">${icon(noSaved ? 'bookmark' : 'search', 21)}</div><h2>${noSaved ? 'Nothing saved yet' : 'No matching plugins'}</h2><p>${noSaved ? 'Bookmark a plugin to create your own shortlist.' : 'Try a different search term or category.'}</p>${noSaved ? '<a href="#explore" data-route="explore" class="button button-primary">Explore plugins</a>' : '<button class="button button-outline" type="button" data-action="reset">Clear filters</button>'}</div>`;
    return;
  }
  $('#results').innerHTML = `<div class="cards">${items.slice(0, state.limit).map(card).join('')}</div>${items.length > state.limit ? `<div class="load-row"><span>Showing ${state.limit} of ${items.length}</span><button class="button button-outline" type="button" data-action="more">Load more ${icon('down', 16)}</button></div>` : ''}`;
}

function changePage(page, { fromSearch = false, push = true } = {}) {
  if (!Object.hasOwn(pages, page)) return;
  if (push && location.hash !== `#${page}`) {
    try { history.pushState(null, '', `#${page}`); } catch { /* Some Android WebViews restrict custom-scheme history. */ }
  }
  if (!fromSearch) {
    state.query = '';
    $('#search').value = '';
  }
  state.category = 'All';
  state.sort = 'default';
  state.limit = 12;
  state.page = page;
  setDrawer(false);
  render(!fromSearch);
  window.scrollTo({ top: 0, behavior: 'instant' });
  if (!fromSearch) $('#main').focus({ preventScroll: true });
}

function toggleSaved(id) {
  const entry = byId.get(id);
  if (!entry) return;
  const added = !state.saved.has(id);
  if (added) state.saved.add(id); else state.saved.delete(id);
  try { localStorage.setItem('null-adb:saved', JSON.stringify([...state.saved])); } catch { /* Session-only in restricted WebViews. */ }
  updateNav();
  const stat = $('#saved-stat');
  if (stat) stat.textContent = state.saved.size;
  for (const button of document.querySelectorAll(`[data-action="save"][data-id="${id}"]`)) {
    button.setAttribute('aria-pressed', String(added));
    button.setAttribute('aria-label', `${added ? 'Remove' : 'Save'} ${entry.name}`);
    button.classList.toggle('marked', added);
  }
  if (state.page === 'saved') {
    const wasModal = $('#modal').open;
    renderResults();
    if (!wasModal) ($('#results [data-action="save"]') ?? $('#results .empty a') ?? $('.filters button[aria-pressed="true"]'))?.focus();
  }
  notify(added ? 'Plugin saved to your shortlist.' : 'Plugin removed from your shortlist.');
}

function notify(message) {
  $('#toast').innerHTML = `${icon('check', 17)}<span>${escapeHtml(message)}</span>`;
  $('#toast').classList.add('show');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => $('#toast').classList.remove('show'), 2600);
}

function showModal(content) {
  modalSequence++;
  $('#modal-inner').innerHTML = `<button class="icon-button modal-close" type="button" data-action="close" aria-label="Close dialog">${icon('x', 22)}</button>${content}`;
  if (!$('#modal').open) $('#modal').showModal();
  $('#modal .modal-close').focus();
}

function showSetup() {
  showModal(`<span class="plugin-icon tone-mint">${icon('console', 24)}</span><p class="eyebrow modal-kicker">AXMANAGER WEBUI</p><h2 id="modal-title">Set up Null-ADB</h2><p>Null-ADB is a plugin for AxManager, not a standalone Android app. The WebUI and diagnostics are bundled in one ZIP.</p>
    <ol class="setup-steps"><li><span>01</span><div><strong>Start AxManager</strong><p>Install AxManager and activate its service using Android wireless debugging or ADB.</p></div></li><li><span>02</span><div><strong>Import the Null-ADB ZIP</strong><p>From the AxManager plugin screen, select Install and choose the downloaded ZIP.</p></div></li><li><span>03</span><div><strong>Open the WebUI</strong><p>Select Null-ADB Plugin Hub, open its WebUI, and try a tool in Diagnostics.</p></div></li></ol>
    <div class="modal-actions">${insideHost ? '' : `<a class="button button-primary" download href="./downloads/null-adb.zip">${icon('download', 16)} Download ZIP</a>`}${ext(AXMANAGER, 'AxManager project', 'button button-outline')}</div>`);
}

function showDetails(entry) {
  if (!entry) return;
  const { icon: fallback, tone } = categories[entry.category] || { icon: 'blocks', tone: 'mint' };
  const saved = state.saved.has(entry.id);
  const originLabel = entry.bundled ? 'BUILT-IN DIAGNOSTIC' : 'COMMUNITY LISTING';
  showModal(`<span class="plugin-icon tone-${tone}">${icon(entry.icon ?? fallback, 24)}</span><p class="eyebrow modal-kicker">${originLabel}</p><h2 id="modal-title">${escapeHtml(entry.name)}</h2><p>${escapeHtml(entry.description)}</p>
    <dl class="metadata"><div><dt>Author</dt><dd>${entry.bundled ? 'Null-ADB' : `@${escapeHtml(entry.author)}`}</dd></div><div><dt>Version</dt><dd>v${escapeHtml(entry.version)}</dd></div><div><dt>Category</dt><dd>${entry.category}</dd></div></dl>
    ${entry.bundled ? `<p class="detail-note">${insideHost ? 'This command reads local device data. No changes are made and nothing is uploaded.' : 'Browser preview only. Sample output does not come from your device.'}</p><section id="diagnostic-output" aria-live="polite" hidden></section>` : '<p class="detail-note">This is a third-party listing, not a bundled or verified download. Review the upstream source, permissions and device requirements before installing.</p>'}
    <div class="modal-actions">${entry.bundled ? `<button class="button button-primary" type="button" data-action="run" data-id="${entry.id}">${icon('terminal', 16)} ${insideHost ? 'Run diagnostic' : 'Show sample'}</button>${ext(entry.url, 'Source credit', 'button button-outline')}` : ext(entry.url, 'Open upstream listing', 'button button-primary')}
      <button class="icon-button bookmark modal-bookmark${saved ? ' marked' : ''}" type="button" data-action="save" data-id="${entry.id}" aria-pressed="${saved}" aria-label="${saved ? 'Remove' : 'Save'} ${escapeHtml(entry.name)}">${icon('bookmark', 19)}</button></div>`);
}

async function outputDiagnostic(button, entry) {
  if (!entry?.bundled) return;
  const sequence = modalSequence;
  const output = $('#diagnostic-output');
  button.disabled = true;
  output.hidden = false;
  output.textContent = insideHost ? 'Reading device…' : 'Preparing sample…';
  let label, text;
  try {
    text = insideHost ? await runDiagnostic(entry.id) : entry.sample;
    label = insideHost ? 'DEVICE OUTPUT' : 'SAMPLE OUTPUT';
  } catch (error) {
    text = error.message;
    label = 'DIAGNOSTIC UNAVAILABLE';
  }
  if (sequence !== modalSequence || !$('#modal').open) return;
  const heading = document.createElement('strong');
  heading.textContent = label;
  const body = document.createElement('pre');
  body.textContent = text;
  output.replaceChildren(heading, body);
  button.disabled = false;
}

const isMobile = () => matchMedia('(max-width: 820px)').matches;
function setDrawer(open) {
  const previous = document.body.classList.contains('drawer-open');
  open = open && isMobile();
  document.body.classList.toggle('drawer-open', open);
  $('.menu-toggle').setAttribute('aria-expanded', String(open));
  $('#sidebar').inert = isMobile() && !open;
  $('#workspace').inert = open;
  if (open) $('#sidebar .brand').focus();
  else if (previous && isMobile()) $('.menu-toggle').focus();
}

$('#modal').addEventListener('click', event => {
  if (event.target !== $('#modal')) return;
  const bounds = event.target.getBoundingClientRect();
  if (event.clientX < bounds.left || event.clientX > bounds.right || event.clientY < bounds.top || event.clientY > bounds.bottom) $('#modal').close();
});
$('#modal').addEventListener('close', () => { modalSequence++; });

$('#app').addEventListener('click', event => {
  const target = event.target.closest('[data-action], [data-route]');
  if (!target || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
  const { action, route, id, category } = target.dataset;
  if (route) { event.preventDefault(); changePage(route); return; }
  switch (action) {
    case 'menu': setDrawer(!document.body.classList.contains('drawer-open')); break;
    case 'setup': setDrawer(false); showSetup(); break;
    case 'close': $('#modal').close(); break;
    case 'save': toggleSaved(id); break;
    case 'details': showDetails(byId.get(id)); break;
    case 'run': outputDiagnostic(target, byId.get(id)); break;
    case 'categories': event.preventDefault(); changePage('explore'); $('.filters button')?.focus(); break;
    case 'filter':
      state.category = category; state.limit = 12;
      for (const button of document.querySelectorAll('.filter-chip')) button.setAttribute('aria-pressed', String(button === target));
      renderResults(); break;
    case 'more': {
      const previousLimit = state.limit;
      state.limit += 12;
      renderResults();
      $('#results .button[data-action="more"]')?.focus({ preventScroll: true });
      if (!$('#results .button[data-action="more"]')) document.querySelectorAll('#results [data-action="details"]')[previousLimit]?.focus({ preventScroll: true });
      break;
    }
    case 'reset':
      state.query = ''; $('#search').value = '';
      state.category = 'All';
      for (const button of document.querySelectorAll('.filter-chip')) button.setAttribute('aria-pressed', String(button.dataset.category === 'All'));
      renderResults(); $('#search').focus(); break;
  }
});
$('#app').addEventListener('change', event => {
  if (event.target.id !== 'sort') return;
  state.sort = event.target.value; state.limit = 12; renderResults();
});
$('#search').addEventListener('input', event => {
  state.query = event.target.value;
  state.limit = 12;
  if (state.page === 'overview') { if (state.query.trim()) changePage('explore', { fromSearch: true }); }
  else renderResults();
});
window.addEventListener('popstate', () => changePage(pageFromHash(), { push: false }));
window.addEventListener('keydown', event => {
  if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k' && !$('#modal').open) {
    event.preventDefault(); setDrawer(false); $('#search').focus();
  }
  if (event.key === 'Escape' && !$('#modal').open && document.body.classList.contains('drawer-open')) setDrawer(false);
});
matchMedia('(max-width: 820px)').addEventListener('change', () => setDrawer(false));
setDrawer(false);
render();
