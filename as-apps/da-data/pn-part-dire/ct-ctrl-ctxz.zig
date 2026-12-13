// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared command context: config, data dir, output, db handles
// Flo: find config beside exe > load > expand ~ in data dir > open the directory db on demand > print lines to stdout
// I/O: process Init + Args (main) > Ctxz; text out on stdout
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig"); const pexp = @import("ut-path-expa.zig"); const sqli = @import("st-part-sqli.zig"); const sche = @import("st-part-sche.zig"); const rows = @import("st-part-rows.zig"); const intk = @import("id-intk-keyz.zig");
const CF = .{ .file = "aa-conf-main.json", .cand = [_][]const u8{ "..", "../..", "." } };
pub const VERS = "0.1.0";
pub const How = enum { read, live, dry };
pub const Ctxz = struct { init: std.process.Init, allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, args: targ.Args, dirz: []const u8, home: []const u8, runz: []const u8, sink: ?*std.ArrayList(u8) = null, gene: intk.Gene = .{} };
pub const Pout = struct { pubi: []const u8, fold: []const u8, mail: []const u8, full_name: []const u8, phon: []const u8, meta: std.json.Value, stat: []const u8, host: []const u8, ver: i64, created_ms: i64, updated_ms: i64 };
// the installed copy (~/.zz-base-bins) has no config beside it: it looks in the repo app folder instead
fn homeDirz(allo: std.mem.Allocator, dirz: []const u8) []const u8 { if (!std.mem.eql(u8, std.fs.path.basename(dirz), ".zz-base-bins")) return dirz; const home = std.fs.path.dirname(dirz) orelse return dirz; const repo = if (@import("builtin").os.tag == .windows) "E:/zz-base-home" else std.fs.path.join(allo, &.{ home, "zz-base-home" }) catch return dirz; return std.fs.path.join(allo, &.{ repo, "as-apps/da-data/pn-part-dire" }) catch dirz; }
pub fn confFind(allo: std.mem.Allocator, iozz: std.Io, args: targ.Args) !cfgz.Conf { if (args.conf.len > 0) { _ = std.Io.Dir.cwd().statFile(iozz, args.conf, .{}) catch { logz.logz("conf", .erro, "config file not found", args.conf, "check the --conf path"); return error.BadConfig; }; return cfgz.confLoad(allo, iozz, args.conf); } const dirz = homeDirz(allo, std.process.executableDirPathAlloc(iozz, allo) catch "."); for (CF.cand) |rela| { const path = std.fs.path.join(allo, &.{ dirz, rela, CF.file }) catch continue; _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch continue; return cfgz.confLoad(allo, iozz, path); } return .{}; }
pub fn ctxzMake(init: std.process.Init, args: targ.Args) !Ctxz { const allo = init.arena.allocator(); const conf = try confFind(allo, init.io, args); const home = init.environ_map.get("USERPROFILE") orelse init.environ_map.get("HOME") orelse ""; const dirz = pexp.pathExpa(allo, home, cfgz.dataDirz(conf)) catch return error.BadConfig; return .{ .init = init, .allo = allo, .iozz = init.io, .conf = conf, .args = args, .dirz = dirz, .home = home, .runz = try allo.dupe(u8, logz.traceId()) }; }
pub fn outz(ctx2: *const Ctxz, text: []const u8) !void { const line = try std.fmt.allocPrint(ctx2.allo, "{s}\n", .{text}); if (ctx2.sink) |sink| { try sink.appendSlice(ctx2.allo, line); return; } try std.Io.File.stdout().writeStreamingAll(ctx2.iozz, line); }
pub fn nowzMill(ctx2: *const Ctxz) i64 { return @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()); }
pub fn dbPath(ctx2: *const Ctxz) ![:0]u8 { const full = try std.fs.path.join(ctx2.allo, &.{ ctx2.dirz, sche.CF.dire }); return ctx2.allo.dupeSentinel(u8, full, 0); }
pub fn dbHave(ctx2: *const Ctxz) bool { const path = dbPath(ctx2) catch return false; _ = std.Io.Dir.cwd().statFile(ctx2.iozz, path, .{}) catch return false; return true; }
pub fn trshPath(ctx2: *const Ctxz) ![]u8 { return pexp.pathExpa(ctx2.allo, ctx2.home, cfgz.trshDirz(ctx2.conf)) catch return error.BadConfig; }
pub fn dbOpen(ctx2: *const Ctxz, how: How) !sqli.Dbzz { if (how == .read) return sche.direOpen(ctx2.allo, try dbPath(ctx2), true, ctx2.conf); if (how == .dry and !dbHave(ctx2)) return sche.memoOpen(ctx2.allo, ctx2.conf); try std.Io.Dir.cwd().createDirPath(ctx2.iozz, ctx2.dirz); return sche.direOpen(ctx2.allo, try dbPath(ctx2), false, ctx2.conf); }
pub fn jsonOrzz(ctx2: *const Ctxz, valu: anytype, plai: []const u8) ![]const u8 { if (ctx2.args.json) return std.json.Stringify.valueAlloc(ctx2.allo, valu, .{}); return plai; }
pub fn poutMake(allo: std.mem.Allocator, part: rows.Part) !Pout { const meta = std.json.parseFromSliceLeaky(std.json.Value, allo, part.meta, .{}) catch std.json.Value{ .object = .empty }; return .{ .pubi = part.pubi, .fold = part.fold, .mail = part.emal, .full_name = part.name, .phon = part.phon, .meta = meta, .stat = part.stat, .host = part.host, .ver = part.verz, .created_ms = part.cret, .updated_ms = part.updt }; }
pub fn partLine(allo: std.mem.Allocator, part: rows.Part) ![]const u8 { return std.fmt.allocPrint(allo, "{s} | {s} | {s} | v{d} | {s}", .{ if (part.name.len == 0) "-" else part.name, part.emal, part.stat, part.verz, part.pubi }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
