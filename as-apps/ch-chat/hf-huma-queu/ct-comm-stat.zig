// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts, no writes, no network
// Flo: check db file > open read-only > count events, open, taken, done tickets, notify rows > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const evst = @import("st-hand-even.zig"); const ntfy = @import("st-hand-ntfy.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, events: i64, open: i64, taken: i64, done: i64, notify: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "hf-huma-queu", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .events = 0, .open = 0, .taken = 0, .done = 0, .notify = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.events = try evst.countEven(&dbzz); stat.open = try evst.countStat(&dbzz, "open"); stat.taken = try evst.countStat(&dbzz, "take"); stat.done = try evst.countStat(&dbzz, "done"); stat.notify = try ntfy.countAll(&dbzz); } const plai = try std.fmt.allocPrint(ctx2.allo, "hf-huma-queu {s} | {s} | events {d} | open {d} | taken {d} | done {d} | notify {d} | data {s}", .{ stat.vers, stat.mode, stat.events, stat.open, stat.taken, stat.done, stat.notify, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
