// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: View DB access: open + migrate + profile check, replace every person + one run row in one transaction; read-only brief, list, one person
// Flo: open > migr STEP > metz.prof = cm-cust-view > begin > put each > runzAdd > commit or rollback
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-cust-schm.zig"); const mk = @import("ru-cust-make.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "cm-cust-view" };
pub const Brief = struct { both: i64 = 0, part: i64 = 0, zalo: i64 = 0, runz: i64 = 0, last: i64 = 0 };
const COLS = "iden, kind, name, link, part_pubi, part_stat, phon_mask, zalo_acct, zalo_from, zalo_name, msgz, text, phot, thre, dmzz, time_frst, time_last, orde";
const SQ = .{ .put = "INSERT OR REPLACE INTO cust(" ++ COLS ++ ", time_seen) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?11,?12,?13,?14,?15,?16,?17,?18,?19);", .radd = "INSERT INTO runz(time_made, both, part, zalo) VALUES(?,?,?,?);", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.brf = "SELECT both, part, zalo, (SELECT COUNT(*) FROM runz), time_made FROM runz ORDER BY rowi DESC LIMIT 1;", .list = "SELECT " ++ COLS ++ " FROM cust_fina WHERE (?1='' OR kind=?1) LIMIT ?2;", .show = "SELECT " ++ COLS ++ " FROM cust WHERE iden=?1;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn isText(comptime T: type) bool { return switch (@typeInfo(T)) { .pointer => true, else => false }; }
fn bindAll(stm: *sq.Stmt, args: anytype) !void { inline for (args, 0..) |one, ix| { const T = @TypeOf(one); const at: c_int = ix + 1; if (comptime isText(T)) { try stm.bindText(at, one); } else try stm.bindInt(at, @intCast(one)); } }
fn rowOf(allo: std.mem.Allocator, stm: *sq.Stmt) !mk.Cust { return .{ .iden = try dupe(allo, stm, 0), .kind = try dupe(allo, stm, 1), .name = try dupe(allo, stm, 2), .link = try dupe(allo, stm, 3), .part_pubi = try dupe(allo, stm, 4), .part_stat = try dupe(allo, stm, 5), .phon_mask = try dupe(allo, stm, 6), .zalo_acct = try dupe(allo, stm, 7), .zalo_from = try dupe(allo, stm, 8), .zalo_name = try dupe(allo, stm, 9), .msgz = stm.colInt(10), .text = stm.colInt(11), .phot = stm.colInt(12), .thre = stm.colInt(13), .dmzz = stm.colInt(14), .frst = stm.colInt(15), .last = stm.colInt(16), .orde = stm.colInt(17) }; }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
// every person replaced + one run row, all or nothing
pub fn save(self: *Out, rows: []const mk.Cust, nowz: i64, both: usize, part: usize, zalo: usize) !void { try self.db.exec("BEGIN IMMEDIATE;"); errdefer self.db.exec("ROLLBACK;") catch {}; var stm = try self.db.prep(SQ.put); defer stm.fini(); for (rows) |rr| { stm.reset(); try bindAll(&stm, .{ rr.iden, rr.kind, rr.name, rr.link, rr.part_pubi, rr.part_stat, rr.phon_mask, rr.zalo_acct, rr.zalo_from, rr.zalo_name, rr.msgz, rr.text, rr.phot, rr.thre, rr.dmzz, rr.frst, rr.last, rr.orde, nowz }); _ = try stm.step(); } var rad = try self.db.prep(SQ.radd); defer rad.fini(); try bindAll(&rad, .{ nowz, both, part, zalo }); _ = try rad.step(); try self.db.exec("COMMIT;"); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try bindAll(&stm, .{ keyz, valu }); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.brf) catch return error.OutSchema; defer stm.fini(); if (!try stm.step()) return .{}; return .{ .both = stm.colInt(0), .part = stm.colInt(1), .zalo = stm.colInt(2), .runz = stm.colInt(3), .last = stm.colInt(4) }; }
fn rowsOf(allo: std.mem.Allocator, path: [:0]const u8, sqlz: [:0]const u8, args: anytype) ![]const mk.Cust { var db = try roOpen(path); defer db.close(); var stm = db.prep(sqlz) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, args); var outp: std.ArrayList(mk.Cust) = .empty; while (try stm.step()) try outp.append(allo, try rowOf(allo, &stm)); return outp.items; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, kind: []const u8, maxz: u32) ![]const mk.Cust { return rowsOf(allo, path, SQ.list, .{ kind, maxz }); }
pub fn showOf(allo: std.mem.Allocator, path: [:0]const u8, iden: []const u8) ![]const mk.Cust { return rowsOf(allo, path, SQ.show, .{iden}); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
