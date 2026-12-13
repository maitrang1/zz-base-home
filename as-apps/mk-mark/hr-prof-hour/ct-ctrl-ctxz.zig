// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared command context: config, folders, clock, output
// Flo: find config beside exe > load > expand ~ in folders > clock (or --now) > print lines to stdout or capture
// I/O: process Init + Args (main) > Ctxz; text out on stdout
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig"); const pexp = @import("ut-path-expa.zig"); const base = @import("nt-vend-base.zig");
const CF = .{ .file = "aa-conf-main.json", .cand = [_][]const u8{ "..", "../..", "." } };
pub const VERS = "0.1.0";
pub const Ctxz = struct { init: std.process.Init, allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, args: targ.Args, dirz: []const u8, secr: []const u8, runz: []const u8, sink: ?*std.ArrayList(u8) = null };
// the installed copy (~/.zz-base-bins) has no config beside it: it looks in the repo app folder instead
fn homeDirz(allo: std.mem.Allocator, dirz: []const u8) []const u8 { if (!std.mem.eql(u8, std.fs.path.basename(dirz), ".zz-base-bins")) return dirz; const home = std.fs.path.dirname(dirz) orelse return dirz; const repo = if (@import("builtin").os.tag == .windows) "E:/zz-base-home" else std.fs.path.join(allo, &.{ home, "zz-base-home" }) catch return dirz; return std.fs.path.join(allo, &.{ repo, "as-apps/mk-mark/hr-prof-hour" }) catch dirz; }
pub fn confFind(allo: std.mem.Allocator, iozz: std.Io, args: targ.Args) !cfgz.Conf { if (args.conf.len > 0) { _ = std.Io.Dir.cwd().statFile(iozz, args.conf, .{}) catch { logz.logz("conf", .erro, "config file not found", args.conf, "check the --conf path"); return error.BadConfig; }; return cfgz.confLoad(allo, iozz, args.conf); } const dirz = homeDirz(allo, std.process.executableDirPathAlloc(iozz, allo) catch "."); for (CF.cand) |rela| { const path = std.fs.path.join(allo, &.{ dirz, rela, CF.file }) catch continue; _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch continue; return cfgz.confLoad(allo, iozz, path); } return .{}; }
pub fn ctxzMake(init: std.process.Init, args: targ.Args) !Ctxz { const allo = init.arena.allocator(); const conf = try confFind(allo, init.io, args); const home = init.environ_map.get("USERPROFILE") orelse init.environ_map.get("HOME") orelse ""; const dirz = pexp.pathExpa(allo, home, cfgz.dataDirz(conf)) catch return error.BadConfig; const secr = pexp.pathExpa(allo, home, conf.secr_loca_main) catch return error.BadConfig; return .{ .init = init, .allo = allo, .iozz = init.io, .conf = conf, .args = args, .dirz = dirz, .secr = secr, .runz = try allo.dupe(u8, logz.traceId()) }; }
pub fn outz(ctx2: *const Ctxz, text: []const u8) !void { const line = try std.fmt.allocPrint(ctx2.allo, "{s}\n", .{text}); if (ctx2.sink) |sink| { try sink.appendSlice(ctx2.allo, line); return; } try std.Io.File.stdout().writeStreamingAll(ctx2.iozz, line); }
pub fn nowzMill(ctx2: *const Ctxz) i64 { if (ctx2.args.nowz) |fixd| return fixd; return @intCast(std.Io.Clock.real.now(ctx2.iozz).toMilliseconds()); }
pub fn vctxOf(ctx2: *const Ctxz) base.Vctx { return .{ .allo = ctx2.allo, .gpaz = ctx2.init.gpa, .iozz = ctx2.iozz, .conf = ctx2.conf, .dirz = ctx2.dirz, .secr = ctx2.secr }; }
pub fn hourPath(ctx2: *const Ctxz) ![]u8 { return std.fs.path.join(ctx2.allo, &.{ ctx2.dirz, ctx2.conf.hour_file_namz }); }
pub fn todayOf(ctx2: *const Ctxz) @import("ut-date-calc.zig").Dayz { return @import("ut-date-calc.zig").locaOf(nowzMill(ctx2), ctx2.conf.zone_offs_mins).dayz; }
pub fn ledgPath(ctx2: *const Ctxz) ![]u8 { return std.fs.path.join(ctx2.allo, &.{ ctx2.dirz, ctx2.conf.ledg_file_namz }); }
pub fn jsonOrzz(ctx2: *const Ctxz, valu: anytype, plai: []const u8) ![]const u8 { if (ctx2.args.json) return std.json.Stringify.valueAlloc(ctx2.allo, valu, .{}); return plai; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
