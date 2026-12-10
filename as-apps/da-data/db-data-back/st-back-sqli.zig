// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Backup log DB access: open + migrate + profile check, add a copy row, a rotation row, a run row; read-only brief and list
// Flo: open > migr STEP > metz.prof = db-data-back > copyAdd (one per DB, right after its copy) / rotaAdd / runzAdd
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-back-schm.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "db-data-back" };
pub const Copy = struct { rowi: i64 = 0, sett: []const u8, rela: []const u8, stat: []const u8, size: i64, msec: i64, note: []const u8 = "", made: i64 };
pub const Brief = struct { okay: i64 = 0, fail: i64 = 0, byte: i64 = 0, rotd: i64 = 0, runz: i64 = 0, last: i64 = 0, last_sett: []const u8 = "", last_okay: i64 = 0, last_fail: i64 = 0 };
pub const Runr = struct { sett: []const u8, foun: usize, okay: usize, fail: usize, skip: usize, byte: u64, rotd: usize };
const SQ = .{ .cadd = "INSERT INTO copz(sett, rela, stat, size, msec, note, time_made) VALUES(?,?,?,?,?,?,?);", .oadd = "INSERT INTO rotz(sett, stat, toto_path, note, time_made) VALUES(?,?,?,?,?);", .radd = "INSERT INTO runz(time_made, sett, foun, okay, fail, skip, byte, rotd) VALUES(?,?,?,?,?,?,?,?);", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.brf1 = "SELECT COALESCE(SUM(stat='okay'), 0), COALESCE(SUM(stat='fail'), 0), COALESCE(SUM(CASE WHEN stat='okay' THEN size ELSE 0 END), 0) FROM copz;", .brf2 = "SELECT COUNT(*) FROM rotz WHERE stat='movd';", .brf3 = "SELECT (SELECT COUNT(*) FROM runz), time_made, sett, okay, fail FROM runz ORDER BY rowi DESC LIMIT 1;", .list = "SELECT rowi, sett, rela, stat, size, msec, note, time_made FROM copz_fina WHERE (?1='' OR stat=?1) LIMIT ?2;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn isText(comptime T: type) bool { return switch (@typeInfo(T)) { .pointer => true, else => false }; }
fn bindAll(stm: *sq.Stmt, args: anytype) !void { inline for (args, 0..) |one, ix| { const T = @TypeOf(one); const at: c_int = ix + 1; if (comptime isText(T)) { try stm.bindText(at, one); } else try stm.bindInt(at, @intCast(one)); } }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn copyAdd(self: *Out, row: Copy) !void { var stm = try self.db.prep(SQ.cadd); defer stm.fini(); try bindAll(&stm, .{ row.sett, row.rela, row.stat, row.size, row.msec, row.note, row.made }); _ = try stm.step(); }
pub fn rotaAdd(self: *Out, sett: []const u8, stat: []const u8, toto: []const u8, note: []const u8, nowz: i64) !void { var stm = try self.db.prep(SQ.oadd); defer stm.fini(); try bindAll(&stm, .{ sett, stat, toto, note, nowz }); _ = try stm.step(); }
pub fn runzAdd(self: *Out, nowz: i64, r: Runr) !void { var stm = try self.db.prep(SQ.radd); defer stm.fini(); try bindAll(&stm, .{ nowz, r.sett, r.foun, r.okay, r.fail, r.skip, r.byte, r.rotd }); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try bindAll(&stm, .{ keyz, valu }); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(allo: std.mem.Allocator, path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) { outp.okay = st1.colInt(0); outp.fail = st1.colInt(1); outp.byte = st1.colInt(2); } var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) outp.rotd = st2.colInt(0);
var st3 = db.prep(SQ.brf3) catch return error.OutSchema; defer st3.fini(); if (try st3.step()) { outp.runz = st3.colInt(0); outp.last = st3.colInt(1); outp.last_sett = try dupe(allo, &st3, 2); outp.last_okay = st3.colInt(3); outp.last_fail = st3.colInt(4); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, stat: []const u8, maxz: u32) ![]const Copy { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ stat, maxz }); var outp: std.ArrayList(Copy) = .empty; while (try stm.step()) try outp.append(allo, .{ .rowi = stm.colInt(0), .sett = try dupe(allo, &stm, 1), .rela = try dupe(allo, &stm, 2), .stat = try dupe(allo, &stm, 3), .size = stm.colInt(4), .msec = stm.colInt(5), .note = try dupe(allo, &stm, 6), .made = stm.colInt(7) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
