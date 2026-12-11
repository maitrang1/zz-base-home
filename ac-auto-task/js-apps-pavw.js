// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partners screen: shared form parts, partner list, one-tab layout
// Flo: status chips > search > list > row click opens the side panel
// I/O: js-apps-part.js answers > page nodes (text only, never HTML)
// ===================================================================
const pavwInpt = (attr = {}) => make('input', { class: 'apps-inpt', spellcheck: 'false', autocomplete: 'off', ...attr });
const pavwFiel = (labl, node) => make('label', { class: 'apps-fiel' }, make('span', { text: labl }), node);
const pavwPick = (list, valu = '') => { const node = make('select', { class: 'apps-inpt' }, ...list.map(([val, text]) => make('option', { value: val, text }))); node.value = valu; return node; };
const pavwWarn = () => make('div', { class: 'apps-warn', role: 'alert' });
const pavwWhen = (msec) => new Date(msec).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' });
const pavwLine = (part) => (part.full_name || '-') + ' · ' + part.mail + ' · ' + part.stat + ' · v' + part.ver;
// build(live) returns the command or throws a plain reason. Save runs exactly what Preview checked, plus --live.
function pavwForm({ nodes, build, say, emit, done, run = partRun, after = partInfo }) {
const warn = pavwWarn(); let next = ''; let turn = 0;
const stop = () => { turn++; next = ''; save.disabled = true; };
const save = butn('Save', async () => { const cmdz = next; if (!cmdz) return; stop(); const got = await run(cmdz); warn.textContent = got.why; emit(got.ok ? 'okay' : 'err', got.ok ? 'Saved: ' + say(got.doc) : got.why, cmdz); if (got.ok && done) done(got.doc); after(); }, 'apps-prim', 'save'); save.disabled = true;
const prev = butn('Preview', async (evnt) => { evnt.preventDefault(); stop(); const mine = turn; warn.textContent = ''; let dry = ''; let real = ''; try { dry = build(false); real = build(true); } catch (erro) { warn.textContent = erro.message; emit('err', erro.message, null); return; }
const got = await run(dry); if (mine !== turn) return; warn.textContent = got.why; emit(got.ok ? 'okay' : 'err', got.ok ? 'Preview: ' + say(got.doc) + '. Nothing saved yet.' : got.why, dry); if (got.ok) { next = real; save.disabled = false; } }, '', 'eye');
const form = make('form', { class: 'apps-card', novalidate: '' }, ...nodes, warn, make('div', { class: 'apps-btns' }, prev, save)); form.addEventListener('input', () => { stop(); warn.textContent = ''; }); form.addEventListener('submit', (evnt) => { evnt.preventDefault(); prev.click(); }); form.stop = stop; return form; }
function pavwList(pick) {
let skip = 0; let stat = ''; let turn = 0; let wait = 0; let rows = []; let sums = null;
const find = pavwInpt({ type: 'search', placeholder: 'search name, email, phone…', 'aria-label': 'Search partners' });
const chips = make('div', { class: 'apps-chips' }); const warn = pavwWarn(); const body = make('tbody'); const none = emptyBox('No partner here');
const chip = ([key, labl]) => { const all = sums ? sums.partners - sums.deleted : ''; const node = butn(labl + (sums ? ' ' + (key ? sums[key] : all) : ''), () => { stat = key; skip = 0; load(); }); node.setAttribute('aria-pressed', String(key === stat)); return node; };
const mark = () => { for (const line of body.children) { const here = line.dataset.pubi === PART.pick; line.classList.toggle('apps-sel', here); line.setAttribute('aria-current', String(here)); } };
const fill = () => { body.replaceChildren(...rows.map((part) => make('tr', { 'data-pubi': part.pubi, on: { click: () => pick(part.pubi, '') } }, make('td', { 'data-labl': 'Name' }, make('button', { type: 'button', class: 'apps-name-btn', text: part.full_name || '-' })), ...[['Email', part.mail], ['Phone', part.phon || '-']].map(([labl, val]) => make('td', { 'data-labl': labl }, make('span', { text: val }))), make('td', { 'data-labl': 'Status' }, badge(part.stat))))); mark(); };
const back = butn('prev', () => { skip = Math.max(0, skip - PART.rows); load(); }, '', 'chevron-left'); const more = butn('next', () => { skip += PART.rows; load(); }, '', 'chevron-right');
async function load() { const mine = ++turn; let cmdz = ''; try { cmdz = partList(stat, skip, find.value.trim()); } catch (erro) { warn.textContent = erro.message; return; } const [got, info] = await Promise.all([partRun(cmdz), partInfo()]); if (mine !== turn) return;
sums = info && info.ok ? info.doc : null; warn.textContent = got.why; rows = got.ok ? got.doc.partners : []; back.disabled = skip === 0; more.disabled = rows.length < PART.rows; none.hidden = !got.ok || rows.length > 0;
chips.replaceChildren(...[['', 'All'], ...PART.stat.map((word) => [word, word])].map(chip)); fill(); paintIcons(); }
find.addEventListener('input', () => { clearTimeout(wait); wait = setTimeout(() => { skip = 0; load(); }, 300); });
const table = make('table', { class: 'apps-tabl' }, make('thead', {}, make('tr', {}, ...['Name', 'Email', 'Phone', 'Status'].map((text) => make('th', { text })))), body);
const node = make('div', { class: 'apps-card apps-list' }, chips, make('div', { class: 'apps-cmdr' }, find, butn('refresh', load, '', 'rotate-cw'), butn('import', () => pick('', 'impo'), '', 'upload'), butn('new', () => pick('', 'new'), 'apps-prim', 'plus')), warn, table, none, make('div', { class: 'apps-btns' }, back, more));
live.subs.set('part-list', () => { if (node.isConnected && !document.hidden) load(); });
return { node, load, mark }; }
// One tab: list on the left, panel on the right; narrow screens show one of the two.
function pavwMain(actn, emit) {
const side = make('div', { class: 'apps-cell apps-pane' }); const root = make('div', { class: 'apps-split' });
// Typed but not saved: a box that no longer holds what it was drawn with.
const dirty = () => [...side.querySelectorAll('input, select')].some((node) => node.value !== (node.defaultValue || ''));
const draw = () => { root.classList.toggle('apps-open', Boolean(PART.pick || PART.mode)); list.mark(); papnShow(side, { emit, pick, reload: list.load }); };
const pick = (pubi, mode) => { if (pubi === PART.pick && mode === PART.mode) return; if (dirty() && !window.confirm('Discard what you typed?')) return; PART.pick = pubi; PART.mode = mode; draw(); };
const list = pavwList(pick); root.append(list.node, side); list.load(); draw();
return [{ node: root, span: 'all' }]; }
DRAW.partn = pavwMain;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
