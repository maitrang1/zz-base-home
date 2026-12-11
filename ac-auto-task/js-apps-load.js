// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Mounts the old hub page inside the new shell
// Flo: fetch old page > add its styles, markup, scripts > forward clicks
// I/O: ht-inde-main.html > real auto-task screens in #appsAuto
// ===================================================================
const CFAD = { page: 'ht-inde-main.html', skip: 'cs-resp-styl.css', tabz: { sche: 'scheSectTab', favo: 'favSectTab', hist: 'histSectTab' }, pick: '.fav-item, .hist-item', run: '.hist-run, .fav-run', tool: '.hist-edit, .item-dots-wrap, .fav-del, button', send: { newz: 'tabAdd', favo: 'favBtn', wrap: 'wrapBtn', lock: 'scrollLockBtn', expo: 'exportBtn', sess: 'sessBtn', load: 'hardReloadBtn', them: 'themeBtn', fdec: 'fontDecBtn', finc: 'fontIncBtn', find: 'paletteBtn' } };
let autoReady = false;
const autoOn = () => autoReady && byId('apps').classList.contains('apps-isauto');
const autoTab = () => Object.keys(CFAD.tabz).find((side) => byId(CFAD.tabz[side]).classList.contains('active')) || 'sche';
function autoSync() { state.wrap = byId('wrapBtn').classList.contains('active'); state.lock = byId('scrollLockBtn').classList.contains('locked'); }
function autoPress(todo) { if (!autoOn() && todo !== 'them') return false; const node = byId(CFAD.send[todo]); if (!node) return false; node.click(); if (todo === 'them') writeSet(CFAP.themz, document.documentElement.dataset.theme); autoSync(); drawFlags(); paintIcons(); return true; }
function autoSide(side) { if (!autoReady || !CFAD.tabz[side]) return false; byId(CFAD.tabz[side]).click(); return true; }
// route is on screen already: choose between the mounted page and the new one, and keep the sidebar in step.
function autoShow(route) {
if (!autoReady) return; const [name, act] = route.split('/'); const here = scrnOf(name).actz[act].type === 'auto'; const clas = byId('apps').classList; const entered = here && state.route !== route; state.route = route;
clas.toggle('apps-isauto', here); byId('appsAuto').hidden = !here; if (!here) { state.side = 'apps'; return; }
if (entered && name === 'sche') { state.side = 'sche'; autoSide('sche'); } else if (entered && state.side === 'apps') state.side = autoTab();
autoSync(); }
const autoNode = (tagz, attr) => Object.assign(document.createElement(tagz), attr);
const autoLoad = (src) => new Promise((done, fail) => { document.body.append(autoNode('script', { src, async: false, onload: done, onerror: () => fail(new Error('cannot load ' + src)) })); });
async function autoMount() {
const resp = await fetch(CFAD.page); if (!resp.ok) throw new Error('cannot load ' + CFAD.page); const doc = new DOMParser().parseFromString(await resp.text(), 'text/html');
const mark = document.querySelector('link[href="cs-apps-vars.css"]'); for (const link of doc.querySelectorAll('link[rel="stylesheet"]')) { const href = link.getAttribute('href'); if (href !== CFAD.skip && !document.querySelector('link[href="' + href + '"]')) mark.before(autoNode('link', { rel: 'stylesheet', href })); }
const srcs = [...doc.querySelectorAll('script[src]')].map((node) => node.getAttribute('src')).filter((src) => src !== 'lucide.min.js');
for (const node of [...doc.body.children]) { if (node.tagName === 'SCRIPT') continue; (node.classList.contains('main') ? byId('appsAuto') : document.body).append(document.importNode(node, true)); }
window.APPS = true; await Promise.all(srcs.map(autoLoad));
autoReady = true; autoSync();
byId('appsAuto').addEventListener('click', (evnt) => { const hit = (sel) => evnt.target.closest(sel); if (hit('.sidebar-tab')) { state.side = autoTab(); drawSide(); } if (!isDesk() && (hit(CFAD.run) || (hit(CFAD.pick) && !hit(CFAD.tool)))) shutSide(); }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
