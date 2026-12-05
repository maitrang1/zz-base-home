// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: List conversations from Zalo's local data layer
// Flo: convs.getAllConvSync > group names from the local group store, other names from the profile cache > map id, group flag, message count, display name
// I/O: window.__zlrd (init first) > JSON [{id, grp, num, name}]
// ===================================================================
async function(){
var R = window.__zlrd; if (!R || !R.ok) return '[]';
var all = await R.H.convs.getAllConvSync(); if (!Array.isArray(all)) all = Object.keys(all || {}).map(function(k) { return all[k]; });
var gn = {}; var gids = [];
for (var g = 0; g < all.length; g++) { if (all[g] && all[g].isGroup) gids.push(String(all[g].userId)); }
if (R.H.grps && gids.length) { try { var gm = await Promise.race([R.H.grps.getGroupsByIds(gids), new Promise(function(res) { setTimeout(function() { res({}); }, 4000); })]) || {}; for (var k in gm) { var gi = gm[k]; if (gi && typeof gi === 'object' && typeof gi.displayName === 'string' && gi.displayName) { gn[String(gi.userId || k)] = gi.displayName; gn[String(k)] = gi.displayName; } } } catch (e) {} }
var out = [];
for (var i = 0; i < all.length; i++) { var c = all[i]; if (!c) continue; var id = String(c.userId); var nm = gn[id] || ''; if (!nm) { try { nm = String(R.H.names.getDName(id) || ''); } catch (e) {} } out.push({ id: id, grp: !!c.isGroup, num: Number(c.numMsg) || 0, name: nm }); }
return JSON.stringify(out);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
