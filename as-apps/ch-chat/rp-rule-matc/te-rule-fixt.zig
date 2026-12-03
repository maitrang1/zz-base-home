// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared test helpers: scratch dirs, memory db, sample rows
// Flo: tmp dir path > memory db > sample rule insert > file checks
// I/O: allocator + TmpDir (tests) > paths, db handles, bools
// ===================================================================
const std = @import("std"); const sche = @import("st-rule-sche.zig"); const sqli = @import("st-rule-sqli.zig"); const rows = @import("st-rule-rows.zig");
pub const BASE: i64 = 1796000000000;
pub fn dirOf(allo: std.mem.Allocator, tmpz: *std.testing.TmpDir) ![]u8 { return std.fmt.allocPrint(allo, ".zig-cache/tmp/{s}", .{tmpz.sub_path}); }
pub fn memo(allo: std.mem.Allocator) !sqli.Dbzz { return sche.memoOpen(allo, .{}); }
pub fn pathZ(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) ![:0]u8 { return std.fmt.allocPrintSentinel(allo, "{s}/{s}", .{ dirz, nmzz }, 0); }
pub fn haveFile(allo: std.mem.Allocator, dirz: []const u8, nmzz: []const u8) bool { const path = std.fmt.allocPrint(allo, "{s}/{s}", .{ dirz, nmzz }) catch return false; defer allo.free(path); _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn reptz(allo: std.mem.Allocator, unit: []const u8, cntz: usize) ![]u8 { var outp: std.ArrayList(u8) = .empty; var indx: usize = 0; while (indx < cntz) : (indx += 1) try outp.appendSlice(allo, unit); return outp.toOwnedSlice(allo); }
pub fn rowOf(rulz: []const u8, chan: []const u8, kwdz: []const u8, prio: i64, body: []const u8, stat: []const u8) rows.Rule { return .{ .keyz = 0, .rulz = rulz, .chan = chan, .intn = rulz, .kwdz = kwdz, .nots = "[]", .prio = prio, .body = body, .repl = "[]", .stat = stat, .verz = 1, .cret = BASE, .updt = BASE }; }
pub fn seed(dbzz: *sqli.Dbzz, rulz: []const u8, chan: []const u8, kwdz: []const u8, prio: i64, body: []const u8, stat: []const u8) !void { try rows.insert(dbzz, rowOf(rulz, chan, kwdz, prio, body, stat)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
