// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for the sidebar app list
// Flo: load scripts in a fake page > compare with disk > check saves
// I/O: repo folders, fake storage > recent and favorite lists
// Run: node "E:\zz-base-home\ac-auto-task\js-apps-list-test.js"
// ===================================================================
const assert = require('assert'); const fs = require('fs'); const path = require('path'); const vm = require('vm'); const tests = []; const test = (name, func) => tests.push([name, func]);
const NOT_APPS = ['ag-agen-code', 'sk-skil-tool']; const LEFT = ['zig-out', '.zig-cache', 'zig-pkg', 'do-docs-deve', 'do-documents', 'zz-dele-auto'];
// a folder holding only docs or build output is not an app
const isApp = (dir) => fs.readdirSync(dir).some((name) => !LEFT.includes(name));
function mkPage() {
const saved = {};
const ctx = { console, JSON, state: { flip: new Set() }, localStorage: { getItem: (key) => saved[key] ?? null }, writeSet: (key, val) => { saved[key] = val; }, drawSide: () => {} };
vm.createContext(ctx); const data = fs.readFileSync(path.join(__dirname, 'js-apps-data.js'), 'utf8').split('\n').find((line) => line.startsWith('const KIND'));
vm.runInContext(data, ctx); vm.runInContext(fs.readFileSync(path.join(__dirname, 'js-apps-list.js'), 'utf8'), ctx);
return { saved, run: (code) => vm.runInContext(code, ctx) }; }
const dirsOf = (dir) => fs.readdirSync(dir, { withFileTypes: true }).filter((item) => item.isDirectory() && !item.name.startsWith('.') && !NOT_APPS.includes(item.name)).map((item) => item.name).sort();
test('the built-in list matches the repo folders', () => { const page = mkPage(); const root = path.join(__dirname, '..', 'as-apps');
const disk = [['base', ['ac-auto-task']], ...dirsOf(root).map((group) => [group, dirsOf(path.join(root, group)).filter((app) => isApp(path.join(root, group, app)))]).filter(([, apps]) => apps.length)];
assert.deepStrictEqual(JSON.parse(page.run('JSON.stringify(KIND.map((kind) => [kind.name, [...kind.appz].sort()]))')), disk); });
test('recent keeps the newest first, once each, eight at most', () => { const page = mkPage(); const apps = JSON.parse(page.run('JSON.stringify(KIND.flatMap((kind) => kind.appz).slice(0, 9))'));
for (const app of [...apps, apps[3]]) page.run('noteApp(' + JSON.stringify(app + '/main') + ')');
const rece = JSON.parse(page.saved.apps_rece); assert.deepStrictEqual([rece.length, rece[0], rece.filter((app) => app === apps[3]).length, rece.includes(apps[0])], [8, apps[3], 1, false]); });
test('screens that are not apps are not recorded, own screens map back', () => { const page = mkPage(); page.run('noteApp("home/main"); noteApp("sche/list")'); assert.strictEqual(page.saved.apps_rece, undefined);
page.run('noteApp("partners/main")'); assert.deepStrictEqual(JSON.parse(page.saved.apps_rece), ['pn-part-dire']); });
test('a star pins and unpins, bad storage reads as empty', () => { const page = mkPage(); page.run('togFavo("wo-work-mode"); togFavo("hb-apps-stat")'); assert.deepStrictEqual(JSON.parse(page.saved.apps_favo), ['hb-apps-stat', 'wo-work-mode']);
page.run('togFavo("wo-work-mode")'); assert.deepStrictEqual(JSON.parse(page.saved.apps_favo), ['hb-apps-stat']); page.saved.apps_favo = '{bad'; assert.strictEqual(page.run('readList(CFLS.favo).length'), 0); });
(async () => { let fail = 0; for (const [name, func] of tests) { try { await func(); console.log('ok   ' + name); } catch (erro) { fail++; console.log('FAIL ' + name + ': ' + erro.message); } } console.log((tests.length - fail) + '/' + tests.length + ' passed'); process.exit(fail ? 1 : 0); })();
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
