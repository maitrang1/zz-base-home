// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: status: read-only health, no network, no writes
// Flo: read config result > count wished locations + problems > count ledger states > check sign-in file > print one line or JSON
// I/O: Ctxz (caller) > stdout text or one JSON object; exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const hol = @import("ru-hour-load.zig"); const ledg = @import("st-ledg-file.zig"); const toke = @import("nt-gbpz-toke.zig");
const Led = struct { pend: u32, sent: u32, fail: u32, unsu: u32 };
const Stat = struct { appz: []const u8, vers: []const u8, mode: []const u8, vend: []const u8, data_path: []const u8, locs: usize, hours_have: bool, wished: usize, wished_bad: usize, ledger: Led, secr_have: bool };
pub fn runzStat(ctx2: *ctx3.Ctxz) !u8 { var stat: Stat = .{ .appz = "hr-prof-hour", .vers = ctx3.VERS, .mode = "read-only", .vend = ctx2.conf.vend_pick_main, .data_path = ctx2.dirz, .locs = ctx2.conf.loca_list.len, .hours_have = false, .wished = 0, .wished_bad = 0, .ledger = .{ .pend = 0, .sent = 0, .fail = 0, .unsu = 0 }, .secr_have = toke.secrHave(ctx2.allo, ctx2.iozz, ctx2.secr) };
if (hol.load(ctx2.allo, ctx2.iozz, ctx2.conf, try ctx3.hourPath(ctx2), ctx3.todayOf(ctx2)) catch null) |lodz| { stat.hours_have = true; stat.wished = lodz.list.len; stat.wished_bad = lodz.probs.len; } const lisz = ledg.load(ctx2.allo, ctx2.iozz, try ctx3.ledgPath(ctx2)) catch &.{}; stat.ledger = .{ .pend = ledg.tally(lisz, ledg.PEND), .sent = ledg.tally(lisz, ledg.SENT), .fail = ledg.tally(lisz, ledg.FAIL), .unsu = ledg.tally(lisz, ledg.UNSU) };
const plai = try std.fmt.allocPrint(ctx2.allo, "hr-prof-hour {s} | {s} | vend {s} | locations {d} | hours file {s} (rows {d}, bad {d}) | ledger sent {d} pend {d} unsu {d} fail {d} | signin {s} | data {s}", .{ stat.vers, stat.mode, stat.vend, stat.locs, if (stat.hours_have) "yes" else "no", stat.wished, stat.wished_bad, stat.ledger.sent, stat.ledger.pend, stat.ledger.unsu, stat.ledger.fail, if (stat.secr_have) "yes" else "no", stat.data_path }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, stat, plai)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
