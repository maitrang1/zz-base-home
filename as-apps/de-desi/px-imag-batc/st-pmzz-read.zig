// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the pm-prod-mast DB (read-only): the JPEG XL photos each product keeps for good, newest first, one row per photo (hash)
// Flo: file there? > open read-only > shape check > rows (file *.jxl) newest first
// I/O: DB path > Photo list (arena owned); empty list when the file is missing; PmSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const mb = @import("st-mbzz-read.zig");
const SQ = .{ .shap = "SELECT hash, file, time_sent FROM medi LIMIT 0;", .list = "SELECT hash, MIN(file), MAX(time_sent) FROM medi WHERE file LIKE '%.jxl' GROUP BY hash ORDER BY MAX(time_sent) DESC, hash LIMIT ?1;" };
pub fn photoList(allo: std.mem.Allocator, iozz: std.Io, path: [:0]const u8, maxz: u32) ![]const mb.Photo { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return &.{}; var db = sq.Db.openRo(path) catch return error.PmSchema; defer db.close(); var shp = db.prep(SQ.shap) catch return error.PmSchema; shp.fini(); var stm = db.prep(SQ.list) catch return error.PmSchema; defer stm.fini(); try stm.bindInt(1, maxz); var outp: std.ArrayList(mb.Photo) = .empty; while (try stm.step()) try outp.append(allo, .{ .hash = try allo.dupe(u8, stm.colText(0)), .file = try allo.dupe(u8, stm.colText(1)), .sent = stm.colInt(2) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
