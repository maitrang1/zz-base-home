// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: stat command: read-only counts of creators per verdict and events
// Flo: open db read-only (if there is one) > count > print one line or JSON
// I/O: Ctxz (caller) > text or JSON on stdout, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const msto = @import("st-scor-fake.zig"); const esto = @import("st-scor-evnt.zig");
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, data_path: []const u8, db_have: bool, creators: i64 = 0, clea: i64 = 0, warn: i64 = 0, risk: i64 = 0, unkn: i64 = 0, events_pending: i64 = 0, events_sent: i64 = 0 };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "fk-kocz-scor", .vers = ctx3.VERS, .mode = "read-only", .data_path = ctx2.dirz, .db_have = false }; if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); stat.db_have = true; const cnt = try msto.counts(&dbzz); stat.creators = cnt.all; stat.clea = cnt.clea; stat.warn = cnt.warn; stat.risk = cnt.risk; stat.unkn = cnt.unkn; const evc = try esto.counts(&dbzz); stat.events_pending = evc.pend; stat.events_sent = evc.sent; }
const plai = try std.fmt.allocPrint(ctx2.allo, "fk-kocz-scor {s} | {s} | creators {d} | clea {d} warn {d} risk {d} unkn {d} | events pending {d} sent {d} | data {s}", .{ stat.vers, stat.mode, stat.creators, stat.clea, stat.warn, stat.risk, stat.unkn, stat.events_pending, stat.events_sent, stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN==============
