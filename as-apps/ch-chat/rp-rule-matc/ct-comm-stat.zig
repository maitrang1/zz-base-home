// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts, no writes, no network
// Flo: check db file > open read-only > count rules by status and answered/missed messages > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const rows = @import("st-rule-rows.zig"); const serv = @import("st-rule-serv.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, rules: i64, active: i64, paused: i64, messages: i64, answered: i64, missed: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "rp-rule-matc", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .rules = 0, .active = 0, .paused = 0, .messages = 0, .answered = 0, .missed = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.rules = try rows.countStat(&dbzz, ""); stat.active = try rows.countStat(&dbzz, "active"); stat.paused = try rows.countStat(&dbzz, "paused"); stat.messages = try serv.countAll(&dbzz); stat.missed = try serv.countMiss(&dbzz); stat.answered = stat.messages - stat.missed; } const plai = try std.fmt.allocPrint(ctx2.allo, "rp-rule-matc {s} | {s} | rules {d} | active {d} paused {d} | messages {d} | answered {d} missed {d} | data {s}", .{ stat.vers, stat.mode, stat.rules, stat.active, stat.paused, stat.messages, stat.answered, stat.missed, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
