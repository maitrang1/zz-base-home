// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the mb-medi-bund DB (read-only): the photo hashes whose file is still on disk (downloaded, not moved to the trash)
// Flo: file there? > open read-only > shape check > one set of hashes (stat done, time_dele 0)
// I/O: DB path > Set of hashes (arena owned); null DB when the file is missing; MbSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Set = std.StringHashMapUnmanaged(void);
const SQ = .{ .shap = "SELECT hash, stat, time_dele FROM medi LIMIT 0;", .disk = "SELECT DISTINCT hash FROM medi WHERE stat='done' AND time_dele=0;" };
pub fn mbOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.MbSchema; errdefer db.close(); var stm = db.prep(SQ.shap) catch return error.MbSchema; stm.fini(); return db; }
pub fn diskSet(allo: std.mem.Allocator, db: *sq.Db) !Set { var stm = db.prep(SQ.disk) catch return error.MbSchema; defer stm.fini(); var outp: Set = .empty; while (try stm.step()) try outp.put(allo, try allo.dupe(u8, stm.colText(0)), {}); return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
