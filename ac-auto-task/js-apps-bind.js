// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Search popup and every click of the all-apps UI
// Flo: wire buttons > wire keys > draw first screen
// I/O: clicks and keys > page; in live mode also the hub
// ===================================================================
const findAll = () => [...Object.keys(SCRN), ...KIND.flatMap((kind) => kind.appz)].flatMap((name) => Object.entries(scrnOf(name).actz).map(([key, actn]) => [scrnOf(name).titl + ': ' + actn.labl, name + '/' + key, scrnOf(name).icon]));
function drawFind() { const text = byId('appsFindInpt').value.toLowerCase(); const hits = findAll().filter(([labl]) => text.split(/\s+/).every((word) => labl.toLowerCase().includes(word))).slice(0, CFAP.hitz); state.pick = Math.max(0, Math.min(state.pick, hits.length - 1)); byId('appsFindList').replaceChildren(...(hits.length ? hits.map(([labl, dest, icoz], indx) => make('button', { type: 'button', class: 'apps-hitz' + (indx === state.pick ? ' apps-on' : ''), 'data-dest': dest, on: { click: () => { shutFind(); goto(dest); } } }, icon(icoz), make('span', { text: labl }))) : [emptyBox('No match')])); paintIcons(); }
function openFind() { const dlog = byId('appsFind'); if (dlog.open) return; byId('appsFindInpt').value = ''; state.pick = 0; drawFind(); dlog.showModal(); byId('appsFindInpt').focus(); }
function shutFind() { byId('appsFind').close(); }
function press(btnz) { state[btnz.dataset.do] = !state[btnz.dataset.do]; drawFlags(); paintIcons(); }
function wipe() { if (state.panl === 'logz') state.logz.length = 0; else state.outp.set(nowRoute(), []); drawPanel(nowRoute()); }
function shutSide() { byId('apps').classList.remove('apps-side-open'); drawRail(); }
// What the Output panel shows now, as plain text.
async function copyPanl() { const route = nowRoute(); const text = panelRows(route).map(([, line]) => line).join('\n'); if (!text) { emit(route, 'info', 'Nothing to copy', null); return; } try { await navigator.clipboard.writeText(text); emit(route, 'okay', 'Output copied', null); } catch { emit(route, 'err', 'Copy blocked by the browser', null); } }
const DOES = { copy: copyPanl, newz: () => goto('term'), them: () => setTheme(document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark'), fdec: () => setZoom(-1), finc: () => setZoom(1), load: () => location.reload(), wrap: press, lock: press, wipe };
const SAYS = { favo: 'Saved to favorite', expo: 'Session exported', impo: 'Session imported', sess: 'Session saved' };
const isDesk = () => viewOf() === 'desk';
function bind() {
byId('apps').addEventListener('click', (evnt) => { const btnz = evnt.target.closest('[data-do]'); if (!btnz) return; const todo = btnz.dataset.do; if (autoPress(todo)) { evnt.stopPropagation(); return; } if (DOES[todo]) DOES[todo](btnz); else emit(nowRoute(), 'okay', SAYS[todo] + ' (fake)', null); });
document.addEventListener('click', (evnt) => { for (const more of document.querySelectorAll('.apps-more[open]')) if (!more.contains(evnt.target) || evnt.target.closest('.apps-drop')) more.open = false; });
byId('appsFindBtn').addEventListener('click', (evnt) => { if (autoPress('find')) evnt.stopPropagation(); else openFind(); }); byId('appsFindInpt').addEventListener('input', () => { state.pick = 0; drawFind(); });
byId('appsFindInpt').addEventListener('keydown', (evnt) => { if (evnt.key === 'ArrowDown' || evnt.key === 'ArrowUp') { evnt.preventDefault(); state.pick += evnt.key === 'ArrowDown' ? 1 : -1; drawFind(); } if (evnt.key === 'Enter') { evnt.preventDefault(); const hit = byId('appsFindList').children[state.pick]; if (hit && hit.dataset.dest) hit.click(); } });
byId('appsFind').addEventListener('click', (evnt) => { if (evnt.target === byId('appsFind')) shutFind(); });
document.addEventListener('keydown', (evnt) => { if ((evnt.ctrlKey || evnt.metaKey) && evnt.key.toLowerCase() === 'k') { evnt.preventDefault(); if (!autoOn()) openFind(); } if (evnt.key === 'Escape') shutSide(); });
byId('appsSideBtn').addEventListener('click', () => { byId('apps').classList.toggle(isDesk() ? 'apps-side-shut' : 'apps-side-open'); drawRail(); });
byId('appsSideVeil').addEventListener('click', shutSide);
byId('appsRail').addEventListener('click', (evnt) => { const btnz = evnt.target.closest('button'); if (!btnz) return; if (btnz.dataset.dest) { goto(btnz.dataset.dest); return; } const side = btnz.dataset.side; const grp = Object.hasOwn(RAIL, side) ? RAIL[side] : null; const away = Boolean(grp?.scrn) && nowRoute().split('/')[0] !== grp.scrn; const same = state.side === side && !away; autoSide(side); if (away) goto(grp.scrn); state.side = side; if (!isDesk() && grp && !HUBS.includes(side)) { shutSide(); drawSide(); return; } byId('appsSideFind').value = ''; const clas = byId('apps').classList; if (isDesk()) clas.toggle('apps-side-shut', same && !clas.contains('apps-side-shut')); else { clas.remove('apps-side-shut'); clas.toggle('apps-side-open', !(same && clas.contains('apps-side-open'))); } drawSide(); });
byId('appsSideFind').addEventListener('input', drawSide);
byId('appsSideAdd').addEventListener('click', () => emit(nowRoute(), 'okay', 'Add to ' + byId('appsSideName').textContent.toLowerCase() + ' (fake)', null));
byId('appsPick').addEventListener('change', (evnt) => goto(evnt.target.value));
byId('appsPanlTabs').addEventListener('click', (evnt) => { const btnz = evnt.target.closest('button'); if (!btnz) return; state.panl = btnz.dataset.panl; byId('apps').classList.add('apps-panl-open'); drawPanel(nowRoute()); });
byId('appsPanlBtn').addEventListener('click', () => byId('apps').classList.toggle('apps-panl-open'));
window.addEventListener('resize', () => { if (viewOf() !== state.view) draw(); }); window.addEventListener('hashchange', draw);
setInterval(() => { const node = byId('appsTime'); if (node) node.textContent = nowTime(); }, CFAP.tick); }
bind(); draw(); liveStart();
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
