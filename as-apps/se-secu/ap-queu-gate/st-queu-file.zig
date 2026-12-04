// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Files on disk: the approval ledger and the saved raw actions
// Flo: ledgRead and ledgAppend keep queu-ledg.ndjson > bodyPut saves the raw action once under body/<sha256>.bin > bodyGet reads it back capped
// I/O: data dir (caller) > bytes, rows appended, body files
// ===================================================================
const std = @import("std");
const CF = .{ .file = "queu-ledg.ndjson", .bodz = "body" };
pub fn ledgRead(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, capz: u64) ![]const u8 { const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); const lim: usize = @as(usize, @intCast(@min(capz, std.math.maxInt(u32)))) + 1; const byte = std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(lim)) catch |err3| { if (err3 == error.FileNotFound) return ""; return error.LedgerBad; }; if (byte.len > capz) return error.LedgerBad; return byte; }
pub fn ledgAppend(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, line: []const u8) !void { std.Io.Dir.cwd().createDirPath(iozz, dirz) catch return error.LedgerBad; const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); var file = std.Io.Dir.cwd().createFile(iozz, path, .{ .read = true, .truncate = false }) catch return error.LedgerBad; defer file.close(iozz); const lenz = file.length(iozz) catch return error.LedgerBad; file.writePositionalAll(iozz, line, lenz) catch return error.LedgerBad; }
pub fn bodyRel(allo: std.mem.Allocator, hash: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}/{s}.bin", .{ CF.bodz, hash }); }
pub fn bodyPut(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, hash: []const u8, body: []const u8) ![]const u8 { const rel = try bodyRel(allo, hash); const full = try std.fs.path.join(allo, &.{ dirz, CF.bodz }); std.Io.Dir.cwd().createDirPath(iozz, full) catch return error.LedgerBad; const path = try std.fs.path.join(allo, &.{ dirz, rel }); if (std.Io.Dir.cwd().statFile(iozz, path, .{})) |_| return rel else |_| {} std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = path, .data = body }) catch return error.LedgerBad; return rel; }
pub fn bodyGet(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, hash: []const u8, capz: u32) ?[]const u8 { const rel = bodyRel(allo, hash) catch return null; const path = std.fs.path.join(allo, &.{ dirz, rel }) catch return null; return std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(@as(usize, capz) + 1)) catch null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
