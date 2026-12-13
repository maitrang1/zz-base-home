// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partners screen: shared form parts, partner list, one-tab layout
// Flo: status chips > search > list > row click opens the side panel
// I/O: js-apps-part.js answers > page nodes (text only, never HTML)
// ===================================================================
const pavwInpt = (attr = {}) => make('input', { class: 'apps-inpt', spellcheck: 'false', autocomplete: 'off', ...attr });
const pavwFiel = (labl, node) => make('label', { class: 'apps-fiel' }, make('span', { text: labl }), node);
const pavwPick = (list, valu = '') => { const node = make('select', { class: 'apps-inpt' }, ...list.map(([val, text]) => make('option', { value: val, text }))); node.value = valu; node.defaultValue = valu; return node; };
const pavwWarn = () => make('div', { class: 'apps-warn', role: 'alert' });
const pavwWhen = (msec) => new Date(msec).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' });
const pavwLine = (part) => (part.full_name || '-') + ' · ' + part.mail + ' · ' + part.stat + ' · v' + part.ver;
// A box is typed-in when it differs from what it was drawn with (a checkbox reads by its tick, not its value).
const pavwTyped = (node) => (node.type === 'checkbox' ? node.checked !== node.defaultChecked : node.value !== (node.defaultValue || ''));
const pavwClean = (root) => { for (const node of root.querySelectorAll('input, select')) { if (node.type === 'checkbox') node.defaultChecked = node.checked; else node.defaultValue = node.value; } };
// build(live) returns the command or throws a plain reason. Save runs exactly what Preview checked, plus --live.
function pavwForm({ nodes, build, say, emit, done, run = partRun, after = partInfo }) {
const warn = pavwWarn(); let next = ''; let turn = 0;
const stop = () => { turn++; next = ''; save.disabled = true; };
const save = butn('Save', async () => { const cmdz = next; if (!cmdz) return; stop(); const got = await run(cmdz); warn.textContent = got.why; emit(got.ok ? 'okay' : 'err', got.ok ? 'Saved: ' + say(got.doc) : got.why, cmdz); if (got.ok) { pavwClean(form); if (done) done(got.doc); } after(); }, 'apps-prim', 'save'); save.disabled = true;
const prev = butn('Preview', async (evnt) => { evnt.preventDefault(); stop(); const mine = turn; warn.textContent = ''; let dry = ''; let real = ''; try { dry = build(false); real = build(true); } catch (erro) { warn.textContent = erro.message; emit('err', erro.message, null); return; }
const got = await run(dry); if (mine !== turn) return; warn.textContent = got.why; emit(got.ok ? 'okay' : 'err', got.ok ? 'Preview: ' + say(got.doc) + '. Nothing saved yet.' : got.why, dry); if (got.ok) { next = real; save.disabled = false; } }, '', 'eye');
const form = make('form', { class: 'apps-card', novalidate: '' }, ...nodes, warn, make('div', { class: 'apps-btns' }, prev, save)); form.addEventListener('input', () => { stop(); warn.textContent = ''; }); form.addEventListener('submit', (evnt) => { evnt.preventDefault(); prev.click(); }); form.stop = stop; return form; }
const PAVW_COLS = [['full_name', 'Name'], ['mail', 'Email'], ['phon', 'Phone'], ['stage', 'Stage'], ['next', 'Next'], ['stat', 'Status']];
const pavwStage = (part) => (part.meta && part.meta.buyi_stag) || '';
const pavwNext = (part) => (part.meta && part.meta.date_next) || '';
const pavwToday = () => { const now = new Date(); return [now.getFullYear(), now.getMonth() + 1, now.getDate()].map((part) => String(part).padStart(2, '0')).join('-'); };
const pavwSort = (rows, key, desc) => { const pick = (part) => (key === 'stage' ? pavwStage(part) : key === 'next' ? pavwNext(part) : part[key] || ''); const out = [...rows].sort((one, two) => pick(one).localeCompare(pick(two))); return desc ? out.reverse() : out; };
function pavwList(pick) {
let skip = 0; let stat = ''; let turn = 0; let wait = 0; let rows = []; let sums = null; let sort = ''; let desc = false;
const find = pavwInpt({ type: 'search', placeholder: 'search name, email, phone…', 'aria-label': 'Search partners' });
const size = pavwPick([['25', '25 rows'], ['50', '50 rows'], ['100', '100 rows'], ['200', '200 rows']], String(PART.rows)); size.setAttribute('aria-label', 'Rows per page');
const tiles = make('div', { class: 'apps-tilz apps-ptil' }); const warn = pavwWarn(); const body = make('tbody'); const none = emptyBox('No partner here'); const meta = make('p', { class: 'apps-line' });
const tile = ([key, labl]) => { const cnt = sums ? (key ? sums[key] : sums.partners - sums.deleted) : '-'; const node = make('button', { type: 'button', class: 'apps-tile', 'aria-pressed': String(key === stat), on: { click: () => { stat = key; skip = 0; load(); } } }, make('b', { text: String(cnt) }), make('span', { text: labl })); return node; };
const mark = () => { for (const line of body.children) { const here = line.dataset.pubi === PART.pick; line.classList.toggle('apps-sel', here); line.setAttribute('aria-current', String(here)); } };
const cell = (labl, node) => make('td', { 'data-labl': labl }, node);
const fill = () => { const today = pavwToday(); body.replaceChildren(...pavwSort(rows, sort, desc).map((part) => { const next = pavwNext(part); const stag = pavwStage(part);
return make('tr', { 'data-pubi': part.pubi, on: { click: () => pick(part.pubi, '') } }, cell('Name', make('button', { type: 'button', class: 'apps-name-btn', text: part.full_name || '-' })), cell('Email', make('span', { text: part.mail })), cell('Phone', make('span', { text: part.phon || '-' })), cell('Stage', make('span', { text: stag || '-' })), cell('Next', make('span', { class: next && next < today && part.stat !== 'deleted' ? 'apps-late' : '', text: next || '-' })), cell('Status', badge(part.stat))); })); mark(); };
const back = butn('prev', () => { skip = Math.max(0, skip - PART.rows); load(); }, '', 'chevron-left'); const more = butn('next', () => { skip += PART.rows; load(); }, '', 'chevron-right');
async function load() { const mine = ++turn; let cmdz = ''; try { cmdz = partList(stat, skip, find.value.trim()); } catch (erro) { warn.textContent = erro.message; return; } const [got, info] = await Promise.all([partRun(cmdz), partInfo()]); if (mine !== turn) return;
sums = info && info.ok ? info.doc : null; warn.textContent = got.why; rows = got.ok ? got.doc.partners : []; back.disabled = skip === 0; more.disabled = rows.length < PART.rows; none.hidden = !got.ok || rows.length > 0;
meta.textContent = got.ok ? (rows.length ? 'showing ' + (skip + 1) + '-' + (skip + rows.length) : '') + (sums && sums.data_path ? (rows.length ? ' · ' : '') + 'data: ' + sums.data_path : '') : '';
tiles.replaceChildren(...[['', 'All'], ...PART.stat.map((word) => [word, word])].map(tile)); fill(); paintIcons(); }
find.addEventListener('input', () => { clearTimeout(wait); wait = setTimeout(() => { skip = 0; load(); }, 300); });
size.addEventListener('change', () => { PART.rows = Number(size.value); skip = 0; load(); });
const head = PAVW_COLS.map(([key, text]) => make('th', { 'aria-sort': 'none', on: { click: () => { desc = sort === key ? !desc : false; sort = key; for (const th of head) th.setAttribute('aria-sort', 'none'); head[PAVW_COLS.findIndex((col) => col[0] === key)].setAttribute('aria-sort', desc ? 'descending' : 'ascending'); fill(); } } }, make('span', { text })));
const table = make('table', { class: 'apps-tabl' }, make('thead', {}, make('tr', {}, ...head)), body);
const node = make('div', { class: 'apps-card apps-list' }, tiles, make('div', { class: 'apps-cmdr' }, find, size, butn('refresh', load, '', 'rotate-cw'), butn('import', () => pick('', 'impo'), '', 'upload'), butn('export', () => pick('', 'expo'), '', 'download'), butn('new', () => pick('', 'new'), 'apps-prim', 'plus')), warn, table, none, make('div', { class: 'apps-btns' }, meta, back, more));
live.subs.set('part-list', () => { if (node.isConnected && !document.hidden) load(); });
return { node, load, mark }; }
// One tab: list on the left, panel on the right; narrow screens show one of the two.
function pavwMain(actn, emit) {
const side = make('div', { class: 'apps-cell apps-pane' }); const root = make('div', { class: 'apps-split' });
// Typed but not saved.
const dirty = () => [...side.querySelectorAll('input, select')].some(pavwTyped);
const sure = () => !dirty() || window.confirm('Discard what you typed?');
const draw = () => { root.classList.toggle('apps-open', Boolean(PART.pick || PART.mode)); list.mark(); papnShow(side, { emit, pick, reload: list.load, sure }); };
const pick = (pubi, mode) => { if (pubi === PART.pick && mode === PART.mode) return; if (!sure()) return; PART.pick = pubi; PART.mode = mode; draw(); };
const list = pavwList(pick); root.append(list.node, side); list.load(); draw();
return [{ node: root, span: 'all' }]; }
DRAW.partn = pavwMain;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
