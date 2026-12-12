// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for the Partners commands, parsing and sample answers
// Flo: load scripts in a fake page > check commands and answers
// I/O: typed values and server lines > command text, answer object
// Run: node "E:\zz-base-home\ac-auto-task\js-apps-part-test.js"
// ===================================================================
const assert = require('assert'); const fs = require('fs'); const path = require('path'); const vm = require('vm'); const tests = []; const test = (name, func) => tests.push([name, func]);
function mkPage(conf = '', reply = '', on = true) {
const posts = [];
const ctx = { console, JSON, Date, Math, Map, DRAW: {}, SCRN: {}, RegExp, live: { on, subs: new Map() }, location: { origin: 'http://hub' }, window: { addEventListener() {} }, localStorage: { getItem: () => conf } };
ctx.fetch = async (url, init) => { posts.push([url, JSON.parse(init.body)]); return { ok: reply !== null, status: 500, text: async () => reply }; };
vm.createContext(ctx); for (const file of ['js-apps-part.js']) vm.runInContext(fs.readFileSync(path.join(__dirname, file), 'utf8'), ctx, { filename: file });
return { posts, run: (code) => vm.runInContext(code, ctx) }; }
const plain = (valu) => JSON.parse(JSON.stringify(valu));
const ID = 'pa_' + '0'.repeat(33); const arg = (valu) => JSON.stringify(valu);
const BADS = ['a"b', 'a$b', 'a`b', 'a%PATH%', 'a!b', 'a^b', 'a\nb', 'a\rb', 'a\\b', '"; del x; "', '$(whoami)'];
test('no rule for typed values lets a shell character through', () => { const page = mkPage(); for (const kind of ['mail', 'name', 'phon', 'iden', 'text']) for (const bad of BADS) assert.strictEqual(page.run('partFits(' + arg(kind) + ',' + arg(bad) + ')'), false, kind + ' ' + arg(bad)); });
test('paths keep backslashes but nothing else dangerous', () => { const page = mkPage(); const fits = (val) => page.run('partFits("file",' + arg(val) + ')');
assert.ok(fits('E:\\data\\new list (2).csv')); assert.ok(fits('/home/a/p.jsonl')); for (const bad of ['rel.csv', '/a/b.txt', '/a/"x.csv', '/a/$HOME.csv', '/a/%X%.csv', '/a/`id`.csv', '/a\n/b.csv']) assert.strictEqual(fits(bad), false, arg(bad)); });
test('read commands', () => { const page = mkPage();
assert.strictEqual(page.run('partList("", 0)'), 'pn-part-dire list --limit 50 --skip 0 --json'); assert.strictEqual(page.run('partList("deleted", 50)'), 'pn-part-dire list --limit 50 --skip 50 --stat deleted --json'); assert.strictEqual(page.run('partView("' + ID + '")'), 'pn-part-dire view --json -- ' + ID);
assert.throws(() => page.run('partList("x", 0)')); assert.throws(() => page.run('partView("a & b")')); });
test('search goes to the app, quoted; a flag or shell text is refused', () => { const page = mkPage(); assert.strictEqual(page.run('partList("", 0, "ann@x")'), 'pn-part-dire list --limit 50 --skip 0 --find "ann@x" --json'); for (const bad of ['--live', 'a"b', '$(id)', '%PATH%']) assert.throws(() => page.run('partList("", 0, ' + arg(bad) + ')'), /search/, bad); });
test('add is a dry run until live is asked, phone is cleaned', () => { const page = mkPage(); const vals = arg({ mail: 'a@x.com', name: 'Nguyễn Văn A', phon: '+84 (90) 000-0000' });
assert.strictEqual(page.run('partFits("name", "A & B / C")'), true);
const base = 'pn-part-dire anew --mail "a@x.com" --full_name "Nguyễn Văn A" --phon "+84900000000"'; assert.strictEqual(page.run('partAnew(' + vals + ', false)'), base + ' --json'); assert.strictEqual(page.run('partAnew(' + vals + ', true)'), base + ' --live --json'); });
test('edit sends only changes, by id, with the version', () => { const page = mkPage();
assert.strictEqual(page.run('partEdit("' + ID + '", 3, { name: "", stat: "suspended" }, false)'), 'pn-part-dire edit ' + ID + ' --ver 3 --full_name "" --stat suspended --json');
assert.throws(() => page.run('partEdit("' + ID + '", 3, {}, false)'), /nothing changed/); assert.throws(() => page.run('partEdit("' + ID + '", 3, { stat: "pending" }, false)')); });
test('a note starting with a dash goes after --', () => { const page = mkPage(); assert.strictEqual(page.run('partNote("back", "' + ID + '", "--live now", false)'), 'pn-part-dire back add --json -- ' + ID + ' "--live now"'); assert.strictEqual(page.run('partLogs("diar", "a@x.com", 0)'), 'pn-part-dire diar list --limit 50 --skip 0 --json -- "a@x.com"'); });
test('meta: typed values, escaped quotes, empty removes, shell text refused', () => { const page = mkPage(); const typed = (typz, raw) => plain(page.run('partTyped(' + arg(typz) + ',' + arg(raw) + ')'));
assert.strictEqual(typed('text', ''), null); assert.deepStrictEqual(typed('list', 'a, b ,c'), ['a', 'b', 'c']); assert.strictEqual(typed('inte', '12'), 12); assert.strictEqual(typed('real', '1.5'), 1.5); assert.strictEqual(typed('bool', 'false'), false); assert.strictEqual(typed('date', '2026-12-20'), '2026-12-20'); assert.deepStrictEqual(typed('obje', 'city=Hue; zip=5'), { city: 'Hue', zip: '5' });
for (const [typz, bad] of [['text', 'a"b'], ['text', 'a & b'], ['text', 'a|b'], ['text', '$(id)'], ['text', 'a\\b'], ['list', 'x%y'], ['inte', '1.5'], ['real', 'x'], ['bool', 'maybe'], ['date', '12/20/2026'], ['obje', 'a b=c']]) assert.throws(() => page.run('partTyped(' + arg(typz) + ',' + arg(bad) + ')'), bad);
assert.strictEqual(page.run('partAnew({ mail: "a@x.com", host: "eu1", meta: { buyi_stag: "lead", task_next: ["a", "b"] } }, true, true)'), 'pn-part-dire upse --mail "a@x.com" --host "eu1" --meta "{\\"buyi_stag\\":\\"lead\\",\\"task_next\\":[\\"a\\",\\"b\\"]}" --live --json'); assert.throws(() => page.run('partMeta({ "Bad Key": 1 })'), /bad field key/); assert.throws(() => page.run('partHost("a b")'), /host/); });
test('edit sends host and meta; an empty host clears it', () => { const page = mkPage(); assert.strictEqual(page.run('partEdit("' + ID + '", 2, { host: "", meta: { date_next: null } }, true)'), 'pn-part-dire edit ' + ID + ' --ver 2 --host "" --meta "{\\"date_next\\":null}" --live --json'); });
test('import and export options', () => { const page = mkPage(); assert.strictEqual(page.run('partImpo("/tmp/a.csv", false, { format: "jsonl", batch: 500, again: true })'), 'pn-part-dire impo --format jsonl --batch 500 --again --json -- "/tmp/a.csv"');
assert.strictEqual(page.run('partExpo("/tmp/export-a.csv", true, { format: "csv", stat: "active", full: true, again: true })'), 'pn-part-dire expo --format csv --stat active --full --again --live --json -- "/tmp/export-a.csv"'); assert.strictEqual(page.run('partExpo("/tmp/export-a.jsonl", false)'), 'pn-part-dire expo --json -- "/tmp/export-a.jsonl"'); assert.throws(() => page.run('partExpo("/tmp/e.csv", false, { stat: "pending ; x" })')); assert.throws(() => page.run('partExpo("/tmp/e.txt", false)')); assert.throws(() => page.run('partImpo("/tmp/a.csv", false, { format: "xml" })')); });
test('import and the test config', () => { assert.strictEqual(mkPage().run('partImpo("/tmp/a.csv", true)'), 'pn-part-dire impo --live --json -- "/tmp/a.csv"');
assert.strictEqual(mkPage('C:\\t\\conf.json').run('partStat()'), 'pn-part-dire stat --json --conf "C:\\t\\conf.json"'); assert.throws(() => mkPage('x" & calc & ".json').run('partStat()'), /bad config path/); });
test('partRead joins split lines and reads the exit code', () => { const page = mkPage(); const lines = [{ t: 'out', d: '{"ok":true,"cou' }, { t: 'out', d: 'nt":0}\n' }, { t: 'err', d: 'note\n' }, { t: 'exit', code: 0 }].map((mesg) => JSON.stringify(mesg)).join('\n');
assert.deepStrictEqual(plain(page.run('partRead(' + arg(lines) + ')')), { code: 0, doc: { ok: true, count: 0 }, errz: 'note' }); });
test('partRun posts the command to /run in the default shell', async () => { const page = mkPage('', JSON.stringify({ t: 'exit', code: 0 })); await page.run('partRun("x y")'); const [url, body] = page.posts[0]; assert.deepStrictEqual([url, body.cmd, body.shell, body.tabId], ['http://hub/run', 'x y', 'default', 'apps-part']); });
test('partRun reports the app message, and a missing app', async () => { const fail = [{ t: 'out', d: '{"ok":false,"msg":"already exists"}\n' }, { t: 'exit', code: 4 }].map((mesg) => JSON.stringify(mesg)).join('\n'); const got = await mkPage('', fail).run('partRun("x")'); assert.deepStrictEqual([got.ok, got.why], [false, 'already exists']);
const none = [{ t: 'err', d: 'not recognized\n' }, { t: 'exit', code: 1 }].map((mesg) => JSON.stringify(mesg)).join('\n'); assert.strictEqual((await mkPage('', none).run('partRun("x")')).why, 'not recognized'); const rows = [{ t: 'out', d: '{"ok":false,"errors":1}\n' }, { t: 'exit', code: 3 }].map((mesg) => JSON.stringify(mesg)).join('\n'); assert.strictEqual((await mkPage('', rows).run('partRun("x")')).ok, true);
assert.strictEqual((await mkPage('', null).run('partRun("x")')).why, 'server error 500'); });
test('opened as a file: sample answers, nothing posted', async () => { const page = mkPage('', '', false); const list = await page.run('partRun(partList("", 0, "two"))'); assert.deepStrictEqual(plain(list.doc.partners.map((part) => part.mail)), ['two@example.com']); assert.strictEqual((await page.run('partRun(partStat())')).doc.partners, 3); assert.strictEqual((await page.run('partRun(partLogs("diar", "' + ID + '", 0))')).doc.total, 1); assert.strictEqual(page.posts.length, 0); });
(async () => { let fail = 0; for (const [name, func] of tests) { try { await func(); console.log('ok   ' + name); } catch (erro) { fail++; console.log('FAIL ' + name + ': ' + erro.message); } } console.log((tests.length - fail) + '/' + tests.length + ' passed'); process.exit(fail ? 1 : 0); })();
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
