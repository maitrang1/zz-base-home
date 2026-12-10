// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the mb-medi-bund DB (read-only): the downloaded JPEG XL photos, newest first, one row per photo (hash)
// Flo: file there? > open read-only > shape check > rows (done, not trashed, image/jxl) newest first
// I/O: DB path > Photo list (arena owned); empty list when the file is missing; MbSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
// file = path relative to the mb-medi-bund data folder; sent = when the Zalo message was sent (ms)
pub const Photo = struct { hash: []const u8, file: []const u8, sent: i64 };
const SQ = .{ .shap = "SELECT hash, file, time_sent, mime, stat, time_dele FROM medi LIMIT 0;", .list = "SELECT hash, MIN(file), MAX(time_sent) FROM medi WHERE stat='done' AND time_dele=0 AND mime='image/jxl' GROUP BY hash ORDER BY MAX(time_sent) DESC, hash LIMIT ?1;" };
pub fn photoList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8, maxz: u32) ![]const Photo { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return &.{}; var db = sq.Db.openRo(path) catch return error.MbSchema; defer db.close(); var shp = db.prep(SQ.shap) catch return error.MbSchema; shp.fini(); var stm = db.prep(SQ.list) catch return error.MbSchema; defer stm.fini(); try stm.bindInt(1, maxz); var outp: std.ArrayList(Photo) = .empty; while (try stm.step()) try outp.append(allo, .{ .hash = try allo.dupe(u8, stm.colText(0)), .file = try allo.dupe(u8, stm.colText(1)), .sent = stm.colInt(2) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
