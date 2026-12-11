// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Products screen: partner picker, list, one product panel
// Flo: pick partner > status chips > search > row opens the panel
// I/O: js-apps-prod.js answers > page nodes (text only, never HTML)
// ===================================================================
const prvwLine = (text) => make('p', { class: 'apps-line', text });
function prvwImge(file, clas) { const urls = prodPics(file); if (!urls.length) return icon('image-off'); const node = make('img', { class: clas, loading: 'lazy', alt: 'photo', src: urls.shift() }); node.addEventListener('error', () => { if (urls.length) node.src = urls.shift(); else { node.replaceWith(icon('image-off')); paintIcons(); } }); return node; }
const prvwGall = (files) => make('div', { class: 'apps-gall' }, ...files.map((file) => make('a', { href: prodPics(file)[0], target: '_blank', rel: 'noopener' }, prvwImge(file, ''))));
function prvwList(tool) {
let rows = []; let brief = null; let stat = ''; let turn = 0;
const who = make('select', { class: 'apps-inpt', 'aria-label': 'Partner' }); const find = pavwInpt({ type: 'search', placeholder: 'search code, car…', 'aria-label': 'Search products' });
const chips = make('div', { class: 'apps-chips' }); const warn = pavwWarn(); const body = make('tbody'); const none = emptyBox('No product here');
const chip = ([key, labl]) => { const node = butn(labl + (brief ? ' ' + brief[key || 'prod'] : ''), () => { stat = key; fill(); draw(); }); node.setAttribute('aria-pressed', String(key === stat)); return node; };
const draw = () => { chips.replaceChildren(...[['', 'All'], ...PROD.stat.map((word) => [word, word])].map(chip)); };
const mark = () => { for (const line of body.children) { const here = line.dataset.code === PROD.pick; line.classList.toggle('apps-sel', here); line.setAttribute('aria-current', String(here)); } };
const fill = () => { const text = find.value.trim().toLowerCase(); const seen = rows.filter((item) => (!stat || item.stat === stat) && (item.prod_publ + ' ' + prodName(item)).toLowerCase().includes(text)); none.hidden = seen.length > 0;
body.replaceChildren(...seen.map((item) => make('tr', { 'data-code': item.prod_publ, on: { click: () => tool.pick(item.prod_publ) } }, make('td', { 'data-labl': 'Photo' }, prvwImge(item.phot, 'apps-thumb')), make('td', { 'data-labl': 'Car' }, make('button', { type: 'button', class: 'apps-name-btn', text: prodName(item) })), ...[['Code', item.prod_publ], ['Km', item.kmzz ? String(item.kmzz) : '-'], ['Price', prodCash(item.pric)], ['Market', prodDiff(item.pric, item.pric_mark)]].map(([labl, val]) => make('td', { 'data-labl': labl }, make('span', { text: val }))), make('td', { 'data-labl': 'Status' }, badge(item.stat))))); mark(); paintIcons(); };
async function load() { const mine = ++turn; warn.textContent = ''; let cmdz = []; try { cmdz = [prodStat(), prodList()]; } catch (erro) { warn.textContent = erro.message; return; } const [sums, got] = await Promise.all(cmdz.map(prodRun)); if (mine !== turn) return;
brief = sums.ok && sums.doc.built ? sums.doc.brief : null; warn.textContent = got.why; rows = got.ok ? got.doc.item : []; if (got.ok && brief && rows.length < brief.prod) warn.textContent = 'Showing ' + rows.length + ' of ' + brief.prod + ' products'; none.querySelector('p').textContent = sums.ok && !sums.doc.built ? 'No products yet for this partner' : 'No product here'; draw(); fill(); if (!got.ok) none.hidden = true; if (brief) SCRN.products.info = brief.prod + ' products'; }
find.addEventListener('input', fill);
const table = make('table', { class: 'apps-tabl' }, make('thead', {}, make('tr', {}, ...['Photo', 'Car', 'Code', 'Km', 'Price', 'Market', 'Status'].map((text) => make('th', { text })))), body);
const node = make('div', { class: 'apps-card apps-list' }, make('div', { class: 'apps-cmdr' }, who, butn('refresh', () => tool.start(), '', 'rotate-cw'), butn('check data', () => tool.chek(), '', 'clipboard-check')), chips, make('div', { class: 'apps-cmdr' }, find), warn, table, none);
return { node, who, warn, load, mark }; }
function prvwPart(side, tool, doc) {
const head = papnHead({ pick: () => tool.pick('') }, badge(doc.stat), make('strong', { text: prodName(doc) }), prvwLine(doc.prod_publ + (doc.from_name ? ' · seller ' + doc.from_name : '')));
const cash = card('Price', prvwLine('asking ' + prodCash(doc.pric) + (doc.pric_typo ? ' (typo?)' : '') + ' · public ' + prodCash(doc.pric_publ)), prvwLine('typical ' + prodCash(doc.pric_medi) + ' · market ' + prodCash(doc.pric_mark) + ' · asking vs market ' + prodDiff(doc.pric, doc.pric_mark)));
const cars = card('Car', prvwLine('km ' + (doc.kmzz || '-') + ' · trim ' + (doc.trim || '-') + ' · engine ' + (doc.engn || '-')), ...doc.spev.map((one) => prvwLine(one.name + ': ' + one.valu)), doc.text ? make('p', { class: 'apps-pre', text: doc.text }) : null);
const stat = pavwPick([['', 'keep ' + doc.stat], ...PROD.stat.filter((word) => word !== doc.stat).map((word) => [word, word])]);
const form = pavwForm({ nodes: [pavwFiel('Status', stat)], build: (real) => { if (!stat.value) throw new Error('nothing changed'); return prodMark(doc.prod_publ, stat.value, real); }, say: (got) => got.prod_publ + ' ' + got.stat_from + ' > ' + got.stat_toto, emit: tool.emit, run: prodRun, after: () => {}, done: () => tool.again() });
const when = pavwWhen;
side.replaceChildren(head, ...(doc.medi.length ? [card('Photos', prvwGall(doc.medi))] : []), cash, cars, make('div', { class: 'apps-card' }, form), papnFold('Posts', ...doc.sigh.map((one) => prvwLine(when(one.time_frst) + ' · ' + prodCash(one.pric) + (one.sold ? ' · sold' : '') + (one.here ? '' : ' · left') + (one.from_name ? ' · ' + one.from_name : '')))), papnFold('Price history', ...doc.pric_list.map((one) => prvwLine(when(one.time_made) + ' · ' + one.kind + ' ' + prodCash(one.pric)))), papnFold('Record info', prvwLine('private code ' + doc.prod_priv), ...doc.stat_list.map((one) => prvwLine(when(one.time_made) + ' · ' + (one.stat_from || '-') + ' > ' + one.stat_toto + ' (' + one.whyz + ')')))); paintIcons(); }
function prvwMain(actn, emit) {
const side = make('div', { class: 'apps-cell apps-pane' }); const root = make('div', { class: 'apps-split' }); let turn = 0;
const idle = () => { side.replaceChildren(make('div', { class: 'apps-card' }, emptyBox('Pick a product'))); paintIcons(); };
const wait = (text) => { const warn = pavwWarn(); side.replaceChildren(papnHead({ pick: () => tool.pick('') }, make('strong', { text })), warn); paintIcons(); return warn; };
const open = async (code) => { const mine = ++turn; PROD.pick = code; root.classList.toggle('apps-open', Boolean(code)); list.mark(); if (!code) { idle(); return; } const warn = wait('Loading…'); let cmdz = ''; try { cmdz = prodShow(code); } catch (erro) { warn.textContent = erro.message; return; } const got = await prodRun(cmdz); if (mine !== turn) return; warn.textContent = got.why; if (got.ok) prvwPart(side, tool, got.doc); };
const chek = async () => { const mine = ++turn; PROD.pick = ''; root.classList.add('apps-open'); list.mark(); const warn = wait('Checking…'); let cmdz = ''; try { cmdz = prodChek(); } catch (erro) { warn.textContent = erro.message; return; } const got = await prodRun(cmdz); if (mine !== turn) return; warn.textContent = got.why; if (!got.ok) return; const doc = got.doc;
side.replaceChildren(papnHead({ pick: () => tool.pick('') }, make('strong', { text: 'Data check' })), card('', prvwLine(doc.built ? doc.prod + ' products · ' + doc.sigh + ' posts · ' + doc.medi + ' photos' : 'not built yet'), prvwLine(doc.miss ? doc.miss + ' gaps' : 'no gap found'), ...(doc.find || []).map((one) => prvwLine(one.kind + ' ' + one.iden)))); paintIcons(); };
// Partner list and niche first; the chosen partner is the one asked for, the last used, else the one in the settings.
const start = async () => { const warn = list.warn; warn.textContent = ''; let cmdz = []; try { cmdz = [prodPeople(), prodStat(false, [])]; } catch (erro) { warn.textContent = erro.message; return; } const [people, base] = [await partRun(cmdz[0]), await prodRun(cmdz[1])];
if (!people.ok || !base.ok) { warn.textContent = people.why || base.why; return; } PROD.nich = base.doc.nich_list[0] || ''; const folk = people.doc.partners; let last = ''; try { last = localStorage.getItem(PROD.last) || ''; } catch { last = ''; }
const mine = folk.find((one) => one.pubi === PROD.want) || folk.find((one) => PROD.part && one.pubi === PROD.part.pubi) || folk.find((one) => one.pubi === last) || null; let used = mine;
if (!used) { const own = await prodRun(prodStat(true, [])); used = folk.find((one) => own.ok && String(own.doc.out_path).includes(one.pubi)) || folk[0] || null; }
PROD.want = ''; list.who.replaceChildren(...folk.map((one) => make('option', { value: one.pubi, text: (one.full_name || '-') + ' · ' + one.mail }))); PROD.part = used; if (!used) { warn.textContent = 'No partner yet: add one on the Partners screen'; return; } list.who.value = used.pubi; list.who.onchange = () => { PROD.part = folk.find((one) => one.pubi === list.who.value) || used; writeSet(PROD.last, PROD.part.pubi); open(''); list.load(); }; open(''); await list.load(); };
const tool = { emit, pick: (code) => { if (code && code === PROD.pick) return; open(code); }, again: async () => { const code = PROD.pick; await list.load(); open(code); }, start, chek };
const list = prvwList(tool); root.append(list.node, side); idle(); start();
return [{ node: root, span: 'all' }]; }
DRAW.prodn = prvwMain;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
