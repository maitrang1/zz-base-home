// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The scrb command: lock, run, one plain line or JSON
// Flo: partner file + paths > lock (live) > ru-scrb-main > format > exit code (1 = the AI did not answer)
// I/O: Ctxz > stdout; the scrb DB changes only with --live
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const prtz = @import("cf-part-rewr.zig"); const lock = @import("ru-lock-main.zig"); const sc = @import("ru-scrb-main.zig");
const CF = .{ .lokz = "run-scrb.lock", .fail = 1 };
pub fn runzScrb(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; _ = try cfgz.nichFind(ctx2.conf, args.nich); const wind = builtin.os.tag == .windows; const data = try dirs.dataOf(ctx2.allo, ctx2.conf, wind, ctx2.home); const part = try prtz.load(ctx2.allo, ctx2.iozz, data); var pool = ctx2.conf;
// --from beats scrb.pool: the partner file is shared by every device, the flag is one device's choice
const from = if (args.from.len > 0) args.from else part.scrb.pool; if (from.len > 0) try cfgz.poolSet(&pool, from);const join = try dirs.joinOf(ctx2.allo, pool, wind, ctx2.home, args.nich);
var held: ?lock.Lock = null; if (args.live and part.scrb.enab) held = try lock.take(ctx2.allo, ctx2.iozz, data, CF.lokz); defer if (held) |*hld| hld.release(); const r = try sc.scrbRun(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .conf = ctx2.conf, .part = part, .data = data, .join = join, .sort = if (part.scrb.sort) try dirs.sortOf(ctx2.allo, ctx2.conf, wind, ctx2.home, args.nich) else "", .nich = args.nich, .live = args.live, .maxz = args.maxz, .nowz = @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()) });
var plai: []const u8 = if (ctx2.args.ters) (if (!r.on) "scrb off" else try ctx3.terz(ctx2, "scrb", .{ .ok = r.ok, .held = r.held, .failed = r.fail, .waiting = r.pend })) else if (!r.on) try std.fmt.allocPrint(ctx2.allo, "scrb | {s} | off (scrb.enab must be true in the partner's data/aa-conf-main.json)", .{r.nich}) else try std.fmt.allocPrint(ctx2.allo, "{s} | {s} | AI check {s} | waiting {d} | ok {d} | held {d} | AI failed {d}", .{ if (args.live) "live" else "dry-run", r.nich, if (r.ai) "on" else "off", r.pend, r.ok, r.held, r.fail }); if (r.on and r.codes.len > 0) plai = try std.fmt.allocPrint(ctx2.allo, "{s}\n{s}{s}", .{ plai, if (args.live) "held: " else "", try std.mem.join(ctx2.allo, " ", r.codes) }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, r, plai)); return if (r.fail > 0) CF.fail else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
