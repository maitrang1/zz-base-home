// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Read-only source: sc-scri-writ current copy (view copy_fina), one row per product + channel
// Flo: open read-only > shape check (schema 1+, query prepares, prof = niche) > Copy rows
// I/O: sc SQLite path + niche (caller) > Copy rows (arena owned); never writes; NoCopy / CopySchema
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
const SQ = .{ .copy = "SELECT prod_priv, prod_publ, chan, vers, sorc, titl, capt, scri FROM copy_fina ORDER BY time_updt, prod_priv, chan;", .meta = "SELECT valu FROM metz WHERE keyz='prof';" };
pub const Copy = struct { priv: []const u8, publ: []const u8, chan: []const u8, vers: i64, sorc: []const u8, titl: []const u8, capt: []const u8, scri: []const u8 };
fn fileHas(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
fn prepOk(dbzz: *sq.Db, sqlz: [:0]const u8) bool { var stm = dbzz.prep(sqlz) catch return false; stm.fini(); return true; }
fn profOk(dbzz: *sq.Db, nich: []const u8) bool { var stm = dbzz.prep(SQ.meta) catch return false; defer stm.fini(); const have = stm.step() catch return false; if (!have) return true; return std.mem.eql(u8, stm.colText(0), nich); }
pub fn copyOpen(iozz: std.Io, path: [:0]const u8, nich: []const u8) !sq.Db { if (!fileHas(iozz, path)) return error.NoCopy; var dbzz = sq.Db.openRo(path) catch return error.NoCopy; errdefer dbzz.close(); const verz = dbzz.verGet() catch return error.CopySchema; if (verz < 1 or !prepOk(&dbzz, SQ.copy) or !profOk(&dbzz, nich)) return error.CopySchema; return dbzz; }
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
pub fn copyList(allo: std.mem.Allocator, dbzz: *sq.Db) ![]const Copy { var stm = try dbzz.prep(SQ.copy); defer stm.fini(); var outp: std.ArrayList(Copy) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try dupe(allo, &stm, 0), .publ = try dupe(allo, &stm, 1), .chan = try dupe(allo, &stm, 2), .vers = stm.colInt(3), .sorc = try dupe(allo, &stm, 4), .titl = try dupe(allo, &stm, 5), .capt = try dupe(allo, &stm, 6), .scri = try dupe(allo, &stm, 7) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
