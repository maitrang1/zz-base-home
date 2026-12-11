// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partners side panel: new, import, or one partner
// Flo: partner head > diary or backlog > edit details > record info
// I/O: PART.pick and PART.mode > pn-part-dire answers > panel nodes
// ===================================================================
const papnShut = (tool) => butn('back', () => tool.pick('', ''), '', 'arrow-left');
const papnHead = (tool, ...kids) => make('div', { class: 'apps-card' }, make('div', { class: 'apps-head' }, papnShut(tool), kids[0]), ...kids.slice(1));
const papnFold = (titl, ...kids) => make('details', { class: 'apps-card' }, make('summary', { text: titl }), ...kids);
function papnAnew(tool) {
const mail = pavwInpt({ type: 'email', placeholder: 'name@example.com' }); const name = pavwInpt({ placeholder: 'optional' }); const phon = pavwInpt({ type: 'tel', placeholder: '+84900000000' });
const form = pavwForm({ nodes: [pavwFiel('Email *', mail), pavwFiel('Name', name), pavwFiel('Phone', phon), make('p', { class: 'apps-line', text: 'A deleted email comes back as a fresh partner.' })], build: (real) => partAnew({ mail: mail.value.trim(), name: name.value.trim(), phon: phon.value.trim() }, real), say: (doc) => doc.result + ' · ' + pavwLine(doc.partner), emit: tool.emit, done: (doc) => { tool.reload(); if (!form.isConnected) return; mail.value = name.value = phon.value = ''; tool.pick(doc.partner.pubi, ''); } });
return [papnHead(tool, make('strong', { text: 'New partner' })), make('div', { class: 'apps-card' }, form)]; }
function papnImpo(tool) {
const path = pavwInpt({ placeholder: 'full path of a .csv or .jsonl file' }); const errs = make('pre', { class: 'apps-pre' });
const say = (doc) => { errs.textContent = [...(doc.sample || []), doc.errors_file ? 'all errors: ' + doc.errors_file : ''].filter(Boolean).join('\n'); return doc.already_done ? 'already imported, nothing to do' : doc.rows + ' rows · ' + doc.created + ' new · ' + doc.updated + ' updated · ' + doc.same + ' same · ' + doc.errors + ' errors'; };
const form = pavwForm({ nodes: [pavwFiel('File on the computer that runs the hub', path), errs], build: (real) => { errs.textContent = ''; return partImpo(path.value.trim(), real); }, say, emit: tool.emit, done: () => { path.defaultValue = path.value; tool.reload(); } });
return [papnHead(tool, make('strong', { text: 'Import' })), make('div', { class: 'apps-card' }, form)]; }
// The note box is built once, so paging or switching lists never wipes what was typed.
function papnLogs(tool, part) {
let kind = 'diar'; let skip = 0; let turn = 0;
const warn = pavwWarn(); const list = make('div', { class: 'apps-cell' }); const note = pavwInpt({ placeholder: 'one line, kept for good', 'aria-label': 'Note' }); note.value = PART.draft || ''; PART.draft = '';
const form = pavwForm({ nodes: [note, make('p', { class: 'apps-line', text: 'A note can never be edited or removed.' })], build: (real) => partNote(kind, part.pubi, note.value.trim(), real), say: (got) => (got.seqz === null ? 'one new line' : 'line #' + got.seqz) + ' · ' + got.partner.mail, emit: tool.emit, done: () => { note.value = ''; skip = 0; load(); } });
const tabs = [['diar', 'diary'], ['back', 'backlog']].map(([key, labl]) => { const node = butn(labl, () => { kind = key; skip = 0; form.stop(); load(); }); node.dataset.kind = key; return node; });
const back = butn('newer', () => { skip = Math.max(0, skip - PART.rows); load(); }, '', 'chevron-left'); const more = butn('older', () => { skip += PART.rows; load(); }, '', 'chevron-right');
async function load() { const mine = ++turn; for (const node of tabs) node.setAttribute('aria-pressed', String(node.dataset.kind === kind)); back.disabled = true; more.disabled = true;
const got = await partRun(partLogs(kind, part.pubi, skip)); if (mine !== turn) return; warn.textContent = got.why; const entries = got.ok ? got.doc.entries : [];
back.disabled = skip === 0; more.disabled = !got.ok || skip + got.doc.count >= got.doc.total;
list.replaceChildren(...(entries.length ? entries.map((entr) => make('p', { class: 'apps-pre', text: pavwWhen(entr.time_ms) + ' · ' + entr.text })) : got.ok ? [emptyBox('No entries yet')] : [])); paintIcons(); }
load(); return { note, node: make('div', { class: 'apps-card' }, make('div', { class: 'apps-chips' }, ...tabs), part.stat === 'deleted' ? null : form, warn, list, make('div', { class: 'apps-btns' }, back, more)) }; }
function papnEdit(tool, part, done) {
const name = pavwInpt(); name.defaultValue = part.full_name; const phon = pavwInpt({ type: 'tel' }); phon.defaultValue = part.phon; const mail = pavwInpt({ type: 'email' }); mail.defaultValue = part.mail; const stat = pavwPick([['', 'keep ' + part.stat], ...PART.stat.slice(1).filter((word) => word !== part.stat).map((word) => [word, word])]);
const changes = () => { const list = {}; if (name.value.trim() !== part.full_name) list.name = name.value.trim(); if (partPhon(phon.value.trim()) !== part.phon) list.phon = phon.value.trim(); if (mail.value.trim() !== part.mail) list.mail = mail.value.trim(); if (stat.value) list.stat = stat.value; return list; };
const form = pavwForm({ nodes: [pavwFiel('Name', name), pavwFiel('Phone', phon), pavwFiel('Email', mail), pavwFiel('Status (deleted only marks, nothing is erased)', stat)], build: (real) => partEdit(part.pubi, part.ver, changes(), real), say: (doc) => doc.result + ' · ' + pavwLine(doc.partner), emit: tool.emit, done });
return papnFold('Edit details', form); }
function papnInfo(part) {
const meta = Object.keys(part.meta || {}).length ? JSON.stringify(part.meta, null, 2) : 'none';
return papnFold('Record info', ...[['id', part.pubi], ['folder', part.fold], ['version', String(part.ver)], ['created', pavwWhen(part.created_ms)], ['changed', pavwWhen(part.updated_ms)]].map(([labl, val]) => make('p', { class: 'apps-line', text: labl + ': ' + val })), make('p', { class: 'apps-line', text: 'extra fields (read only):' }), make('pre', { class: 'apps-pre', text: meta })); }
async function papnPart(side, tool) {
const sele = PART.pick; const warn = pavwWarn(); side.replaceChildren(papnHead(tool, make('strong', { text: 'Loading…' })), warn); paintIcons();
let cmdz = ''; try { cmdz = partView(sele); } catch (erro) { warn.textContent = erro.message; return; } const got = await partRun(cmdz); if (sele !== PART.pick || PART.mode) return; warn.textContent = got.why; if (!got.ok) return;
const part = got.doc; const logs = papnLogs(tool, part); const done = () => { tool.reload(); if (PART.pick !== part.pubi) return; PART.draft = logs.note.value; papnPart(side, tool); };
side.replaceChildren(papnHead(tool, badge(part.stat), make('strong', { text: part.full_name || '-' }), make('p', { class: 'apps-line', text: part.mail + ' · ' + (part.phon || 'no phone') }), make('div', { class: 'apps-btns' }, butn('products', () => prodOpen(part.pubi), '', 'car'))), logs.node, papnEdit(tool, part, done), papnInfo(part)); paintIcons(); }
function papnShow(side, tool) {
if (PART.pick) { papnPart(side, tool); return; }
side.replaceChildren(...(PART.mode === 'new' ? papnAnew(tool) : PART.mode === 'impo' ? papnImpo(tool) : [make('div', { class: 'apps-card' }, emptyBox('Pick a partner, or add a new one'))])); paintIcons(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
