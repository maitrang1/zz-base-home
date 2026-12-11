// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Side cards that fill the work area columns
// Flo: draw main cards > add quick, status, recent
// I/O: screen definition > card cells for the grid
// ===================================================================
const sideCards = (name, act, scrn, goto, emit) => {
const quick = card('Quick actions', ...Object.entries(scrn.actz).filter(([key]) => key !== act).map(([key, actn]) => row(actn.labl, '›', () => goto(name + '/' + key))), row('new terminal', '›', () => goto('term')), row('copy command', '›', () => emit('okay', 'Command copied (fake)', null)));
const stat = card('Status', row('health', 'ok', () => goto('sche/list')), row(scrn.info, 'now', () => {}), row('writes', 'preview first', () => {}));
const rece = card('Recent', ...RECE.map(([time, text]) => row(text, time, () => goto('term'))));
return [quick, stat, rece]; };
const pageCells = (name, act, scrn, goto, emit) => {
const actn = scrn.actz[act]; const main = DRAW[actn.type](actn, emit, goto); const cells = main.map(({ node, span }) => make('div', { class: 'apps-cell' + (span ? ' apps-' + span : '') }, node));
if (actn.live || actn.solo || ['home', 'term', 'conf'].includes(actn.type)) return cells;
const [quick, stat, rece] = sideCards(name, act, scrn, goto, emit); const used = main.reduce((sum, item) => sum + (item.span === 'two' ? 2 : 1), 0) % 3;
const extr = used === 2 ? [[quick, stat, rece]] : used === 1 ? [[quick, stat], [rece]] : [[quick], [stat], [rece]];
return [...cells, ...extr.map((kids) => make('div', { class: 'apps-cell' + (kids.length === 3 ? ' apps-trio' : '') }, ...kids))]; };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
