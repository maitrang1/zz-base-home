// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command revi: AI audit of the car fields, dry-run unless --live
// Flo: guard flags > revi_enab for --live > cars DB path > own lock (live) > open DB > reviRun > one count line (or JSON)
// I/O: aa-conf-main.json + te-text-clea-cars.db (caller paths) > count line on stdout; exit 0 ok, 1 AI failed, 2 off or bad use, 4 DB not ready or locked
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const dirs = @import("cf-dirs-main.zig"); const lock = @import("ru-lock-main.zig"); const rm = @import("ru-revi-main.zig"); const clea = @import("st-clea-sqli.zig"); const cl = @import("ru-revi-call.zig");
const CF = .{ .lokd = "revi", .micro = 1000000.0 };
fn guardz(ctx2: *ctx3.Ctxz) !void { const args = ctx2.args; if (args.text != null or args.inpf != null or args.outf != null or args.cars or args.gatz) return error.BadUsage; }
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
pub fn runzRevi(ctx2: *ctx3.Ctxz) !u8 { try guardz(ctx2); const args = ctx2.args; if (args.live and !ctx2.conf.revi_enab) return error.AiOff; const dirz = try dirs.dirsOf(ctx2.allo, ctx2.conf, builtin.os.tag == .windows, ctx2.home, true); if (!fileHas(ctx2.iozz, dirz.outz)) return error.OutSchema;
const ldir = try std.fs.path.join(ctx2.allo, &.{ dirz.data, CF.lokd }); var held: ?lock.Lock = null; if (args.live) held = try lock.take(ctx2.allo, ctx2.iozz, ldir); defer if (held) |*hld| hld.release();
var out = if (args.live) try clea.Out.open(ctx2.allo, dirz.outz) else clea.Out.openRo(dirz.outz) catch return error.OutSchema; defer out.close(); const now = std.Io.Clock.real.now(ctx2.iozz).toMilliseconds();
const rep = try rm.reviRun(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .out = &out, .outz = dirz.outz, .conf = ctx2.conf, .live = args.live, .now_ms = now, .cwd = ldir, .ask = &cl.ask });
const plai = try std.fmt.allocPrint(ctx2.allo, "{s} | revi | rows {d} cands {d} cache {d} sent {d} fill {d} rej {d} miss {d} fail {d} calls {d}{s} cost {d:.4} | out {s}", .{ if (args.live) "live" else "dry-run", rep.rows, rep.cands, rep.cache, rep.sent, rep.fill, rep.rej, rep.miss, rep.fail, rep.calls, if (rep.capped) " capped" else "", @as(f64, @floatFromInt(rep.cost_u)) / CF.micro, rep.out }); try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, rep, plai)); return if (rep.fail > 0) 1 else 0; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
