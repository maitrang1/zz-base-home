// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: scratch vault home + git/age mock rules
// Flo: scratch home > secr files + identity + encr/.git + recipients > rule builders for git -C encr > far bundle bytes
// I/O: TmpDir + mock > Fixt {ctxz, paths}; never touches real secr or encr
// ===================================================================
const std = @import("std");
const cx = @import("ct-ctrl-ctxz.zig");
const cfgz = @import("cf-conf-load.zig");
const make = @import("te-ctxz-make.zig");
const mock = @import("te-mock-runn.zig");
const tarz = @import("ut-tarz-pack.zig");
const gitz = @import("ru-vaul-gitz.zig");
const disk = @import("ru-vaul-disk.zig");
pub const AGEH = "age-encryption.org/v1\nCIPHER";
pub const Fixt = struct { allo: std.mem.Allocator, home: []const u8, secr: []const u8, gitd: []const u8, ctxz: cx.Ctxz };
pub fn fileSet(path: []const u8, data: []const u8) !void {
if (std.fs.path.dirname(path)) |parn| try std.Io.Dir.cwd().createDirPath(std.testing.io, parn);
try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = data });
}
pub fn fileGet(allo: std.mem.Allocator, path: []const u8) ?[]u8 { return std.Io.Dir.cwd().readFileAlloc(std.testing.io, path, allo, .limited(1 << 20)) catch null; }
pub fn init(allo: std.mem.Allocator, tmp: *const std.testing.TmpDir, outw: *std.Io.Writer, mck: *mock.Mock, cfgv: cfgz.Conf, live: bool, full: bool) !Fixt {
const home = try make.homeOf(allo, tmp);
var ctxz = make.make(allo, outw, mck, cfgv, home, live, false);
ctxz.ostg = .linux;
const fixt: Fixt = .{ .allo = allo, .home = home, .secr = try gitz.secrRoot(&ctxz), .gitd = try gitz.gitdPath(&ctxz), .ctxz = ctxz };
if (full) {
try fileSet(try gitz.idzzPath(&ctxz), "AGE-SECRET-KEY-FAKE");
try std.Io.Dir.cwd().createDirPath(std.testing.io, try gitz.gitdFile(&ctxz, ".git"));
try fileSet(try gitz.gitdFile(&ctxz, cfgv.vaul_reci_name), "age1pq1fake\n");
}
return fixt;
}
pub fn near(fixt: *const Fixt, rel: []const u8) ![]u8 { return std.fs.path.join(fixt.allo, &.{ fixt.secr, rel }); }
pub fn trsh(fixt: *const Fixt, rel: []const u8) ![]u8 { return std.fs.path.join(fixt.allo, &.{ fixt.home, "trsh", disk.CF.tras, rel }); }
pub fn baseSet(fixt: *const Fixt, pairs: []const [2][]const u8) !void {
var mapz = std.StringHashMap([]const u8).init(fixt.allo);
for (pairs) |pair| try mapz.put(pair[0], try disk.shaHex(fixt.allo, pair[1]));
try disk.baseWrit(fixt.allo, std.testing.io, try gitz.basePath(&fixt.ctxz, gitz.CF.mani), &mapz);
}
pub fn baseGet(fixt: *const Fixt) !std.StringHashMap([]const u8) { return disk.baseRead(fixt.allo, std.testing.io, try gitz.basePath(&fixt.ctxz, gitz.CF.mani)); }
pub fn git(fixt: *const Fixt, args: []const []const u8) ![]const []const u8 { return std.mem.concat(fixt.allo, []const u8, &.{ &.{ "git", "-C", fixt.gitd }, args }); }
pub fn rule(fixt: *const Fixt, args: []const []const u8, code: u8, outz: []const u8) !mock.Rule { return .{ .pref = try git(fixt, args), .code = code, .outz = outz }; }
pub fn tipArg(fixt: *const Fixt, remo: []const u8) ![]const u8 { return std.fmt.allocPrint(fixt.allo, "refs/remotes/{s}/main", .{remo}); }
pub fn bundSpec(fixt: *const Fixt, rev: []const u8) ![]const u8 { return std.fmt.allocPrint(fixt.allo, "{s}:{s}", .{ rev, fixt.ctxz.conf.vaul_bund_name }); }
pub fn partPath(fixt: *const Fixt) ![]const u8 { return std.fmt.allocPrint(fixt.allo, "{s}.part", .{try gitz.gitdFile(&fixt.ctxz, fixt.ctxz.conf.vaul_bund_name)}); }
pub fn encRule(fixt: *const Fixt) !mock.Rule { return .{ .pref = &.{ "age", "-e" }, .make = try partPath(fixt), .mdat = AGEH }; }
pub fn farTar(fixt: *const Fixt, entrs: []const tarz.Entr) ![]u8 { return tarz.pack(fixt.allo, entrs); }
pub fn called(mck: *const mock.Mock, part: []const u8) usize { var cntz: usize = 0; for (mck.call.items) |call| { if (std.mem.indexOf(u8, call, part) != null) cntz += 1; } return cntz; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
