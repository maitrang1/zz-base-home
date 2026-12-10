// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts
// Flo: read-only; no data folder is made
// I/O: args + db (caller) > text or JSON
// Run: zig build test -Dfile=ct-comm-stat.zig
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const rq = @import("st-ugcc-req.zig"); const rsto = @import("st-ugcc-rcpt.zig"); const esto = @import("st-ugcc-evnt.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, requests: i64, ask: i64, deny: i64, cons: i64, recv: i64, appr: i64, rjct: i64, revk: i64, wait: i64, receipts: i64, events_pending: i64, events_sent: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "ug-cust-coll", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .requests = 0, .ask = 0, .deny = 0, .cons = 0, .recv = 0, .appr = 0, .rjct = 0, .revk = 0, .wait = 0, .receipts = 0, .events_pending = 0, .events_sent = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.requests = try rq.countAll(&dbzz); const cnt = try rq.counts(&dbzz); stat.ask = cnt.ask; stat.deny = cnt.deny; stat.cons = cnt.cons; stat.recv = cnt.recv; stat.appr = cnt.appr; stat.rjct = cnt.rjct; stat.revk = cnt.revk; stat.wait = cnt.wait; stat.receipts = try rsto.countAll(&dbzz); const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; }
const plai = try std.fmt.allocPrint(ctx2.allo, "ug-cust-coll {s} | {s} | requests {d} | ask {d} deny {d} consent {d} received {d} approved {d} rejected {d} revoked {d} | waiting for receipt {d} | receipts {d} | events pending {d} sent {d} | data {s}", .{ stat.vers, stat.mode, stat.requests, stat.ask, stat.deny, stat.cons, stat.recv, stat.appr, stat.rjct, stat.revk, stat.wait, stat.receipts, stat.events_pending, stat.events_sent, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
