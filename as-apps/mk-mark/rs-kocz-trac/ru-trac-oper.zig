// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Save one metrics row: add, update (empty number keeps the stored one), or same; one event per real change
// Flo: find by creator + campaign + day > merge > insert or update or same > event with a per-row counter
// I/O: Dbzz + Mval + time (caller) > Oout flags; the caller owns the transaction
// ===================================================================
const std = @import("std"); const sqli = @import("st-trac-sqli.zig"); const msto = @import("st-trac-metr.zig"); const esto = @import("st-trac-evnt.zig"); const vali = @import("ru-trac-vali.zig"); const evbd = @import("ru-evnt-body.zig"); const type3 = @import("st-trac-type.zig");
pub const Oout = struct { keyz: i64, created: bool, updated: bool, same: bool, events: u64 };
fn pickNum(oldz: i64, newz: i64) i64 { return if (newz < 0) oldz else newz; }
fn pickTxt(oldz: []const u8, newz: []const u8) []const u8 { return if (newz.len == 0) oldz else newz; }
fn evtAdd(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, met: type3.Metr, nowz: i64) !u64 { const pref = try evbd.prefMake(allo, met); const nthz = (try esto.countPref(dbzz, pref)) + 1; const evt = try evbd.evntMake(allo, met, nthz, nowz); return if (try esto.add(dbzz, evt.idkz, evbd.UPDA, evt.body, nowz)) 1 else 0; }
pub fn upsertOne(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, mval: vali.Mval, nowz: i64) !Oout { const inp = mval.metr; var outc: Oout = .{ .keyz = 0, .created = false, .updated = false, .same = false, .events = 0 }; var met: type3.Metr = undefined;
if (try msto.getDay(dbzz, allo, mval.plat, mval.hand, inp.camp, inp.dayz)) |oldz| { met = oldz; met.view = pickNum(oldz.view, inp.view); met.lead = pickNum(oldz.lead, inp.lead); met.ordr = pickNum(oldz.ordr, inp.ordr); met.cost = pickNum(oldz.cost, inp.cost); met.note = pickTxt(oldz.note, inp.note); outc.keyz = oldz.keyz; if (met.view == oldz.view and met.lead == oldz.lead and met.ordr == oldz.ordr and met.cost == oldz.cost and std.mem.eql(u8, met.note, oldz.note)) { outc.same = true; return outc; } try msto.update(dbzz, oldz.keyz, met, nowz); outc.updated = true; }
else { met = inp; met.plat = mval.plat; met.hand = mval.hand; if (met.view < 0) met.view = 0; if (met.lead < 0) met.lead = 0; if (met.ordr < 0) met.ordr = 0; if (met.cost < 0) met.cost = 0; met.keyz = try msto.insert(dbzz, met, nowz); outc.keyz = met.keyz; outc.created = true; }
outc.events = try evtAdd(allo, dbzz, met, nowz); return outc; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
