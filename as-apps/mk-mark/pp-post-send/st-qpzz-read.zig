// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the qp-post-queu DB (read-only): queue items whose slot time has come (view slot_fina), oldest slot first; how many wait in all
// Flo: file there? > open read-only > shape check > due rows (slot <= now) + slotted count
// I/O: DB path + now > Item rows (arena owned); null when the file is missing; QpSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
// fina = the final labeled text to post; slot = UTC ms when it may go out
pub const Item = struct { priv: []const u8, code: []const u8, chan: []const u8, vers: i64, titl: []const u8, fina: []const u8, slot: i64 };
const SQ = .{ .shap = "SELECT prod_priv, prod_publ, chan, vers, titl, fina, slot FROM slot_fina LIMIT 0;", .dues = "SELECT prod_priv, prod_publ, chan, vers, titl, fina, slot FROM slot_fina WHERE slot <= ?1 ORDER BY slot, prod_priv, chan;", .cntz = "SELECT COUNT(*) FROM slot_fina;" };
pub fn qpOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.QpSchema; errdefer db.close(); var stm = db.prep(SQ.shap) catch return error.QpSchema; stm.fini(); return db; }
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub fn dueList(allo: std.mem.Allocator, db: *sq.Db, nowz: i64) ![]const Item { var stm = db.prep(SQ.dues) catch return error.QpSchema; defer stm.fini(); try stm.bindInt(1, nowz); var outp: std.ArrayList(Item) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try dupe(allo, &stm, 0), .code = try dupe(allo, &stm, 1), .chan = try dupe(allo, &stm, 2), .vers = stm.colInt(3), .titl = try dupe(allo, &stm, 4), .fina = try dupe(allo, &stm, 5), .slot = stm.colInt(6) }); return outp.items; }
pub fn slotCount(db: *sq.Db) !i64 { var stm = db.prep(SQ.cntz) catch return error.QpSchema; defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
