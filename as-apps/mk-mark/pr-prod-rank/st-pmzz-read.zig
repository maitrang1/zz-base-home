// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the pm-prod-mast DB (read-only): one product's status, name, price, market price, sightings and photo count (view prod_fina)
// Flo: file there? > open read-only > shape check > one row per product id
// I/O: DB path + private product id > Prod (arena owned); null DB when the file is missing; PmSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
// pric / mark = asking / market price (whole currency units, 0 = none); sigh = times the product was seen posted; medi = photos and videos
pub const Prod = struct { found: bool = false, code: []const u8 = "", stat: []const u8 = "", name: []const u8 = "", pric: i64 = 0, mark: i64 = 0, sigh: i64 = 0, medi: i64 = 0 };
const SQ = .{ .shap = "SELECT prod_priv, prod_publ, stat, bran, modl, year, pric, pric_mark, sigh_cntz, medi_cntz FROM prod_fina LIMIT 0;", .prod = "SELECT prod_publ, stat, TRIM(bran || ' ' || modl || ' ' || CASE WHEN year > 0 THEN year ELSE '' END), pric, pric_mark, sigh_cntz, medi_cntz FROM prod_fina WHERE prod_priv=?1;" };
pub fn pmOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.PmSchema; errdefer db.close(); var stm = db.prep(SQ.shap) catch return error.PmSchema; stm.fini(); return db; }
pub fn prodOf(allo: std.mem.Allocator, db: *sq.Db, priv: []const u8) !Prod { var stm = db.prep(SQ.prod) catch return error.PmSchema; defer stm.fini(); try stm.bindText(1, priv); if (!try stm.step()) return .{}; return .{ .found = true, .code = try allo.dupe(u8, stm.colText(0)), .stat = try allo.dupe(u8, stm.colText(1)), .name = try allo.dupe(u8, stm.colText(2)), .pric = stm.colInt(3), .mark = stm.colInt(4), .sigh = stm.colInt(5), .medi = stm.colInt(6) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
