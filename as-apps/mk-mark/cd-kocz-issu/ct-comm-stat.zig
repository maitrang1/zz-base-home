// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts of codes, usage rows and events
// Flo: open db read-only (if there is one) > count > print one line or JSON
// I/O: Ctxz (caller) > text or JSON on stdout, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const csto = @import("st-code-code.zig"); const usto = @import("st-code-usez.zig"); const esto = @import("st-code-evnt.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, codes: i64, act: i64, ret: i64, usage_rows: i64, events_pending: i64, events_sent: i64 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "cd-kocz-issu", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false, .codes = 0, .act = 0, .ret = 0, .usage_rows = 0, .events_pending = 0, .events_sent = 0 }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; stat.codes = try csto.countAll(&dbzz); const cnt = try csto.counts(&dbzz); stat.act = cnt.act; stat.ret = cnt.ret; stat.usage_rows = try usto.countAll(&dbzz); const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; }
const plai = try std.fmt.allocPrint(ctx2.allo, "cd-kocz-issu {s} | {s} | codes {d} | act {d} ret {d} | usage rows {d} | events pending {d} sent {d} | data {s}", .{ stat.vers, stat.mode, stat.codes, stat.act, stat.ret, stat.usage_rows, stat.events_pending, stat.events_sent, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
