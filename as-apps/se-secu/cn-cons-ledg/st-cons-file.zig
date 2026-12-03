// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Append-only consent ledger file, never rotated, never rewritten
// Flo: read whole file (empty if missing, refuse over the cap) > append one row at the end
// I/O: data dir + row line (caller) > bytes of the ledger, or one new line on disk
// ===================================================================
const std = @import("std");
const CF = .{ .file = "cons-ledg.ndjson" };
pub fn ledgRead(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, capz: u64) ![]const u8 { const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); const lim: usize = @as(usize, @intCast(@min(capz, std.math.maxInt(u32)))) + 1; return std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(lim)) catch |err3| { if (err3 == error.FileNotFound) return ""; return error.LedgerBad; }; }
pub fn ledgAppend(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, line: []const u8) !void { try std.Io.Dir.cwd().createDirPath(iozz, dirz); const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); var file = std.Io.Dir.cwd().createFile(iozz, path, .{ .read = true, .truncate = false }) catch return error.LedgerBad; defer file.close(iozz); const lenz = file.length(iozz) catch return error.LedgerBad; file.writePositionalAll(iozz, line, lenz) catch return error.LedgerBad; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
