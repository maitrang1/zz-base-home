// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for the live layer of the all-apps UI
// Flo: load live scripts in a fake page > check saves and parsing
// I/O: fake server replies > posted bodies, merged job lists
// Run: node "E:\zz-base-home\ac-auto-task\js-apps-api-test.js"
// ===================================================================
const assert = require('assert'); const fs = require('fs'); const path = require('path'); const vm = require('vm'); const tests = []; const test = (name, func) => tests.push([name, func]);
function mkPage(reply) {
const posts = []; const claims = [];
const ctx = { console, JSON, Date, Math, Map, AbortSignal, DRAW: {}, SIDE: {}, SCRN: {}, STAT: {}, location: { origin: 'http://hub', protocol: 'http:' }, window: { addEventListener() {} }, BroadcastChannel: class { postMessage(mesg) { claims.push(mesg); } close() {} } };
ctx.fetch = async (url, init) => { const route = url.replace('http://hub', ''); const body = init && init.body ? JSON.parse(init.body) : undefined; if (body !== undefined) posts.push([route, body]); const data = reply(route, body); return { ok: data !== null, text: async () => JSON.stringify(data) }; };
vm.createContext(ctx); for (const file of ['js-apps-api.js', 'js-apps-jobs.js', 'js-apps-runz.js']) vm.runInContext(fs.readFileSync(path.join(__dirname, file), 'utf8'), ctx, { filename: file });
return { posts, claims, run: (code) => vm.runInContext(code, ctx) }; }
const plain = (valu) => JSON.parse(JSON.stringify(valu));
const task = { id: 'a', type: 'cron', on: true, kind: 'shell', run: 'echo a', sche: '0 1 * * *', cmt: 'note', dela: 0, noLog: false, catc: 1, plat: 'windows', ids: null, plus: null, tmo: null, lastCode: 0 };
const data = (extra = {}) => ({ ready: true, fileOk: true, rejects: [], tasks: [task, { id: 'b', type: 'hand', on: false, kind: 'shell', run: 'echo b' }], ...extra });
test('taskStri keeps every saved field and drops live state', () => { const page = mkPage(() => ({})); assert.deepStrictEqual(plain(page.run('taskStri(' + JSON.stringify(task) + ')')), { id: 'a', type: 'cron', on: true, kind: 'shell', run: 'echo a', _cmt: 'note', sche: '0 1 * * *', plat: 'windows', dela: 0, noLog: false, catc: 1 }); });
test('taskWord names each state', () => { const page = mkPage(() => ({})); const word = (item) => page.run('taskWord(' + JSON.stringify(item) + ')'); assert.deepStrictEqual([word({ on: false }), word({ on: true }), word({ on: true, lastCode: 0 }), word({ on: true, lastCode: 2 }), word({ on: true, chain: { paused: true } }), word({ on: true, chain: { paused: false, state: 'run' } }), word({ on: true, chain: { paused: false, state: 'wait' } })], ['off', 'waiting', 'ok', 'failed', 'paused', 'running', 'waiting']); });
test('jobAct sends the wanted on value, not a blind flip', async () => { const page = mkPage(() => ({ ok: true })); page.run('liveLoad = async () => {}'); await page.run('jobAct("/task/toggle", "a", () => {}, { on: false })'); assert.deepStrictEqual(page.posts, [['/task/toggle', { id: 'a', on: false }]]); });
test('jobsMerge replaces one job and keeps the rest', () => { const page = mkPage(() => ({})); const orig = plain(page.run('taskStri(' + JSON.stringify(task) + ')')); const out = plain(page.run('jobsMerge(' + [data(), orig, { ...orig, run: 'echo z' }].map((item) => JSON.stringify(item)).join(',') + ')')); assert.deepStrictEqual(out.list.map((item) => item.run), ['echo z', 'echo b']); });
test('jobsMerge refuses saves that would lose jobs', () => { const page = mkPage(() => ({})); const why = (...args) => page.run('jobsMerge(' + args.map((item) => JSON.stringify(item)).join(',') + ')').why; const next = { id: 'c', type: 'hand', run: 'x' };
assert.ok(why(null, null, next)); assert.ok(why(data({ fileOk: false }), null, next)); assert.ok(why(data({ ready: false }), null, next)); assert.ok(why(data({ rejects: [{ id: 'q' }] }), null, next)); assert.ok(why(data(), null, { ...next, id: 'a' })); assert.ok(why(data(), { id: 'a', run: 'old' }, { id: 'a', run: 'new' })); assert.strictEqual(why(data(), null, next), undefined); });
test('confSave re-reads, claims the tab, then writes one key', async () => { const page = mkPage((route) => (route === '/config' ? { cmrn_favs: '[{"cmd":"old"}]', other: 'x' } : { ok: true })); assert.strictEqual(await page.run('confSave(CFAL.favs, (list) => [...list, { cmd: "new" }])'), true); assert.deepStrictEqual(page.claims, ['claim']); assert.deepStrictEqual(page.posts, [['/config/patch', { cmrn_favs: '[{"cmd":"old"},{"cmd":"new"}]' }]]); });
test('confSave writes nothing when settings cannot be read', async () => { const page = mkPage(() => null); assert.strictEqual(await page.run('confSave(CFAL.favs, () => [])'), false); assert.deepStrictEqual([page.posts, page.claims], [[], []]); });
test('ndjsonFeed holds a split line and skips bad ones', () => { const page = mkPage(() => ({})); const first = plain(page.run('ndjsonFeed("", "{\\"t\\":\\"out\\"}\\nnot json\\n{\\"t\\":")')); assert.deepStrictEqual(first, { rest: '{"t":', mesgs: [{ t: 'out' }] }); assert.deepStrictEqual(plain(page.run('ndjsonFeed(' + JSON.stringify(first.rest) + ', "\\"hb\\"}\\n")')), { rest: '', mesgs: [{ t: 'hb' }] }); });
(async () => { let fail = 0; for (const [name, func] of tests) { try { await func(); console.log('ok   ' + name); } catch (erro) { fail++; console.log('FAIL ' + name + ': ' + erro.message); } } console.log((tests.length - fail) + '/' + tests.length + ' passed'); process.exit(fail ? 1 : 0); })();
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
