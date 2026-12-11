// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partners screens: list, add, edit, diary, import
// Flo: draw form or table > preview (dry-run) > Save runs --live
// I/O: js-apps-part.js answers > page nodes (text only, never HTML)
// ===================================================================
const pavwInpt = (attr = {}) => make('input', { class: 'apps-inpt', spellcheck: 'false', autocomplete: 'off', ...attr });
const pavwFiel = (labl, node) => make('label', { class: 'apps-fiel' }, make('span', { text: labl }), node);
const pavwPick = (list, valu = '') => { const node = make('select', { class: 'apps-inpt' }, ...list.map(([val, text]) => make('option', { value: val, text }))); node.value = valu; return node; };
const pavwWarn = () => make('div', { class: 'apps-warn', role: 'alert' });
const pavwWhen = (msec) => new Date(msec).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' });
const pavwLine = (part) => (part.full_name || '-') + ' · ' + part.mail + ' · ' + part.stat + ' · v' + part.ver;
// build(live) returns the command or throws a plain reason. Save runs exactly what Preview checked, plus --live.
function pavwForm({ titl, nodes, build, say, emit, done }) {
const warn = pavwWarn(); let next = ''; let turn = 0;
const stop = () => { turn++; next = ''; save.disabled = true; };
const save = butn('Save', async () => { const cmdz = next; if (!cmdz) return; stop(); const got = await partRun(cmdz); warn.textContent = got.why; emit(got.ok ? 'okay' : 'err', got.ok ? 'Saved: ' + say(got.doc) : got.why, cmdz); if (got.ok && done) done(got.doc); partInfo(); }, 'apps-prim', 'save'); save.disabled = true;
const prev = butn('Preview', async (evnt) => { evnt.preventDefault(); stop(); const mine = turn; warn.textContent = ''; let dry = ''; let real = ''; try { dry = build(false); real = build(true); } catch (erro) { warn.textContent = erro.message; emit('err', erro.message, null); return; }
const got = await partRun(dry); if (mine !== turn) return; warn.textContent = got.why; emit(got.ok ? 'okay' : 'err', got.ok ? 'Preview: ' + say(got.doc) + '. Nothing saved yet.' : got.why, dry); if (got.ok) { next = real; save.disabled = false; } }, '', 'eye');
const form = make('form', { class: 'apps-card', novalidate: '' }, titl ? make('h2', { text: titl }) : null, ...nodes, warn, make('div', { class: 'apps-btns' }, prev, save)); form.addEventListener('input', () => { stop(); warn.textContent = ''; }); form.addEventListener('submit', (evnt) => { evnt.preventDefault(); prev.click(); }); return form; }
function pavwList(actn, emit) {
let skip = 0; let rows = []; let turn = 0;
const find = pavwInpt({ type: 'search', placeholder: 'search this page…', 'aria-label': 'Filter partners' }); const stat = pavwPick([['', 'all but deleted'], ...PART.stat.map((word) => [word, word])]); stat.setAttribute('aria-label', 'Status');
const note = make('p', { class: 'apps-line' }); const warn = pavwWarn(); const body = make('tbody'); const none = emptyBox('Nothing here yet');
const fill = () => { const text = find.value.toLowerCase(); const seen = rows.filter((part) => (part.full_name + ' ' + part.mail + ' ' + part.phon).toLowerCase().includes(text)); none.hidden = seen.length > 0;
body.replaceChildren(...seen.map((part) => make('tr', {}, ...[['Name', part.full_name || '-'], ['Email', part.mail], ['Phone', part.phon || '-']].map(([labl, val]) => make('td', { 'data-labl': labl }, make('span', { text: val }))), make('td', { 'data-labl': 'Status' }, badge(part.stat)), make('td', { 'data-labl': 'Actions' }, make('div', { class: 'apps-acts' }, butn('open', () => partOpen(part.pubi, 'edit'), '', 'pencil'), butn('diary', () => partOpen(part.pubi, 'diary'), '', 'notebook-pen')))))); paintIcons(); };
const back = butn('newer', () => { skip = Math.max(0, skip - PART.rows); load(); }, '', 'chevron-left'); const more = butn('older', () => { skip += PART.rows; load(); }, '', 'chevron-right');
async function load() { const mine = ++turn; let cmdz = ''; try { cmdz = partList(stat.value, skip); } catch (erro) { warn.textContent = erro.message; return; } const [got, sums] = await Promise.all([partRun(cmdz), partInfo()]); if (mine !== turn) return;
warn.textContent = got.why; rows = got.ok ? got.doc.partners : []; back.disabled = skip === 0; more.disabled = rows.length < PART.rows;
note.textContent = sums && sums.ok ? sums.doc.partners + ' partners · ' + PART.stat.map((word) => sums.doc[word] + ' ' + word).join(' · ') + ' · data ' + sums.doc.data_path : ''; fill(); if (!got.ok) none.hidden = true; }
find.addEventListener('input', fill); stat.addEventListener('change', () => { skip = 0; load(); });
const table = make('table', { class: 'apps-tabl' }, make('thead', {}, make('tr', {}, ...['Name', 'Email', 'Phone', 'Status', 'Actions'].map((text) => make('th', { text })))), body);
const card_ = make('div', { class: 'apps-card' }, make('div', { class: 'apps-cmdr' }, find, stat, butn('refresh', load, '', 'rotate-cw')), note, warn, table, none, make('div', { class: 'apps-btns' }, back, more));
live.subs.set('part-list', () => { if (card_.isConnected && !document.hidden) load(); }); load();
return [{ node: card_, span: 'all' }]; }
function pavwAdd(actn, emit) {
const mail = pavwInpt({ type: 'email', placeholder: 'name@example.com' }); const name = pavwInpt({ placeholder: 'optional' }); const phon = pavwInpt({ type: 'tel', placeholder: '+84900000000' });
const form = pavwForm({ titl: 'new partner', nodes: [pavwFiel('Email *', mail), pavwFiel('Name', name), pavwFiel('Phone', phon), make('p', { class: 'apps-line', text: 'A deleted email comes back as a fresh partner.' })], build: (real) => partAnew({ mail: mail.value.trim(), name: name.value.trim(), phon: phon.value.trim() }, real), say: (doc) => doc.result + ' · ' + pavwLine(doc.partner), emit });
return [{ node: form, span: 'two' }]; }
// Both Edit and Diary start from one partner: picked on the list, or typed here.
function pavwWhom(open) {
const inpt = pavwInpt({ placeholder: 'email or partner id', 'aria-label': 'Partner email or id' }); inpt.value = PART.pick; const go = () => { PART.pick = inpt.value.trim(); open(); }; inpt.addEventListener('keydown', (evnt) => { if (evnt.key === 'Enter') go(); });
return make('div', { class: 'apps-card' }, make('div', { class: 'apps-cmdr' }, inpt, butn('open', go, 'apps-prim', 'search'))); }
function pavwEdit(actn, emit) {
const box = make('div', { class: 'apps-cell' }); let turn = 0;
const show = (part) => { PART.pick = part.pubi; const meta = Object.keys(part.meta || {}).length ? JSON.stringify(part.meta, null, 2) : 'none';
const info = card('stored', ...[['id', part.pubi], ['folder', part.fold], ['status', part.stat], ['version', String(part.ver)], ['created', pavwWhen(part.created_ms)], ['changed', pavwWhen(part.updated_ms)]].map(([labl, val]) => make('p', { class: 'apps-line', text: labl + ': ' + val })), make('p', { class: 'apps-line', text: 'extra fields (read only):' }), make('pre', { class: 'apps-pre', text: meta }));
const name = pavwInpt(); name.value = part.full_name; const phon = pavwInpt({ type: 'tel' }); phon.value = part.phon; const mail = pavwInpt({ type: 'email' }); mail.value = part.mail; const stat = pavwPick([['', 'keep ' + part.stat], ...PART.stat.slice(1).filter((word) => word !== part.stat).map((word) => [word, word])]);
const changes = () => { const list = {}; if (name.value.trim() !== part.full_name) list.name = name.value.trim(); if (partPhon(phon.value.trim()) !== part.phon) list.phon = phon.value.trim(); if (mail.value.trim() !== part.mail) list.mail = mail.value.trim(); if (stat.value) list.stat = stat.value; return list; };
const form = pavwForm({ titl: 'edit', nodes: [pavwFiel('Name', name), pavwFiel('Phone', phon), pavwFiel('Email', mail), pavwFiel('Status (deleted only marks, nothing is erased)', stat)], build: (real) => partEdit(part.pubi, part.ver, changes(), real), say: (doc) => doc.result + ' · ' + pavwLine(doc.partner), emit, done: () => load() });
return [form, info]; };
async function load() { const mine = ++turn; const whom = pavwWhom(load); const warn = pavwWarn(); if (!PART.pick) { box.replaceChildren(whom); paintIcons(); return; }
let cmdz = ''; try { cmdz = partView(PART.pick); } catch (erro) { warn.textContent = erro.message; box.replaceChildren(whom, warn); paintIcons(); return; } const got = await partRun(cmdz); if (mine !== turn) return; warn.textContent = got.why; box.replaceChildren(whom, warn, ...(got.ok ? show(got.doc) : [])); paintIcons(); }
load(); return [{ node: box, span: 'two' }]; }
function pavwDiary(actn, emit) {
const box = make('div', { class: 'apps-cell' }); let kind = 'diar'; let skip = 0; let turn = 0;
const open = () => { skip = 0; load(); };
const show = (doc) => { const tabs = make('div', { class: 'apps-btns' }, ...[['diar', 'diary'], ['back', 'backlog']].map(([key, labl]) => butn(labl, () => { kind = key; open(); }, key === kind ? 'apps-prim' : '')));
const note = pavwInpt({ placeholder: 'one line, kept for good' });
const form = pavwForm({ titl: 'add to ' + (kind === 'diar' ? 'diary' : 'backlog'), nodes: [pavwFiel('Note (can never be edited or removed)', note)], build: (real) => partNote(kind, doc.partner.pubi, note.value.trim(), real), say: (got) => (got.seqz === null ? 'one new line' : 'line #' + got.seqz) + ' · ' + got.partner.mail, emit, done: () => open() });
const lines = doc.entries.map((entr) => make('p', { class: 'apps-pre', text: '#' + entr.seqz + ' · ' + pavwWhen(entr.time_ms) + ' · ' + entr.text }));
const back = butn('newer', () => { skip = Math.max(0, skip - PART.rows); load(); }, '', 'chevron-left'); back.disabled = skip === 0; const more = butn('older', () => { skip += PART.rows; load(); }, '', 'chevron-right'); more.disabled = skip + doc.count >= doc.total;
return [make('div', { class: 'apps-card' }, make('h2', { text: pavwLine(doc.partner) }), tabs, ...(lines.length ? lines : [emptyBox('No entries yet')]), make('div', { class: 'apps-btns' }, back, more)), ...(doc.partner.stat === 'deleted' ? [] : [form])]; };
async function load() { const mine = ++turn; const whom = pavwWhom(open); const warn = pavwWarn(); if (!PART.pick) { box.replaceChildren(whom); paintIcons(); return; }
let cmdz = ''; try { cmdz = partLogs(kind, PART.pick, skip); } catch (erro) { warn.textContent = erro.message; box.replaceChildren(whom, warn); paintIcons(); return; } const got = await partRun(cmdz); if (mine !== turn) return; warn.textContent = got.why; box.replaceChildren(whom, warn, ...(got.ok ? show(got.doc) : [])); paintIcons(); }
load(); return [{ node: box, span: 'two' }]; }
function pavwImpo(actn, emit) {
const path = pavwInpt({ placeholder: 'full path of a .csv or .jsonl file' }); const errs = make('pre', { class: 'apps-pre' });
const say = (doc) => { errs.textContent = [...(doc.sample || []), doc.errors_file ? 'all errors: ' + doc.errors_file : ''].filter(Boolean).join('\n'); return doc.already_done ? 'already imported, nothing to do' : doc.rows + ' rows · ' + doc.created + ' new · ' + doc.updated + ' updated · ' + doc.same + ' same · ' + doc.errors + ' errors'; };
const form = pavwForm({ titl: 'import', nodes: [pavwFiel('File on the computer that runs the hub', path), errs], build: (real) => { errs.textContent = ''; return partImpo(path.value.trim(), real); }, say, emit });
return [{ node: form, span: 'two' }]; }
DRAW.partl = pavwList; DRAW.parta = pavwAdd; DRAW.parte = pavwEdit; DRAW.partd = pavwDiary; DRAW.parti = pavwImpo;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
