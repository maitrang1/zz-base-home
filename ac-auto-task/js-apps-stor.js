// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Live history and favorites, shared with the hub
// Flo: read settings > list in sidebar > write back one key
// I/O: /config /config/patch /save > SIDE, history, favorites
// ===================================================================
function storSide() { for (const [name, titl, key] of [['favo', 'Favorite', CFAL.favs], ['hist', 'History', CFAL.hist]]) SIDE[name] = [titl, confList(key).slice(0, CFAL.side).map((item) => item.cmd || item), 'term/main', runzFill]; }
const histPush = (list, cmdz, code) => { const old = list.find((item) => item.cmd === cmdz) || {}; return [{ ...old, cmd: cmdz, code, ts: Date.now(), label: old.label || lablAutoBuil(cmdz) }, ...list.filter((item) => item.cmd !== cmdz)].slice(0, CFAL.histz); };
const favsPush = (list, cmdz) => (list.some((item) => (item.cmd || item) === cmdz) ? list : [...list, { cmd: cmdz, group: null }]);
const storDraw = () => { storSide(); drawSide(); const fill = live.subs.get('runz'); if (fill) fill(); paintIcons(); };
async function histAdd(cmdz, exit, kept) { await call('/save', { cmd: cmdz, data: { stdout: kept, code: exit.code, elapsed: exit.elapsed, cwd: exit.cwd } }); await confSave(CFAL.hist, (list) => histPush(list, cmdz, exit.code)); storDraw(); }
async function favAdd(cmdz) { const text = cmdz.trim(); if (!text) { emit(nowRoute(), 'err', 'Type a command first, then save it', null); return; } const okay = await confSave(CFAL.favs, (list) => favsPush(list, text)); emit(nowRoute(), okay ? 'okay' : 'err', okay ? 'Saved to favorite: ' + text : 'Could not save the favorite', null); storDraw(); }
function liveSideAdd(side) { if (side === 'favo') favAdd(runzInpt().value); else if (side === 'sche') jobOpen(''); else return false; return true; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
