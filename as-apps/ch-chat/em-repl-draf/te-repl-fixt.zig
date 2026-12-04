// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared test helpers: scratch dirs, memory db, sample items
// Flo: tmp dir path > memory db > item builder + insert > file checks
// I/O: allocator + TmpDir (tests) > paths, db handles, items, bools
// ===================================================================
const std = @import("std"); const sche = @import("st-repl-sche.zig"); const sqli = @import("st-repl-sqli.zig"); const itst = @import("st-repl-item.zig");
pub const BASE: i64 = 1796000000000; pub const MINZ: i64 = 60000; pub const HOUR: i64 = 3600000;
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn chat(evid: []const u8, text: []const u8, timz: i64) itst.Item { return .{ .evid = evid, .kind = "chat", .chan = "msgr", .cidz = "c1", .text = text, .timz = timz, .duez = timz + HOUR, .runz = "t", .cret = timz }; }
pub fn revi(evid: []const u8, star: i64, text: []const u8, timz: i64) itst.Item { return .{ .evid = evid, .kind = "revi", .chan = "gbiz", .cidz = "r1", .text = text, .star = star, .timz = timz, .duez = timz + 24 * HOUR, .runz = "t", .cret = timz }; }
pub fn statOf(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, evid: []const u8) ![]const u8 { const item = try itst.findEvid(dbzz, allo, evid) orelse return "none"; return item.stat; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
