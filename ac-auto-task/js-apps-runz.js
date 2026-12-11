// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Live terminal: run, stdin, stop, attach
// Flo: post command > read the line stream > paint lines
// I/O: /run /stdin /kill /job/keep /job/attach > terminal screen
// ===================================================================
const RUNZ = { iden: '', outp: null, inpt: null };
function ndjsonFeed(hold, chunk) { const lines = (hold + chunk).split('\n'); const rest = lines.pop(); const mesgs = []; for (const line of lines) { try { mesgs.push(JSON.parse(line)); } catch { continue; } } return { rest, mesgs }; }
const runzOutp = () => { if (!RUNZ.outp) RUNZ.outp = make('div', { class: 'apps-card apps-mono apps-out apps-logz', 'aria-live': 'polite' }); return RUNZ.outp; };
const runzInpt = () => { if (!RUNZ.inpt) RUNZ.inpt = make('input', { class: 'apps-inpt apps-mono', placeholder: 'enter command…', spellcheck: 'false', autocomplete: 'off', 'aria-label': 'Command' }); return RUNZ.inpt; };
const runzFill = (text) => { goto('term'); runzInpt().value = text; setTimeout(() => runzInpt().focus()); };
const runzMode = (iden) => { RUNZ.iden = iden; runzInpt().placeholder = iden ? 'input for the running command, then Enter' : 'enter command…'; };
const runzTail = () => { if (!state.lock) requestAnimationFrame(() => { runzOutp().scrollTop = runzOutp().scrollHeight; }); };
async function runzRead(resp, cmdz) {
const box = runzOutp(); const wrapz = make('div'); box.append(make('p', { class: 'apps-cmdl', text: '› ' + cmdz }), wrapz); const strm = lineStrmMake(wrapz, fmtStamp(new Date()));
const read = resp.body.getReader(); const deco = new TextDecoder(); let hold = ''; let exit = null; let kept = '';
for (;;) { const { value, done } = await read.read(); if (done) break; const got = ndjsonFeed(hold, deco.decode(value, { stream: true })); hold = got.rest; for (const mesg of got.mesgs) { if (mesg.t === 'out' || mesg.t === 'err') { strm.push(mesg.d); if (kept.length < CF_OUTP.trncSize) kept += mesg.d; } else if (mesg.t === 'exit') exit = mesg; } runzTail(); }
strm.end(); box.append(make('p', { class: exit && exit.code === 0 ? 'apps-line-okay' : 'apps-line-err', text: exit ? 'exit ' + exit.code + ' · ' + fmtElapsed(exit.elapsed) : 'stream closed' })); runzTail(); return { exit, kept }; }
async function runzGo(cmdz, atta, emit) {
if (RUNZ.iden) { emit('err', 'a command is already running', null); return; } const iden = atta || Date.now() + '-' + Math.random().toString(36).slice(2); runzMode(iden); let done = null;
try { const resp = atta ? await fetch(location.origin + '/job/attach?id=' + encodeURIComponent(iden)) : await fetch(location.origin + '/run', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ cmd: cmdz, shell: 'default', tabId: 'apps', tab: 'apps', jobId: iden }) }); if (!resp.ok || !resp.body) throw new Error('server error ' + resp.status); setTimeout(liveLoad, CFAL.soon); done = await runzRead(resp, cmdz); }
catch (erro) { runzOutp().append(make('p', { class: 'apps-line-err', text: String(erro.message || erro) })); }
runzMode(''); const code = done && done.exit ? done.exit.code : null; emit(code === 0 ? 'okay' : 'err', cmdz + ' · ' + (code === null ? 'no exit code' : 'exit ' + code), cmdz);
if (!atta && done && done.exit) await histAdd(cmdz, done.exit, done.kept); await liveLoad(); }
async function runzSend(text) { const resp = await call('/stdin', { jobId: RUNZ.iden, data: text, nl: true }); runzOutp().append(make('p', { class: resp.ok ? 'apps-cmdl' : 'apps-line-err', text: resp.ok ? '< ' + text : whyOf(resp) })); runzTail(); }
const runzStop = (emit) => { if (!RUNZ.iden) { emit('err', 'Nothing is running', null); return; } call('/kill', { id: RUNZ.iden }); };
function drawRunz(actn, emit) {
const inpt = runzInpt(); const send = () => { if (RUNZ.iden) { runzSend(inpt.value); inpt.value = ''; return; } const text = inpt.value.trim(); if (!text) return; inpt.value = ''; runzGo(text, '', emit); };
inpt.onkeydown = (evnt) => { if (evnt.key === 'Enter') send(); };
const runn = make('div', { class: 'apps-card' }); const favs = make('div', { class: 'apps-card' }); const hist = make('div', { class: 'apps-card' });
const fill = () => { const jobs = runnOf(); runn.replaceChildren(make('h2', { text: 'running ' + jobs.length }), ...jobs.map((job) => row(job.cmd || job.id, job.id === RUNZ.iden ? 'shown' : 'attach', () => { if (job.id !== RUNZ.iden) runzGo(job.cmd || job.id, job.id, emit); })));
for (const [box, titl, key] of [[favs, 'favorite', CFAL.favs], [hist, 'history', CFAL.hist]]) box.replaceChildren(make('h2', { text: titl }), ...confList(key).slice(0, CFAL.side).map((item) => row(item.cmd || item, '›', () => runzFill(item.cmd || item)))); };
live.subs.set('runz', fill); fill();
const bar = make('div', { class: 'apps-cmdr' }, inpt, butn('run', send, 'apps-prim', 'play'), butn('stop', () => runzStop(emit), '', 'square'), butn('clear', () => runzOutp().replaceChildren(), '', 'eraser'));
return [{ node: make('div', { class: 'apps-cell' }, bar, runzOutp()), span: 'two' }, { node: make('div', { class: 'apps-cell' }, runn, favs, hist), span: '' }]; }
DRAW.runz = drawRunz;
window.addEventListener('beforeunload', () => { if (RUNZ.iden) navigator.sendBeacon(location.origin + '/job/keep', new Blob([JSON.stringify({ id: RUNZ.iden })], { type: 'application/json' })); });
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
