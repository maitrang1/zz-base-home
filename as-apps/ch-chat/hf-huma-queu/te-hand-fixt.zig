// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared test helpers: scratch dirs, memory db, sample events
// Flo: tmp dir path > memory db > event insert + ticket rebuild > file checks
// I/O: allocator + TmpDir (tests) > paths, db handles, bools
// ===================================================================
const std = @import("std"); const sche = @import("st-hand-sche.zig"); const sqli = @import("st-hand-sqli.zig"); const evst = @import("st-hand-even.zig");
pub const BASE: i64 = 1796000000000; pub const MINZ: i64 = 60000;
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn rowOf(evid: []const u8, chan: []const u8, cidz: []const u8, kind: []const u8, ownr: []const u8, rsnz: []const u8, ctxz: []const u8, timz: i64) evst.Even { return .{ .seqz = 0, .evid = evid, .chan = chan, .cidz = cidz, .kind = kind, .ownr = ownr, .rsnz = rsnz, .ctxz = ctxz, .timz = timz, .runz = "t", .cret = BASE }; }
pub fn addz(allo: std.mem.Allocator, dbzz: *sqli.Dbzz, evid: []const u8, chan: []const u8, cidz: []const u8, kind: []const u8, ownr: []const u8, rsnz: []const u8, ctxz: []const u8, timz: i64) !void { try evst.insert(dbzz, rowOf(evid, chan, cidz, kind, ownr, rsnz, ctxz, timz)); try evst.handSync(dbzz, allo, chan, cidz); }
pub fn statOf(dbzz: *sqli.Dbzz, chan: []const u8, cidz: []const u8) ![]const u8 { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const hand = try evst.handGet(dbzz, ar.allocator(), chan, cidz) orelse return "none"; return if (std.mem.eql(u8, hand.stat, "none")) "none" else if (std.mem.eql(u8, hand.stat, "open")) "open" else if (std.mem.eql(u8, hand.stat, "take")) "take" else "done"; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
