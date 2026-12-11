// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Sidebar app list: recent, favorite, whole repo
// Flo: read saved names > build three foldable sections
// I/O: KIND + localStorage > sidebar rows, saved recent and favorites
// ===================================================================
const CFLS = { rece: 'apps_rece', favo: 'apps_favo', max: 8 };
// apps that already have their own screen
const ALIA = { 'pn-part-dire': 'partners', 'pm-prod-mast': 'products' };
const readList = (key) => { try { const list = JSON.parse(localStorage.getItem(key)); return Array.isArray(list) ? list.filter((item) => typeof item === 'string') : []; } catch { return []; } };
const appOf = (route) => { const name = route.split('/')[0]; const app = Object.keys(ALIA).find((key) => ALIA[key] === name) || name; return KIND.some((kind) => kind.appz.includes(app)) ? app : ''; };
const saveList = (key, list) => writeSet(key, JSON.stringify(list));
function noteApp(route) { const app = appOf(route); if (app) saveList(CFLS.rece, [app, ...readList(CFLS.rece).filter((item) => item !== app)].slice(0, CFLS.max)); }
function togFavo(app) { const list = readList(CFLS.favo); saveList(CFLS.favo, list.includes(app) ? list.filter((item) => item !== app) : [...list, app].sort()); drawSide(); }
const fold = (key, labl, open, clas = '') => make('button', { type: 'button', class: 'apps-fold ' + clas, 'aria-expanded': String(open), on: { click: () => { if (state.flip.has(key)) state.flip.delete(key); else state.flip.add(key); drawSide(); } } }, icon(open ? 'chevron-down' : 'chevron-right'), make('span', { text: labl }));
function appRows(find, route) {
const here = appOf(route); const favs = readList(CFLS.favo); const hits = (list) => list.filter((app) => app.includes(find));
const line = (app) => make('div', { class: 'apps-rowa' }, make('button', { type: 'button', class: 'apps-link' + (app === here ? ' apps-on' : ''), text: app, on: { click: () => goto(ALIA[app] || app) } }), make('button', { type: 'button', class: 'apps-star', title: (favs.includes(app) ? 'unpin ' : 'pin ') + app, 'aria-label': 'favorite ' + app, 'aria-pressed': String(favs.includes(app)), on: { click: () => togFavo(app) } }, icon('star')));
// sections start open, repo folders start closed; a click flips either
const part = (key, labl, apps, none) => { const open = Boolean(find) || !state.flip.has(key); const kids = typeof apps === 'function' ? apps() : apps.map(line); return [fold(key, labl, open, 'apps-sect'), ...(open ? (kids.length ? kids : [make('p', { class: 'apps-line apps-none', text: none })]) : [])]; };
const tree = () => KIND.flatMap((kind) => { const apps = kind.name.includes(find) ? kind.appz : hits(kind.appz); if (!apps.length) return []; const open = Boolean(find) || state.flip.has('dir ' + kind.name); return [fold('dir ' + kind.name, kind.name + ' ' + apps.length, open), ...(open ? apps.map(line) : [])]; });
return [...part('rece', 'Recent', hits(readList(CFLS.rece)), find ? 'No match' : 'Opened apps show here'), ...part('favo', 'Favorite', hits(favs), find ? 'No match' : 'Star an app to pin it'), ...part('base', 'Basehome', tree, 'No match')]; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
