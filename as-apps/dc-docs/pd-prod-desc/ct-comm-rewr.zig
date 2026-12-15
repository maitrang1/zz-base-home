// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The rewr command: lock, run, one plain line or JSON
// Flo: paths > lock (live) > ru-rewr-main > format > exit code (1 = the AI did not answer)
// I/O: Ctxz > stdout; our DB changes only with --live
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const lock = @import("ru-lock-main.zig"); const rw = @import("ru-rewr-main.zig");
const CF = .{ .lokz = "run-rewr.lock", .fail = 1 };
pub fn runzRewr(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const dirz = try ctx3.dirsGet(ctx2); var held: ?lock.Lock = null; if (args.live and ctx2.conf.rewr_call.enab) held = try lock.take(ctx2.allo, ctx2.iozz, dirz.data, CF.lokz); defer if (held) |*hld| hld.release(); const r = try rw.rewrRun(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .dirs = dirz, .conf = ctx2.conf, .nich = args.nich, .appd = ctx3.appDir(ctx2.allo, ctx2.iozz, args), .live = args.live, .maxz = args.maxz, .nowz = @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()) });
var plai: []const u8 = if (ctx2.args.ters) (if (!r.on) "rewr off" else try ctx3.terz(ctx2, "rewr", .{ .done = r.done, .refused = r.bad, .failed = r.fail, .waiting = r.pend })) else if (!r.on) try std.fmt.allocPrint(ctx2.allo, "rewr | {s} | off (rewr_call.enab must be true in the app conf and in the partner's data/aa-conf-main.json)", .{r.nich}) else try std.fmt.allocPrint(ctx2.allo, "{s} | {s} | waiting {d} | rewritten {d} | refused {d} | AI failed {d} | calls today {d}", .{ if (args.live) "live" else "dry-run", r.nich, r.pend, r.done, r.bad, r.fail, r.day }); if (r.on and !args.live and r.codes.len > 0) plai = try std.fmt.allocPrint(ctx2.allo, "{s}\n{s}", .{ plai, try std.mem.join(ctx2.allo, " ", r.codes) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, r, plai)); return if (r.fail > 0) CF.fail else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
