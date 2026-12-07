// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts, writes nothing
// Flo: open db read-only if present > count events, orders per state, money received, outbox > one line or JSON
// I/O: Ctxz > stdout line or JSON
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const evst = @import("st-link-even.zig"); const rows = @import("st-link-ordr.zig"); const ntfy = @import("st-link-ntfy.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, events: i64 = 0, orders: i64 = 0, want: i64 = 0, link: i64 = 0, paid: i64 = 0, canc: i64 = 0, expd: i64 = 0, mismatch: i64 = 0, received: i64 = 0, notify: i64 = 0 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "pl-chat-link", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.events = try evst.countEven(&dbzz); stat.orders = try rows.countAll(&dbzz); stat.want = try rows.countStat(&dbzz, "want"); stat.link = try rows.countStat(&dbzz, "link"); stat.paid = try rows.countStat(&dbzz, "paid"); stat.canc = try rows.countStat(&dbzz, "canc"); stat.expd = try rows.countStat(&dbzz, "expd"); stat.mismatch = try rows.countStat(&dbzz, "misz"); stat.received = try rows.sumzPaid(&dbzz); stat.notify = try ntfy.countAll(&dbzz); }
const plai = try std.fmt.allocPrint(ctx2.allo, "pl-chat-link {s} | {s} | events {d} | orders {d} | want {d} | link {d} | paid {d} | canc {d} | expd {d} | mismatch {d} | received {d} | notify {d} | data {s}", .{ stat.vers, stat.mode, stat.events, stat.orders, stat.want, stat.link, stat.paid, stat.canc, stat.expd, stat.mismatch, stat.received, stat.notify, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
