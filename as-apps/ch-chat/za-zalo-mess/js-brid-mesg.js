// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One page of decrypted local messages, normalized
// Flo: messages.getLastMessageFrom(conv, cursor) > map kind, text, sender (the message's own dName, else the profile cache), quote, media links > JSON, oldest first
// I/O: args (conv id, cursor msg id, cursor time ms text, count) > JSON [{thre, idzz, frmz, name, tsms, kind, text, quot, medi[{seqn, urlz, thum, name, size, mime, dura}]}]
// ===================================================================
async function(conv, mid, dt, cnt){
var R = window.__zlrd; if (!R || !R.ok) return '[]';
var K = { 1: 'text', 2: 'photo', 11: 'photo', 3: 'voice', 4: 'sticker', 13: 'sticker', 5: 'doodle', 6: 'link', 7: 'gif', 17: 'place', 18: 'video', 19: 'file', 20: 'recl', '-27': 'recl', 21: 'card', 23: 'folder', 25: 'card', 26: 'poll', 27: 'card', 52: 'card', 53: 'card', 601: 'call' };
var M = { photo: 1, voice: 1, video: 1, file: 1, gif: 1, doodle: 1, card: 1 };
var r = await R.H.msgs.getLastMessageFrom(conv, mid, dt, cnt, false);
var a = Array.isArray(r) ? r : ((r && r.messages) || []); var out = [];
function nm(u) { if (u === 'me') return 'me'; if (R.nc[u] === undefined) { var s = ''; try { s = String(R.H.names.getDName(u) || ''); } catch (e) {} R.nc[u] = s; } return R.nc[u]; }
function uz(v) { return (typeof v === 'string' && /^https?:\/\//i.test(v)) ? v : ''; }
function nz(v) { var n = Math.round(Number(v)); return isFinite(n) && n > 0 ? n : 0; }
function sz(v) { return typeof v === 'string' ? v : ''; }
function mediOf(m) { var o = Array.isArray(m) ? m[0] : m; if (!o || typeof o !== 'object') return []; var p = o.params; if (typeof p === 'string') { try { p = JSON.parse(p); } catch (e) { p = null; } } if (!p || typeof p !== 'object') p = {}; var u = uz(o.oriUrl) || uz(o.hdUrl) || uz(o.href) || uz(o.normalUrl) || uz(p.hd) || uz(p.rawUrl) || uz(p.item && p.item.data_url) || uz(o.thumbUrl) || uz(o.thumb); if (!u) return []; return [{ seqn: 0, urlz: u, thum: uz(o.thumbUrl) || uz(o.thumb) || uz(p.thumb), name: sz(p.fileName) || sz(o.title), size: nz(p.fileSize || o.fileSize), mime: sz(p.fileExt) || sz(p.mimeType), dura: nz(p.duration || o.duration) }]; }
for (var i = 0; i < a.length; i++) {
var x = a[i]; if (!x || x.msgId === undefined) continue; var m = x.message; var t = '';
if (typeof m === 'string') t = m; else if (Array.isArray(m)) t = (m[0] && m[0].title) || ''; else if (m && typeof m === 'object') { t = m.title || m.description || ''; if (!t && typeof m.params === 'string') { try { var cm = JSON.parse(m.params).customMsg; if (cm && cm.msg) t = sz(cm.msg.vi) || sz(cm.msg.en); } catch (e) {} } }
var f = String(x.fromUid) === '0' ? 'me' : String(x.fromUid); var kd = K[x.msgType] || 'other';
out.push({ thre: String(x.toUid || conv), idzz: String(x.msgId), frmz: f, name: f === 'me' ? 'me' : (sz(x.dName) || nm(f)), tsms: Number(x.sendDttm) || 0, kind: kd, text: t, quot: (x.quote && x.quote.globalMsgId) ? String(x.quote.globalMsgId) : '', medi: M[kd] ? mediOf(m) : [] });
}
return JSON.stringify(out);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
