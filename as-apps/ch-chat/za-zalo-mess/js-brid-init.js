// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Find Zalo Web data-layer modules by method names, read only
// Flo: webpack require via one pushed chunk > scan exports by property descriptors (1.5 s cap) > keep handles on window
// I/O: page (Zalo Web) > JSON {ok, miss[]}; handles in window.__zlrd
// ===================================================================
async function(){
var W = window;
if (W.__zlrd && W.__zlrd.ok) return JSON.stringify({ ok: true, miss: [] });
var req = null;
try { if (W.webpackJsonp && W.webpackJsonp.push) { var id = 'zlrd' + Date.now(); var mod = {}; mod[id] = function(m, e, r) { req = r; }; W.webpackJsonp.push([[id], mod, [[id]]]); } } catch (e) {}
if (!req || !req.c) return JSON.stringify({ ok: false, miss: ['webpack'] });
var H = {}; var t0 = Date.now(); var keys = Object.keys(req.c);
function has(o, names) { if (!o || (typeof o !== 'object' && typeof o !== 'function')) return false; var seen = {}; var p = o; for (var d = 0; d < 2 && p; d++) { var ns = Object.getOwnPropertyNames(p); for (var i = 0; i < ns.length; i++) seen[ns[i]] = 1; p = Object.getPrototypeOf(p); } for (var j = 0; j < names.length; j++) { if (!seen[names[j]]) return false; } return true; }
function safe(o, k) { var d = Object.getOwnPropertyDescriptor(o, k); if (!d) return undefined; if ('value' in d) return d.value; if (d.get && Function.prototype.toString.call(d.get).length < 80) { try { return d.get.call(o); } catch (e) { return undefined; } } return undefined; }
for (var i = 0; i < keys.length && Date.now() - t0 < 1500; i++) {
var m = req.c[keys[i]]; if (!m || !m.exports) continue; var ex = m.exports; if (typeof ex !== 'object' && typeof ex !== 'function') continue;
var cd = Object.getOwnPropertyDescriptor(ex, 'ConvInfoDataManager'); if (cd && !H.convs) { try { var cv = 'value' in cd ? cd.value : cd.get.call(ex); if (has(cv, ['getAllConvSync'])) H.convs = cv; } catch (e) {} }
function dbConv(v) { if (typeof v !== 'function') return null; var g = Object.getOwnPropertyDescriptor(v, 'getInstance'); if (!g || typeof g.value !== 'function' || Function.prototype.toString.call(g.value).length > 300) return null; var inst = null; try { inst = v.getInstance(); } catch (e) { return null; } var C = inst && inst.Core && inst.Core.Conversation; if (!C || typeof C.getAll !== 'function' || !inst.Core.Message) return null; return { getAllConvSync: function() { return C.getAll({ from: '', to: '', excludeFrom: false, excludeTo: false }, {}); } }; }
var ns = Object.getOwnPropertyNames(ex);
for (var j = 0; j < ns.length; j++) { var v = safe(ex, ns[j]); if (!H.convs) { var dc = dbConv(v); if (dc) H.convs = dc; } if (!H.msgs && has(v, ['getLastMessageFrom', 'getOldestValidMessage'])) H.msgs = v; else if (!H.names && has(v, ['getDName', 'getAliasName', 'getProfileByIdFromCache'])) H.names = v; else if (!H.grps && has(v, ['getGroupsByIds', 'getAllGroupInfo'])) H.grps = v; }
if (H.msgs && H.names && H.convs && H.grps) break;
}
var miss = []; if (!H.msgs) miss.push('messages'); if (!H.names) miss.push('names'); if (!H.convs) miss.push('convs');
W.__zlrd = { ok: miss.length === 0, H: H, nc: {} };
return JSON.stringify({ ok: miss.length === 0, miss: miss });
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
