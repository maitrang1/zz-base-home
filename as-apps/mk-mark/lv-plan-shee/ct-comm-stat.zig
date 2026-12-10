// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts of codes, usage rows and events
// Flo: open db read-only (if there is one) > count > print one line or JSON
// I/O: Ctxz (caller) > text or JSON on stdout, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const dsto = @import("st-plan-sess.zig"); const psto = @import("st-plan-pin.zig"); const rsto = @import("st-plan-rcpt.zig"); const esto = @import("st-plan-evnt.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, sessions: i64, pins: i64, plan: i64, live: i64, done: i64, miss: i64, canc: i64, wait: i64, receipts: i64, events_pending: i64, events_sent: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "lv-plan-shee", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .sessions = 0, .pins = 0, .plan = 0, .live = 0, .done = 0, .miss = 0, .canc = 0, .wait = 0, .receipts = 0, .events_pending = 0, .events_sent = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.sessions = try dsto.countAll(&dbzz); stat.pins = try psto.countAll(&dbzz); const cnt = try dsto.counts(&dbzz); stat.plan = cnt.plan; stat.live = cnt.live; stat.done = cnt.done; stat.miss = cnt.miss; stat.canc = cnt.canc; stat.wait = cnt.wait; stat.receipts = try rsto.countAll(&dbzz); const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; }
const plai = try std.fmt.allocPrint(ctx2.allo, "lv-plan-shee {s} | {s} | sessions {d} pins {d} | plan {d} live {d} done {d} miss {d} canc {d} | waiting for receipt {d} | receipts {d} | events pending {d} sent {d} | data {s}", .{ stat.vers, stat.mode, stat.sessions, stat.pins, stat.plan, stat.live, stat.done, stat.miss, stat.canc, stat.wait, stat.receipts, stat.events_pending, stat.events_sent, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
