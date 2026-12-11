// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Safe pn-part-dire commands for the Partners screen
// Flo: check each input > build command > POST /run > read JSON answer
// I/O: screen values > pn-part-dire runs (file mode: sample answers) > answer object
// ===================================================================
const PART = { appz: 'pn-part-dire', conf: 'apps_part_conf', tab: 'apps-part', rows: 50, pick: '', mode: '', draft: '', stat: ['pending', 'active', 'suspended', 'deleted'] };
// Every typed value goes inside double quotes. No rule may let through " $ ` % ! ^ or a new line, and only paths may hold a backslash.
const PRUL = {
mail: [/^[A-Za-z0-9._+-]{1,64}@[A-Za-z0-9-]{1,63}(\.[A-Za-z0-9-]{1,63})+$/, 'email: letters, digits and . _ + - only'],
name: [/^[\p{L}\p{M}\p{N} .,'()&/_+-]{0,200}$/u, "name: letters, digits, spaces and . , ' ( ) & / _ + - only"],
phon: [/^(\+[0-9]{8,15})?$/, 'phone: + then 8 to 15 digits, or empty'],
find: [/^(?!-)[\p{L}\p{M}\p{N} .,'()&/_+@-]{1,100}$/u, "search: letters, digits, spaces and . , ' ( ) & / _ + @ - only, not starting with -"],
iden: [/^pa_[0-9a-hjkmnp-tv-z]{33}$/, 'not a partner id'],
text: [/^[\p{L}\p{M}\p{N} .,:;?'()+=@#/_&*-]{1,4000}$/u, "note: one line; letters, digits, spaces and . , : ; ? ' ( ) + = @ # / _ & * - only"],
file: [/^(?:[A-Za-z]:[\\/]|[\\/])[\p{L}\p{M}\p{N} .,'()_+=@#&\\/-]*\.(csv|jsonl)$/u, 'file: the full path of a .csv or .jsonl file, no special characters'],
conf: [/^(?:[A-Za-z]:[\\/]|[\\/])[\p{L}\p{M}\p{N} .,'()_+=@#&~\\/-]*\.json$/u, 'bad config path in ' + PART.conf] };
const partFits = (kind, val) => PRUL[kind][0].test(val);
function partQ(kind, val) { if (!partFits(kind, val)) throw new Error(PRUL[kind][1]); return '"' + val + '"'; }
const partPhon = (val) => val.replace(/[\s().-]/g, '');
const partSel = (val) => (partFits('iden', val) ? val : partQ('mail', val));
const partNumb = (val) => { if (!Number.isInteger(val) || val < 0) throw new Error('not a whole number'); return String(val); };
const partOne = (list, val) => { if (!list.includes(val)) throw new Error('unknown choice'); return val; };
const partStore = () => { try { return localStorage.getItem(PART.conf) || ''; } catch { return ''; } };
// tail words follow "--", so a value that starts with "-" is never read as a flag.
function partCmd(head, tail = []) { const conf = partStore(); const flgs = ['--json', ...(conf ? ['--conf', partQ('conf', conf)] : [])]; return [PART.appz, ...head, ...flgs, ...(tail.length ? ['--', ...tail] : [])].join(' '); }
const partFlag = (live) => (live ? ['--live'] : []);
const partStat = () => partCmd(['stat']);
const partList = (stat, skip, find = '') => partCmd(['list', '--limit', String(PART.rows), '--skip', partNumb(skip), ...(stat ? ['--stat', partOne(PART.stat, stat)] : []), ...(find ? ['--find', partQ('find', find)] : [])]);
const partView = (sel) => partCmd(['view'], [partSel(sel)]);
function partAnew(vals, live) { const head = ['anew', '--mail', partQ('mail', vals.mail)]; if (vals.name) head.push('--full_name', partQ('name', vals.name)); if (vals.phon) head.push('--phon', partQ('phon', partPhon(vals.phon))); return partCmd([...head, ...partFlag(live)]); }
// changes holds only what differs from the stored partner; an empty name or phone clears it.
function partEdit(sel, verz, changes, live) { const head = ['edit', partSel(sel), '--ver', partNumb(verz)];
if ('name' in changes) head.push('--full_name', partQ('name', changes.name)); if ('phon' in changes) head.push('--phon', partQ('phon', partPhon(changes.phon))); if ('stat' in changes) head.push('--stat', partOne(PART.stat.slice(1), changes.stat)); if ('mail' in changes) head.push('--new-mail', partQ('mail', changes.mail));
if (head.length === 4) throw new Error('nothing changed'); return partCmd([...head, ...partFlag(live)]); }
const partLogs = (kind, sel, skip) => partCmd([partOne(['diar', 'back'], kind), 'list', '--limit', String(PART.rows), '--skip', partNumb(skip)], [partSel(sel)]);
const partNote = (kind, sel, text, live) => partCmd([partOne(['diar', 'back'], kind), 'add', ...partFlag(live)], [partSel(sel), partQ('text', text)]);
const partImpo = (path, live) => partCmd(['impo', ...partFlag(live)], [partQ('file', path)]);
function ndjsonFeed(hold, chunk) { const lines = (hold + chunk).split('\n'); const rest = lines.pop(); const mesgs = []; for (const line of lines) { try { mesgs.push(JSON.parse(line)); } catch { continue; } } return { rest, mesgs }; }
function partRead(text) { const mesgs = ndjsonFeed('', text + '\n').mesgs; const join = (kind) => mesgs.filter((mesg) => mesg.t === kind).map((mesg) => mesg.d).join(''); const exit = mesgs.find((mesg) => mesg.t === 'exit'); let doc = null;
for (const line of join('out').split('\n')) { if (!line.startsWith('{')) continue; try { doc = JSON.parse(line); } catch { continue; } }
return { code: exit ? exit.code : null, doc, errz: join('err').trim() }; }
async function partRun(cmdz, { appz = PART.appz, fake = partFake } = {}) { if (!live.on) return fake(cmdz); try { const resp = await fetch(location.origin + '/run', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ cmd: cmdz, shell: 'default', tabId: PART.tab, tab: 'partners', jobId: PART.tab + '-' + Date.now() + '-' + Math.random().toString(36).slice(2) }) }); if (!resp.ok) throw new Error('server error ' + resp.status);
const got = partRead(await resp.text()); const okay = (got.code === 0 || got.code === 3) && Boolean(got.doc); // 3 = done, some rows refused
const why = okay ? '' : (got.doc && got.doc.msg) || got.errz.split('\n').slice(-2).join(' ') || (got.code === null ? 'no exit code' : 'exit ' + got.code + ': no answer from ' + appz);
return { ok: okay, code: got.code, doc: got.doc, why }; } catch (erro) { return { ok: false, code: null, doc: null, why: String(erro.message || erro) }; } }
// Opened as a file: made-up partners, nothing runs and nothing is saved.
const FAKE = ['one', 'two', 'three'].map((word, indx) => ({ pubi: 'pa_' + String(indx).repeat(33), mail: word + '@example.com', full_name: 'Sample ' + word, phon: '+8490000000' + (indx + 1), stat: PART.stat[(indx + 1) % 3], ver: 1, fold: 'a000/b000/c000', meta: {}, created_ms: Date.now(), updated_ms: Date.now() }));
function partFake(cmdz) { const word = (flag) => ((cmdz.match(new RegExp(flag + ' "?([^" ]+)')) || [])[1] || ''); const verb = cmdz.split(' ')[1]; const part = FAKE.find((item) => cmdz.includes(item.pubi)) || FAKE[0]; let doc = { result: 'fake', partner: part, seqz: null, rows: 0, created: 0, updated: 0, same: 0, errors: 0 };
if (verb === 'stat') doc = { partners: FAKE.length, data_path: 'sample', ...Object.fromEntries(PART.stat.map((stat) => [stat, FAKE.filter((item) => item.stat === stat).length])) };
else if (verb === 'view') doc = part; else if (verb === 'list') { const find = word('--find').toLowerCase(); const stat = word('--stat'); doc = { partners: FAKE.filter((item) => (!stat || item.stat === stat) && (item.full_name + ' ' + item.mail + ' ' + item.phon).toLowerCase().includes(find)) }; }
else if (cmdz.includes(' list ')) doc = { partner: part, entries: [{ seqz: 1, time_ms: Date.now(), text: 'sample line' }], count: 1, total: 1 };
return { ok: true, code: 0, doc, why: '' }; }
async function partInfo() { let cmdz = ''; try { cmdz = partStat(); } catch { return null; } const got = await partRun(cmdz); SCRN.partners.info = got.ok ? got.doc.partners + ' partners' : 'partners: no answer'; if (nowRoute().startsWith('partners/')) drawFoot(SCRN.partners); return got; }
function partLive() { SCRN.partners.actz.main.live = true; SCRN.partners.info = 'partners';
window.addEventListener('hashchange', () => { if (nowRoute().startsWith('partners/')) partInfo(); });
if (nowRoute().startsWith('partners/')) partInfo(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
