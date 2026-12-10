// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Move log DB access: open + migrate + profile check, add a move row, add a run row; read-only brief and list
// Flo: open > migr STEP > metz.prof = rv-reti-poli > moveAdd (one per file, right after the move) / runzAdd
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-reti-schm.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "rv-reti-poli" };
pub const Move = struct { rowi: i64 = 0, rule: []const u8, stat: []const u8, from: []const u8, toto: []const u8, size: i64, modi: i64, note: []const u8 = "", made: i64 };
pub const Brief = struct { movd: i64 = 0, fail: i64 = 0, byte: i64 = 0, runz: i64 = 0, last: i64 = 0 };
const SQ = .{ .madd = "INSERT INTO movz(rule, stat, from_path, toto_path, size, time_modi, note, time_made) VALUES(?,?,?,?,?,?,?,?);", .radd = "INSERT INTO runz(time_made, rulz, movd, fail, byte) VALUES(?,?,?,?,?);", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.brf1 = "SELECT COALESCE(SUM(stat='movd'), 0), COALESCE(SUM(stat='fail'), 0), COALESCE(SUM(CASE WHEN stat='movd' THEN size ELSE 0 END), 0) FROM movz;", .brf2 = "SELECT COUNT(*), COALESCE(MAX(time_made), 0) FROM runz;", .list = "SELECT rowi, rule, stat, from_path, toto_path, size, time_modi, note, time_made FROM movz_fina WHERE (?1='' OR rule=?1) LIMIT ?2;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn isText(comptime T: type) bool { return switch (@typeInfo(T)) { .pointer => true, else => false }; }
fn bindAll(stm: *sq.Stmt, args: anytype) !void { inline for (args, 0..) |one, ix| { const T = @TypeOf(one); const at: c_int = ix + 1; if (comptime isText(T)) { try stm.bindText(at, one); } else try stm.bindInt(at, @intCast(one)); } }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn moveAdd(self: *Out, row: Move) !void { var stm = try self.db.prep(SQ.madd); defer stm.fini(); try bindAll(&stm, .{ row.rule, row.stat, row.from, row.toto, row.size, row.modi, row.note, row.made }); _ = try stm.step(); }
pub fn runzAdd(self: *Out, nowz: i64, rulz: usize, movd: usize, fail: usize, byte: u64) !void { var stm = try self.db.prep(SQ.radd); defer stm.fini(); try bindAll(&stm, .{ nowz, rulz, movd, fail, byte }); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try bindAll(&stm, .{ keyz, valu }); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) { outp.movd = st1.colInt(0); outp.fail = st1.colInt(1); outp.byte = st1.colInt(2); } var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) { outp.runz = st2.colInt(0); outp.last = st2.colInt(1); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, rule: []const u8, maxz: u32) ![]const Move { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ rule, maxz }); var outp: std.ArrayList(Move) = .empty; while (try stm.step()) try outp.append(allo, .{ .rowi = stm.colInt(0), .rule = try dupe(allo, &stm, 1), .stat = try dupe(allo, &stm, 2), .from = try dupe(allo, &stm, 3), .toto = try dupe(allo, &stm, 4), .size = stm.colInt(5), .modi = stm.colInt(6), .note = try dupe(allo, &stm, 7), .made = stm.colInt(8) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
