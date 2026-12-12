// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partners side panel: new, import, export, or one partner in tabs
// Flo: partner head > tabs: work · diary · backlog · details · info
// I/O: PART.pick and PART.mode > pn-part-dire answers > panel nodes
// ===================================================================
const papnShut = (tool) => butn('back', () => tool.pick('', ''), '', 'arrow-left');
const papnHead = (tool, ...kids) => make('div', { class: 'apps-card' }, make('div', { class: 'apps-head' }, papnShut(tool), kids[0]), ...kids.slice(1));
const papnFold = (titl, ...kids) => make('details', { class: 'apps-card' }, make('summary', { text: titl }), ...kids);
const pavwChek = (labl) => { const node = make('input', { type: 'checkbox' }); return { node, field: make('label', { class: 'apps-fiel apps-chek' }, node, make('span', { text: labl })) }; };
const papnGrps = (meta, open) => PAFI.map((grup, indx) => pafiGroup(grup, meta, open && indx === 0));
function papnAnew(tool) {
const mail = pavwInpt({ type: 'email', placeholder: 'name@example.com' }); const name = pavwInpt({ placeholder: 'optional' }); const phon = pavwInpt({ type: 'tel', placeholder: '+84900000000' }); const host = pavwInpt({ placeholder: 'optional, e.g. eu1' }); const upse = pavwChek('If the email exists, update it (upse)'); const grps = papnGrps({}, true); const boxes = grps.flatMap((grup) => grup.boxes);
const form = pavwForm({ nodes: [pavwFiel('Email *', mail), pavwFiel('Name', name), pavwFiel('Phone', phon), pavwFiel('Host', host), upse.field, make('p', { class: 'apps-line', text: 'A deleted email comes back as a fresh partner. Extra fields below are optional.' }), ...grps.map((grup) => grup.node)], build: (real) => partAnew({ mail: mail.value.trim(), name: name.value.trim(), phon: phon.value.trim(), host: host.value.trim(), meta: pafiDiff(boxes) }, real, upse.node.checked), say: (doc) => doc.result + ' · ' + pavwLine(doc.partner), emit: tool.emit, done: (doc) => { tool.reload(); if (!form.isConnected) return; tool.pick(doc.partner.pubi, ''); } });
return [papnHead(tool, make('strong', { text: 'New partner' })), make('div', { class: 'apps-card' }, form)]; }
function papnImpo(tool) {
const path = pavwInpt({ placeholder: 'full path of a .csv or .jsonl file' }); const fmt = pavwPick([['', 'format: by file name'], ['csv', 'csv'], ['jsonl', 'jsonl']]); const batc = pavwInpt({ type: 'number', min: '1', placeholder: 'rows per batch (default from app config)' }); const agan = pavwChek('Run again (even if already imported)'); const errs = make('pre', { class: 'apps-pre' });
const say = (doc) => { errs.textContent = [...(doc.sample || []), doc.errors_file ? 'all errors: ' + doc.errors_file : ''].filter(Boolean).join('\n'); return doc.already_done ? 'already imported, nothing to do' : doc.rows + ' rows · ' + doc.created + ' new · ' + doc.updated + ' updated · ' + doc.same + ' same · ' + doc.errors + ' errors'; };
const form = pavwForm({ nodes: [pavwFiel('File on the computer that runs the hub', path), pavwFiel('Format', fmt), pavwFiel('Batch size', batc), agan.field, make('p', { class: 'apps-line', text: 'Columns: mail (needed), full_name, phon, host, meta. A stopped import resumes from the last saved batch. Refused rows are listed and skipped.' }), errs], build: (real) => { errs.textContent = ''; return partImpo(path.value.trim(), real, { format: fmt.value, batch: batc.value.trim() ? Number(batc.value) : 0, again: agan.node.checked }); }, say, emit: tool.emit, done: () => { path.defaultValue = path.value; tool.reload(); } });
return [papnHead(tool, make('strong', { text: 'Import' })), make('div', { class: 'apps-card' }, form)]; }
function papnExpo(tool) {
const path = pavwInpt({ placeholder: 'full path, e.g. /home/me/export-partners.csv' }); const fmt = pavwPick([['', 'format: by file name'], ['csv', 'csv'], ['jsonl', 'jsonl']]); const stat = pavwPick([['', 'all (not deleted)'], ...PART.stat.map((word) => [word, word])]); const full = pavwChek('Full: every field, id, version and times'); const agan = pavwChek('Replace the file if it exists');
const form = pavwForm({ nodes: [pavwFiel('Save to (on the computer that runs the hub)', path), pavwFiel('Format', fmt), pavwFiel('Status', stat), full.field, agan.field, make('p', { class: 'apps-line', text: 'The file is plain text with personal data: name it export-… and keep it private. Preview counts the rows and writes nothing.' })], build: (real) => partExpo(path.value.trim(), real, { format: fmt.value, stat: stat.value, full: full.node.checked, again: agan.node.checked }), say: (doc) => doc.rows + ' rows · ' + (doc.written ? 'written to ' + doc.file : 'nothing written yet'), emit: tool.emit });
return [papnHead(tool, make('strong', { text: 'Export' })), make('div', { class: 'apps-card' }, form)]; }
// The note box is built once, so paging or switching lists never wipes what was typed.
function papnLogs(tool, part, kind) {
let skip = 0; let turn = 0;
const warn = pavwWarn(); const list = make('div', { class: 'apps-cell' }); const note = pavwInpt({ placeholder: 'one line, kept for good', 'aria-label': 'Note' }); note.value = PART.draft || ''; PART.draft = '';
const form = pavwForm({ nodes: [note, make('p', { class: 'apps-line', text: 'A note can never be edited or removed. Times are local.' })], build: (real) => partNote(kind, part.pubi, note.value.trim(), real), say: (got) => (got.seqz === null ? 'one new line' : 'line #' + got.seqz) + ' · ' + got.partner.mail, emit: tool.emit, done: () => { note.value = ''; skip = 0; load(); } });
const back = butn('newer', () => { skip = Math.max(0, skip - PART.rows); load(); }, '', 'chevron-left'); const more = butn('older', () => { skip += PART.rows; load(); }, '', 'chevron-right'); const sums = make('p', { class: 'apps-line' });
async function load() { const mine = ++turn; back.disabled = true; more.disabled = true;
const got = await partRun(partLogs(kind, part.pubi, skip)); if (mine !== turn) return; warn.textContent = got.why; const entries = got.ok ? got.doc.entries : [];
back.disabled = skip === 0; more.disabled = !got.ok || skip + got.doc.count >= got.doc.total; sums.textContent = got.ok ? got.doc.total + ' entries' : '';
list.replaceChildren(...(entries.length ? entries.map((entr) => make('p', { class: 'apps-pre' }, make('b', { text: '#' + entr.seqz + ' · ' + pavwWhen(entr.time_ms) }), document.createTextNode('\n' + entr.text))) : got.ok ? [emptyBox('No entries yet')] : [])); paintIcons(); }
load(); return { note, node: make('div', { class: 'apps-card' }, part.stat === 'deleted' ? null : form, warn, sums, list, make('div', { class: 'apps-btns' }, back, more)) }; }
// One edit form for any set of boxes: core fields (all tab) and typed extra fields. Only what changed is sent.
function papnEdit(tool, part, done, kind) {
const core = kind === 'edit'; const nodes = []; let name; let phon; let mail; let host; let stat;
if (core) { name = pavwInpt(); name.defaultValue = part.full_name; name.value = part.full_name; phon = pavwInpt({ type: 'tel' }); phon.defaultValue = part.phon; phon.value = part.phon; mail = pavwInpt({ type: 'email' }); mail.defaultValue = part.mail; mail.value = part.mail; host = pavwInpt({ placeholder: 'empty = none' }); host.defaultValue = part.host || ''; host.value = part.host || ''; stat = pavwPick([['', 'keep ' + part.stat], ...PART.stat.slice(1).filter((word) => word !== part.stat).map((word) => [word, word])]);
nodes.push(pavwFiel('Name', name), pavwFiel('Phone', phon), pavwFiel('Email', mail), pavwFiel('Host', host), pavwFiel('Status (deleted only marks, nothing is erased)', stat)); }
const meta = part.meta || {}; const grps = core ? PAFI.map((grup) => pafiGroup(grup, meta)) : [pafiGroup(PAFI[0], meta, true)]; const boxes = grps.flatMap((grup) => grup.boxes); nodes.push(...grps.map((grup) => grup.node)); const rest = core ? pafiOther(meta) : null; if (rest) nodes.push(rest);
const changes = () => { const list = {}; if (core) { if (name.value.trim() !== part.full_name) list.name = name.value.trim(); if (partPhon(phon.value.trim()) !== part.phon) list.phon = phon.value.trim(); if (mail.value.trim() !== part.mail) list.mail = mail.value.trim(); if (host.value.trim() !== (part.host || '')) list.host = host.value.trim(); if (stat.value) list.stat = stat.value; } const diff = pafiDiff(boxes); if (Object.keys(diff).length) list.meta = diff; return list; };
return pavwForm({ nodes, build: (real) => partEdit(part.pubi, part.ver, changes(), real), say: (doc) => doc.result + ' · ' + pavwLine(doc.partner), emit: tool.emit, done }); }
function papnInfo(part) {
const meta = Object.keys(part.meta || {}).length ? JSON.stringify(part.meta, null, 2) : 'none';
return make('div', { class: 'apps-card' }, ...[['id', part.pubi], ['folder', part.fold], ['host', part.host || '-'], ['version', String(part.ver)], ['created', pavwWhen(part.created_ms)], ['changed', pavwWhen(part.updated_ms)]].map(([labl, val]) => make('p', { class: 'apps-line', text: labl + ': ' + val })), make('p', { class: 'apps-line', text: 'all extra fields (JSON):' }), make('pre', { class: 'apps-pre', text: meta })); }
const PAPN_TABS = [['work', 'Work', 'briefcase'], ['diar', 'Diary', 'notebook-pen'], ['back', 'Backlog', 'list-todo'], ['edit', 'Details', 'pencil'], ['info', 'Info', 'info']];
const papnCopy = (text, tool, what) => { try { navigator.clipboard.writeText(text); tool.emit('okay', 'Copied ' + what, null); } catch { tool.emit('err', 'Copy blocked by the browser', null); } };
async function papnPart(side, tool) {
const sele = PART.pick; const warn = pavwWarn(); side.replaceChildren(papnHead(tool, make('strong', { text: 'Loading…' })), warn); paintIcons();
let cmdz = ''; try { cmdz = partView(sele); } catch (erro) { warn.textContent = erro.message; return; } const got = await partRun(cmdz); if (sele !== PART.pick || PART.mode) return; warn.textContent = got.why; if (!got.ok) return;
const part = got.doc; let logs = null; const body = make('div', { class: 'apps-cell' }); const tabs = make('div', { class: 'apps-chips', role: 'tablist' });
const done = () => { tool.reload(); if (PART.pick !== part.pubi) return; PART.draft = logs ? logs.note.value : ''; papnPart(side, tool); };
const show = (key) => { PART.view = key; logs = null; for (const node of tabs.children) node.setAttribute('aria-pressed', String(node.dataset.tab === key));
if (key === 'diar' || key === 'back') { logs = papnLogs(tool, part, key); body.replaceChildren(logs.node); } else if (key === 'info') body.replaceChildren(papnInfo(part)); else body.replaceChildren(make('div', { class: 'apps-card' }, papnEdit(tool, part, done, key))); paintIcons(); };
for (const [key, labl, icoz] of PAPN_TABS) { const node = butn(labl, () => { if (key !== PART.view && !tool.sure()) return; show(key); }, '', icoz); node.dataset.tab = key; tabs.append(node); }
side.replaceChildren(papnHead(tool, badge(part.stat), make('strong', { text: part.full_name || '-' }), make('p', { class: 'apps-line', text: part.mail + ' · ' + (part.phon || 'no phone') + (part.host ? ' · host ' + part.host : '') }), make('div', { class: 'apps-btns' }, butn('copy id', () => papnCopy(part.pubi, tool, 'id'), '', 'copy'), butn('copy email', () => papnCopy(part.mail, tool, 'email'), '', 'mail'), butn('products', () => prodOpen(part.pubi), '', 'car'))), tabs, body); show(PAPN_TABS.some(([key]) => key === PART.view) ? PART.view : 'work'); }
function papnShow(side, tool) {
if (PART.pick) { papnPart(side, tool); return; }
side.replaceChildren(...(PART.mode === 'new' ? papnAnew(tool) : PART.mode === 'impo' ? papnImpo(tool) : PART.mode === 'expo' ? papnExpo(tool) : [make('div', { class: 'apps-card' }, emptyBox('Pick a partner, or add a new one'))])); paintIcons(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
