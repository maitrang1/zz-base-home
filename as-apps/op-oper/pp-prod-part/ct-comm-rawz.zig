// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The raw command: the seller's own words, cleaned, one file per car > plain lines (or JSON); own lock
// Flo: Ctxz > niche check > paths > lock (live) > run > format > exit code
// I/O: Ctxz > stdout; files in data/raw-<niche>/ only with --live
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const lock = @import("ru-lock-main.zig"); const main = @import("ru-rawz-main.zig"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .lokz = "run-raw.lock" };
pub fn runzRawz(ctx2: *ctx3.Ctxz) !u8 { const nich = cfgz.nichGet(ctx2.conf, ctx2.args.nich) orelse return error.NoNich; const dirz = try ctx3.dirsGet(ctx2, ctx2.args.nich); const live = ctx2.args.live; if (live) try std.Io.Dir.cwd().createDirPath(ctx2.iozz, dirz.data); var held: ?lock.Lock = if (live) try lock.take(ctx2.allo, ctx2.iozz, dirz.data, CF.lokz) else null; defer if (held) |*hld| hld.release();
const sum = try main.run(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .conf = ctx2.conf, .dirz = dirz, .nich = nich, .live = live, .maxz = ctx2.args.maxz orelse ctx2.conf.smar.call_maxz });
var plai: std.ArrayList(u8) = .empty; for (sum.list) |one| try plai.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "{s}{s}\n{s}\n", .{ one.code, if (one.check) " | CHECK: may still hold an address" else "", one.text }));
try plai.appendSlice(ctx2.allo, try std.fmt.allocPrint(ctx2.allo, "{s} | AI {s} | cars for sale {d} | already a file {d} | no seller text {d} | new {d} | written {d} | to check {d} | AI silent {d} | left for next run {d}{s}{s}", .{ if (live) "live" else "dry-run (nothing saved, no AI call)", if (sum.ai) "on" else "off", sum.cars, sum.have, sum.none, sum.todo, sum.made, sum.check, sum.fail, sum.left, if (live) " | folder " else "", if (live) sum.fold else "" }));
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, sum, plai.items)); return if (sum.fail > 0) 1 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
