// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The look and chek commands: judge the photos with no verdict yet (look), or only count what is waiting (chek)
// Flo: Ctxz > niche check > paths > lock (live) > ru-imgs-main run > plain line (or JSON) > exit code
// I/O: Ctxz > stdout; our DB and the work folder change only with look --live
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const lock = @import("ru-lock-main.zig"); const main = @import("ru-imgs-main.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .lokz = "run-look.lock" };
fn plai(ctx2: *ctx3.Ctxz, sum: main.Sum, mode: []const u8) ![]const u8 { return std.fmt.allocPrint(ctx2.allo, "{s} | AI {s} | cars {d} | photos {d} | judged {d} | to judge {d} | AI calls {d} | ok {d} | doc {d} | hold {d} | silent {d} | lost {d} | over cap {d} | left for next run {d} | car summaries changed {d}", .{ mode, if (sum.ai) "on" else "off", sum.cars, sum.phot, sum.done, sum.todo, sum.calls, sum.ok, sum.doc, sum.hold, sum.silent, sum.lost, sum.capd, sum.left, sum.looks }); }
pub fn runzLook(ctx2: *ctx3.Ctxz) !u8 { if (!cfgz.nichHas(ctx2.conf, ctx2.args.nich)) return error.NoNich; const dirz = try ctx3.dirsGet(ctx2, ctx2.args.nich); const live = ctx2.args.live; if (live and !ctx2.conf.ai_on) return error.AiOff; if (live) try std.Io.Dir.cwd().createDirPath(ctx2.iozz, dirz.data); var held: ?lock.Lock = if (live) try lock.take(ctx2.allo, ctx2.iozz, dirz.data, CF.lokz) else null; defer if (held) |*hld| hld.release();
const sum = try main.run(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .conf = ctx2.conf, .dirz = dirz, .live = live, .maxz = ctx2.args.maxz orelse ctx2.conf.smar.call_maxz, .nowz = ctx3.nowMs(ctx2), .code = ctx2.args.code }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, sum, try plai(ctx2, sum, if (live) "live" else "dry-run (no AI call, nothing saved)"))); return if (sum.silent > 0) 1 else 0; }
pub fn runzChek(ctx2: *ctx3.Ctxz) !u8 { if (!cfgz.nichHas(ctx2.conf, ctx2.args.nich)) return error.NoNich; const dirz = try ctx3.dirsGet(ctx2, ctx2.args.nich); const sum = try main.run(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .conf = ctx2.conf, .dirz = dirz, .live = false, .maxz = std.math.maxInt(usize), .nowz = 0 }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, sum, try plai(ctx2, sum, "chek"))); return if (sum.todo > 0) 3 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
