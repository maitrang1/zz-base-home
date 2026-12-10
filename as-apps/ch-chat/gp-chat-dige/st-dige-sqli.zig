// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Digest DB access: open + migrate + profile check, save a day row, read the old AI summary, add a run row; read-only brief, list, one day
// Flo: open > migr STEP > metz.prof = gp-chat-dige > begin > aiOld / put / runzAdd > commit or rollback
// I/O: SQLite file (caller path) > rows (arena owned, JSON columns parsed back); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-dige-schm.zig"); const mk = @import("ru-dige-make.zig"); const pm = @import("ru-dige-prom.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "gp-chat-dige" };
pub const Row = struct { day: []const u8, acct: []const u8, thre: []const u8, name: []const u8, busy: bool, dige: mk.Dige, ai: ?pm.Summ = null, ai_whyz: []const u8 = "", made: i64 = 0 };
pub const Brief = struct { days: i64 = 0, rows: i64 = 0, busy: i64 = 0, runz: i64 = 0, last: i64 = 0, last_day: []const u8 = "" };
pub const Old = struct { msgz: i64, ai_text: []const u8 };
const COLS = "day, acct, thre, name, busy, msgz, text, phot, othr, from_cnt, hour, hour_cnt, topf, word, ques, ai_text, ai_whyz, time_made";
const SQ = .{ .dput = "INSERT OR REPLACE INTO dige(" ++ COLS ++ ") VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?11,?12,?13,?14,?15,?16,?17,?18);", .aold = "SELECT msgz, ai_text FROM dige WHERE day=?1 AND acct=?2 AND thre=?3;", .radd = "INSERT INTO runz(day, time_made, chat, busy, ai_okay, ai_fail) VALUES(?,?,?,?,?,?);", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.brf1 = "SELECT COUNT(DISTINCT day), COUNT(*), COALESCE(SUM(busy), 0), COALESCE(MAX(day), '') FROM dige;", .brf2 = "SELECT COUNT(*), COALESCE(MAX(time_made), 0) FROM runz;", .list = "SELECT " ++ COLS ++ " FROM dige_fina LIMIT ?1;", .dayz = "SELECT " ++ COLS ++ " FROM dige_fina WHERE day=?1;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn isText(comptime T: type) bool { return switch (@typeInfo(T)) { .pointer => true, else => false }; }
fn bindAll(stm: *sq.Stmt, args: anytype) !void { inline for (args, 0..) |one, ix| { const T = @TypeOf(one); const at: c_int = ix + 1; if (comptime isText(T)) { try stm.bindText(at, one); } else if (T == bool) { try stm.bindInt(at, @intFromBool(one)); } else try stm.bindInt(at, @intCast(one)); } }
fn jsnOf(allo: std.mem.Allocator, valu: anytype) ![]const u8 { return std.json.Stringify.valueAlloc(allo, valu, .{}); }
fn jsnRead(comptime T: type, allo: std.mem.Allocator, text: []const u8, dflt: T) T { if (text.len == 0) return dflt; return std.json.parseFromSliceLeaky(T, allo, text, .{ .ignore_unknown_fields = true, .allocate = .alloc_always }) catch dflt; }
fn rowOf(allo: std.mem.Allocator, stm: *sq.Stmt) !Row { const aitx = stm.colText(15); return .{ .day = try dupe(allo, stm, 0), .acct = try dupe(allo, stm, 1), .thre = try dupe(allo, stm, 2), .name = try dupe(allo, stm, 3), .busy = stm.colInt(4) != 0, .dige = .{ .msgz = @intCast(stm.colInt(5)), .text = @intCast(stm.colInt(6)), .phot = @intCast(stm.colInt(7)), .othr = @intCast(stm.colInt(8)), .from = @intCast(stm.colInt(9)), .hour = @intCast(stm.colInt(10)), .hcnt = @intCast(stm.colInt(11)), .topf = jsnRead([]const mk.Name, allo, stm.colText(12), &.{}), .word = jsnRead([]const mk.Name, allo, stm.colText(13), &.{}), .ques = jsnRead([]const []const u8, allo, stm.colText(14), &.{}) }, .ai = if (aitx.len > 0) jsnRead(?pm.Summ, allo, aitx, null) else null, .ai_whyz = try dupe(allo, stm, 16), .made = stm.colInt(17) }; }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn begin(self: *Out) !void { try self.db.exec("BEGIN IMMEDIATE;"); }
pub fn commit(self: *Out) !void { try self.db.exec("COMMIT;"); }
pub fn rollback(self: *Out) void { self.db.exec("ROLLBACK;") catch {}; }
// the saved row's message count + AI summary, to skip a new AI call when nothing changed
pub fn aiOld(self: *Out, allo: std.mem.Allocator, day: []const u8, acct: []const u8, thre: []const u8) !?Old { var stm = try self.db.prep(SQ.aold); defer stm.fini(); try bindAll(&stm, .{ day, acct, thre }); if (!try stm.step()) return null; return .{ .msgz = stm.colInt(0), .ai_text = try dupe(allo, &stm, 1) }; }
pub fn put(self: *Out, allo: std.mem.Allocator, row: Row, ai_text: []const u8) !void { var stm = try self.db.prep(SQ.dput); defer stm.fini(); const dd = row.dige; try bindAll(&stm, .{ row.day, row.acct, row.thre, row.name, row.busy, dd.msgz, dd.text, dd.phot, dd.othr, dd.from, dd.hour, dd.hcnt, try jsnOf(allo, dd.topf), try jsnOf(allo, dd.word), try jsnOf(allo, dd.ques), ai_text, row.ai_whyz, row.made }); _ = try stm.step(); }
pub fn runzAdd(self: *Out, day: []const u8, nowz: i64, chat: usize, busy: usize, aiok: usize, aifl: usize) !void { var stm = try self.db.prep(SQ.radd); defer stm.fini(); try bindAll(&stm, .{ day, nowz, chat, busy, aiok, aifl }); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try bindAll(&stm, .{ keyz, valu }); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(allo: std.mem.Allocator, path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) { outp.days = st1.colInt(0); outp.rows = st1.colInt(1); outp.busy = st1.colInt(2); outp.last_day = try dupe(allo, &st1, 3); } var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) { outp.runz = st2.colInt(0); outp.last = st2.colInt(1); } return outp; }
fn rowsOf(allo: std.mem.Allocator, path: [:0]const u8, sqlz: [:0]const u8, args: anytype) ![]const Row { var db = try roOpen(path); defer db.close(); var stm = db.prep(sqlz) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, args); var outp: std.ArrayList(Row) = .empty; while (try stm.step()) try outp.append(allo, try rowOf(allo, &stm)); return outp.items; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, maxz: u32) ![]const Row { return rowsOf(allo, path, SQ.list, .{maxz}); }
pub fn dayRows(allo: std.mem.Allocator, path: [:0]const u8, day: []const u8) ![]const Row { return rowsOf(allo, path, SQ.dayz, .{day}); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
