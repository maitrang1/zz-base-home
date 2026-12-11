// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Search popup and every click of the mockup
// Flo: wire buttons > wire keys > draw first screen
// I/O: clicks and keys > page only, nothing sent
// ===================================================================
const findAll = () => [...Object.keys(SCRN), ...KIND.flatMap((kind) => kind.appz)].flatMap((name) => Object.entries(scrnOf(name).actz).map(([key, actn]) => [scrnOf(name).titl + ': ' + actn.labl, name + '/' + key, scrnOf(name).icon]));
function drawFind() { const text = byId('appsFindInpt').value.toLowerCase(); const hits = findAll().filter(([labl]) => text.split(/\s+/).every((word) => labl.toLowerCase().includes(word))).slice(0, CFAP.hitz); state.pick = Math.max(0, Math.min(state.pick, hits.length - 1)); byId('appsFindList').replaceChildren(...(hits.length ? hits.map(([labl, dest, icoz], indx) => make('button', { type: 'button', class: 'apps-hitz' + (indx === state.pick ? ' apps-on' : ''), 'data-dest': dest, on: { click: () => { shutFind(); goto(dest); } } }, icon(icoz), make('span', { text: labl }))) : [emptyBox('No match')])); paintIcons(); }
function openFind() { const dlog = byId('appsFind'); if (dlog.open) return; byId('appsFindInpt').value = ''; state.pick = 0; drawFind(); dlog.showModal(); byId('appsFindInpt').focus(); }
function shutFind() { byId('appsFind').close(); }
function press(btnz) { const clas = byId('apps').classList; btnz.setAttribute('aria-pressed', String(btnz.getAttribute('aria-pressed') !== 'true')); if (btnz.dataset.do === 'wrap') clas.toggle('apps-nowrap', btnz.getAttribute('aria-pressed') !== 'true'); if (btnz.dataset.do === 'lock') { state.lock = btnz.getAttribute('aria-pressed') === 'true'; btnz.replaceChildren(icon(state.lock ? 'lock' : 'lock-open')); paintIcons(); } }
const DOES = { newz: () => goto('term'), them: () => setTheme(document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark'), fdec: () => setZoom(-1), finc: () => setZoom(1), load: () => location.reload(), wrap: press, lock: press, wipe: () => { state.outp.set(nowRoute(), []); state.logz.length = 0; drawPanel(nowRoute()); } };
const SAYS = { favo: 'Saved to favorite', expo: 'Session exported', impo: 'Session imported', sess: 'Session saved', copy: 'Output copied' };
const fold = () => viewOf() === 'desk';
function bind() {
byId('apps').addEventListener('click', (evnt) => { const btnz = evnt.target.closest('[data-do]'); if (!btnz) return; const todo = btnz.dataset.do; if (DOES[todo]) DOES[todo](btnz); else emit(nowRoute(), 'okay', SAYS[todo] + ' (fake)', null); });
document.addEventListener('click', (evnt) => { for (const menu of document.querySelectorAll('.apps-more[open]')) if (!menu.contains(evnt.target) || evnt.target.closest('.apps-drop')) menu.open = false; });
byId('appsFindBtn').addEventListener('click', openFind); byId('appsFindInpt').addEventListener('input', () => { state.pick = 0; drawFind(); });
byId('appsFindInpt').addEventListener('keydown', (evnt) => { if (evnt.key === 'ArrowDown' || evnt.key === 'ArrowUp') { evnt.preventDefault(); state.pick += evnt.key === 'ArrowDown' ? 1 : -1; drawFind(); } if (evnt.key === 'Enter') { evnt.preventDefault(); const hit = byId('appsFindList').children[state.pick]; if (hit && hit.dataset.dest) hit.click(); } });
byId('appsFind').addEventListener('click', (evnt) => { if (evnt.target === byId('appsFind')) shutFind(); });
document.addEventListener('keydown', (evnt) => { if ((evnt.ctrlKey || evnt.metaKey) && evnt.key.toLowerCase() === 'k') { evnt.preventDefault(); openFind(); } if (evnt.key === 'Escape') byId('apps').classList.remove('apps-side-open'); });
byId('appsSideBtn').addEventListener('click', () => byId('apps').classList.toggle(fold() ? 'apps-side-shut' : 'apps-side-open'));
byId('appsSideVeil').addEventListener('click', () => byId('apps').classList.remove('apps-side-open'));
byId('appsRail').addEventListener('click', (evnt) => { const btnz = evnt.target.closest('button'); if (!btnz) return; if (btnz.dataset.dest) { goto(btnz.dataset.dest); return; } const same = state.side === btnz.dataset.side; state.side = btnz.dataset.side; byId('appsSideFind').value = ''; const clas = byId('apps').classList; if (fold()) clas.toggle('apps-side-shut', same && !clas.contains('apps-side-shut')); else { clas.remove('apps-side-shut'); clas.toggle('apps-side-open', !(same && clas.contains('apps-side-open'))); } drawSide(); });
byId('appsSideFind').addEventListener('input', drawSide);
byId('appsSideFold').addEventListener('click', () => { state.open.clear(); drawSide(); });
byId('appsSideAdd').addEventListener('click', () => emit(nowRoute(), 'okay', 'Add to ' + byId('appsSideName').textContent.toLowerCase() + ' (fake)', null));
byId('appsPick').addEventListener('change', (evnt) => goto(evnt.target.value));
byId('appsPanlTabs').addEventListener('click', (evnt) => { const btnz = evnt.target.closest('button'); if (!btnz) return; state.panl = btnz.dataset.panl; byId('apps').classList.add('apps-panl-open'); drawPanel(nowRoute()); });
byId('appsPanlBtn').addEventListener('click', () => byId('apps').classList.toggle('apps-panl-open'));
window.addEventListener('resize', () => { if (viewOf() !== state.view) draw(); }); window.addEventListener('hashchange', draw);
setInterval(() => { const node = byId('appsTime'); if (node) node.textContent = nowTime(); }, CFAP.tick); }
bind(); draw();
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
