// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read the pq-prod-queu DB (read-only): the items ready to post (view redy_fina), oldest first
// Flo: file there? > open read-only > shape check > ready rows
// I/O: DB path > Item rows (arena owned); null when the file is missing; QpSchema when the shape is unknown
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
// fina = the final labeled text to post; made = UTC ms when it joined the queue
pub const Item = struct { priv: []const u8, code: []const u8, chan: []const u8, vers: i64, titl: []const u8, fina: []const u8, made: i64 };
const SQ = .{ .shap = "SELECT prod_priv, prod_publ, chan, vers, titl, fina, time_made FROM redy_fina LIMIT 0;", .dues = "SELECT prod_priv, prod_publ, chan, vers, titl, fina, time_made FROM redy_fina ORDER BY time_made, prod_priv, chan;" };
pub fn qpOpen(iozz: std.Io, path: [:0]const u8) !?sq.Db { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return null; var db = sq.Db.openRo(path) catch return error.QpSchema; errdefer db.close(); var stm = db.prep(SQ.shap) catch return error.QpSchema; stm.fini(); return db; }
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub fn dueList(allo: std.mem.Allocator, db: *sq.Db) ![]const Item { var stm = db.prep(SQ.dues) catch return error.QpSchema; defer stm.fini(); var outp: std.ArrayList(Item) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try dupe(allo, &stm, 0), .code = try dupe(allo, &stm, 1), .chan = try dupe(allo, &stm, 2), .vers = stm.colInt(3), .titl = try dupe(allo, &stm, 4), .fina = try dupe(allo, &stm, 5), .made = stm.colInt(6) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
