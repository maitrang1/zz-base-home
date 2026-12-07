// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared test helpers: scratch dirs, memory db, sample lines
// Flo: tmp dir path > memory db > clean sample line > file checks
// I/O: allocator + TmpDir (tests) > paths, db handles, Lines, bools
// ===================================================================
const std = @import("std"); const sche = @import("st-lead-sche.zig"); const sqli = @import("st-lead-sqli.zig"); const vali = @import("ru-lead-vali.zig");
pub const BASE: i64 = 1796000000000; pub const MINZ: i64 = 60000;
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn line(evid: []const u8, src: []const u8, phon: []const u8, mail: []const u8, at: i64) vali.Line { return .{ .evid = evid, .src = src, .tag = "t1", .phon = phon, .mail = mail, .purp = "mark", .word = "I agree", .at = at }; }
pub fn noco(evid: []const u8, phon: []const u8, at: i64) vali.Line { return .{ .evid = evid, .src = "site", .tag = "t2", .name = "Bo", .phon = phon, .at = at }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
