// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Safe pn-part-dire commands for the Partners screen
// Flo: check each input > build command > POST /run > read JSON answer
// I/O: screen values > pn-part-dire runs (file mode: sample answers) > answer object
// ===================================================================
const PART = { appz: 'pn-part-dire', conf: 'apps_part_conf', tab: 'apps-part', rows: 50, view: 'work', pick: '', mode: '', draft: '', stat: ['pending', 'active', 'suspended', 'deleted'] };
// Every typed value goes inside double quotes. No rule may let through " $ ` % ! ^ or a new line, and only paths may hold a backslash.
const PRUL = {
mail: [/^[A-Za-z0-9._+-]{1,64}@[A-Za-z0-9-]{1,63}(\.[A-Za-z0-9-]{1,63})+$/, 'email: letters, digits and . _ + - only'],
name: [/^[\p{L}\p{M}\p{N} .,'()&/_+-]{0,200}$/u, "name: letters, digits, spaces and . , ' ( ) & / _ + - only"],
phon: [/^(\+[0-9]{8,15})?$/, 'phone: + then 8 to 15 digits, or empty'],
find: [/^(?!-)[\p{L}\p{M}\p{N} .,'()&/_+@-]{1,100}$/u, "search: letters, digits, spaces and . , ' ( ) & / _ + @ - only, not starting with -"],
iden: [/^pa_[0-9a-hjkmnp-tv-z]{33}$/, 'not a partner id'],
text: [/^[\p{L}\p{M}\p{N} .,:;?'()+=@#/_&*-]{1,4000}$/u, "note: one line; letters, digits, spaces and . , : ; ? ' ( ) + = @ # / _ & * - only"],
file: [/^(?:[A-Za-z]:[\\/]|[\\/])[\p{L}\p{M}\p{N} .,'()_+=@#&\\/-]*\.(csv|jsonl)$/u, 'file: the full path of a .csv or .jsonl file, no special characters'],
host: [/^[A-Za-z0-9._-]{0,63}$/, 'host: letters, digits and . _ - only'],
mtxt: [/^[\p{L}\p{M}\p{N} .,:;?'+=@#/_*-]{0,2000}$/u, "text: letters, digits, spaces and . , : ; ? ' + = @ # / _ * - only"],
mitm: [/^[\p{L}\p{M}\p{N} .:?'+@#/_*-]{1,500}$/u, "list item: letters, digits, spaces and . : ? ' + @ # / _ * - only (items split by comma)"],
mkey: [/^[a-z0-9_]{1,40}$/, 'object key: a-z, 0-9 and _ only'],
mnam: [/^[a-z]{4}(_[a-z]{4})*$/, 'bad field key'],
mint: [/^-?[0-9]{1,15}$/, 'whole number only'],
mnum: [/^-?[0-9]{1,15}(\.[0-9]{1,10})?$/, 'number only'],
mdat: [/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/, 'date: YYYY-MM-DD'],
form: [/^(csv|jsonl)$/, 'format: csv or jsonl'],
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
// One typed meta value: '' removes the key (null). The JSON goes in double quotes, so its quotes are escaped; rules above keep out every shell character.
function partTyped(typz, raw) { const text = String(raw).trim(); if (text === '') return null;
if (typz === 'text') { if (!partFits('mtxt', text)) throw new Error(PRUL.mtxt[1]); return text; } if (typz === 'inte') { if (!partFits('mint', text)) throw new Error(PRUL.mint[1]); return Number(text); } if (typz === 'real') { if (!partFits('mnum', text)) throw new Error(PRUL.mnum[1]); return Number(text); }
if (typz === 'bool') { if (text !== 'true' && text !== 'false') throw new Error('yes or no only'); return text === 'true'; } if (typz === 'date') { if (!partFits('mdat', text)) throw new Error(PRUL.mdat[1]); return text; }
if (typz === 'last') { if (!partFits('mtxt', text)) throw new Error(PRUL.mtxt[1]); return [text]; } // a list that keeps one item
if (typz === 'list') return text.split(',').map((item) => item.trim()).filter(Boolean).map((item) => { if (!partFits('mitm', item)) throw new Error(PRUL.mitm[1]); return item; });
if (typz === 'obje') { const out = {}; for (const pair of text.split(';')) { const [key, ...rest] = pair.split('='); const val = rest.join('=').trim(); if (!key.trim() && !val) continue; if (!partFits('mkey', key.trim())) throw new Error(PRUL.mkey[1]); if (!partFits('mitm', val)) throw new Error(PRUL.mitm[1]); out[key.trim()] = val; } return out; } throw new Error('unknown type'); }
function partMeta(meta) { const keys = Object.keys(meta); if (!keys.length) return []; for (const key of keys) if (!partFits('mnam', key)) throw new Error(PRUL.mnam[1]); return ['--meta', '"' + JSON.stringify(meta).replace(/"/g, '\\"') + '"']; }
const partHost = (val) => { if (!partFits('host', val)) throw new Error(PRUL.host[1]); return ['--host', '"' + val + '"']; };
const partStat = () => partCmd(['stat']);
const partList = (stat, skip, find = '') => partCmd(['list', '--limit', String(PART.rows), '--skip', partNumb(skip), ...(stat ? ['--stat', partOne(PART.stat, stat)] : []), ...(find ? ['--find', partQ('find', find)] : [])]);
const partView = (sel) => partCmd(['view'], [partSel(sel)]);
function partAnew(vals, live, upse = false) { const head = [upse ? 'upse' : 'anew', '--mail', partQ('mail', vals.mail)]; if (vals.name) head.push('--full_name', partQ('name', vals.name)); if (vals.phon) head.push('--phon', partQ('phon', partPhon(vals.phon))); if (vals.host) head.push(...partHost(vals.host)); if (vals.meta) head.push(...partMeta(vals.meta)); return partCmd([...head, ...partFlag(live)]); }
const partUpse = (vals, live) => partAnew(vals, live, true);
// changes holds only what differs from the stored partner; an empty name or phone clears it.
function partEdit(sel, verz, changes, live) { const head = ['edit', partSel(sel), '--ver', partNumb(verz)];
if ('name' in changes) head.push('--full_name', partQ('name', changes.name)); if ('phon' in changes) head.push('--phon', partQ('phon', partPhon(changes.phon))); if ('stat' in changes) head.push('--stat', partOne(PART.stat.slice(1), changes.stat)); if ('mail' in changes) head.push('--new-mail', partQ('mail', changes.mail)); if ('host' in changes) head.push(...partHost(changes.host)); if (changes.meta) head.push(...partMeta(changes.meta));
if (head.length === 4) throw new Error('nothing changed'); return partCmd([...head, ...partFlag(live)]); }
const partLogs = (kind, sel, skip) => partCmd([partOne(['diar', 'back'], kind), 'list', '--limit', String(PART.rows), '--skip', partNumb(skip)], [partSel(sel)]);
const partNote = (kind, sel, text, live) => partCmd([partOne(['diar', 'back'], kind), 'add', ...partFlag(live)], [partSel(sel), partQ('text', text)]);
const partFmt = (val) => (val ? ['--format', partOne(['csv', 'jsonl'], val)] : []);
const partImpo = (path, live, opts = {}) => partCmd(['impo', ...partFmt(opts.format), ...(opts.batch ? ['--batch', partNumb(opts.batch)] : []), ...(opts.again ? ['--again'] : []), ...partFlag(live)], [partQ('file', path)]);
const partExpo = (path, live, opts = {}) => partCmd(['expo', ...partFmt(opts.format), ...(opts.stat ? ['--stat', partOne(PART.stat, opts.stat)] : []), ...(opts.full ? ['--full'] : []), ...(opts.again ? ['--again'] : []), ...partFlag(live)], [partQ('file', path)]);
function ndjsonFeed(hold, chunk) { const lines = (hold + chunk).split('\n'); const rest = lines.pop(); const mesgs = []; for (const line of lines) { try { mesgs.push(JSON.parse(line)); } catch { continue; } } return { rest, mesgs }; }
function partRead(text) { const mesgs = ndjsonFeed('', text + '\n').mesgs; const join = (kind) => mesgs.filter((mesg) => mesg.t === kind).map((mesg) => mesg.d).join(''); const exit = mesgs.find((mesg) => mesg.t === 'exit'); let doc = null;
for (const line of join('out').split('\n')) { if (!line.startsWith('{')) continue; try { doc = JSON.parse(line); } catch { continue; } }
return { code: exit ? exit.code : null, doc, errz: join('err').trim() }; }
async function partRun(cmdz, { appz = PART.appz, fake = partFake } = {}) { if (live.ready) await live.ready; if (!live.on) return fake(cmdz); try { const resp = await fetch(location.origin + '/run', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ cmd: cmdz, shell: 'default', tabId: PART.tab, tab: 'partners', jobId: PART.tab + '-' + Date.now() + '-' + Math.random().toString(36).slice(2) }) }); if (!resp.ok) throw new Error('server error ' + resp.status);
const got = partRead(await resp.text()); const okay = (got.code === 0 || got.code === 3) && Boolean(got.doc); // 3 = done, some rows refused
const why = okay ? '' : (got.doc && got.doc.msg) || got.errz.split('\n').slice(-2).join(' ') || (got.code === null ? 'no exit code' : 'exit ' + got.code + ': no answer from ' + appz);
return { ok: okay, code: got.code, doc: got.doc, why }; } catch (erro) { return { ok: false, code: null, doc: null, why: String(erro.message || erro) }; } }
// Opened as a file: made-up partners, nothing runs and nothing is saved.
const FAKE = ['one', 'two', 'three'].map((word, indx) => ({ pubi: 'pa_' + String(indx).repeat(33), mail: word + '@example.com', full_name: 'Sample ' + word, phon: '+8490000000' + (indx + 1), stat: PART.stat[(indx + 1) % 3], ver: 1, host: 'eu' + (indx + 1), fold: 'a000/b000/c000', meta: indx ? { buyi_stag: 'offer', date_next: '2026-12-2' + indx, task_next: ['send offer'] } : {}, created_ms: Date.now(), updated_ms: Date.now() }));
function partFake(cmdz) { const word = (flag) => ((cmdz.match(new RegExp(flag + ' "?([^" ]+)')) || [])[1] || ''); const verb = cmdz.split(' ')[1]; const part = FAKE.find((item) => cmdz.includes(item.pubi)) || FAKE[0]; let doc = { result: 'fake', partner: part, seqz: null, rows: 0, created: 0, updated: 0, same: 0, errors: 0 };
if (verb === 'stat') doc = { partners: FAKE.length, data_path: 'sample data (file mode)', ...Object.fromEntries(PART.stat.map((stat) => [stat, FAKE.filter((item) => item.stat === stat).length])) };
else if (verb === 'view') doc = part; else if (verb === 'list') { const find = word('--find').toLowerCase(); const stat = word('--stat'); doc = { partners: FAKE.filter((item) => (!stat || item.stat === stat) && (item.full_name + ' ' + item.mail + ' ' + item.phon).toLowerCase().includes(find)) }; }
else if (verb === 'expo') doc = { file: 'sample', format: 'csv', rows: FAKE.length, written: false, full: cmdz.includes('--full'), stat: word('--stat') };
else if (cmdz.includes(' list ')) doc = { partner: part, entries: [{ seqz: 1, time_ms: Date.now(), text: 'sample line' }], count: 1, total: 1 };
return { ok: true, code: 0, doc, why: '' }; }
// Deleted ones are only marked, so they are not counted: same number as the All tile.
const partTotal = (doc) => { const cnt = doc.partners - doc.deleted; return cnt + (cnt === 1 ? ' partner' : ' partners'); };
async function partInfo() { let cmdz = ''; try { cmdz = partStat(); } catch { return null; } const got = await partRun(cmdz); SCRN.partners.info = got.ok ? partTotal(got.doc) : 'partners: no answer'; if (nowRoute().startsWith('partners/')) drawFoot(SCRN.partners); return got; }
function partLive() { SCRN.partners.actz.main.live = true; SCRN.partners.info = 'partners';
window.addEventListener('hashchange', () => { if (nowRoute().startsWith('partners/')) partInfo(); });
if (nowRoute().startsWith('partners/')) partInfo(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
