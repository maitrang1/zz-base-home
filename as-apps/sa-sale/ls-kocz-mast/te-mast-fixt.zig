// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helpers: scratch dirs, memory db, fixed clock
// Flo: tmp dir path under .zig-cache > open memory db > fixed time
// I/O: testing allocator (caller) > paths and open Dbzz; never touches live data
// ===================================================================
const std = @import("std"); const sche = @import("st-mast-sche.zig"); const sqli = @import("st-mast-sqli.zig");
pub const BASE: i64 = 1796000000000;
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn rept(allo: std.mem.Allocator, chrz: u8, cntz: usize) ![]u8 { const buff = try allo.alloc(u8, cntz); @memset(buff, chrz); return buff; }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn writTxt(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8, data: []const u8) !void { const path = try std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }); defer allo.free(path); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = data }); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn evntLine(allo: std.mem.Allocator, idkz: []const u8, kind: []const u8, plat: []const u8, hand: []const u8, timz: i64, extra: []const u8) ![]u8 { return std.fmt.allocPrint(allo, "{{\"idkz\":\"{s}\",\"kind\":\"{s}\",\"plat\":\"{s}\",\"hand\":\"{s}\",\"timz\":{d}{s}}}\n", .{ idkz, kind, plat, hand, timz, extra }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
