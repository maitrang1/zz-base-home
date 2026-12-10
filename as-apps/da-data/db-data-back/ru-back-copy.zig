// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Back up one live SQLite DB the safe way: VACUUM INTO a .part file (a clean snapshot, works on a busy WAL DB, never a file copy), check it, then give it its real name
// Flo: make the target folder > open source read-only > VACUUM INTO <target>.part-<tag> > integrity_check on the copy = ok? > rename (never over a file) > size
// I/O: source DB path + target path + tag > bytes written; the source is only read; a copy that fails its check stays as .part (evidence, rotated out with its set)
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const CF = .{ .vacu = "VACUUM INTO ?1;", .chek = "PRAGMA integrity_check;" };
pub fn partPath(allo: std.mem.Allocator, dest: []const u8, tag: []const u8) ![:0]const u8 { return std.fmt.allocPrintSentinel(allo, "{s}.part-{s}", .{ dest, tag }, 0); }
fn vacuInto(allo: std.mem.Allocator, from: []const u8, part: []const u8) !void { var db = sq.Db.openRo(try allo.dupeSentinel(u8, from, 0)) catch return error.OpenFail; defer db.close(); var stm = db.prep(CF.vacu) catch return error.CopyFail; defer stm.fini(); try stm.bindText(1, part); _ = stm.step() catch return error.CopyFail; }
// first row of integrity_check is "ok" on a sound file
pub fn chekOk(path: [:0]const u8) bool { var db = sq.Db.openRo(path) catch return false; defer db.close(); var stm = db.prep(CF.chek) catch return false; defer stm.fini(); const rowz = stm.step() catch return false; return rowz and std.mem.eql(u8, stm.colText(0), "ok"); }
pub fn copyOne(allo: std.mem.Allocator, iozz: std.Io, from: []const u8, dest: []const u8, tag: []const u8) !u64 { const cwdz = std.Io.Dir.cwd(); try cwdz.createDirPath(iozz, std.fs.path.dirname(dest) orelse return error.BadPath); const part = try partPath(allo, dest, tag); try vacuInto(allo, from, part); if (!chekOk(part)) return error.BadCheck;
cwdz.renamePreserve(part, cwdz, dest, iozz) catch |err3| switch (err3) { error.PathAlreadyExists => return error.Exists, error.OperationUnsupported => { _ = cwdz.statFile(iozz, dest, .{ .follow_symlinks = false }) catch { try cwdz.rename(part, cwdz, dest, iozz); return (try cwdz.statFile(iozz, dest, .{})).size; }; return error.Exists; }, else => return err3 }; return (try cwdz.statFile(iozz, dest, .{})).size; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
