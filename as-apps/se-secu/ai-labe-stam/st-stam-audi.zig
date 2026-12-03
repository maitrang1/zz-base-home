// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Append-only audit log of stamps, no message text inside
// Flo: build one JSON row (sha256 of final text) > rotate if over the cap (move aside) > append at end of file
// I/O: Outz + run id + time (caller) > one ndjson line in the data folder
// ===================================================================
const std = @import("std"); const stam = @import("ru-labl-stam.zig");
const CF = .{ .file = "stam-audi.ndjson", .pref = "stam-audi_", .suff = ".ndjson" };
const Row = struct { ts_ms: i64, run: []const u8, chan: []const u8, kind: []const u8, lang: []const u8, labl: []const u8, act: []const u8, chars: u64, hash: []const u8 };
pub fn rowzMake(allo: std.mem.Allocator, mill: i64, runz: []const u8, outz: stam.Outz) ![]const u8 { var dige: [32]u8 = undefined; std.crypto.hash.sha2.Sha256.hash(outz.text, &dige, .{}); const hexz = std.fmt.bytesToHex(dige, .lower); const row: Row = .{ .ts_ms = mill, .run = runz, .chan = outz.chan, .kind = outz.kind, .lang = outz.lang, .labl = outz.labl, .act = @tagName(outz.act), .chars = outz.chars, .hash = &hexz }; const jsnz = try std.json.Stringify.valueAlloc(allo, row, .{}); return std.fmt.allocPrint(allo, "{s}\n", .{jsnz}); }
fn rotaMove(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, mill: i64) !void { const oldz = try std.fs.path.join(allo, &.{ dirz, CF.file }); const name = try std.fmt.allocPrint(allo, "{s}{d}{s}", .{ CF.pref, mill, CF.suff }); const newz = try std.fs.path.join(allo, &.{ dirz, name }); const cwdz = std.Io.Dir.cwd(); try cwdz.renamePreserve(oldz, cwdz, newz, iozz); }
pub fn appendRow(allo: std.mem.Allocator, iozz: std.Io, dirz: []const u8, capz: u64, mill: i64, line: []const u8) !void { try std.Io.Dir.cwd().createDirPath(iozz, dirz); const path = try std.fs.path.join(allo, &.{ dirz, CF.file }); var file = std.Io.Dir.cwd().createFile(iozz, path, .{ .read = true, .truncate = false }) catch return error.AuditBad; var lenz = file.length(iozz) catch { file.close(iozz); return error.AuditBad; }; if (lenz >= capz) { file.close(iozz); rotaMove(allo, iozz, dirz, mill) catch return error.AuditBad; file = std.Io.Dir.cwd().createFile(iozz, path, .{ .read = true, .truncate = false }) catch return error.AuditBad; lenz = 0; } defer file.close(iozz); file.writePositionalAll(iozz, line, lenz) catch return error.AuditBad; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
