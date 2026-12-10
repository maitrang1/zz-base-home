// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts of briefs per status and events
// Flo: open db read-only (if there is one) > count > print one line or JSON
// I/O: Ctxz (caller) > text or JSON on stdout, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const bsto = @import("st-brie-doc.zig"); const esto = @import("st-brie-evnt.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, briefs: i64 = 0, by_stat: bsto.Cnts = .{}, events_pending: i64 = 0, events_sent: i64 = 0 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "bf-kocz-brie", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.by_stat = try bsto.counts(&dbzz); stat.briefs = stat.by_stat.all; const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; }
const cnt = stat.by_stat; const plai = try std.fmt.allocPrint(ctx2.allo, "bf-kocz-brie {s} | {s} | briefs {d} | draf {d} redy {d} sent {d} sign {d} canc {d} | events pending {d} sent {d} | data {s}", .{ stat.vers, stat.mode, stat.briefs, cnt.draf, cnt.redy, cnt.sent, cnt.sign, cnt.canc, stat.events_pending, stat.events_sent, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
