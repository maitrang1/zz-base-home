// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: status command: read-only counts, no writes, no network
// Flo: check db file > open read-only > count rows by status > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const rows = @import("st-part-rows.zig"); const cfgz = @import("cf-conf-load.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, partners: i64, pending: i64, active: i64, suspended: i64, deleted: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "pa-part-dire", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .partners = 0, .pending = 0, .active = 0, .suspended = 0, .deleted = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.partners = try rows.countAll(&dbzz); stat.pending = try rows.countStat(&dbzz, "pending"); stat.active = try rows.countStat(&dbzz, "active"); stat.suspended = try rows.countStat(&dbzz, "suspended"); stat.deleted = try rows.countStat(&dbzz, "deleted"); } const plai = try std.fmt.allocPrint(ctx2.allo, "pa-part-dire {s} | {s} | partners {d} | pending {d} active {d} suspended {d} deleted {d} | data {s}", .{ stat.vers, stat.mode, stat.partners, stat.pending, stat.active, stat.suspended, stat.deleted, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
