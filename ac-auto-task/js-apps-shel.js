// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shell: routing, tabs, sidebar, panel, footer
// Flo: read hash > open tab > draw screen > update chrome
// I/O: URL hash, state and live data > page
// ===================================================================
const CFAP = { homez: 'home/main', slotz: { desk: 4, tab: 3, mobi: 1 }, themz: 'apps_theme', zoomz: [-2, 4], zstep: 0.1, hitz: 12, tick: 15000 };
const byId = (iden) => document.getElementById(iden);
const state = { tabz: [], pagez: new Map(), logz: [], side: 'apps', open: new Set(), zoom: 0, panl: 'outp', outp: new Map(), cmdz: new Map(), pick: 0, view: '', wrap: true, lock: false };
const viewOf = () => getComputedStyle(document.documentElement).getPropertyValue('--view').trim() || 'desk';
const scrnOf = (name) => Object.hasOwn(SCRN, name) ? SCRN[name] : KIND.some((kind) => kind.appz.includes(name)) ? GENR(name) : null;
const routeOf = (text) => { const [name, act] = String(text || '').split('/'); const scrn = scrnOf(name); if (!scrn) return CFAP.homez; return name + '/' + (Object.hasOwn(scrn.actz, act || '') ? act : Object.keys(scrn.actz)[0]); };
const nowRoute = () => routeOf(location.hash.slice(1));
const goto = (dest) => { const next = routeOf(dest); byId('apps').classList.remove('apps-side-open'); if ('#' + next === location.hash) draw(); else location.hash = next; };
const writeSet = (key, val) => { try { localStorage.setItem(key, val); } catch { return; } };
function setTheme(name) { document.documentElement.dataset.theme = name; writeSet(CFAP.themz, name); }
function setZoom(step) { state.zoom = Math.max(CFAP.zoomz[0], Math.min(CFAP.zoomz[1], state.zoom + step)); document.documentElement.style.setProperty('--zoom', 1 + state.zoom * CFAP.zstep); }
const nowTime = () => new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
function emit(route, kind, text, cmdz) { const rows = state.outp.get(route) || []; rows.push([kind, nowTime() + '  ' + text]); state.outp.set(route, rows); if (cmdz) state.cmdz.set(route, cmdz); state.logz.push([kind, nowTime() + '  ' + route + '  ' + text]); byId('apps').classList.add('apps-panl-open'); state.panl = 'outp'; drawPanel(route); }
function panelRows(route) { const [name, act] = route.split('/'); const actn = scrnOf(name).actz[act]; return state.panl === 'outp' ? state.outp.get(route) || [] : state.panl === 'logz' ? state.logz : [['info', state.cmdz.get(route) || actn.cmdz || 'no command on this screen']]; }
function drawPanel(route) {
const body = byId('appsPanlBody'); const rows = panelRows(route);
for (const tabz of byId('appsPanlTabs').children) tabz.setAttribute('aria-selected', String(tabz.dataset.panl === state.panl));
body.replaceChildren(...(rows.length ? rows.map(([kind, text]) => make('p', { class: 'apps-line apps-line-' + kind, text })) : [make('p', { class: 'apps-line', text: 'Nothing yet' })])); if (!state.lock) body.scrollTop = body.scrollHeight;
const last = (state.outp.get(route) || []).slice(-1)[0]; byId('appsPanlPeek').textContent = last ? last[1] : 'Result · Logs'; }
const MORE = [['wrap', 'word wrap', 'wrap-text'], ['lock', 'lock scroll', 'lock'], ['favo', 'save to favorite', 'star'], ['expo', 'export session', 'download'], ['sess', 'named session', 'layout-dashboard'], ['fdec', 'smaller font', 'a-arrow-down'], ['finc', 'larger font', 'a-arrow-up']];
const moreBtn = ([todo, labl, icoz]) => { const btnz = butn(labl, null, '', icoz); btnz.dataset.do = todo; return btnz; };
const menu = (kids) => make('details', { class: 'apps-more' }, make('summary', { class: 'apps-icob', title: 'more', 'aria-label': 'more' }, icon('more-horizontal')), make('div', { class: 'apps-drop' }, ...kids));
function drawFlags() { for (const btnz of byId('apps').querySelectorAll('[data-do="wrap"], [data-do="lock"]')) btnz.setAttribute('aria-pressed', String(state[btnz.dataset.do])); byId('apps').classList.toggle('apps-nowrap', !state.wrap); byId('appsLockBtn').replaceChildren(icon(state.lock ? 'lock' : 'lock-open')); }
function drawHead(route, name, act, scrn) {
const real = live.on && Boolean(scrn.actz[act].live); byId('appsStat').classList.toggle('apps-live', real); byId('appsStat').title = real ? 'live: real data, buttons really run' : 'fake data, nothing runs'; byId('appsStatText').textContent = real ? 'live' : 'fake';
byId('appsTitl').textContent = scrn.titl; document.title = scrn.titl + ' · zz-base';
const mobi = state.view === 'mobi'; const acts = Object.keys(scrn.actz).length > 1 ? Object.entries(scrn.actz) : []; const room = CFAP.slotz[state.view]; const shown = acts.slice(0, room); if (acts.length > room && !shown.some(([key]) => key === act)) shown[shown.length - 1] = acts.find(([key]) => key === act);
const mkAct = ([key, actn]) => butn(actn.labl, () => goto(name + '/' + key), key === act ? 'apps-on' : '');
const rest = acts.filter((item) => !shown.includes(item)).map(mkAct); if (mobi) rest.push(butn('new terminal', () => goto('term'), '', 'square-terminal'), butn('close screen', () => shut(route), '', 'x'), butn('hard reload', () => location.reload(), '', 'rotate-cw'));
if (state.view !== 'desk') rest.push(...MORE.filter(([todo]) => mobi || todo !== 'wrap').map(moreBtn));
byId('appsSlot').replaceChildren(...shown.map(mkAct), ...(rest.length ? [menu(rest)] : [])); drawFlags(); }
function drawTabs(route) {
const label = (item) => { const [name, act] = item.split('/'); const scrn = scrnOf(name); return scrn.titl + (Object.keys(scrn.actz).length > 1 ? ' · ' + scrn.actz[act].labl : ''); };
byId('appsTabs').replaceChildren(...state.tabz.map((item) => make('div', { class: 'apps-tabx' + (item === route ? ' apps-on' : '') }, make('button', { type: 'button', class: 'apps-tabn', role: 'tab', 'aria-selected': String(item === route), on: { click: () => goto(item) } }, icon(scrnOf(item.split('/')[0]).icon), make('span', { text: label(item) })), make('button', { type: 'button', class: 'apps-tabc', title: 'close', 'aria-label': 'Close ' + label(item), on: { click: () => shut(item) } }, icon('x')))), make('button', { type: 'button', class: 'apps-tabc', title: 'new tab', 'aria-label': 'new tab', on: { click: () => goto('term') } }, icon('plus')));
byId('appsPick').replaceChildren(...state.tabz.map((item) => { const opt = make('option', { value: item, text: label(item) }); opt.selected = item === route; return opt; })); }
function shut(item) { const indx = state.tabz.indexOf(item); state.tabz.splice(indx, 1); state.pagez.delete(item); state.outp.delete(item); state.cmdz.delete(item); const next = state.tabz[Math.max(0, indx - 1)] || CFAP.homez; if (item === nowRoute()) goto(next); else drawTabs(nowRoute()); paintIcons(); }
const HUBS = ['sche', 'favo', 'hist'];
const sideOf = (route) => { const name = route.split('/')[0]; if (Object.hasOwn(RAIL, name)) return name; const kind = KIND.find((item) => item.appz.includes(name)); return (kind && Object.keys(RAIL).find((key) => RAIL[key].kinds?.includes(kind.name))) || 'apps'; };
function drawRail() {
const here = nowRoute().split('/')[0]; const open = state.view !== 'desk' && byId('apps').classList.contains('apps-side-open'); const lit = HUBS.includes(state.side) ? 'sche' : state.side;
for (const btnz of byId('appsRail').querySelectorAll('[data-side]')) btnz.setAttribute('aria-pressed', String(btnz.dataset.side === lit && (lit !== 'apps' || open)));
for (const btnz of byId('appsRail').querySelectorAll('[data-dest]')) btnz.setAttribute('aria-current', String(!open && btnz.dataset.dest === here)); }
function drawSide() {
drawRail();
const body = byId('appsSideBody'); const find = byId('appsSideFind').value.toLowerCase(); const route = nowRoute(); const here = route.split('/')[0];
byId('apps').dataset.sidz = HUBS.includes(state.side) ? 'hub' : 'apps';
const grp = state.side !== 'sche' && Object.hasOwn(RAIL, state.side) ? RAIL[state.side] : null; byId('appsSideName').textContent = grp ? grp.titl : state.side === 'apps' ? 'Apps' : SIDE[state.side][0];
const link = (text, dest, clas = '', pick = null) => make('button', { type: 'button', class: 'apps-link ' + clas + (!pick && dest === route ? ' apps-on' : ''), text, on: { click: () => (pick ? pick(text) : goto(dest)) } });
const screen = (name) => [make('button', { type: 'button', class: 'apps-link apps-dayz' + (here === name ? ' apps-on' : ''), on: { click: () => goto(name) } }, icon(SCRN[name].icon), make('span', { text: SCRN[name].titl })), ...(here === name && Object.keys(SCRN[name].actz).length > 1 ? Object.entries(SCRN[name].actz).map(([key, actn]) => link(actn.labl, name + '/' + key, 'apps-kidz')) : [])];
if (grp) { const apps = KIND.filter((kind) => grp.kinds?.includes(kind.name)).flatMap((kind) => kind.appz).filter((app) => app.includes(find)).map((app) => link(app, app + '/main')); const rows = [...(grp.scrn ? screen(grp.scrn) : []), ...apps]; body.replaceChildren(...(rows.length ? rows : [emptyBox('No app matches')])); paintIcons(); return; }
if (state.side !== 'apps') { const [, items, dest, pick] = SIDE[state.side]; const hits = items.filter((text) => text.toLowerCase().includes(find)); body.replaceChildren(...(hits.length ? hits.map((text) => link(text, dest, '', pick)) : [emptyBox('No match')])); paintIcons(); return; }
const daily = ['partners', 'products', 'queue', 'sche', 'conf'].filter((name) => SCRN[name].titl.toLowerCase().includes(find)).flatMap(screen);
const folds = KIND.map((kind) => { const hits = kind.appz.filter((app) => app.includes(find) || kind.name.includes(find)); if (!hits.length) return null; const open = Boolean(find) || state.open.has(kind.name); return make('div', {}, make('button', { type: 'button', class: 'apps-fold', 'aria-expanded': String(open), on: { click: () => { if (state.open.has(kind.name)) state.open.delete(kind.name); else state.open.add(kind.name); drawSide(); } } }, icon(open ? 'chevron-down' : 'chevron-right'), make('span', { text: kind.name + ' ' + hits.length })), ...(open ? hits.map((app) => link(app, app + '/main', 'apps-kidz')) : [])); }).filter(Boolean);
const all = [...daily, ...folds]; body.replaceChildren(...(all.length ? all : [emptyBox('No app matches')])); paintIcons(); }
function drawFoot(scrn) {
const item = (icoz, text, dest, tone = '') => make('button', { type: 'button', class: 'apps-fit apps-tone-' + tone, on: { click: () => goto(dest) } }, icon(icoz), make('span', { text }));
const data = live.data || {}; const real = () => [item('circle-alert', STAT.red + ' red', 'sche', 'err'), item('play', runnOf().length + ' running', 'term'), item('calendar-clock', (data.armed ?? 0) + '/' + (data.total ?? 0) + ' armed', 'sche')];
const fake = () => [item('circle-alert', STAT.red + ' red', 'sche', 'err'), item('check', STAT.appr + ' approve', 'queue', 'warn'), item('send', STAT.due + ' due', 'queue/due'), item('car', STAT.live + ' live', 'products')];
byId('appsFoot').replaceChildren(make('span', { class: 'apps-fit' + (live.on && live.down ? ' apps-tone-err' : '') }, make('span', { class: 'apps-dot' }), make('span', { text: live.on && live.down ? 'hub offline' : 'hub' })), ...(live.on ? real() : fake()), ...['sbCmd', 'sbLeft'].map((iden) => (live.on ? byId(iden) : null)).filter(Boolean), make('span', { class: 'apps-fit apps-foor', text: scrn.info }), make('span', { class: 'apps-fit', id: 'appsTime', text: nowTime() })); }
function drawBubl() { for (const [side, numb] of [['sche', STAT.red], ['queue', live.on ? 0 : STAT.appr], ['apps', STAT.red]]) { const btnz = byId('appsRail').querySelector('[data-side="' + side + '"]'); btnz.querySelector('.apps-bubl')?.remove(); if (numb) btnz.append(make('span', { class: 'apps-bubl', text: String(numb) })); } }
function drawPage(route) { const [name, act] = route.split('/'); if (!state.pagez.has(route)) state.pagez.set(route, make('div', { class: 'apps-page' }, ...pageCells(name, act, scrnOf(name), goto, (kind, text, cmdz) => emit(route, kind, text, cmdz)))); byId('appsView').replaceChildren(state.pagez.get(route)); }
function draw() {
state.view = viewOf(); const route = nowRoute(); const [name, act] = route.split('/'); const scrn = scrnOf(name);
if (!state.tabz.includes(route)) state.tabz.push(route);
if (!state.outp.has(route)) byId('apps').classList.remove('apps-panl-open');
drawPage(route); const entered = state.route !== route; state.route = route; if (!autoShow(route, entered) && entered) state.side = sideOf(route); drawHead(route, name, act, scrn); drawTabs(route); drawSide(); drawPanel(route); drawFoot(scrn); drawBubl();
paintIcons(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
