// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: List conversations from Zalo's local data layer
// Flo: convs.getAllConvSync > map id, group flag, message count, display name
// I/O: window.__zlrd (init first) > JSON [{id, grp, num, name}]
// ===================================================================
async function(){
var R = window.__zlrd; if (!R || !R.ok) return '[]';
var all = await R.H.convs.getAllConvSync(); if (!Array.isArray(all)) all = Object.keys(all || {}).map(function(k) { return all[k]; });
var out = [];
for (var i = 0; i < all.length; i++) { var c = all[i]; if (!c) continue; var id = String(c.userId); var nm = ''; try { nm = String(R.H.names.getDName(id) || ''); } catch (e) {} out.push({ id: id, grp: !!c.isGroup, num: Number(c.numMsg) || 0, name: nm }); }
return JSON.stringify(out);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
