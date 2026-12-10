// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the pm-prod-mast DB (read-only): one product's brand, model and year (view prod_fina), for tags
// Flo: file there? > open read-only > shape check > one row per product id
// I/O: DB path + private product id > Prod (arena owned); null DB when the file is missing; PmSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const Prod = struct { found: bool = false, bran: []const u8 = "", modl: []const u8 = "", year: i64 = 0 };
const SQ = .{ .shap = "SELECT prod_priv, bran, modl, year FROM prod_fina LIMIT 0;", .prod = "SELECT bran, modl, year FROM prod_fina WHERE prod_priv=?1;" };
pub fn pmOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.PmSchema; errdefer db.close(); var stm = db.prep(SQ.shap) catch return error.PmSchema; stm.fini(); return db; }
pub fn prodOf(allo: std.mem.Allocator, db: *sq.Db, priv: []const u8) !Prod { var stm = db.prep(SQ.prod) catch return error.PmSchema; defer stm.fini(); try stm.bindText(1, priv); if (!try stm.step()) return .{}; return .{ .found = true, .bran = try allo.dupe(u8, stm.colText(0)), .modl = try allo.dupe(u8, stm.colText(1)), .year = stm.colInt(2) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
