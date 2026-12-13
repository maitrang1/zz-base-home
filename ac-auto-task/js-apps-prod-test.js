// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for the Products commands, photo links and sample answers
// Flo: load scripts in a fake page > check commands, links and answers
// I/O: typed values > command text, photo links, answer objects
// Run: node "E:\zz-base-home\ac-auto-task\js-apps-prod-test.js"
// ===================================================================
const assert = require('assert'); const fs = require('fs'); const path = require('path'); const vm = require('vm'); const tests = []; const test = (name, func) => tests.push([name, func]);
const ID = 'pa_' + '1'.repeat(33);
function mkPage(root = 'E:\\base\\ac-auto-task', on = true, conf = '') {
const ctx = { console, JSON, Date, Math, Map, RegExp, DRAW: {}, SCRN: {}, window: { addEventListener() {} }, localStorage: { getItem: (key) => (key === 'apps_prod_conf' ? conf : '') }, live: { on, data: { root }, subs: new Map() } };
vm.createContext(ctx); for (const file of ['js-apps-part.js', 'js-apps-prod.js']) vm.runInContext(fs.readFileSync(path.join(__dirname, file), 'utf8'), ctx, { filename: file });
const run = (code) => vm.runInContext(code, ctx); run("PROD.nich = 'cars'; PROD.part = { pubi: '" + ID + "', fold: 'a000/b000/c000' };"); return { run }; }
const arg = (valu) => JSON.stringify(valu); const plain = (valu) => JSON.parse(JSON.stringify(valu));
test('settings file sits beside the hub folder, on any system', () => { assert.strictEqual(mkPage().run('prodConf()'), 'E:\\base/as-apps/op-oper/pm-prod-mast/aa-conf-main.json'); assert.strictEqual(mkPage('/home/a/base/ac-auto-task').run('prodConf()'), '/home/a/base/as-apps/op-oper/pm-prod-mast/aa-conf-main.json'); assert.strictEqual(mkPage('x', true, '/t/c.json').run('prodConf()'), '/t/c.json'); assert.throws(() => mkPage('').run('prodConf()'), /refresh/); });
test('commands name the partner; mark is a dry run until live is asked', () => { const page = mkPage('/b/ac-auto-task'); const tail = ' --part "' + ID + '" --fold "a000/b000/c000" --json --conf "/b/as-apps/op-oper/pm-prod-mast/aa-conf-main.json"';
assert.strictEqual(page.run('prodList()'), 'pm-prod-mast list --nich "cars" --max 1000' + tail); assert.strictEqual(page.run('prodMark("cars_AAAA_0001", "sold", false)'), 'pm-prod-mast mark "cars_AAAA_0001" sold --nich "cars"' + tail); assert.ok(page.run('prodMark("cars_AAAA_0001", "sold", true)').includes('--nich "cars" --live --part')); });
test('shell text never reaches a command', () => { const page = mkPage(); for (const bad of ['x"; del y; "', '$(id)', '%PATH%', 'cars_AAAA_0001 --live', '../..']) { assert.throws(() => page.run('prodShow(' + arg(bad) + ')'), /product code/, bad); assert.throws(() => page.run('prodMark("cars_AAAA_0001", ' + arg(bad) + ', false)'), /unknown choice/, bad); } page.run('PROD.part.fold = "a000/../.."'); assert.throws(() => page.run('prodList()'), /partner folder/); page.run('PROD.nich = "ca rs"'); assert.throws(() => page.run('prodChek()')); });
test('photos show only browser-readable files, inside the partner folder', () => { const page = mkPage(); const base = '/media?p=a000/b000/c000/' + ID + '/APPs-zzOWN.com/';
assert.deepStrictEqual(plain(page.run('prodPics("cars/4a/ab.jxl")')), [base + 'op-oper/mb-medi-bund/data/cars/4a/ab.jpg']); assert.deepStrictEqual(plain(page.run('prodPics("cars/4a/ab.bin")')), []); assert.deepStrictEqual(plain(page.run('prodPics("cars/4a/ab.jpg")')), [base + 'op-oper/mb-medi-bund/data/cars/4a/ab.jpg']); assert.deepStrictEqual(plain(page.run('prodPics("")')), []); assert.deepStrictEqual(plain(mkPage('x', false).run('prodPics("cars/4a/ab.jxl")')), []); });
test('money, gap to market and car name', () => { const page = mkPage(); assert.deepStrictEqual(plain(page.run('[prodCash(970000000), prodCash(0), prodDiff(970, 960), prodDiff(900, 1000), prodDiff(5, 0), prodName({ bran: "honda", modl: "crv", trim: "L", year: 2024 }), prodName({ year: 0 })]')), ['970 M', '-', '+1%', '-10%', '-', 'honda crv L 2024', '-']); });
test('opened as a file: sample cars, no settings needed', async () => { const page = mkPage(undefined, false); page.run('live.data = undefined'); const got = await page.run('prodRun(prodList())'); assert.strictEqual(got.doc.item.length, 3); assert.strictEqual((await page.run('prodRun(prodStat())')).doc.brief.prod, 3); });
(async () => { let fail = 0; for (const [name, func] of tests) { try { await func(); console.log('ok   ' + name); } catch (erro) { fail++; console.log('FAIL ' + name + ': ' + erro.message); } } console.log((tests.length - fail) + '/' + tests.length + ' passed'); process.exit(fail ? 1 : 0); })();
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
