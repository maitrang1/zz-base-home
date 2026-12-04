// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts, no writes, no network
// Flo: check db file > open read-only > count events, chats, waiting chats, alerts > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const evst = @import("st-tick-even.zig"); const aler = @import("st-tick-aler.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, events: i64, chats: i64, waiting: i64, alerts: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "sl-tick-time", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .events = 0, .chats = 0, .waiting = 0, .alerts = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.events = try evst.countEven(&dbzz); stat.chats = try evst.countChat(&dbzz); stat.waiting = try evst.countWait(&dbzz); stat.alerts = try aler.countAll(&dbzz); } const plai = try std.fmt.allocPrint(ctx2.allo, "sl-tick-time {s} | {s} | events {d} | chats {d} | waiting {d} | alerts {d} | data {s}", .{ stat.vers, stat.mode, stat.events, stat.chats, stat.waiting, stat.alerts, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
