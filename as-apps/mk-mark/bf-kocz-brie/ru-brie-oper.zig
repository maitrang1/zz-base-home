// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Save one brief (add, update, same), mark it ready after a render, move it along the status path
// Flo: find by creator + campaign > merge (empty keeps) > insert or update or same > one event per real change
// I/O: Dbzz + Bval + time (caller) > Oout flags; the caller owns the transaction
// ===================================================================
const std = @import("std"); const sqli = @import("st-brie-sqli.zig"); const bsto = @import("st-brie-doc.zig"); const esto = @import("st-brie-evnt.zig"); const vali = @import("ru-brie-vali.zig"); const evbd = @import("ru-evnt-body.zig"); const type3 = @import("st-brie-type.zig");
pub const Oout = struct { keyz: i64, created: bool, updated: bool, same: bool, events: u64 };
fn pickNum(oldz: i64, newz: i64) i64 { return if (newz < 0) oldz else newz; }
fn pickTxt(oldz: []const u8, newz: []const u8) []const u8 { return if (newz.len == 0) oldz else newz; }
fn frozen(stat: []const u8) bool { return std.mem.eql(u8, stat, "sent") or std.mem.eql(u8, stat, "sign") or std.mem.eql(u8, stat, "canc"); }
fn evtAdd(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, bri: type3.Brie, nowz: i64) !u64 { const pref = try evbd.prefMake(allo, bri); const nthz = (try esto.countPref(dbzz, pref)) + 1; const evt = try evbd.evntMake(allo, bri, nthz, nowz); return if (try esto.add(dbzz, evt.idkz, evbd.UPDA, evt.body, nowz)) 1 else 0; }
pub fn upsertOne(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, bval: vali.Bval, nowz: i64) !Oout { const inp = bval.brie; var outc: Oout = .{ .keyz = 0, .created = false, .updated = false, .same = false, .events = 0 }; var bri: type3.Brie = undefined;
if (try bsto.getKey(dbzz, allo, bval.plat, bval.hand, inp.camp)) |oldz| { bri = oldz; bri.kind = pickTxt(oldz.kind, inp.kind); bri.star = pickNum(oldz.star, inp.star); bri.endd = pickNum(oldz.endd, inp.endd); bri.fee = pickNum(oldz.fee, inp.fee); bri.dlvr = pickNum(oldz.dlvr, inp.dlvr); bri.post = pickTxt(oldz.post, inp.post); bri.tmpl = pickTxt(oldz.tmpl, inp.tmpl); bri.note = pickTxt(oldz.note, inp.note); outc.keyz = oldz.keyz; if (bri.endd > 0 and bri.endd < bri.star) return error.BadDate;
const sam = std.mem.eql(u8, bri.kind, oldz.kind) and bri.star == oldz.star and bri.endd == oldz.endd and bri.fee == oldz.fee and bri.dlvr == oldz.dlvr and std.mem.eql(u8, bri.post, oldz.post) and std.mem.eql(u8, bri.tmpl, oldz.tmpl) and std.mem.eql(u8, bri.note, oldz.note); if (sam) { outc.same = true; return outc; } if (frozen(oldz.stat)) return error.Frozen; bri.stat = "draf"; try bsto.update(dbzz, oldz.keyz, bri, nowz); outc.updated = true; }
else { bri = inp; bri.plat = bval.plat; bri.hand = bval.hand; if (bri.kind.len == 0) bri.kind = "once"; if (bri.star < 0) bri.star = 0; if (bri.endd < 0) bri.endd = 0; if (bri.fee < 0) bri.fee = 0; if (bri.dlvr < 0) bri.dlvr = 0; if (bri.endd > 0 and bri.endd < bri.star) return error.BadDate; bri.stat = "draf"; bri.keyz = try bsto.insert(dbzz, bri, nowz); outc.keyz = bri.keyz; outc.created = true; }
outc.events = try evtAdd(allo, dbzz, bri, nowz); return outc; }
pub fn isReady(bri: type3.Brie) bool { return bri.star > 0 and bri.dlvr >= 1; }
pub fn pickOne(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, sele: vali.Sele, camp: []const u8) !type3.Brie { return (try bsto.getKey(dbzz, allo, sele.plat, sele.hand, camp)) orelse error.NotFound; }
pub fn readyOne(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, bri: type3.Brie, nowz: i64) !u64 { if (frozen(bri.stat)) return error.Frozen; if (!isReady(bri)) return error.NotReady; if (std.mem.eql(u8, bri.stat, "redy")) return 0; var nxt = bri; nxt.stat = "redy"; try bsto.update(dbzz, bri.keyz, nxt, nowz); return evtAdd(allo, dbzz, nxt, nowz); }
fn stepOk(from: []const u8, to: []const u8) bool { if (std.mem.eql(u8, to, "sent")) return std.mem.eql(u8, from, "redy"); if (std.mem.eql(u8, to, "sign")) return std.mem.eql(u8, from, "sent"); if (std.mem.eql(u8, to, "canc")) return std.mem.eql(u8, from, "draf") or std.mem.eql(u8, from, "redy") or std.mem.eql(u8, from, "sent"); return false; }
pub fn moveOne(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, bri: type3.Brie, to: []const u8, nowz: i64) !u64 { if (std.mem.eql(u8, bri.stat, to)) return 0; if (!stepOk(bri.stat, to)) return error.BadMove; var nxt = bri; nxt.stat = to; try bsto.update(dbzz, bri.keyz, nxt, nowz); return evtAdd(allo, dbzz, nxt, nowz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
