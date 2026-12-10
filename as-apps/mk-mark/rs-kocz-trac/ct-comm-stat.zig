// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts of metrics rows, creators, campaigns, total cost and events
// Flo: open db read-only (if there is one) > count > print one line or JSON
// I/O: Ctxz (caller) > text or JSON on stdout, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const msto = @import("st-trac-metr.zig"); const esto = @import("st-trac-evnt.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, rows: i64 = 0, creators: i64 = 0, campaigns: i64 = 0, cost_total: i64 = 0, events_pending: i64 = 0, events_sent: i64 = 0 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "rs-kocz-trac", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; const cnt = try msto.counts(&dbzz); stat.rows = cnt.rows; stat.creators = cnt.creators; stat.campaigns = cnt.camps; stat.cost_total = cnt.cost; const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; }
const plai = try std.fmt.allocPrint(ctx2.allo, "rs-kocz-trac {s} | {s} | rows {d} | creators {d} | campaigns {d} | cost {d} | events pending {d} sent {d} | data {s}", .{ stat.vers, stat.mode, stat.rows, stat.creators, stat.campaigns, stat.cost_total, stat.events_pending, stat.events_sent, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
