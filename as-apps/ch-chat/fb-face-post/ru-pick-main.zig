// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick the best car to publish: rank order, first one that is ready and not posted lately
// Flo: pd-prod-data list > per car: unsure? sent lately? > pd-prod-data car (dry-run): miss? photos? > first pass wins
// I/O: Ctx (conf, partner, tool runner, ledger history) > Resu; nothing is saved, nothing is posted
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tool = @import("ru-tool-call.zig"); const pars = @import("ru-pick-pars.zig");
const CF = .{ .daym = 86_400_000 };
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, part: cfgz.Part, pdex: []const u8, nich: []const u8, nowz: i64, tool: tool.ToolFn, hist: []const pars.Hist };
pub const Skip = struct { code: []const u8, rank: i64, whyz: []const u8 };
pub const Pick = struct { code: []const u8, rank: i64, pric: i64, titl: []const u8, media: i64 };
pub const Resu = struct { nich: []const u8, part: []const u8, sale: i64, scanned: usize, skips: []const Skip, pick: ?Pick = null, next: []const u8 = "" };
pub fn poolOf(allo: std.mem.Allocator, part: cfgz.Part) ![]const u8 { return std.fmt.allocPrint(allo, "{s}:{s}", .{ part.iden, part.fold }); }
fn histWhy(ctx: Ctx, code: []const u8) !?[]const u8 { var sent: i64 = 0; for (ctx.hist) |one| { if (!std.mem.eql(u8, one.code, code)) continue; if (std.mem.eql(u8, one.stat, "pend")) return "unsure: settle it first"; sent = @max(sent, one.updt); } const days: i64 = ctx.conf.pick_cool_days; if (sent > 0 and days > 0 and ctx.nowz - sent < days * CF.daym) return try std.fmt.allocPrint(ctx.allo, "sent {d} days ago (cooldown {d})", .{ @divFloor(ctx.nowz - sent, CF.daym), days }); return null; }
fn call(ctx: Ctx, argv: []const []const u8, okay: []const u8) !tool.Outp { const outp = ctx.tool(ctx.allo, ctx.iozz, argv, "", ctx.conf.tool_secs, std.fs.path.dirname(ctx.pdex) orelse ".") catch return error.PickTool; if (std.mem.findScalar(u8, okay, outp.code) == null) return error.PickTool; return outp; }
fn carWhy(ctx: Ctx, code: []const u8, pool: []const u8, media: *i64) !?[]const u8 { const outp = try call(ctx, &.{ ctx.pdex, "car", code, "--nich", ctx.nich, "--pool", pool, "--json" }, &.{ 0, 3 }); const car = try pars.carRead(ctx.allo, outp.text); media.* = car.media; if (car.miss.len > 0) return try std.fmt.allocPrint(ctx.allo, "miss: {s}", .{try std.mem.join(ctx.allo, " ", car.miss)}); if (outp.code == 3) return "pd-prod-data car needs you"; if (car.media < ctx.conf.pick_phot_minz) return try std.fmt.allocPrint(ctx.allo, "photos {d} (need {d})", .{ car.media, ctx.conf.pick_phot_minz }); return null; }
pub fn run(ctx: Ctx) !Resu { const pool = try poolOf(ctx.allo, ctx.part); const maxs = try std.fmt.allocPrint(ctx.allo, "{d}", .{ctx.conf.pick_scan_maxz}); const outp = try call(ctx, &.{ ctx.pdex, "list", "--nich", ctx.nich, "--max", maxs, "--pool", pool, "--json" }, &.{0}); const lst = try pars.listRead(ctx.allo, outp.text);
var skips: std.ArrayList(Skip) = .empty; var resu: Resu = .{ .nich = ctx.nich, .part = ctx.part.iden, .sale = lst.sale, .scanned = 0, .skips = &.{} };
for (lst.rows) |row| { resu.scanned += 1; var media: i64 = 0; const why = (try histWhy(ctx, row.code)) orelse (try carWhy(ctx, row.code, pool, &media)); if (why) |txt| { try skips.append(ctx.allo, .{ .code = row.code, .rank = row.rank, .whyz = txt }); continue; } resu.pick = .{ .code = row.code, .rank = row.rank, .pric = row.pric, .titl = row.titl, .media = media }; resu.next = try std.fmt.allocPrint(ctx.allo, "{s} car {s} --nich {s} --pool {s} --live", .{ ctx.pdex, row.code, ctx.nich, pool }); break; }
resu.skips = skips.items; return resu; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
