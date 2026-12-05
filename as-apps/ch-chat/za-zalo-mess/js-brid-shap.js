// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Count message types and show the key shape of media messages
// Flo: list convs > newest page each (timeout) > count msgType > walk one sample per non-text type > JSON, no chat text
// I/O: args (max convs, time budget ms) > JSON {convs, scanned, slow, msgs, byType, samples}; key paths, value types, lengths, URL host only
// ===================================================================
async function(maxc, budg){
var R = window.__zlrd; if (!R || !R.ok) return JSON.stringify({ ok: false });
var all = await R.H.convs.getAllConvSync(); if (!Array.isArray(all)) all = Object.keys(all || {}).map(function(k) { return all[k]; });
var byType = {}, samples = {}, scanned = 0, msgs = 0, slow = 0, T0 = Date.now();
function host(s) { try { var u = new URL(s); return u.host + ' path=' + u.pathname.length + (u.search ? ' query=' + u.search.length : ' noquery'); } catch (e) { return null; } }
function walk(o, p, d, acc) {
if (d > 4 || o === null || o === undefined || acc.length > 70) return;
if (typeof o === 'string') { var h = /^https?:\/\//i.test(o) ? host(o) : null; var js = (o.charAt(0) === '{' || o.charAt(0) === '[') ? ' jsonlike' : ''; acc.push(p + ': str ' + (h ? 'URL ' + h : 'len=' + Math.min(o.length, 999) + js)); return; }
if (typeof o === 'number' || typeof o === 'boolean') { acc.push(p + ': ' + typeof o); return; }
if (Array.isArray(o)) { acc.push(p + ': arr' + o.length); if (o.length) walk(o[0], p + '[0]', d + 1, acc); return; }
if (typeof o === 'object') { var ks = Object.keys(o); for (var i = 0; i < ks.length && i < 40; i++) walk(o[ks[i]], p + '.' + ks[i], d + 1, acc); }
}
for (var i = 0; i < all.length && scanned < maxc; i++) {
var c = all[i]; if (!c) continue; scanned++;
if (Date.now() - T0 > budg) break;
var r = null; try { r = await Promise.race([R.H.msgs.getLastMessageFrom(String(c.userId), '99999999999999999', String(Date.now() + 172800000), 40, false), new Promise(function(res) { setTimeout(function() { res(null); }, 8000); })]); } catch (e) { r = null; }
if (!r) { slow++; continue; }
var a = Array.isArray(r) ? r : ((r && r.messages) || []);
for (var j = 0; j < a.length; j++) { var x = a[j]; if (!x || x.msgId === undefined) continue; msgs++; var t = String(x.msgType); byType[t] = (byType[t] || 0) + 1; if (t !== '1' && !samples[t]) { var acc = []; walk(x, 'x', 0, acc); samples[t] = acc; } }
}
return JSON.stringify({ ok: true, convs: all.length, scanned: scanned, slow: slow, msgs: msgs, byType: byType, samples: samples });
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
