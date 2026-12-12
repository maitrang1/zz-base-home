// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB: open (migrate, niche check), load the copy rows, write a new version (copy + hist + evnt), drop, mark (hash only, no version), meta, read-outs for stat, list, show; rows are never deleted
// Flo: open (newer schema or another niche = OutSchema) > migr STEP > begin > load > put / drop / mark > commit or rollback
// I/O: our SQLite file (or :memory: for a dry-run with no DB yet) > rows; arena-owned text out
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-copy-schm.zig");
pub const STEP = schm.STEP;
pub const Row = struct { priv: []const u8, chan: []const u8, publ: []const u8 = "", stat: []const u8 = "curr", vers: i64 = 0, hash: []const u8 = "", titl: []const u8 = "", capt: []const u8 = "", scri: []const u8 = "", made: i64 = 0, updt: i64 = 0 };
pub const Brief = struct { curr: i64 = 0, drop: i64 = 0, prod: i64 = 0, hist: i64 = 0, evnt: i64 = 0 };
pub const Hist = struct { vers: i64, titl: []const u8, made: i64 };
const COLS = "prod_priv, chan, prod_publ, stat, vers, hash, titl, capt, scri, time_made, time_updt";
const SQ = .{ .call = "SELECT " ++ COLS ++ " FROM copy ORDER BY prod_priv, chan;", .cput = "INSERT INTO copy VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?11) ON CONFLICT(prod_priv, chan) DO UPDATE SET prod_publ=?3, stat=?4, vers=?5, hash=?6, titl=?7, capt=?8, scri=?9, time_updt=?11;", .hadd = "INSERT INTO hist(prod_priv, chan, vers, titl, capt, scri, time_made) VALUES(?,?,?,?,?,?,?);", .eadd = "INSERT INTO evnt(kind, prod_priv, prod_publ, chan, vers, time_made) VALUES(?,?,?,?,?,?);",
.drop = "UPDATE copy SET stat='drop', time_updt=?3 WHERE prod_priv=?1 AND chan=?2;", .mark = "UPDATE copy SET hash=?3, time_updt=?4 WHERE prod_priv=?1 AND chan=?2;", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.brief = "SELECT (SELECT COUNT(*) FROM copy WHERE stat='curr'), (SELECT COUNT(*) FROM copy WHERE stat='drop'), (SELECT COUNT(DISTINCT prod_priv) FROM copy WHERE stat='curr'), (SELECT COUNT(*) FROM hist), (SELECT COUNT(*) FROM evnt);",
.list = "SELECT " ++ COLS ++ " FROM copy WHERE stat='curr' AND (?1='' OR chan=?1) ORDER BY time_updt DESC, prod_publ, chan LIMIT ?2;", .show = "SELECT " ++ COLS ++ " FROM copy WHERE REPLACE(REPLACE(UPPER(prod_publ),'_',''),'-','')=?1 ORDER BY chan;", .hist = "SELECT vers, titl, time_made FROM hist WHERE prod_priv=?1 AND chan=?2 ORDER BY rowi;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn bindAll(stm: *sq.Stmt, args: anytype) !void { inline for (args, 0..) |one, ix| { const T = @TypeOf(one); const at: c_int = ix + 1; if (comptime isText(T)) { try stm.bindText(at, one); } else try stm.bindInt(at, @intCast(one)); } }
fn isText(comptime T: type) bool { return switch (@typeInfo(T)) { .pointer => true, else => false }; }
fn rowOf(allo: std.mem.Allocator, stm: *sq.Stmt) !Row { return .{ .priv = try dupe(allo, stm, 0), .chan = try dupe(allo, stm, 1), .publ = try dupe(allo, stm, 2), .stat = try dupe(allo, stm, 3), .vers = stm.colInt(4), .hash = try dupe(allo, stm, 5), .titl = try dupe(allo, stm, 6), .capt = try dupe(allo, stm, 7), .scri = try dupe(allo, stm, 8), .made = stm.colInt(9), .updt = stm.colInt(10) }; }
pub fn keyOf(allo: std.mem.Allocator, priv: []const u8, chan: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}|{s}", .{ priv, chan }); }
pub const Out = struct { db: sq.Db,
// newer schema than this app or another niche's DB = OutSchema; a fresh DB gets prof = niche
pub fn open(allo: std.mem.Allocator, path: [:0]const u8, nich: []const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", nich); } else if (!std.mem.eql(u8, prof, nich)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn begin(self: *Out) !void { try self.db.exec("BEGIN IMMEDIATE;"); }
pub fn commit(self: *Out) !void { try self.db.exec("COMMIT;"); }
pub fn rollback(self: *Out) void { self.db.exec("ROLLBACK;") catch {}; }
pub fn loadAll(self: *Out, allo: std.mem.Allocator) !std.StringHashMapUnmanaged(Row) { var stm = try self.db.prep(SQ.call); defer stm.fini(); var outp: std.StringHashMapUnmanaged(Row) = .empty; while (try stm.step()) { const row = try rowOf(allo, &stm); try outp.put(allo, try keyOf(allo, row.priv, row.chan), row); } return outp; }
// a new version: the copy row, its history line, one event (copy_new on vers 1, else copy_upd)
pub fn put(self: *Out, row: Row) !void { var stm = try self.db.prep(SQ.cput); defer stm.fini(); try bindAll(&stm, .{ row.priv, row.chan, row.publ, row.stat, row.vers, row.hash, row.titl, row.capt, row.scri, row.made, row.updt }); _ = try stm.step(); var hst = try self.db.prep(SQ.hadd); defer hst.fini(); try bindAll(&hst, .{ row.priv, row.chan, row.vers, row.titl, row.capt, row.scri, row.updt }); _ = try hst.step(); try self.evnt(if (row.vers == 1) "copy_new" else "copy_upd", row.priv, row.publ, row.chan, row.vers, row.updt); }
pub fn drop(self: *Out, row: Row, nowz: i64) !void { var stm = try self.db.prep(SQ.drop); defer stm.fini(); try bindAll(&stm, .{ row.priv, row.chan, nowz }); _ = try stm.step(); try self.evnt("copy_drop", row.priv, row.publ, row.chan, row.vers, nowz); }
// same text, new fingerprint: no new version, no event
pub fn mark(self: *Out, row: Row, nowz: i64) !void { var stm = try self.db.prep(SQ.mark); defer stm.fini(); try bindAll(&stm, .{ row.priv, row.chan, row.hash, nowz }); _ = try stm.step(); }
fn evnt(self: *Out, kind: []const u8, priv: []const u8, publ: []const u8, chan: []const u8, vers: i64, nowz: i64) !void { var stm = try self.db.prep(SQ.eadd); defer stm.fini(); try bindAll(&stm, .{ kind, priv, publ, chan, vers, nowz }); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try bindAll(&stm, .{ keyz, valu }); _ = try stm.step(); } };
// read-outs open the DB read-only; a missing DB is the caller's check
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn rowsOf(allo: std.mem.Allocator, path: [:0]const u8) !std.StringHashMapUnmanaged(Row) { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.call) catch return error.OutSchema; defer stm.fini(); var outp: std.StringHashMapUnmanaged(Row) = .empty; while (try stm.step()) { const row = try rowOf(allo, &stm); try outp.put(allo, try keyOf(allo, row.priv, row.chan), row); } return outp; }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.brief) catch return error.OutSchema; defer stm.fini(); if (!try stm.step()) return .{}; return .{ .curr = stm.colInt(0), .drop = stm.colInt(1), .prod = stm.colInt(2), .hist = stm.colInt(3), .evnt = stm.colInt(4) }; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, chan: []const u8, maxz: u32) ![]const Row { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ chan, maxz }); var outp: std.ArrayList(Row) = .empty; while (try stm.step()) try outp.append(allo, try rowOf(allo, &stm)); return outp.items; }
// code typed any way: case, _ and - ignored
pub fn showOf(allo: std.mem.Allocator, path: [:0]const u8, code: []const u8) ![]const Row { var norm: std.ArrayList(u8) = .empty; for (code) |chr| { if (std.ascii.isAlphanumeric(chr)) try norm.append(allo, std.ascii.toUpper(chr)); } var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.show) catch return error.OutSchema; defer stm.fini(); try stm.bindText(1, norm.items); var outp: std.ArrayList(Row) = .empty; while (try stm.step()) try outp.append(allo, try rowOf(allo, &stm)); return outp.items; }
pub fn histOf(allo: std.mem.Allocator, path: [:0]const u8, priv: []const u8, chan: []const u8) ![]const Hist { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.hist) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ priv, chan }); var outp: std.ArrayList(Hist) = .empty; while (try stm.step()) try outp.append(allo, .{ .vers = stm.colInt(0), .titl = try dupe(allo, &stm, 1), .made = stm.colInt(2) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
