// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Files on disk: the hour-gate ledger
// Flo: ledgRead and ledgAppend keep hour-ledg.ndjson, capped and fail closed
// I/O: data dir (caller) > bytes, rows appended
// ===================================================================
const std = @import("std");
const CF = .{ .file = "hour-ledg.ndjson" };
pub fn ledgRead(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, capz: u64) ![]const u8 { const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); const lim: usize = @as(usize, @intCast(@min(capz, std.math.maxInt(u32)))) + 1; const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(lim)) catch |err3| { if (err3 == error.FileNotFound) return ""; return error.LedgerBad; }; if (byte.len > capz) return error.LedgerBad; return byte; }
pub fn ledgAppend(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, line: []const u8) !void { std.Io.Dir.cwd().createDirPath(iozz, dirz) catch return error.LedgerBad; const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); var file = std.Io.Dir.cwd().createFile(iozz, path, .{ .read = true, .truncate = false }) catch return error.LedgerBad; defer file.close(iozz); const lenz = file.length(iozz) catch return error.LedgerBad; file.writePositionalAll(iozz, line, lenz) catch return error.LedgerBad; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
