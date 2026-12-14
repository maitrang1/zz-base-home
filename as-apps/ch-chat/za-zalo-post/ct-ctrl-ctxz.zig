// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Command context: config, partner paths, output, clock
// Flo: find config (--conf, else beside the exe or the repo app folder) > expand ~ > partner folder
// I/O: Init + Args > Ctx; lines to stdout
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const cfgz = @import("cf-conf-load.zig"); const targ = @import("ct-ctrl-args.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .file = "aa-conf-main.json", .cand = [_][]const u8{ "..", "../..", "." }, .appz = "as-apps/ch-chat/za-zalo-post", .part = "APPs-zzOWN.com/ch-chat/za-zalo-post" };
pub const Ctx = struct { allo: std.mem.Allocator, iozz: std.Io, conf: cfgz.Conf, args: targ.Args, home: []const u8 };
// the installed copy (~/.zz-base-bins) has no config beside it: it looks in the repo app folder
fn homeDirz(allo: std.mem.Allocator, dirz: []const u8) []const u8 { if (!std.mem.eql(u8, std.fs.path.basename(dirz), ".zz-base-bins")) return dirz; const home = std.fs.path.dirname(dirz) orelse return dirz; const repo = if (builtin.os.tag == .windows) "E:/zz-base-home" else std.fs.path.join(allo, &.{ home, "zz-base-home" }) catch return dirz; return std.fs.path.join(allo, &.{ repo, CF.appz }) catch dirz; }
fn confFind(allo: std.mem.Allocator, iozz: std.Io, path: []const u8) !cfgz.Conf { if (path.len > 0) return cfgz.confLoad(allo, iozz, path); const dirz = homeDirz(allo, std.process.executableDirPathAlloc(iozz, allo) catch "."); for (CF.cand) |rela| { const cand = try std.fs.path.join(allo, &.{ dirz, rela, CF.file }); _ = std.Io.Dir.cwd().statFile(iozz, cand, .{}) catch continue; return cfgz.confLoad(allo, iozz, cand); } return error.BadConfig; }
pub fn make(init: std.process.Init, args: targ.Args) !Ctx { const allo = init.arena.allocator(); const conf = try confFind(allo, init.io, args.conf); const home = init.environ_map.get("USERPROFILE") orelse init.environ_map.get("HOME") orelse ""; return .{ .allo = allo, .iozz = init.io, .conf = conf, .args = args, .home = home }; }
pub fn partDirz(ctx: *const Ctx, part: cfgz.Part) ![]const u8 { const root = pexp.pathExpa(ctx.allo, ctx.home, cfgz.dataDirz(ctx.conf)) catch return error.BadConfig; return std.fs.path.join(ctx.allo, &.{ root, "pn-part-data", part.part_fold, part.part_iden, CF.part }); }
pub fn outbDirz(ctx: *const Ctx) ![]const u8 { const root = pexp.pathExpa(ctx.allo, ctx.home, cfgz.zaloData(ctx.conf)) catch return error.BadConfig; return std.fs.path.join(ctx.allo, &.{ root, "outb" }); }
pub fn joinz(ctx: *const Ctx, dirz: []const u8, name: []const u8) ![:0]const u8 { return ctx.allo.dupeSentinel(u8, try std.fs.path.join(ctx.allo, &.{ dirz, name }), 0); }
pub fn have(ctx: *const Ctx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(ctx.iozz, path, .{}) catch return false; return true; }
pub fn nowMs(ctx: *const Ctx) i64 { return @intCast(std.Io.Clock.real.now(ctx.iozz).toMilliseconds()); }
pub fn outz(ctx: *const Ctx, comptime fmt: []const u8, args: anytype) !void { try std.Io.File.stdout().writeStreamingAll(ctx.iozz, try std.fmt.allocPrint(ctx.allo, fmt ++ "\n", args)); }
pub fn json(ctx: *const Ctx, valu: anytype) !void { try outz(ctx, "{s}", .{try std.json.Stringify.valueAlloc(ctx.allo, valu, .{})}); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
