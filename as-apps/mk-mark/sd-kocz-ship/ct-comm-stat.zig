// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts, no writes, no network
// Flo: check db file > open read-only > count orders by status, late orders, events > print line or JSON
// I/O: Ctxz (caller) > one stdout document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const osto = @import("st-ship-ordr.zig"); const esto = @import("st-ship-evnt.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, orders: i64, new: i64, pack: i64, ship: i64, dlvd: i64, canc: i64, retn: i64, lost: i64, late: i64, events_pending: i64, events_sent: i64 };
const DAY: i64 = 86400000;
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "sd-kocz-ship", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .orders = 0, .new = 0, .pack = 0, .ship = 0, .dlvd = 0, .canc = 0, .retn = 0, .lost = 0, .late = 0, .events_pending = 0, .events_sent = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.orders = try osto.countAll(&dbzz); const cnt = try osto.counts(&dbzz); stat.new = cnt.new; stat.pack = cnt.pack; stat.ship = cnt.ship; stat.dlvd = cnt.dlvd; stat.canc = cnt.canc; stat.retn = cnt.retn; stat.lost = cnt.lost; stat.late = try osto.countLate(&dbzz, ctx3.nowzMill(ctx2), @as(i64, ctx2.conf.late_pack_days) * DAY, @as(i64, ctx2.conf.late_ship_days) * DAY); const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; }
const plai = try std.fmt.allocPrint(ctx2.allo, "sd-kocz-ship {s} | {s} | orders {d} | new {d} pack {d} ship {d} dlvd {d} canc {d} retn {d} lost {d} | late {d} | events pending {d} sent {d} | data {s}", .{ stat.vers, stat.mode, stat.orders, stat.new, stat.pack, stat.ship, stat.dlvd, stat.canc, stat.retn, stat.lost, stat.late, stat.events_pending, stat.events_sent, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
