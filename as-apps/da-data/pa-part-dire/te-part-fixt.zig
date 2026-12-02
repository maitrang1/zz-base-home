// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helpers: scratch dirs, memory db, fixed clock
// Flo: tmp dir path under .zig-cache > open memory directory db > fixed epoch-based time
// I/O: testing allocator (caller) > paths and open Dbzz; never touches live data
// ===================================================================
const std = @import("std"); const sche = @import("st-part-sche.zig"); const sqli = @import("st-part-sqli.zig"); const intk = @import("id-intk-keyz.zig");
pub const BASE: i64 = intk.CF.epoc + 86400000;
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn rept(allo: std.mem.Allocator, chrz: u8, cntz: usize) ![]u8 { const buff = try allo.alloc(u8, cntz); @memset(buff, chrz); return buff; }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn writTxt(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8, data: []const u8) !void { const path = try std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }); defer allo.free(path); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = data }); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
