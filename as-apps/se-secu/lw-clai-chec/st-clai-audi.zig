// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Append-only audit log of checks, no checked text inside
// Flo: build one JSON row (sha256 of the checked text) > rotate if over the cap (move aside) > append at end of file
// I/O: run id + time + Verd (caller) > one ndjson line in the data folder
// ===================================================================
const std = @import("std"); const core = @import("ru-clai-core.zig");
const CF = .{ .file = "clai-audi.ndjson", .pref = "clai-audi_", .suff = ".ndjson" };
const Row = struct { ts_ms: i64, run: []const u8, code: []const u8, hitz: usize, byte_coun: u64, hash: []const u8 };
fn openCoun(verd: core.Verd) usize { var coun: usize = 0; for (verd.hitz) |hit| { if (!hit.safe) coun += 1; } return coun; }
pub fn rowzMake(allo: std.mem.Allocator, mill: i64, runz: []const u8, text: []const u8, verd: core.Verd) ![]const u8 { var dige: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(text, &dige, .{}); const hexz = std.fmt.bytesToHex(dige, .lower); const row: Row = .{ .ts_ms = mill, .run = runz, .code = @tagName(verd.code), .hitz = openCoun(verd), .byte_coun = text.len, .hash = &hexz }; const jsnz = try std.json.Stringify.valueAlloc(allo, row, .{}); return std.fmt.allocPrint(allo, "{s}\n", .{jsnz}); }
fn rotaMove(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, mill: i64) !void { const oldz = try std.fs.path.join(allo, &.{ dirz, CF.file }); const name = try std.fmt.allocPrint(allo, "{s}{d}{s}", .{ CF.pref, mill, CF.suff }); const newz = try std.fs.path.join(allo, &.{ dirz, name }); const cwdz = std.Io.Dir.cwd(); try cwdz.renamePreserve(oldz, cwdz, newz, iozz); }
pub fn appendRow(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, capz: u64, mill: i64, line: []const u8) !void { std.Io.Dir.cwd().createDirPath(iozz, dirz) catch return error.AuditBad; const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); var file = std.Io.Dir.cwd().createFile(iozz, path, .{ .read = true, .truncate = false }) catch return error.AuditBad; var lenz = file.length(iozz) catch { file.close(iozz); return error.AuditBad; }; if (lenz >= capz) { file.close(iozz); rotaMove(allo, iozz, dirz, mill) catch return error.AuditBad; file = std.Io.Dir.cwd().createFile(iozz, path, .{ .read = true, .truncate = false }) catch return error.AuditBad; lenz = 0; } defer file.close(iozz); file.writePositionalAll(iozz, line, lenz) catch return error.AuditBad; }
pub fn readAll(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, capz: u64) ![]const u8 { const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); return std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(capz)) catch |err3| { if (err3 == error.FileNotFound) return ""; return error.AuditBad; }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
