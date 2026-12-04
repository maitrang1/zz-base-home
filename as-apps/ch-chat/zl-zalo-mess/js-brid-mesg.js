// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One page of decrypted local messages, normalized
// Flo: messages.getLastMessageFrom(conv, cursor) > map kind, text, sender, quote > JSON, oldest first
// I/O: args (conv id, cursor msg id, cursor time ms text, count) > JSON [{thre, idzz, frmz, name, tsms, kind, text, quot}]
// ===================================================================
async function(conv, mid, dt, cnt){
var R = window.__zlrd; if (!R || !R.ok) return '[]';
var K = { 1: 'text', 2: 'photo', 11: 'photo', 3: 'voice', 4: 'sticker', 13: 'sticker', 5: 'doodle', 6: 'link', 7: 'gif', 17: 'place', 18: 'video', 19: 'file', 20: 'recl', '-27': 'recl', 21: 'card', 23: 'folder', 25: 'card', 26: 'poll', 27: 'card', 52: 'card', 53: 'card', 601: 'call' };
var r = await R.H.msgs.getLastMessageFrom(conv, mid, dt, cnt, false);
var a = Array.isArray(r) ? r : ((r && r.messages) || []); var out = [];
function nm(u) { if (u === 'me') return 'me'; if (R.nc[u] === undefined) { var s = ''; try { s = String(R.H.names.getDName(u) || ''); } catch (e) {} R.nc[u] = s; } return R.nc[u]; }
for (var i = 0; i < a.length; i++) {
var x = a[i]; if (!x || x.msgId === undefined) continue; var m = x.message; var t = '';
if (typeof m === 'string') t = m; else if (Array.isArray(m)) t = (m[0] && m[0].title) || ''; else if (m && typeof m === 'object') t = m.title || m.description || '';
var f = String(x.fromUid) === '0' ? 'me' : String(x.fromUid);
out.push({ thre: String(x.toUid || conv), idzz: String(x.msgId), frmz: f, name: nm(f), tsms: Number(x.sendDttm) || 0, kind: K[x.msgType] || 'other', text: t, quot: (x.quote && x.quote.globalMsgId) ? String(x.quote.globalMsgId) : '' });
}
return JSON.stringify(out);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
