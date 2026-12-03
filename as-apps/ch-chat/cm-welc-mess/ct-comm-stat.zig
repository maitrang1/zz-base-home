// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts, no writes, no network
// Flo: check db file > open read-only > count templates by status and served welcomes > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const tmpl = @import("st-welc-tmpl.zig"); const serv = @import("st-welc-serv.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, templates: i64, active: i64, paused: i64, served: i64, fallbacks: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "cm-welc-mess", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .templates = 0, .active = 0, .paused = 0, .served = 0, .fallbacks = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.templates = try tmpl.countStat(&dbzz, ""); stat.active = try tmpl.countStat(&dbzz, "active"); stat.paused = try tmpl.countStat(&dbzz, "paused"); stat.served = try serv.countAll(&dbzz); stat.fallbacks = try serv.countMiss(&dbzz); } const plai = try std.fmt.allocPrint(ctx2.allo, "cm-welc-mess {s} | {s} | templates {d} | active {d} paused {d} | served {d} | fallbacks {d} | data {s}", .{ stat.vers, stat.mode, stat.templates, stat.active, stat.paused, stat.served, stat.fallbacks, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
