// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for live mode and the mounted hub page
// Flo: load scripts in a fake page > check words, Home data, switching
// I/O: fake jobs and routes > screen definitions, class and tab changes
// Run: node "E:\zz-base-home\ac-auto-task\js-apps-api-test.js"
// ===================================================================
const assert = require('assert'); const fs = require('fs'); const path = require('path'); const vm = require('vm'); const tests = []; const test = (name, func) => tests.push([name, func]);
function mkPage() {
const nodes = {}; const nodeOf = (iden) => nodes[iden] || (nodes[iden] = { hidden: true, tabs: new Set(), clicks: 0, click() { this.clicks++; }, classList: { set: new Set(), toggle(clas, on) { if (on) this.set.add(clas); else this.set.delete(clas); }, contains(clas) { return this.set.has(clas); } } });
const ctx = { console, JSON, Date, Math, Map, STAT: {}, SCRN: { home: { actz: { main: {} } }, sche: { actz: { list: {} } } }, state: { side: 'apps', pagez: new Map() }, byId: nodeOf,
scrnOf: (name) => ({ actz: { list: { type: name === 'sche' ? 'auto' : 'list' }, main: { type: name === 'term' ? 'auto' : 'home' } } }) };
vm.createContext(ctx); for (const file of ['js-apps-load.js', 'js-apps-api.js']) vm.runInContext(fs.readFileSync(path.join(__dirname, file), 'utf8'), ctx, { filename: file });
return { nodeOf, run: (code) => vm.runInContext(code, ctx) }; }
const plain = (valu) => JSON.parse(JSON.stringify(valu));
test('taskWord names each state', () => { const page = mkPage(); const word = (item) => page.run('taskWord(' + JSON.stringify(item) + ')'); assert.deepStrictEqual([word({ on: false }), word({ on: true }), word({ on: true, lastCode: 0 }), word({ on: true, lastCode: 1 }), word({ on: true, chain: { state: 'wait' } }), word({ on: true, chain: { paused: true } })], ['off', 'waiting', 'ok', 'failed', 'waiting', 'paused']); });
test('Home counts failed and running jobs', () => { const page = mkPage(); page.run('live.jobs = [{ done: false }, { done: true }]; live.data = { armed: 2 }; liveHome([{ id: "a", on: true, lastCode: 1 }, { id: "b", on: true, lastCode: 0 }])');
assert.deepStrictEqual(plain(page.run('SCRN.home.actz.main.cardz.map((card) => card[1])')), [1, 1, 2, 2]); assert.strictEqual(page.run('SCRN.home.actz.main.needz[0][1].startsWith("a failed")'), true); });
test('autoShow does nothing before the hub page is mounted', () => { const page = mkPage(); page.run('autoShow("sche/list")'); assert.strictEqual(page.nodeOf('apps').classList.contains('apps-isauto'), false); });
test('autoShow swaps screens and picks the schedule tab', () => { const page = mkPage(); page.run('autoReady = true; autoSync = () => {}; autoShow("sche/list", true)');
assert.deepStrictEqual([page.nodeOf('apps').classList.contains('apps-isauto'), page.nodeOf('appsAuto').hidden, page.run('state.side'), page.nodeOf('scheSectTab').clicks], [true, false, 'sche', 1]);
assert.strictEqual(page.run('autoShow("partners/list", true)'), false); assert.deepStrictEqual([page.nodeOf('apps').classList.contains('apps-isauto'), page.nodeOf('appsAuto').hidden], [false, true]); });
test('autoPress leaves other screens to the shell', () => { const page = mkPage(); page.run('autoReady = true'); assert.strictEqual(page.run('autoPress("wrap")'), false); assert.strictEqual(page.nodeOf('wrapBtn').clicks, 0); });
test('screens wait for boot: ready settles after live mode is known, also when the hub is not there', async () => { const page = mkPage(); let done = false; page.run('live.ready').then(() => { done = true; }); await Promise.resolve(); assert.strictEqual(done, false);
page.run('location = { protocol: "file:" }'); await page.run('liveStart()'); await page.run('live.ready'); assert.strictEqual(page.run('live.on'), false); });
(async () => { let fail = 0; for (const [name, func] of tests) { try { await func(); console.log('ok   ' + name); } catch (erro) { fail++; console.log('FAIL ' + name + ': ' + erro.message); } } console.log((tests.length - fail) + '/' + tests.length + ' passed'); process.exit(fail ? 1 : 0); })();
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
