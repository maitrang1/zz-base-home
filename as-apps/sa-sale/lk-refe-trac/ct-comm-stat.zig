// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts of mirrored codes, orders and events
// Flo: open db read-only (if there is one) > count > print one line or JSON
// I/O: Ctxz (caller) > text or JSON on stdout, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const csto = @import("st-trac-code.zig"); const osto = @import("st-trac-ordr.zig"); const esto = @import("st-trac-evnt.zig"); const ssto = @import("st-trac-seen.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, codes: i64, act: i64, ret: i64, orders: i64, conf: i64, unkn: i64, retd: i64, pend: i64, events_pending: i64, events_sent: i64, files_read: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "lk-refe-trac", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .codes = 0, .act = 0, .ret = 0, .orders = 0, .conf = 0, .unkn = 0, .retd = 0, .pend = 0, .events_pending = 0, .events_sent = 0, .files_read = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.codes = try csto.countAll(&dbzz); const ccnt = try csto.counts(&dbzz); stat.act = ccnt.act; stat.ret = ccnt.ret; stat.orders = try osto.countAll(&dbzz); const ocnt = try osto.counts(&dbzz); stat.conf = ocnt.conf; stat.unkn = ocnt.unkn; stat.retd = ocnt.retd; stat.pend = ocnt.pend; const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; stat.files_read = try ssto.countFile(&dbzz); }
const plai = try std.fmt.allocPrint(ctx2.allo, "lk-refe-trac {s} | {s} | codes {d} (act {d} ret {d}) | orders {d} | conf {d} unkn {d} retd {d} pend {d} | events pending {d} sent {d} | files read {d} | data {s}", .{ stat.vers, stat.mode, stat.codes, stat.act, stat.ret, stat.orders, stat.conf, stat.unkn, stat.retd, stat.pend, stat.events_pending, stat.events_sent, stat.files_read, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
