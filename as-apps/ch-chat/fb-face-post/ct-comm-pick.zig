// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The pick command: the best car to publish next, printed only
// Flo: Ctxz > partner > ledger history (read-only) > pick run > lines > exit code
// I/O: Ctxz > stdout (text or JSON); the ledger, Facebook and pd-prod-data files are never changed
// ===================================================================
const std = @import("std"); const ctx3 = @import("ct-ctrl-ctxz.zig"); const cfgz = @import("cf-conf-load.zig"); const pk = @import("ru-pick-main.zig"); const pars = @import("ru-pick-pars.zig"); const st = @import("st-send-sqli.zig"); const tool = @import("ru-tool-call.zig");
fn pf(ctx2: *const ctx3.Ctxz, comptime fmt: []const u8, args: anytype) ![]const u8 { return std.fmt.allocPrint(ctx2.allo, fmt, args); }
fn fileHas(ctx2: *const ctx3.Ctxz, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(ctx2.iozz, path, .{}) catch return false; return true; }
pub fn runzPick(ctx2: *ctx3.Ctxz) !u8 { const part = cfgz.partFind(ctx2.conf, ctx2.args.part) orelse return error.NoPart; const dirz = try ctx3.dirsGet(ctx2, part); var hist: []const pars.Hist = &.{}; if (fileHas(ctx2, dirz.outz)) { var out = try st.Out.openRo(dirz.outz); defer out.close(); hist = try out.hist(ctx2.allo); }
const nich = if (ctx2.args.nich.len > 0) ctx2.args.nich else ctx2.conf.pick_nich; const nowz: i64 = @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()); const r = try pk.run(.{ .allo = ctx2.allo, .iozz = ctx2.iozz, .conf = ctx2.conf, .part = part, .pdex = dirz.pdex, .nich = nich, .nowz = nowz, .tool = tool.run, .hist = hist });
var plai: std.ArrayList(u8) = .empty; try plai.appendSlice(ctx2.allo, try pf(ctx2, "pick | niche {s} | partner {s} | for sale {d} | scanned {d}", .{ r.nich, r.part, r.sale, r.scanned })); const shown = @min(r.skips.len, ctx2.conf.list_maxz); for (r.skips[0..shown]) |one| try plai.appendSlice(ctx2.allo, try pf(ctx2, "\n{s} | rank {d} | skip | {s}", .{ one.code, one.rank, one.whyz })); if (shown < r.skips.len) try plai.appendSlice(ctx2.allo, try pf(ctx2, "\n... {d} more skips (--json lists all)", .{r.skips.len - shown}));
if (r.pick) |one| { try plai.appendSlice(ctx2.allo, try pf(ctx2, "\nPICK {s} | rank {d} | price {d} | {s} | photos {d}\nnext: {s}\nthen: that command prints the fb-face-post mpla line; run it with --rehearse first", .{ one.code, one.rank, one.pric, one.titl, one.media, r.next })); } else try plai.appendSlice(ctx2.allo, "\nnone ready: nothing to pick");
try ctx3.outz(ctx2, try ctx3.jsonOrzz(ctx2, r, plai.items)); return if (r.pick != null) 0 else 4; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
