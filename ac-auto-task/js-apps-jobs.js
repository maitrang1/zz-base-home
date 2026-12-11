// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Live schedule: job table, job actions, add and edit
// Flo: draw table > act > preview change > save whole list
// I/O: /tasks, /task/*, /pause, /resume > jobs screens
// ===================================================================
const CFAJ = { types: ['live', 'boot', 'cron', 'disk', 'mail', 'even', 'flag', 'hand', 'idle', 'link', 'loop', 'once', 'powe', 'proc', 'puls', 'queu', 'sola', 'tcpr', 'webs'], cols: ['Job', 'When', 'Last run', 'State'] };
function taskStri(task) { const outp = { id: task.id, type: task.type, on: task.on, kind: task.kind || 'shell', run: task.run }; if (task.cmt || task._cmt) outp._cmt = task.cmt || task._cmt; for (const key of ['sche', 'cwd', 'shell', 'tmo', 'try', 'plat', 'acc']) if (task[key]) outp[key] = task[key]; for (const key of ['dela', 'noLog', 'catc']) if (task[key] !== undefined && task[key] !== null) outp[key] = task[key]; for (const key of ['ids', 'plus']) if (Array.isArray(task[key])) outp[key] = task[key]; return outp; }
function jobsMerge(data, orig, next) {
if (!data || !data.ready || !data.fileOk) return { why: 'task file is not loaded cleanly, fix it first' }; if ((data.rejects || []).length) return { why: 'the file has rejected lines a save would drop, fix them first' };
const list = data.tasks.map(taskStri); const indx = list.findIndex((task) => task.id === next.id);
if (!orig) return indx >= 0 ? { why: 'id already used: ' + next.id } : { list: [...list, next] };
if (indx < 0 || JSON.stringify(list[indx]) !== JSON.stringify(orig)) return { why: 'job changed since you opened it, open it again' }; list[indx] = next; return { list }; }
async function jobAct(path, iden, emit, more) { const resp = await call(path, { id: iden, ...more }); emit(resp.ok ? 'okay' : 'err', path.slice(1) + ' ' + iden + ': ' + (resp.ok ? 'ok' : whyOf(resp)), 'POST ' + path); await liveLoad(); }
const sure = (text, func) => () => { if (window.confirm(text)) func(); };
const jobOpen = (iden) => { live.edit = iden; state.pagez.delete('sche/edit'); goto('sche/edit'); };
function jobBtns(task, emit, show) {
const iden = task.id; const list = [butn('run', sure('Run "' + iden + '" now? This runs a real command.', () => jobAct('/task/fire', iden, emit)), '', 'play'), butn(task.on ? 'turn off' : 'turn on', sure('Turn ' + (task.on ? 'off' : 'on') + ' "' + iden + '"?', () => jobAct('/task/toggle', iden, emit, { on: !task.on })), '', 'power')];
if (task.chain) list.push(butn(task.chain.paused ? 'resume' : 'pause', () => jobAct(task.chain.paused ? '/resume' : '/pause', iden, emit), '', task.chain.paused ? 'play' : 'pause'), butn('stop', sure('Stop the running chain "' + iden + '"?', () => jobAct('/task/abort', iden, emit)), 'apps-dang', 'square'));
list.push(butn('log', () => show(iden), '', 'scroll-text'), butn('edit', () => jobOpen(iden), '', 'pencil')); return make('div', { class: 'apps-acts' }, ...list); }
function drawJobs(actn, emit) {
const find = make('input', { class: 'apps-inpt', type: 'search', placeholder: 'search jobs…', 'aria-label': 'Filter jobs' }); const body = make('tbody'); const note = make('div', { class: 'apps-warn', role: 'alert' }); const logh = make('h2'); const logb = make('pre', { class: 'apps-pre apps-out' }); const logc = make('div', { class: 'apps-card' }, logh, logb); logc.hidden = true;
const show = async (iden) => { const resp = await call('/task/log?id=' + encodeURIComponent(iden)); logc.hidden = false; logh.textContent = 'log · ' + iden; logb.textContent = resp.ok ? fmtLogText(resp.text) || 'no runs yet' : 'could not read the log'; };
const fill = () => { const data = live.data || {}; const bads = [...(data.armErrors || []), ...(data.rejects || [])]; note.textContent = live.down ? 'hub is not answering' : data.fileOk === false ? 'task file unreadable' : bads.map((item) => item.id + ': ' + item.why).join(' · ');
const text = find.value.toLowerCase(); const rows = tasksOf().filter((task) => (task.id + ' ' + (task.cmt || '')).toLowerCase().includes(text));
body.replaceChildren(...rows.map((task) => make('tr', {}, ...taskRow(task).map((cell, indx) => make('td', { 'data-labl': CFAJ.cols[indx] }, indx === 3 ? badge(cell) : make('span', { text: cell }))), make('td', { 'data-labl': 'Actions' }, jobBtns(task, emit, show))))); paintIcons(); };
find.addEventListener('input', fill); live.subs.set('jobs', fill); fill();
const head = make('div', { class: 'apps-cmdr' }, find, butn('new job', () => jobOpen(''), 'apps-prim', 'plus'), butn('refresh', liveLoad, '', 'rotate-cw'));
return [{ node: make('div', { class: 'apps-cell' }, make('div', { class: 'apps-card' }, head, note, make('table', { class: 'apps-tabl' }, make('thead', {}, make('tr', {}, ...[...CFAJ.cols, 'Actions'].map((text) => make('th', { text })))), body)), logc), span: 'all' }]; }
function jobRead(base, flds) {
const outp = { ...base, type: flds.get('type').value, on: flds.get('on').checked, id: flds.get('id').value.trim() };
for (const key of ['sche', 'run', 'cwd', 'shell', '_cmt']) { if (!flds.has(key)) continue; const valu = flds.get(key).value.trim(); if (valu) outp[key] = valu; else if (key === 'run') outp.run = ''; else delete outp[key]; }
for (const key of ['tmo', 'try']) { const valu = flds.get(key).value.trim(); if (!valu) delete outp[key]; else if (/^\d+$/.test(valu)) outp[key] = Number(valu); else return { why: key + ' must be a whole number' }; }
if (flds.has('ids')) outp.ids = flds.get('ids').value.split(',').map((item) => item.trim()).filter(Boolean); if (!outp.id) return { why: 'id is needed' }; return flds.has('run') && !outp.run ? { why: 'command is needed' } : { outp }; }
function drawJobf(actn, emit) {
const task = tasksOf().find((item) => item.id === live.edit); const orig = task ? taskStri(task) : null; const base = orig || { id: '', type: 'cron', on: false, kind: 'shell', run: '' };
const flds = new Map(); const field = (key, labl, node) => { flds.set(key, node); return make('label', { class: 'apps-fiel' }, make('span', { text: labl }), node); };
const text = (key, labl, hint, valu = base[key]) => { const node = make('input', { class: 'apps-inpt', placeholder: hint, spellcheck: 'false', autocomplete: 'off' }); node.value = valu ?? ''; return field(key, labl, node); };
const type = make('select', { class: 'apps-inpt' }, ...CFAJ.types.map((name) => make('option', { value: name, text: name }))); type.value = base.type; const onzz = make('input', { type: 'checkbox' }); onzz.checked = Boolean(base.on);
const rows = [text('id', 'Id *', 'job-name'), field('type', 'Trigger *', type), text('sche', 'Schedule', '0 2 * * * · 15m · path'), Array.isArray(base.ids) ? text('ids', 'Chain steps (comma separated)', 'a, b', base.ids.join(', ')) : text('run', 'Command *', 'command'), text('cwd', 'Folder', ''), text('shell', 'Shell', 'auto'), text('tmo', 'Time limit (seconds)', ''), text('try', 'Retries', ''), text('_cmt', 'Note', ''), field('on', 'Switched on', onzz)]; if (orig) flds.get('id').readOnly = true;
const warn = make('div', { class: 'apps-warn', role: 'alert' }); const diff = make('pre', { class: 'apps-pre' }); let next = null;
const save = butn('Save', async () => { save.disabled = true; const resp = await call('/tasks'); const merg = jobsMerge(resp.ok ? resp.data : null, orig, next); if (merg.why) { warn.textContent = merg.why; return; } const done = await call('/tasks', merg.list); if (!done.ok) { warn.textContent = whyOf(done); return; } emit('okay', 'Saved job ' + next.id, 'POST /tasks'); await liveLoad(); state.pagez.delete('sche/edit'); goto('sche/list'); }, 'apps-prim', 'save'); save.disabled = true;
const prev = butn('Preview', (evnt) => { evnt.preventDefault(); const got = jobRead(base, flds); warn.textContent = got.why || ''; next = got.outp || null; diff.textContent = next ? 'before: ' + (orig ? JSON.stringify(orig) : '(new job)') + '\nafter:  ' + JSON.stringify(next) : ''; save.disabled = !next; }, '', 'eye');
const form = make('form', { class: 'apps-card', novalidate: '' }, make('h2', { text: orig ? 'edit ' + orig.id : 'new job' }), ...rows, warn, diff, make('div', { class: 'apps-btns' }, prev, save)); form.addEventListener('input', () => { save.disabled = true; diff.textContent = ''; }); form.addEventListener('submit', (evnt) => { evnt.preventDefault(); prev.click(); });
return [{ node: form, span: 'two' }]; }
DRAW.jobs = drawJobs; DRAW.jobf = drawJobf;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
