// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our output DB: one row per message (latest cleaned version) + a small meta table with the cursor
// Flo: open (WAL, schema 1) > begin > upsert / mark recall / has > set cursor > commit; openRo only reads the meta
// I/O: cleaned rows + cursor (caller) > te-text-clea.db or te-text-clea-cars.db (SQLite, one writer)
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
pub const STEP = [_][:0]const u8{
\\CREATE TABLE clea(acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, rowi INTEGER NOT NULL, vers TEXT NOT NULL, from_iden TEXT NOT NULL, from_name TEXT NOT NULL, time_sent INTEGER NOT NULL, kind TEXT NOT NULL, text_clea TEXT NOT NULL, recl INTEGER NOT NULL, chgd INTEGER NOT NULL, PRIMARY KEY(acct, thre_iden, mess_iden)) WITHOUT ROWID; CREATE INDEX clea_rowi ON clea(rowi); CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
};
const SQ = .{ .ins = "INSERT INTO clea(acct, thre_iden, mess_iden, rowi, vers, from_iden, from_name, time_sent, kind, text_clea, recl, chgd) VALUES(?,?,?,?,?,?,?,?,?,?,0,?) ON CONFLICT(acct, thre_iden, mess_iden) DO UPDATE SET rowi=excluded.rowi, vers=excluded.vers, from_iden=excluded.from_iden, from_name=excluded.from_name, time_sent=excluded.time_sent, kind=excluded.kind, text_clea=excluded.text_clea, recl=0, chgd=excluded.chgd WHERE excluded.rowi > clea.rowi;", .has = "SELECT 1 FROM clea WHERE acct=? AND thre_iden=? AND mess_iden=?;", .rcl = "UPDATE clea SET rowi=?, vers='recl', text_clea='', recl=1, chgd=1 WHERE acct=? AND thre_iden=? AND mess_iden=? AND rowi < ?;", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz(keyz, valu) VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;" };
pub const Row = struct { acct: []const u8, thre: []const u8, mess: []const u8, rowi: i64, vers: []const u8, from_iden: []const u8, from_name: []const u8, time_sent: i64, kind: []const u8, text: []const u8, chgd: bool };
pub const Out = struct { dbzz: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var dbzz = try sq.Db.open(path); errdefer dbzz.close(); try dbzz.migr(allo, &STEP); return .{ .dbzz = dbzz }; }
pub fn openRo(path: [:0]const u8) !Out { var dbzz = try sq.Db.openRo(path); errdefer dbzz.close(); if (try dbzz.verGet() != @as(i64, STEP.len)) return error.SqliOpen; return .{ .dbzz = dbzz }; }
pub fn close(self: *Out) void { self.dbzz.close(); }
pub fn begin(self: *Out) !void { try self.dbzz.exec("BEGIN IMMEDIATE;"); }
pub fn commit(self: *Out) !void { try self.dbzz.exec("COMMIT;"); }
pub fn rollback(self: *Out) void { self.dbzz.exec("ROLLBACK;") catch {}; }
pub fn metGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.dbzz.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return allo.dupe(u8, stm.colText(0)); }
pub fn metSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.dbzz.prep(SQ.mset); defer stm.fini(); try stm.bindText(1, keyz); try stm.bindText(2, valu); _ = try stm.step(); }
pub fn has(self: *Out, row: Row) !bool { var stm = try self.dbzz.prep(SQ.has); defer stm.fini(); try stm.bindText(1, row.acct); try stm.bindText(2, row.thre); try stm.bindText(3, row.mess); return stm.step(); }
pub fn upsert(self: *Out, row: Row) !void { var stm = try self.dbzz.prep(SQ.ins); defer stm.fini(); try stm.bindText(1, row.acct); try stm.bindText(2, row.thre); try stm.bindText(3, row.mess); try stm.bindInt(4, row.rowi); try stm.bindText(5, row.vers); try stm.bindText(6, row.from_iden); try stm.bindText(7, row.from_name); try stm.bindInt(8, row.time_sent); try stm.bindText(9, row.kind); try stm.bindText(10, row.text); try stm.bindInt(11, if (row.chgd) 1 else 0); _ = try stm.step(); }
pub fn reclMark(self: *Out, row: Row) !bool { var stm = try self.dbzz.prep(SQ.rcl); defer stm.fini(); try stm.bindInt(1, row.rowi); try stm.bindText(2, row.acct); try stm.bindText(3, row.thre); try stm.bindText(4, row.mess); try stm.bindInt(5, row.rowi); _ = try stm.step(); return self.dbzz.changes() > 0; }
pub fn count(self: *Out) !i64 { var stm = try self.dbzz.prep("SELECT COUNT(*) FROM clea;"); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
