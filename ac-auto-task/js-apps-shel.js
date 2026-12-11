// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Mockup shell: routing, tabs, sidebar, panel, search
// Flo: read hash > open tab > draw screen > update chrome
// I/O: clicks and URL hash > page only, nothing sent
// ===================================================================
const CFAP = { homez: 'home/main', slotz: 4, themz: 'apps_theme', zoomz: [-2, 4], small: '(max-width: 600px)', wide: '(min-width: 1024px)' };
const byId = (iden) => document.getElementById(iden);
const state = { tabz: [], pagez: new Map(), logz: [], side: 'apps', open: new Set(), zoom: 0, panl: 'outp', outp: new Map(), cmdz: new Map(), pick: 0 };
const scrnOf = (name) => Object.hasOwn(SCRN, name) ? SCRN[name] : KIND.some((kind) => kind.appz.includes(name)) ? GENR(name) : null;
const routeOf = (text) => { const [name, act] = String(text || '').split('/'); const scrn = scrnOf(name); if (!scrn) return CFAP.homez; return name + '/' + (scrn.actz[act] ? act : Object.keys(scrn.actz)[0]); };
const nowRoute = () => routeOf(location.hash.slice(1));
const goto = (dest) => { const next = routeOf(dest); byId('apps').classList.remove('apps-side-open'); if ('#' + next === location.hash) draw(); else location.hash = next; };
const readSet = (key) => { try { return localStorage.getItem(key); } catch { return null; } };
const writeSet = (key, val) => { try { localStorage.setItem(key, val); } catch { return; } };
function setTheme(name) { document.documentElement.dataset.theme = name; writeSet(CFAP.themz, name); }
function setZoom(step) { state.zoom = Math.max(CFAP.zoomz[0], Math.min(CFAP.zoomz[1], state.zoom + step)); document.documentElement.style.setProperty('--apps-zoom', 1 + state.zoom / 10); }
function emit(route, kind, text, cmdz) { const time = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }); const rows = state.outp.get(route) || []; rows.push([kind, time + '  ' + text]); state.outp.set(route, rows); if (cmdz) state.cmdz.set(route, cmdz); state.logz.push([kind, time + '  ' + route + '  ' + text]); byId('apps').classList.add('apps-panl-open'); state.panl = 'outp'; drawPanel(route); }
function drawPanel(route) {
const body = byId('appsPanlBody'); const [name, act] = route.split('/'); const actn = scrnOf(name).actz[act];
for (const tabz of byId('appsPanlTabs').children) tabz.setAttribute('aria-selected', String(tabz.dataset.panl === state.panl));
const rows = state.panl === 'outp' ? state.outp.get(route) || [] : state.panl === 'logz' ? state.logz : [['info', state.cmdz.get(route) || (actn && actn.cmdz) || 'no command on this screen']];
body.replaceChildren(...(rows.length ? rows.map(([kind, text]) => make('p', { class: 'apps-line apps-line-' + kind, text })) : [make('p', { class: 'apps-line', text: 'Nothing yet' })])); body.scrollTop = body.scrollHeight;
const last = (state.outp.get(route) || []).slice(-1)[0]; byId('appsPanlPeek').textContent = last ? last[1] : 'Result · Logs'; }
function drawHead(name, act, scrn) {
byId('appsTitl').textContent = scrn.titl; document.title = scrn.titl + ' · zz-base mockup'; byId('appsInfo').textContent = scrn.info;
const acts = Object.entries(scrn.actz); const room = matchMedia(CFAP.small).matches ? 1 : CFAP.slotz; const shown = acts.slice(0, room); if (acts.length > room && !shown.some(([key]) => key === act)) shown[shown.length - 1] = acts.find(([key]) => key === act);
const mkAct = ([key, actn]) => make('button', { type: 'button', class: 'apps-btn' + (key === act ? ' apps-on' : ''), text: actn.labl, on: { click: () => goto(name + '/' + key) } });
const rest = acts.filter((item) => !shown.includes(item)); const more = rest.length ? make('details', { class: 'apps-more' }, make('summary', { class: 'apps-btn', 'aria-label': 'More actions' }, icon('ellipsis')), make('div', { class: 'apps-drop' }, ...rest.map(mkAct))) : null;
byId('appsSlot').replaceChildren(...(acts.length > 1 ? [...shown.map(mkAct), more].filter(Boolean) : [])); }
function drawTabs(route) {
byId('appsTabs').replaceChildren(...state.tabz.map((item) => { const [name, act] = item.split('/'); const scrn = scrnOf(name); const labl = scrn.titl + (Object.keys(scrn.actz).length > 1 ? ' · ' + scrn.actz[act].labl : ''); return make('div', { class: 'apps-tabx' + (item === route ? ' apps-on' : '') }, make('button', { type: 'button', class: 'apps-tabn', role: 'tab', 'aria-selected': String(item === route), on: { click: () => goto(item) } }, icon(scrn.icon), make('span', { text: labl })), make('button', { type: 'button', class: 'apps-tabc', 'aria-label': 'Close ' + labl, on: { click: () => shut(item) } }, icon('x'))); }), make('button', { type: 'button', class: 'apps-tabc apps-tabp', 'aria-label': 'New terminal', on: { click: () => goto('term/main') } }, icon('plus')));
byId('appsPick').replaceChildren(...state.tabz.map((item) => { const [name, act] = item.split('/'); const opt = make('option', { value: item, text: scrnOf(name).titl + ' › ' + scrnOf(name).actz[act].labl }); opt.selected = item === route; return opt; })); }
function shut(item) { const indx = state.tabz.indexOf(item); state.tabz.splice(indx, 1); state.pagez.delete(item); state.outp.delete(item); const next = state.tabz[Math.max(0, indx - 1)] || CFAP.homez; if (item === nowRoute()) goto(next); else drawTabs(nowRoute()); paintIcons(); }
function drawSide() {
const body = byId('appsSideBody'); const find = byId('appsSideFind').value.toLowerCase(); const route = nowRoute();
for (const btnz of byId('appsRail').querySelectorAll('[data-side]')) btnz.setAttribute('aria-pressed', String(btnz.dataset.side === state.side && !/^(home|conf)\//.test(route)));
byId('appsSideName').textContent = state.side === 'apps' ? 'Apps' : SIDE[state.side][0];
const link = (text, dest, clas = '') => make('button', { type: 'button', class: 'apps-link ' + clas + (dest === route ? ' apps-on' : ''), text, on: { click: () => goto(dest) } });
if (state.side !== 'apps') { const [, items, dest] = SIDE[state.side]; const hits = items.filter((text) => text.toLowerCase().includes(find)); body.replaceChildren(...(hits.length ? hits.map((text) => link(text, dest)) : [emptyBox('No match')])); paintIcons(); return; }
const daily = ['partners', 'products', 'queue'].filter((name) => SCRN[name].titl.toLowerCase().includes(find)).flatMap((name) => [make('button', { type: 'button', class: 'apps-link apps-dayz' + (route.startsWith(name + '/') ? ' apps-on' : ''), on: { click: () => goto(name) } }, icon(SCRN[name].icon), make('span', { text: SCRN[name].titl })), ...(route.startsWith(name + '/') ? Object.entries(SCRN[name].actz).map(([key, actn]) => link(actn.labl, name + '/' + key, 'apps-kidz')) : [])]);
const folds = KIND.map((kind) => { const hits = kind.appz.filter((app) => app.includes(find) || kind.name.includes(find)); if (!hits.length) return null; const open = Boolean(find) || state.open.has(kind.name) || hits.includes(route.split('/')[0]); return make('div', {}, make('button', { type: 'button', class: 'apps-fold', 'aria-expanded': String(open), on: { click: () => { if (state.open.has(kind.name)) state.open.delete(kind.name); else state.open.add(kind.name); drawSide(); } } }, icon(open ? 'chevron-down' : 'chevron-right'), make('span', { text: kind.name + ' ' + hits.length })), ...(open ? hits.map((app) => link(app, app + '/main', 'apps-kidz')) : [])); }).filter(Boolean);
const all = [...daily, ...folds]; body.replaceChildren(...(all.length ? all : [emptyBox('No app matches')])); paintIcons(); }
function draw() {
const route = nowRoute(); const [name, act] = route.split('/'); const scrn = scrnOf(name); const actn = scrn.actz[act];
if (!state.tabz.includes(route)) state.tabz.push(route);
if (!state.pagez.has(route)) state.pagez.set(route, make('div', { class: 'apps-page' }, make('div', { class: 'apps-crum', text: scrn.titl + ' › ' + actn.labl }), DRAW[actn.type](actn, (kind, text, cmdz) => emit(route, kind, text, cmdz), goto)));
byId('appsView').replaceChildren(state.pagez.get(route)); drawHead(name, act, scrn); drawTabs(route); drawSide(); drawPanel(route);
for (const btnz of byId('appsRail').querySelectorAll('[data-dest]')) btnz.setAttribute('aria-current', String(btnz.dataset.dest === name));
paintIcons(); }
const findAll = () => [...Object.keys(SCRN), ...KIND.flatMap((kind) => kind.appz)].flatMap((name) => Object.entries(scrnOf(name).actz).map(([key, actn]) => [scrnOf(name).titl + ': ' + actn.labl, name + '/' + key, scrnOf(name).icon]));
function drawFind() { const text = byId('appsFindInpt').value.toLowerCase(); const hits = findAll().filter(([labl]) => text.split(/\s+/).every((word) => labl.toLowerCase().includes(word))).slice(0, 12); state.pick = Math.max(0, Math.min(state.pick, hits.length - 1)); byId('appsFindList').replaceChildren(...(hits.length ? hits.map(([labl, dest, icoz], indx) => make('button', { type: 'button', class: 'apps-hitz' + (indx === state.pick ? ' apps-on' : ''), 'data-dest': dest, on: { click: () => { shutFind(); goto(dest); } } }, icon(icoz), make('span', { text: labl }))) : [emptyBox('No match')])); paintIcons(); }
function openFind() { const dlog = byId('appsFind'); if (dlog.open) return; byId('appsFindInpt').value = ''; state.pick = 0; drawFind(); dlog.showModal(); byId('appsFindInpt').focus(); }
function shutFind() { byId('appsFind').close(); }
function bind() {
byId('appsFindBtn').addEventListener('click', openFind); byId('appsFindInpt').addEventListener('input', () => { state.pick = 0; drawFind(); });
byId('appsFindInpt').addEventListener('keydown', (evnt) => { if (evnt.key === 'ArrowDown' || evnt.key === 'ArrowUp') { evnt.preventDefault(); state.pick += evnt.key === 'ArrowDown' ? 1 : -1; drawFind(); } if (evnt.key === 'Enter') { evnt.preventDefault(); const hit = byId('appsFindList').children[state.pick]; if (hit && hit.dataset.dest) hit.click(); } });
byId('appsFind').addEventListener('click', (evnt) => { if (evnt.target === byId('appsFind')) shutFind(); });
document.addEventListener('keydown', (evnt) => { if ((evnt.ctrlKey || evnt.metaKey) && evnt.key.toLowerCase() === 'k') { evnt.preventDefault(); openFind(); } if (evnt.key === 'Escape') byId('apps').classList.remove('apps-side-open'); });
byId('appsSideBtn').addEventListener('click', () => byId('apps').classList.toggle(matchMedia(CFAP.wide).matches ? 'apps-side-shut' : 'apps-side-open'));
byId('appsSideVeil').addEventListener('click', () => byId('apps').classList.remove('apps-side-open'));
byId('appsRail').addEventListener('click', (evnt) => { const btnz = evnt.target.closest('button'); if (!btnz) return; if (btnz.dataset.dest) { goto(btnz.dataset.dest); return; } const same = state.side === btnz.dataset.side; state.side = btnz.dataset.side; byId('appsSideFind').value = ''; const clas = byId('apps').classList; if (matchMedia(CFAP.wide).matches) clas.toggle('apps-side-shut', same && !clas.contains('apps-side-shut')); else clas.toggle('apps-side-open', !(same && clas.contains('apps-side-open'))); drawSide(); });
byId('appsSideFind').addEventListener('input', drawSide);
byId('appsPick').addEventListener('change', (evnt) => goto(evnt.target.value));
byId('appsPickShut').addEventListener('click', () => shut(nowRoute())); byId('appsPickNewz').addEventListener('click', () => goto('term/main'));
byId('appsThemeBtn').addEventListener('click', () => setTheme(document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark'));
byId('appsFontDec').addEventListener('click', () => setZoom(-1)); byId('appsFontInc').addEventListener('click', () => setZoom(1));
byId('appsPanlTabs').addEventListener('click', (evnt) => { const btnz = evnt.target.closest('button'); if (!btnz) return; state.panl = btnz.dataset.panl; byId('apps').classList.add('apps-panl-open'); drawPanel(nowRoute()); });
byId('appsPanlBtn').addEventListener('click', () => byId('apps').classList.toggle('apps-panl-open'));
byId('appsWarnBtn').addEventListener('click', () => goto('sche/list')); byId('appsApprBtn').addEventListener('click', () => goto('queue/list'));
matchMedia(CFAP.small).addEventListener('change', draw); window.addEventListener('hashchange', () => { if (matchMedia(CFAP.small).matches) byId('apps').classList.remove('apps-panl-open'); draw(); });
const tick = () => { byId('appsTime').textContent = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }); }; tick(); setInterval(tick, 15000); }
bind(); draw();
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
