// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Draws each mockup screen from its definition
// Flo: pick type > build elements > fake the result
// I/O: SCRN entry > one page element (nothing sent anywhere)
// ===================================================================
const make = (tagz, attr = {}, ...kids) => { const node = document.createElement(tagz); for (const [key, val] of Object.entries(attr)) { if (key === 'on') { for (const [evnt, func] of Object.entries(val)) node.addEventListener(evnt, func); } else if (key === 'text') node.textContent = val; else node.setAttribute(key, val); } node.append(...kids.filter(Boolean)); return node; };
const icon = (name) => make('i', { 'data-lucide': name, 'aria-hidden': 'true' });
const paintIcons = () => window.lucide && window.lucide.createIcons();
const butn = (labl, func, clas = '', icoz = '') => make('button', { type: 'button', class: 'apps-btn ' + clas, on: { click: func } }, icoz ? icon(icoz) : null, make('span', { text: labl }));
const badge = (word) => make('span', { class: 'apps-badg apps-badg-' + word.replace(/\s/g, '-'), text: word });
const emptyBox = (text) => make('div', { class: 'apps-empt' }, icon('inbox'), make('p', { text }));
const quote = (val) => '"' + val.replace(/"/g, "'") + '"';
const TONES = /^(ok|active|live|ready|fair|pending|waiting|redy|draf|sold|suspended|failed|high)$/;
const card = (titl, ...kids) => make('div', { class: 'apps-card' }, titl ? make('h2', { text: titl }) : null, ...kids);
const row = (text, side, func, tone = '') => make('button', { type: 'button', class: 'apps-need apps-tone-' + tone, on: { click: func } }, make('span', { text }), make('span', { text: side }));
function drawForm(actn, emit) {
const flds = new Map(); const warn = make('div', { class: 'apps-warn', role: 'alert' });
const save = actn.save ? butn('Save', () => { emit('okay', actn.save + ' (fake)', null); save.disabled = true; }, 'apps-prim', 'save') : null; if (save) save.disabled = true;
const cmdOf = () => [actn.cmdz, ...[...flds].filter(([, inpt]) => inpt.value.trim()).map(([key, inpt]) => '--' + key + ' ' + quote(inpt.value.trim()))].join(' ');
const rows = actn.fldz.map(([key, labl, hint, need, kind]) => { const inpt = make(kind === 'area' ? 'textarea' : 'input', { class: 'apps-inpt', placeholder: hint, spellcheck: 'false', autocomplete: 'off', ...(kind === 'area' ? { rows: '3' } : { type: kind }) }); inpt.addEventListener('input', () => { if (save) save.disabled = true; warn.textContent = ''; }); flds.set(key, inpt); return make('label', { class: 'apps-fiel' }, make('span', { text: labl + (need ? ' *' : '') }), inpt); });
const chek = () => { for (const [key, labl, , need, kind] of actn.fldz) { const val = flds.get(key).value.trim(); if (need && !val) return labl + ' is needed'; if (val && kind === 'email' && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(val)) return labl + ' is not a valid email'; } return ''; };
const prev = butn(actn.save ? 'Preview' : 'Run check', (evnt) => { evnt.preventDefault(); const bad = chek(); warn.textContent = bad; if (bad) { emit('err', bad, cmdOf()); return; } emit('okay', actn.save ? 'Preview: ' + actn.okay + '. Nothing saved yet.' : actn.okay, cmdOf()); if (save) save.disabled = false; }, save ? '' : 'apps-prim', 'eye');
const form = make('form', { class: 'apps-card', novalidate: '' }, ...rows, warn, make('div', { class: 'apps-btns' }, prev, save)); form.addEventListener('submit', (evnt) => { evnt.preventDefault(); prev.click(); }); return form; }
function drawImpo(actn, emit) {
const warn = make('div', { class: 'apps-warn', role: 'alert' }); const file = make('input', { type: 'file', accept: '.csv,.jsonl', class: 'apps-inpt' });
const save = butn('Import', () => { emit('okay', actn.save + ' (fake)', null); save.disabled = true; }, 'apps-prim', 'upload'); save.disabled = true;
const prev = butn('Preview', () => { const name = file.files[0] && file.files[0].name; warn.textContent = name ? '' : 'Pick a file first'; if (!name) { emit('err', 'Pick a file first', actn.cmdz); return; } emit('okay', 'Preview: ' + actn.okay + '. Nothing saved yet.', actn.cmdz + ' ' + quote(name)); save.disabled = false; }, '', 'eye');
file.addEventListener('change', () => { save.disabled = true; warn.textContent = ''; });
return make('div', { class: 'apps-card' }, make('label', { class: 'apps-fiel' }, make('span', { text: 'CSV or JSONL file' }), file), warn, make('div', { class: 'apps-btns' }, prev, save)); }
function drawList(actn) {
if (!actn.rows.length) return [{ node: card('List', emptyBox('Nothing here yet')), span: 'two' }];
const body = make('tbody'); const none = emptyBox('No match'); none.hidden = true;
for (const cells of actn.rows) body.append(make('tr', {}, ...cells.map((cell, indx) => make('td', { 'data-labl': actn.cols[indx] }, TONES.test(cell) ? badge(cell) : make('span', { text: cell })))));
const find = make('input', { class: 'apps-inpt', type: 'search', placeholder: 'search…', 'aria-label': 'Filter rows' }); find.addEventListener('input', () => { let seen = 0; for (const line of body.children) { line.hidden = !line.textContent.toLowerCase().includes(find.value.toLowerCase()); if (!line.hidden) seen++; } none.hidden = seen > 0; });
return [{ node: card('', find, make('table', { class: 'apps-tabl' }, make('thead', {}, make('tr', {}, ...actn.cols.map((text) => make('th', { text })))), body), none), span: 'two' }]; }
function drawAppr(actn, emit) {
return actn.rows.map(([name, text]) => { const stat = badge('waiting'); const done = (word, kind) => { stat.textContent = word; stat.className = 'apps-badg apps-badg-' + word; btns.hidden = true; emit(kind, name + ': ' + word + ' (fake)', actn.cmdz.replace('yes', kind === 'okay' ? 'yes' : 'no')); }; const btns = make('div', { class: 'apps-btns' }, butn('Deny', () => done('denied', 'err'), 'apps-dang', 'x'), butn('Approve', () => done('approved', 'okay'), 'apps-prim', 'check')); return { node: make('div', { class: 'apps-card' }, make('div', { class: 'apps-head' }, make('strong', { text: name }), stat), make('p', { text }), btns), span: '' }; }); }
function drawHome(actn, emit, goto) {
const tilz = make('div', { class: 'apps-tilz' }, ...actn.cardz.map(([icoz, numb, text, dest, tone]) => make('button', { type: 'button', class: 'apps-tile apps-tone-' + tone, on: { click: () => goto(dest) } }, icon(icoz), make('b', { text: String(numb) }), make('span', { text }))));
const jobz = SCRN.sche.actz.list.rows.map(([name, when, , stat]) => row(name, when + ' · ' + stat, () => goto('sche/list'), stat === 'failed' ? 'err' : ''));
return [{ node: tilz, span: 'all' }, { node: card('What needs you now', ...actn.needz.map(([tone, text, dest]) => row(text, '›', () => goto(dest), tone))), span: '' }, { node: card('Schedule', ...jobz), span: '' }, { node: card('Recent', ...(actn.rece || RECE).map(([time, text]) => row(text, time, () => goto('term')))), span: '' }]; }
function drawTerm(actn, emit, goto) {
const inpt = make('input', { class: 'apps-inpt apps-mono', placeholder: 'enter command…', spellcheck: 'false', autocomplete: 'off', 'aria-label': 'Command' }); const logz = make('div', { class: 'apps-card apps-mono apps-logz' }, make('p', { text: 'Type a command and press run. Nothing really runs.' }));
const runz = () => { const cmdz = inpt.value.trim(); if (!cmdz) return; logz.append(make('p', { class: 'apps-cmdl', text: '› ' + cmdz }), make('p', { text: 'exit 0 · fake output' })); emit('okay', 'Ran: ' + cmdz + ' (fake)', cmdz); inpt.value = ''; };
inpt.addEventListener('keydown', (evnt) => { if (evnt.key === 'Enter') runz(); });
const lists = [['favorite', SIDE.favo[1]], ['history', SIDE.hist[1]]].map(([titl, list]) => card(titl, ...list.map((text) => row(text, '›', () => { inpt.value = text; inpt.focus(); }))));
return [{ node: make('div', { class: 'apps-cell' }, make('div', { class: 'apps-cmdr' }, inpt, butn('run', runz, 'apps-prim', 'play'), butn('abort', () => emit('err', 'Nothing is running', null), '', 'square')), logz), span: 'two' }, { node: make('div', { class: 'apps-cell' }, ...lists), span: '' }]; }
function drawConf() {
const look = card('Theme', make('div', { class: 'apps-btns' }, butn('Light', () => setTheme('light'), '', 'sun'), butn('Dark', () => setTheme('dark'), '', 'moon')));
const font = card('Text size', make('div', { class: 'apps-btns' }, butn('A-', () => setZoom(-1)), butn('A+', () => setZoom(1))));
const keys = card('Keys', row('command palette', 'Ctrl+K', openFind), row('close', 'Esc', () => {}), row('run', 'Enter', () => {}));
return [look, font, keys].map((node) => ({ node, span: '' })); }
const DRAW = { form: (actn, emit) => [{ node: drawForm(actn, emit), span: '' }], impo: (actn, emit) => [{ node: drawImpo(actn, emit), span: '' }], list: drawList, appr: drawAppr, home: drawHome, term: drawTerm, conf: drawConf };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
