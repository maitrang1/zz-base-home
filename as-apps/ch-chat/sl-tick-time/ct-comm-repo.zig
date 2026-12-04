// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: repo command: reply-time report per channel for a window (default: the last 7 days)
// Flo: check window > open read-only > walk all events per chat > waits that start in the window > on-time %, late, open, avg/p50/p90 > print
// I/O: Ctxz with [--from --to --chan --at] (caller) > stdout lines or one JSON document, exit 0
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const evst = @import("st-tick-even.zig"); const repo = @import("ru-tick-repo.zig"); const busi = @import("ru-time-busi.zig"); const vali = @import("ru-tick-vali.zig");
const CF = .{ .week = 7 * busi.DAYZ };
fn secText(ctx2: *ctx3.Ctxz, secz: ?i64) ![]const u8 { return if (secz) |valu| busi.minsText(ctx2.allo, valu * 1000) else "-"; }
fn lineOf(ctx2: *ctx3.Ctxz, stat: repo.Chst) ![]u8 { const pcnt = if (stat.pct_on_time) |valu| try std.fmt.allocPrint(ctx2.allo, "{d}%", .{valu}) else "-"; const targ = if (stat.target_sec) |valu| try std.fmt.allocPrint(ctx2.allo, " | target {d} min", .{@divTrunc(valu, 60)}) else ""; return std.fmt.allocPrint(ctx2.allo, "{s} | waits {d} | answered {d} closed {d} open {d} | on time {d} late {d} ({s}) | avg {s} p50 {s} p90 {s} min{s}", .{ stat.chan, stat.waits, stat.answered, stat.closed, stat.open, stat.on_time, stat.late, pcnt, try secText(ctx2, stat.avg_sec), try secText(ctx2, stat.p50_sec), try secText(ctx2, stat.p90_sec), targ }); }
pub fn runzRepo(ctx2: *ctx3.Ctxz) !u8 { const chan = ctx2.args.chan orelse ""; if (chan.len > 0) _ = try vali.chanFind(chan); const nowz = try ctx3.nowzMill(ctx2); const upto = ctx2.args.upto orelse nowz; const from = ctx2.args.from orelse upto - CF.week; if (from >= upto or upto - from > @as(i64, ctx2.conf.span_days_maxz) * busi.DAYZ) return error.BadWind;
var accu = repo.Accu.init(ctx2.allo, ctx2.conf, from, upto, nowz); if (ctx3.dbHave(ctx2)) { var dbzz = try ctx3.dbOpen(ctx2, .read); defer dbzz.close(); var walk = try evst.walkFrom(&dbzz, chan, 0); defer walk.fini(); while (try walk.next()) |step| try accu.feed(step); } const resu = try accu.done(chan); if (ctx2.args.json) { try ctx3.outz(ctx2, try std.json.Stringify.valueAlloc(ctx2.allo, resu, .{})); return 0; }
try ctx3.outz(ctx2, try std.fmt.allocPrint(ctx2.allo, "repo | {s} to {s} | open-hours clock", .{ try busi.loclText(ctx2.allo, ctx2.conf, from), try busi.loclText(ctx2.allo, ctx2.conf, upto) })); for (resu.chans) |stat| try ctx3.outz(ctx2, try lineOf(ctx2, stat)); if (chan.len == 0) try ctx3.outz(ctx2, try lineOf(ctx2, resu.total)); return 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
