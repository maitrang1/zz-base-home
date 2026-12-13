// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the pm-prod-mast DB (read-only): one product's price and status, and its photo files (paths under the mb-medi-bund data folder), oldest message first
// Flo: file there? > open read-only > shape check > prod row + medi rows
// I/O: DB path + private product id > Prod (arena owned); null DB when the file is missing; PmSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
// pric = pm's public price, prod.pric_publ (whole currency units, 0 = none); file = path under the mb-medi-bund data folder, '/' between parts
pub const Prod = struct { found: bool = false, stat: []const u8 = "", pric: i64 = 0, file: []const []const u8 = &.{} };
const SQ = .{ .shap = "SELECT p.prod_priv, p.stat, p.pric_publ, m.file, m.time_sent FROM prod p, medi m LIMIT 0;", .prod = "SELECT stat, pric_publ FROM prod WHERE prod_priv=?1;", .medi = "SELECT file FROM medi WHERE prod_priv=?1 ORDER BY time_sent, hash;" };
pub fn pmOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.PmSchema; errdefer db.close(); var stm = db.prep(SQ.shap) catch return error.PmSchema; stm.fini(); return db; }
pub fn prodOf(allo: std.mem.Allocator, db: *sq.Db, priv: []const u8) !Prod { var outp: Prod = .{}; { var stm = db.prep(SQ.prod) catch return error.PmSchema; defer stm.fini(); try stm.bindText(1, priv); if (!try stm.step()) return outp; outp.found = true; outp.stat = try allo.dupe(u8, stm.colText(0)); outp.pric = stm.colInt(1); }
var stm = db.prep(SQ.medi) catch return error.PmSchema; defer stm.fini(); try stm.bindText(1, priv); var list: std.ArrayList([]const u8) = .empty; while (try stm.step()) try list.append(allo, try allo.dupe(u8, stm.colText(0))); outp.file = list.items; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
