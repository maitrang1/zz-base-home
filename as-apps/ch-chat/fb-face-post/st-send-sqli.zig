// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: The post ledger: pend before posting, result after
// Flo: open + migrate (or read-only) > find, add, set, list
// I/O: ledger path + rows > SQLite file; OutSchema for a foreign or newer DB
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-send-schm.zig");
pub const Row = struct { keyz: []const u8, chan: []const u8, name: []const u8, url: []const u8, stat: []const u8, note: []const u8, made: i64, updt: i64 };
pub const Brief = struct { sent: i64 = 0, fail: i64 = 0, pend: i64 = 0, skip: i64 = 0, last: i64 = 0 };
const COLS = "keyz, chan, name, url, stat, note, time_made, time_updt";
fn mine(db: *sq.Db) !void { const ver = db.verGet() catch return error.OutSchema; if (ver > schm.STEP.len) return error.OutSchema; var stm = db.prep("SELECT COUNT(*) FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND name<>'send';") catch return error.OutSchema; defer stm.fini(); if (!(stm.step() catch return error.OutSchema) or stm.colInt(0) != 0) return error.OutSchema; }
fn rowRead(allo: std.mem.Allocator, stm: *sq.Stmt) !Row { return .{ .keyz = try allo.dupe(u8, stm.colText(0)), .chan = try allo.dupe(u8, stm.colText(1)), .name = try allo.dupe(u8, stm.colText(2)), .url = try allo.dupe(u8, stm.colText(3)), .stat = try allo.dupe(u8, stm.colText(4)), .note = try allo.dupe(u8, stm.colText(5)), .made = stm.colInt(6), .updt = stm.colInt(7) }; }
fn numz(db: *sq.Db, sqlz: [:0]const u8) !i64 { var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); try mine(&db); db.migr(allo, &schm.STEP) catch return error.OutSchema; return .{ .db = db }; }
pub fn openRo(path: [:0]const u8) !Out { var db = sq.Db.openRo(path) catch return error.OutSchema; errdefer db.close(); try mine(&db); if ((db.verGet() catch 0) == 0) return error.OutSchema; return .{ .db = db }; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn find(self: *Out, allo: std.mem.Allocator, keyz: []const u8) !?Row { var stm = try self.db.prep("SELECT " ++ COLS ++ " FROM send WHERE keyz=?1;"); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return null; return try rowRead(allo, &stm); }
pub fn pendAdd(self: *Out, keyz: []const u8, chan: []const u8, name: []const u8, url: []const u8, nowz: i64) !void { var stm = try self.db.prep("INSERT INTO send(" ++ COLS ++ ") VALUES(?1,?2,?3,?4,'pend','',?5,?5) ON CONFLICT(keyz) DO UPDATE SET stat='pend', note='', time_updt=?5;"); defer stm.fini(); try stm.bindText(1, keyz); try stm.bindText(2, chan); try stm.bindText(3, name); try stm.bindText(4, url); try stm.bindInt(5, nowz); _ = try stm.step(); }
pub fn statSet(self: *Out, keyz: []const u8, stat: []const u8, note: []const u8, nowz: i64) !void { var stm = try self.db.prep("UPDATE send SET stat=?2, note=?3, time_updt=?4 WHERE keyz=?1;"); defer stm.fini(); try stm.bindText(1, keyz); try stm.bindText(2, stat); try stm.bindText(3, note); try stm.bindInt(4, nowz); _ = try stm.step(); }
pub fn pendCount(self: *Out) !i64 { return numz(&self.db, "SELECT COUNT(*) FROM send WHERE stat='pend';"); }
pub fn skipLast(self: *Out) !i64 { return numz(&self.db, "SELECT COALESCE(MAX(time_updt),0) FROM send WHERE stat='skip';"); }
pub fn brief(self: *Out) !Brief { return .{ .sent = try numz(&self.db, "SELECT COUNT(*) FROM send WHERE stat='sent';"), .fail = try numz(&self.db, "SELECT COUNT(*) FROM send WHERE stat='fail';"), .pend = try self.pendCount(), .skip = try numz(&self.db, "SELECT COUNT(*) FROM send WHERE stat='skip';"), .last = try numz(&self.db, "SELECT COALESCE(MAX(time_updt),0) FROM send;") }; }
pub fn list(self: *Out, allo: std.mem.Allocator, stat: []const u8, maxz: u32) ![]const Row { var stm = try self.db.prep("SELECT " ++ COLS ++ " FROM send WHERE ?1='' OR stat=?1 ORDER BY time_updt DESC, keyz LIMIT ?2;"); defer stm.fini(); try stm.bindText(1, stat); try stm.bindInt(2, maxz); var rows: std.ArrayList(Row) = .empty; while (try stm.step()) try rows.append(allo, try rowRead(allo, &stm)); return rows.items; } };
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
