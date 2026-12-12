// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the pm-prod-mast DB (read-only): the products marked live and since when, then per product its name, model key, public price, market price, photo count (view prod_fina) and its last price change (table pric)
// Flo: file there? > open read-only > shape check > live list > one row per product id > its two newest public prices
// I/O: DB path > Live rows; + private product id > Prod (arena owned); null DB when the file is missing; PmSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
// pric = the price buyers see (never the asking price), mark = market price (whole units, 0 = none); medi = photos and videos; prev / chng = the public price before the last change and when it changed (0 = never)
// name = brand model year, or the public code when a product has neither brand nor model (never the post text: it can hold a phone or a private price); kind = brand|model in lower case, "" when no model
// since = when the product was marked live (prod.time_stat: the last status change)
pub const Live = struct { priv: []const u8, since: i64 };
pub const Prod = struct { found: bool = false, code: []const u8 = "", name: []const u8 = "", kind: []const u8 = "", pric: i64 = 0, mark: i64 = 0, medi: i64 = 0, prev: i64 = 0, chng: i64 = 0 };
const SQ = .{ .shap = "SELECT prod_priv, prod_publ, stat, time_stat, bran, modl, year, pric_publ, pric_mark, medi_cntz FROM prod_fina LIMIT 0;", .live = "SELECT prod_priv, time_stat FROM prod_fina WHERE stat='live' ORDER BY prod_priv;",.shp2 = "SELECT prod_priv, pric, time_made, kind, rowi FROM pric LIMIT 0;", .prod = "SELECT prod_publ, CASE WHEN bran='' AND modl='' THEN prod_publ ELSE TRIM(bran || ' ' || modl || ' ' || CASE WHEN year > 0 THEN year ELSE '' END) END, CASE WHEN modl='' THEN '' ELSE LOWER(bran || '|' || modl) END, pric_publ, pric_mark, medi_cntz FROM prod_fina WHERE prod_priv=?1;", .hist = "SELECT pric, time_made FROM pric WHERE prod_priv=?1 AND kind='publ' ORDER BY rowi DESC LIMIT 2;" };
pub fn pmOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.PmSchema; errdefer db.close(); for ([_][:0]const u8{ SQ.shap, SQ.shp2 }) |sqlz| { var stm = db.prep(sqlz) catch return error.PmSchema; stm.fini(); } return db; }
pub fn liveList(allo: std.mem.Allocator, db: *sq.Db) ![]const Live { var stm = db.prep(SQ.live) catch return error.PmSchema; defer stm.fini(); var outp: std.ArrayList(Live) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try allo.dupe(u8, stm.colText(0)), .since = stm.colInt(1) }); return outp.items; }
pub fn prodOf(allo: std.mem.Allocator, db: *sq.Db, priv: []const u8) !Prod { var stm = db.prep(SQ.prod) catch return error.PmSchema; defer stm.fini(); try stm.bindText(1, priv); if (!try stm.step()) return .{}; var outp: Prod = .{ .found = true, .code = try allo.dupe(u8, stm.colText(0)), .name = try allo.dupe(u8, stm.colText(1)), .kind = try allo.dupe(u8, stm.colText(2)), .pric = stm.colInt(3), .mark = stm.colInt(4), .medi = stm.colInt(5) };
var hst = db.prep(SQ.hist) catch return error.PmSchema; defer hst.fini(); try hst.bindText(1, priv); if (try hst.step()) { const when = hst.colInt(1); if (try hst.step()) { outp.prev = hst.colInt(0); outp.chng = when; } } return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
