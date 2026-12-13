// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The desc command: sale text for one partner's cars > plain line (or JSON); its own lock, so the 4-minute runz is not blocked
// Flo: Ctxz > niche check > paths > lock (live) > run > format > exit code
// I/O: Ctxz > stdout; our DB and desc-<niche>.txt change only with --live
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const lock = @import("ru-lock-main.zig"); const main = @import("ru-desc-main.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .lokz = "run-desc.lock" };
pub fn runzDesc(ctx2: *ctx3.Ctxz) !u8 { const nich = cfgz.nichGet(ctx2.conf, ctx2.args.nich) orelse return error.NoNich; const dirz = try ctx3.dirsGet(ctx2, ctx2.args.nich); const live = ctx2.args.live; if (live) try std.Io.Dir.cwd().createDirPath(ctx2.iozz, dirz.data); var held: ?lock.Lock = if (live) try lock.take(ctx2.allo, ctx2.iozz, dirz.data, CF.lokz) else null; defer if (held) |*hld| hld.release();
const sum = try main.run(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .conf = ctx2.conf, .dirz = dirz, .nich = nich, .live = live, .maxz = ctx2.args.maxz orelse ctx2.conf.smar.call_maxz, .nowz = @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()) });
const plai = try std.fmt.allocPrint(ctx2.allo, "{s} | AI {s} | cars {d} | no copy {d} | unchanged {d} | new or changed {d} | written by AI {d} | source wording {d} | AI silent {d} | left for next run {d}{s}{s}", .{ if (live) "live" else "dry-run (nothing saved, no AI call)", if (sum.ai) "on" else "off", sum.cars, sum.none, sum.same, sum.todo, sum.made, sum.orig, sum.fail, sum.left, if (live) " | file " else "", if (live) sum.file else "" });
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, sum, plai)); return if (sum.fail > 0) 1 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
