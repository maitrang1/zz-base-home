// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the sc-scri-writ DB (read-only): the saved copy of one product on one channel (title, caption, video script), dropped or not: a posted car is live, no longer in sc's scope, and its kept copy is what was listed
// Flo: file there? > open read-only > shape check > one row per product + channel
// I/O: DB path + product id + channel > Copy (arena owned); null DB when the file is missing; ScSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Copy = struct { found: bool = false, titl: []const u8 = "", capt: []const u8 = "", scri: []const u8 = "" };
const SQ = .{ .shap = "SELECT prod_priv, prod_publ, chan, vers, sorc, titl, capt, scri FROM copy LIMIT 0;", .copy = "SELECT titl, capt, scri FROM copy WHERE prod_priv=?1 AND chan=?2;" };
pub fn scOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.ScSchema; errdefer db.close(); var stm = db.prep(SQ.shap) catch return error.ScSchema; stm.fini(); return db; }
pub fn copyOf(allo: std.mem.Allocator, db: *sq.Db, priv: []const u8, chan: []const u8) !Copy { var stm = db.prep(SQ.copy) catch return error.ScSchema; defer stm.fini(); try stm.bindText(1, priv); try stm.bindText(2, chan); if (!try stm.step()) return .{}; return .{ .found = true, .titl = try allo.dupe(u8, stm.colText(0)), .capt = try allo.dupe(u8, stm.colText(1)), .scri = try allo.dupe(u8, stm.colText(2)) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
