// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Move one file into the trash: same-drive rename only (never copy + delete), never over an existing file, clash names per sy-sync-rule §4, skip a file that changed since the scan
// Flo: re-stat (same mtime?) > make the target folder > rename that refuses to replace > taken: <name>_<stamp>, then -2, -3 ... > final path
// I/O: source + target paths > final target path; Changed when the file moved on since the scan; rename errors pass up (other drive, busy, denied)
// ===================================================================
const std = @import("std"); const rm = @import("ru-rule-matc.zig");
const CF = .{ .trys = 50 };
fn exists(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{ .follow_symlinks = false }) catch return false; return true; }
pub fn moveOne(allo: std.mem.Allocator, iozz: std.Io, from: []const u8, dest: []const u8, mtim: i64, stamp: []const u8) ![]const u8 { const cwdz = std.Io.Dir.cwd(); const stat = cwdz.statFile(iozz, from, .{ .follow_symlinks = false }) catch return error.Changed; if (stat.kind != .file or stat.mtime.toMilliseconds() != mtim) return error.Changed; try cwdz.createDirPath(iozz, std.fs.path.dirname(dest) orelse return error.BadPath);
var numz: u32 = 0; while (numz < CF.trys) : (numz += 1) { const name = if (numz == 0) dest else try rm.clashName(allo, dest, stamp, numz); cwdz.renamePreserve(from, cwdz, name, iozz) catch |err3| switch (err3) { error.PathAlreadyExists => continue, error.OperationUnsupported => { if (exists(iozz, name)) continue; try cwdz.rename(from, cwdz, name, iozz); return name; }, else => return err3 }; return name; } return error.TooManyClashes; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
