// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Live mode: server calls, shared settings, job state
// Flo: detect hub > load jobs > feed screens > poll
// I/O: HTTP /ping /tasks /jobs /config > live, STAT, SCRN.sche rows
// ===================================================================
const CFAL = { pollz: 15000, soon: 600, timo: 8000, chan: 'cmrn-tab', favs: 'cmrn_favs', hist: 'cmrn_hist', histz: 200, rece: 8, side: 50 };
const live = { on: false, down: false, data: null, jobs: [], conf: {}, subs: new Map(), edit: '' };
async function call(path, body) { try { const init = { signal: AbortSignal.timeout(CFAL.timo) }; if (body !== undefined) Object.assign(init, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) }); const resp = await fetch(location.origin + path, init); const text = await resp.text(); let data = null; try { data = JSON.parse(text); } catch { data = null; } return { ok: resp.ok, data, text }; } catch { return { ok: false, data: null, text: '' }; } }
const whyOf = (resp) => (resp.data && (resp.data.why || resp.data.error)) || 'server did not answer';
const claim = () => { try { const chan = new BroadcastChannel(CFAL.chan); chan.postMessage('claim'); chan.close(); } catch { return; } };
function confList(key) { try { const valu = live.conf[key]; const list = typeof valu === 'string' ? JSON.parse(valu) : valu; return Array.isArray(list) ? list : []; } catch { return []; } }
async function confRead() { const resp = await call('/config'); if (resp.ok && resp.data && typeof resp.data === 'object') { live.conf = resp.data; return true; } return false; }
async function confSave(key, change) { if (!(await confRead())) return false; const text = JSON.stringify(change(confList(key))); claim(); const resp = await call('/config/patch', { [key]: text }); if (resp.ok) live.conf[key] = text; return resp.ok; }
function taskWord(task) { if (!task.on) return 'off'; if (task.chain) return task.chain.paused ? 'paused' : task.chain.state === 'wait' ? 'waiting' : 'running'; if (task.lastCode === null || task.lastCode === undefined) return 'waiting'; return task.lastCode === 0 ? 'ok' : 'failed'; }
const taskRow = (task) => [task.id, task.sche || task.type, task.lastWhen || '—', taskWord(task)];
const tasksOf = () => (live.data && Array.isArray(live.data.tasks) ? live.data.tasks : []);
const runnOf = () => live.jobs.filter((job) => !job.done);
function liveHome(tasks) { const bads = tasks.filter((task) => taskWord(task) === 'failed'); const armd = (live.data && live.data.armed) || 0; Object.assign(SCRN.home.actz.main, { live: true, cardz: [['circle-alert', bads.length, 'red job', 'sche/list', 'err'], ['play', runnOf().length, 'running', 'term', ''], ['calendar-clock', armd, 'armed', 'sche/list', ''], ['layout-grid', tasks.length, 'jobs', 'sche/list', '']], needz: bads.length ? bads.map((task) => ['err', task.id + ' failed ' + (task.lastWhen || ''), 'sche/list']) : [['info', 'No job has failed', 'sche/list']], rece: confList(CFAL.hist).slice(0, CFAL.rece).map((item) => [item.ts ? new Date(item.ts).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : '', item.cmd]) }); }
function liveApply() {
const tasks = tasksOf(); STAT.red = tasks.filter((task) => taskWord(task) === 'failed').length; SCRN.sche.info = tasks.length + ' jobs'; SCRN.sche.actz.list.rows = tasks.map(taskRow); SIDE.sche = ['Schedule', tasks.map((task) => task.id), 'sche/list']; liveHome(tasks);
for (const func of live.subs.values()) func(); state.pagez.delete('home/main'); if (nowRoute() === 'home/main') drawPage('home/main'); drawFoot(scrnOf(nowRoute().split('/')[0])); drawSide(); drawBubl(); paintIcons(); }
async function liveLoad() { const [tasks, jobs] = await Promise.all([call('/tasks'), call('/jobs')]); live.down = !tasks.ok; if (tasks.ok && tasks.data) live.data = tasks.data; if (jobs.ok && jobs.data) live.jobs = jobs.data.jobs || []; liveApply(); }
async function liveStart() {
if (!location.protocol.startsWith('http')) return; const resp = await call('/ping'); if (!resp.ok || !resp.data || !resp.data.ok) return;
live.on = true; SCRN.sche.actz = { list: { labl: 'Jobs', type: 'jobs', live: true, rows: [], cmdz: 'GET /tasks' }, edit: { labl: 'Add / edit', type: 'jobf', live: true, cmdz: 'POST /tasks' } }; SCRN.term.info = 'real commands'; SCRN.term.actz = { main: { labl: 'shell', type: 'runz', live: true, cmdz: 'POST /run' } }; if (typeof partLive === 'function') partLive();
await confRead(); storSide(); state.pagez.clear(); await liveLoad(); draw(); setInterval(() => { if (!document.hidden) liveLoad(); }, CFAL.pollz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
