// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared test helpers: scratch dirs, memory db, sample group/member/post rows, open-hours config
// Flo: tmp dir path > memory db > row builders + inserts > file checks
// I/O: allocator + TmpDir (tests) > paths, db handles, rows, bools
// ===================================================================
const std = @import("std"); const sche = @import("st-grou-sche.zig"); const sqli = @import("st-grou-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const grst = @import("st-grou-grup.zig"); const mbst = @import("st-grou-memb.zig"); const psst = @import("st-grou-post.zig");
// BASE = 2026-11-30 00:53Z = 07:53 at UTC+7; NOON = 12:53 local (inside 8-21)
pub const BASE: i64 = 1796000000000; pub const MINZ: i64 = 60000; pub const HOUR: i64 = 3600000; pub const NOON: i64 = BASE + 5 * HOUR;
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn grup(gidz: []const u8, rule: []const u8) grst.Grup { return .{ .gidz = gidz, .name = "Thợ điện HN", .audi = "work", .acct = "main", .rule = rule, .rulv = if (rule.len > 0) 1 else 0, .runz = "t", .cret = BASE }; }
pub fn addGrup(dbzz: *sqli.Dbzz, gidz: []const u8, rule: []const u8) !void { try grst.insert(dbzz, grup(gidz, rule)); }
pub fn addMemb(dbzz: *sqli.Dbzz, gidz: []const u8, whoz: []const u8, want: []const u8, have: []const u8) !void { try mbst.insert(dbzz, .{ .gidz = gidz, .whoz = whoz, .want = want, .have = have, .runz = "t", .cret = BASE }); }
pub fn addPost(dbzz: *sqli.Dbzz, gidz: []const u8, pidz: []const u8, whnz: i64) !void { try psst.insert(dbzz, .{ .pidz = pidz, .gidz = gidz, .text = "Sale today", .whnz = whnz, .runz = "t", .cret = BASE }); }
// open all day so tests do not depend on the hour they run
pub fn allDay() cfgz.Conf { var conf: cfgz.Conf = .{}; conf.hour_open = 0; conf.hour_shut = 24; return conf; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
