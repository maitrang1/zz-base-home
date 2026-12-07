// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared test helpers: scratch dirs, memory db, sample events
// Flo: tmp dir path > memory db > sample line per kind > file checks
// I/O: allocator + TmpDir (tests) > paths, db handles, Lines, bools
// ===================================================================
const std = @import("std"); const sche = @import("st-link-sche.zig"); const sqli = @import("st-link-sqli.zig"); const vali = @import("ru-link-vali.zig");
pub const BASE: i64 = 1796000000000; pub const MINZ: i64 = 60000; pub const URLZ = "https://pay.payos.vn/web/abc123";
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn ask(evid: []const u8, ord: []const u8, amnt: i64, at: i64) vali.Line { return .{ .evid = evid, .kind = "ask", .ord = ord, .chan = "zalo", .cid = "u1", .amnt = amnt, .desc = "SO 1", .at = at }; }
pub fn link(evid: []const u8, ord: []const u8, code: i64, at: i64) vali.Line { return .{ .evid = evid, .kind = "link", .ord = ord, .url = URLZ, .code = code, .at = at }; }
pub fn paid(evid: []const u8, code: i64, amnt: i64, at: i64) vali.Line { return .{ .evid = evid, .kind = "paid", .code = code, .amnt = amnt, .at = at }; }
pub fn stat(evid: []const u8, kind: []const u8, ord: []const u8, at: i64) vali.Line { return .{ .evid = evid, .kind = kind, .ord = ord, .at = at }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
