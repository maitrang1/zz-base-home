// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick the best car to publish: ready cars in rank order, the first one not posted lately and with its form filled; stage its files
// Flo: pd-prod-data list --redy > per car: unsure? sent lately? > pd-prod-data car (dry-run): miss? > first pass wins > stage: car --live, read media.txt
// I/O: Ctx (conf, partner, tool runner, ledger history) > Resu or Staged; the pick saves nothing, stage writes only pd-prod-data's car folder
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const tool = @import("ru-tool-call.zig"); const pars = @import("ru-cars-pars.zig");
const CF = .{ .daym = 86_400_000, .maxz = 65536, .carz = "carz.txt", .desc = "desc.txt", .medi = "media.txt" };
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, part: cfgz.Part, pdex: []const u8, nich: []const u8, nowz: i64, tool: tool.ToolFn, hist: []const pars.Hist, only: []const u8 = "" };
pub const Skip = struct { code: []const u8, rank: i64, whyz: []const u8 };
pub const Pick = struct { code: []const u8, rank: i64, pric: i64, titl: []const u8, media: i64 };
pub const Resu = struct { nich: []const u8, part: []const u8, sale: i64, scanned: usize, skips: []const Skip, pick: ?Pick = null };
pub const Staged = struct { cars: []const u8, text: []const u8, media: []const u8, price: i64 };
pub fn poolOf(allo: std.mem.Allocator, part: cfgz.Part) ![]const u8 { return std.fmt.allocPrint(allo, "{s}:{s}", .{ part.iden, part.fold }); }
fn histWhy(ctx: Ctx, code: []const u8) !?[]const u8 { var sent: i64 = 0; for (ctx.hist) |one| { if (!std.mem.eql(u8, one.code, code)) continue; if (std.mem.eql(u8, one.stat, "pend")) return "unsure: settle it first"; sent = @max(sent, one.updt); } const days: i64 = ctx.conf.cars_cool_days; if (sent > 0 and days > 0 and ctx.nowz - sent < days * CF.daym) return try std.fmt.allocPrint(ctx.allo, "sent {d} days ago (cooldown {d})", .{ @divFloor(ctx.nowz - sent, CF.daym), days }); return null; }
fn call(ctx: Ctx, argv: []const []const u8, okay: []const u8) !tool.Outp { const outp = ctx.tool(ctx.allo, ctx.iozz, argv, "", ctx.conf.tool_secs, std.fs.path.dirname(ctx.pdex) orelse ".") catch return error.CarsTool; if (std.mem.findScalar(u8, okay, outp.code) == null) return error.CarsTool; return outp; }
fn carWhy(ctx: Ctx, code: []const u8, pool: []const u8, car: *pars.Car) !?[]const u8 { const outp = try call(ctx, &.{ ctx.pdex, "car", code, "--nich", ctx.nich, "--pool", pool, "--json" }, &.{ 0, 3 }); car.* = try pars.carRead(ctx.allo, outp.text); if (car.miss.len > 0) return try std.fmt.allocPrint(ctx.allo, "miss: {s}", .{try std.mem.join(ctx.allo, " ", car.miss)}); if (outp.code == 3) return "pd-prod-data car needs you"; return null; }
pub fn run(ctx: Ctx) !Resu { const pool = try poolOf(ctx.allo, ctx.part); var resu: Resu = .{ .nich = ctx.nich, .part = ctx.part.iden, .sale = 0, .scanned = 0, .skips = &.{} }; var rows: []const pars.Row = &.{};
if (ctx.only.len > 0) { const one = try ctx.allo.alloc(pars.Row, 1); one[0] = .{ .code = ctx.only }; rows = one; } else { const maxs = try std.fmt.allocPrint(ctx.allo, "{d}", .{ctx.conf.cars_scan_maxz}); const outp = try call(ctx, &.{ ctx.pdex, "list", "--nich", ctx.nich, "--max", maxs, "--redy", "--pool", pool, "--json" }, &.{0}); const lst = try pars.listRead(ctx.allo, outp.text); resu.sale = lst.sale; rows = lst.rows; }
var skips: std.ArrayList(Skip) = .empty;
for (rows) |row| { resu.scanned += 1; var car: pars.Car = .{}; const why = (try histWhy(ctx, row.code)) orelse (try carWhy(ctx, row.code, pool, &car)); if (why) |txt| { try skips.append(ctx.allo, .{ .code = row.code, .rank = row.rank, .whyz = txt }); continue; } resu.pick = .{ .code = row.code, .rank = row.rank, .pric = if (row.pric > 0) row.pric else car.price, .titl = row.titl, .media = car.media }; break; }
resu.skips = skips.items; return resu; }
pub fn stage(ctx: Ctx, code: []const u8) !Staged { const pool = try poolOf(ctx.allo, ctx.part); const outp = try call(ctx, &.{ ctx.pdex, "car", code, "--nich", ctx.nich, "--pool", pool, "--live", "--json" }, &.{0}); const car = try pars.carRead(ctx.allo, outp.text); if (!car.saved or car.dir.len == 0) return error.CarsJson;
const list = std.Io.Dir.cwd().readFileAlloc(ctx.iozz, try std.fs.path.join(ctx.allo, &.{ car.dir, CF.medi }), ctx.allo, .limited(CF.maxz)) catch return error.CarsJson; var names: std.ArrayList([]const u8) = .empty; var iter = std.mem.tokenizeAny(u8, list, "\r\n"); while (iter.next()) |line| { const one = std.mem.trim(u8, line, " \t"); if (one.len > 0) try names.append(ctx.allo, one); } if (names.items.len == 0) return error.CarsJson;
return .{ .cars = try std.fs.path.join(ctx.allo, &.{ car.dir, CF.carz }), .text = try std.fs.path.join(ctx.allo, &.{ car.dir, CF.desc }), .media = try std.mem.join(ctx.allo, ",", names.items), .price = car.price }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
