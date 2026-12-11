// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Safe pm-prod-mast commands for the Products screen
// Flo: settings file beside the hub folder > check input > build command > run
// I/O: screen values > pm-prod-mast answers (file mode: sample answers)
// ===================================================================
const PROD = { appz: 'pm-prod-mast', conf: 'apps_prod_conf', last: 'apps_prod_part', nich: '', part: null, pick: '', want: '', stat: ['draf', 'redy', 'live', 'sold', 'gone', 'hide'] };
const PRRL = { code: [/^[a-z]{4}(_[0-9A-Za-z]{4}){2}$/, 'not a product code'], fold: [/^a[0-9]{3}\/b[0-9]{3}\/c[0-9]{3}$/, 'not a partner folder'], nich: [/^[a-z]{4}$/, 'not a niche'] };
function prodQ(kind, val) { if (!PRRL[kind][0].test(val)) throw new Error(PRRL[kind][1]); return '"' + val + '"'; }
// The hub reports its own folder; the app settings sit next to it. No drive letter is written here.
function prodConf() { if (!live.on) return '/sample.json'; let path = ''; try { path = localStorage.getItem(PROD.conf) || ''; } catch { path = ''; } if (path) return path; const root = String((live.data && live.data.root) || ''); if (!root) throw new Error('the hub did not say where it is yet: press refresh'); return root.replace(/[\\/]+[^\\/]*[\\/]*$/, '') + '/as-apps/op-oper/pm-prod-mast/aa-conf-main.json'; }
const prodWho = () => (PROD.part ? ['--part', partQ('iden', PROD.part.pubi), '--fold', prodQ('fold', PROD.part.fold)] : []);
const prodCmd = (head, who = prodWho()) => [PROD.appz, ...head, ...who, '--json', '--conf', partQ('conf', prodConf())].join(' ');
const prodNich = () => ['--nich', prodQ('nich', PROD.nich)];
const prodStat = (nich = true, who = prodWho()) => prodCmd(['stat', ...(nich ? prodNich() : [])], who);
const prodList = () => prodCmd(['list', ...prodNich(), '--max', '1000']);
const prodShow = (code) => prodCmd(['show', prodQ('code', code), ...prodNich()]);
const prodChek = () => prodCmd(['chek', ...prodNich()]);
const prodMark = (code, stat, real) => prodCmd(['mark', prodQ('code', code), partOne(PROD.stat, stat), ...prodNich(), ...partFlag(real)]);
const prodPeople = () => partCmd(['list', '--limit', '1000', '--skip', '0']);
const prodRun = (cmdz) => partRun(cmdz, { appz: PROD.appz, fake: prodFake });
// "cars/4a/<hash>.jxl" > the JPEG copy px-imag-batc made, else the product's own file.
function prodPics(file) { if (!PROD.part || !live.on) return []; const bits = String(file).split('/'); if (bits.length !== 3) return []; const base = '/media?p=' + PROD.part.fold + '/' + PROD.part.pubi + '/APPs-zzOWN.com/'; const made = base + 'de-desi/px-imag-batc/data/' + bits[0] + '/fbmp/' + bits[1] + '/' + bits[2].replace(/\.[a-z]+$/i, '.jpg'); return /\.(jpe?g|png|webp)$/i.test(bits[2]) ? [base + 'op-oper/pm-prod-mast/data/' + file, made] : [made]; }
const prodCash = (numb) => (numb ? Math.round(numb / 1e6) + ' M' : '-');
const prodDiff = (asks, mark) => (asks && mark ? (asks >= mark ? '+' : '') + Math.round((asks - mark) / mark * 100) + '%' : '-');
const prodName = (item) => [item.bran, item.modl, item.trim, item.year || ''].filter(Boolean).join(' ') || '-';
// Opened as a file: made-up cars, nothing runs and nothing is saved.
const PRFK = [['sedan', 'draf', 630], ['suv', 'live', 845], ['pickup', 'sold', 512]].map(([modl, stat, cash], indx) => ({ prod_publ: 'cars_AAAA_000' + (indx + 1), stat, bran: 'sample', modl, trim: '', year: 2019 + indx, kmzz: 30000, pric: cash * 1e6, pric_publ: cash * 1e6, pric_mark: (cash - 10) * 1e6, pric_medi: 0, engn: '', phot: '', medi: [], sigh: [], pric_list: [], stat_list: [], spev: [], text: 'sample listing', from_name: 'sample seller', prod_priv: 'sample' }));
function prodFake(cmdz) { const verb = cmdz.split(' ')[1]; const code = (cmdz.match(/cars_[A-Z0-9_]+/) || [''])[0]; const item = PRFK.find((one) => one.prod_publ === code) || PRFK[0]; let doc = { prod_publ: item.prod_publ, stat_from: item.stat, stat_toto: 'fake', chng: true };
if (cmdz.startsWith('pn-part-dire')) doc = { partners: FAKE }; else if (verb === 'stat') doc = { nich_list: ['cars'], out_path: FAKE[0].pubi, built: true, brief: Object.fromEntries([['prod', PRFK.length], ...PROD.stat.map((stat) => [stat, PRFK.filter((one) => one.stat === stat).length])]) };
else if (verb === 'list') doc = { item: PRFK.map((one) => ({ ...one, medi: 0 })) }; else if (verb === 'show') doc = item; else if (verb === 'chek') doc = { built: true, prod: PRFK.length, sigh: 3, medi: 0, miss: 0, find: [] };
return { ok: true, code: 0, doc, why: '' }; }
function prodOpen(pubi) { PROD.want = pubi; state.pagez.delete('products/main'); goto('products'); }
function prodLive() { SCRN.products.actz.main.live = true; SCRN.products.info = 'products'; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
