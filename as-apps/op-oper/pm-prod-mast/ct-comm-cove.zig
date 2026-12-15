// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The cove command: AI cover photo per ready product (or one hand pin) > one plain line + one line per product (or JSON); one lock for live writes
// Flo: Ctxz > niche paths > lock run-cove.lock (live; its own file, so a mark or an impo is never held up by the AI wait) > coveRun > format > exit 0, or 1 for a live run whose AI tool is silent or paused, or whose pin failed
// I/O: Ctxz > stdout; our DB changes only with --live; the AI tool is run only by a live cove without --pin
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const lock = @import("ru-lock-main.zig"); const cm = @import("ru-cove-main.zig"); const cs = @import("st-cove-sqli.zig"); const ob = @import("st-prod-sqli.zig"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .lokz = "run-cove.lock" };
fn pf(ctx2: *const ctx3.Ctxz, comptime fmt: []const u8, args: anytype) ![]const u8 { return std.fmt.allocPrint(ctx2.allo, fmt, args); }
pub fn runzCove(ctx2: *ctx3.Ctxz) !u8 { const args = ctx2.args; const dirz = try ctx3.dirsGet(ctx2); var held: ?lock.Lock = null; if (args.live) held = try lock.take(ctx2.allo, ctx2.iozz, dirz.data, CF.lokz); defer if (held) |*hld| hld.release();
const r = try cm.coveRun(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .conf = ctx2.conf, .nich = args.nich, .dirs = dirz, .live = args.live, .maxz = args.maxz orelse 0, .code = args.code, .pin = args.pin, .nowz = std.Io.Clock.real.now(ctx2.iozz).toMilliseconds() });
if (args.ters and !r.paused and !r.silent) { try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, r, try ctx3.terz(ctx2, "cove", .{ .good = r.good, .failed = r.failed }))); return 0; } var plai: std.ArrayList(u8) = .empty; const cost = @as(f64, @floatFromInt(r.cost_u)) / 1000000.0;
try plai.appendSlice(ctx2.allo, try pf(ctx2, "cove | {s} | {s} | due {d} | asked {d} good {d} failed {d} | under 2 photos {d} | calls left today {d} | cost est. ${d:.6} | {s}", .{ r.mode, r.nich, r.due, r.asked, r.good, r.failed, r.few, r.left_today, cost, r.out })); if (r.paused) try plai.appendSlice(ctx2.allo, "\npaused: the AI tool gave no answer in the last hour");
for (r.list) |one| { if (std.mem.eql(u8, one.resu, "would ask")) { try plai.appendSlice(ctx2.allo, try pf(ctx2, "\nwould ask {s}", .{one.publ})); } else if (std.mem.eql(u8, one.resu, "fail")) { try plai.appendSlice(ctx2.allo, try pf(ctx2, "\n{s} | fail | {s}", .{ one.publ, one.whyz })); } else try plai.appendSlice(ctx2.allo, try pf(ctx2, "\n{s} | {s} | {s} | {s}", .{ one.publ, one.resu, one.hash, one.whyz })); }
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, r, plai.items)); return if ((args.live and (r.silent or r.paused)) or (args.pin.len > 0 and r.failed > 0)) 1 else 0; }
// the cover of one product for show: "cover <hash> pin|AI (<why>) at <time>"; a DB older than schema 8 has none
pub fn coveLines(ctx2: *const ctx3.Ctxz, path: [:0]const u8, priv: []const u8) ![]const u8 { var out: ob.Out = .{ .db = try sq.Db.openRo(path) }; defer out.close(); const ver = try out.db.verGet(); if (ver < 8 or ver > ob.STEP.len) return ""; const row = (try cs.coveOf(&out, ctx2.allo, priv)) orelse return try pf(ctx2, "\ncover none yet", .{});
if (row.hash.len == 0) return try pf(ctx2, "\ncover none (last try at {d}: {s})", .{ row.time_made, row.whyz }); return try pf(ctx2, "\ncover {s} {s} ({s}) at {d}", .{ row.hash, if (row.pinz) "pin" else "AI", row.whyz, row.time_made }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
