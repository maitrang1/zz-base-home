// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared test helpers: scratch dirs, memory db, sample events
// Flo: tmp dir path > memory db > event insert + chat rebuild > file checks
// I/O: allocator + TmpDir (tests) > paths, db handles, bools
// ===================================================================
const std = @import("std"); const sche = @import("st-tick-sche.zig"); const sqli = @import("st-tick-sqli.zig"); const evst = @import("st-tick-even.zig");
pub const BASE: i64 = 1796000000000; pub const MINZ: i64 = 60000;
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn rowOf(evid: []const u8, chan: []const u8, cidz: []const u8, kind: []const u8, whoz: []const u8, timz: i64) evst.Even { return .{ .seqz = 0, .evid = evid, .chan = chan, .cidz = cidz, .kind = kind, .whoz = whoz, .timz = timz, .runz = "t", .cret = BASE }; }
pub fn addz(dbzz: *sqli.Dbzz, evid: []const u8, chan: []const u8, cidz: []const u8, kind: []const u8, whoz: []const u8, timz: i64, bott: bool) !void { try evst.insert(dbzz, rowOf(evid, chan, cidz, kind, whoz, timz)); try evst.chatSync(dbzz, chan, cidz, bott); }
pub fn waitOf(dbzz: *sqli.Dbzz, chan: []const u8, cidz: []const u8) !i64 { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const chat = try evst.chatGet(dbzz, ar.allocator(), chan, cidz) orelse return -1; return chat.wait; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
