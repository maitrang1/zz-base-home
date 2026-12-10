// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Board DB access: open + migrate + profile check, load the board, save a row (+ one event on a change), add a run row; read-only brief, list, history
// Flo: open > migr STEP > metz.prof = hb-apps-stat > begin > loadAll / put / runzAdd > commit or rollback
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-stat-schm.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "hb-apps-stat" };
pub const Row = struct { kind: []const u8, name: []const u8, stat: []const u8 = "gren", note: []const u8 = "", sinc: i64 = 0, chek: i64 = 0 };
pub const Evnt = struct { rowi: i64, kind: []const u8, name: []const u8, stat: []const u8, note: []const u8, made: i64 };
pub const Brief = struct { gren: i64 = 0, redz: i64 = 0, gone: i64 = 0, evnt: i64 = 0, runz: i64 = 0, last: i64 = 0 };
const COLS = "kind, name, stat, note, time_sinc, time_chek";
const SQ = .{ .ball = "SELECT " ++ COLS ++ " FROM bord;", .bput = "INSERT INTO bord VALUES(?1,?2,?3,?4,?5,?6) ON CONFLICT(kind, name) DO UPDATE SET stat=?3, note=?4, time_sinc=?5, time_chek=?6;", .eadd = "INSERT INTO evnt(kind, name, stat, note, time_made) VALUES(?,?,?,?,?);", .radd = "INSERT INTO runz(time_made, gren, redz, gone) VALUES(?,?,?,?);", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.cnts = "SELECT stat, COUNT(*) FROM bord GROUP BY stat;", .rcnt = "SELECT (SELECT COUNT(*) FROM evnt), COUNT(*), COALESCE(MAX(time_made), 0) FROM runz;", .list = "SELECT " ++ COLS ++ " FROM bord_fina WHERE (?1='' OR stat=?1) LIMIT ?2;", .show = "SELECT " ++ COLS ++ " FROM bord WHERE name=?1 ORDER BY kind;", .hist = "SELECT rowi, kind, name, stat, note, time_made FROM evnt WHERE name=?1 ORDER BY rowi DESC LIMIT ?2;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn bindAll(stm: *sq.Stmt, args: anytype) !void { inline for (args, 0..) |one, ix| { const T = @TypeOf(one); const at: c_int = ix + 1; if (comptime isText(T)) { try stm.bindText(at, one); } else try stm.bindInt(at, @intCast(one)); } }
fn isText(comptime T: type) bool { return switch (@typeInfo(T)) { .pointer => true, else => false }; }
fn rowOf(allo: std.mem.Allocator, stm: *sq.Stmt) !Row { return .{ .kind = try dupe(allo, stm, 0), .name = try dupe(allo, stm, 1), .stat = try dupe(allo, stm, 2), .note = try dupe(allo, stm, 3), .sinc = stm.colInt(4), .chek = stm.colInt(5) }; }
pub fn keyOf(allo: std.mem.Allocator, kind: []const u8, name: []const u8) ![]const u8 { return std.fmt.allocPrint(allo, "{s}|{s}", .{ kind, name }); }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn begin(self: *Out) !void { try self.db.exec("BEGIN IMMEDIATE;"); }
pub fn commit(self: *Out) !void { try self.db.exec("COMMIT;"); }
pub fn rollback(self: *Out) void { self.db.exec("ROLLBACK;") catch {}; }
pub fn loadAll(self: *Out, allo: std.mem.Allocator) !std.StringArrayHashMapUnmanaged(Row) { var stm = try self.db.prep(SQ.ball); defer stm.fini(); var outp: std.StringArrayHashMapUnmanaged(Row) = .empty; while (try stm.step()) { const one = try rowOf(allo, &stm); try outp.put(allo, try keyOf(allo, one.kind, one.name), one); } return outp; }
// saves the row; a status change also writes one event
pub fn put(self: *Out, row: Row, evnt: bool) !void { var stm = try self.db.prep(SQ.bput); defer stm.fini(); try bindAll(&stm, .{ row.kind, row.name, row.stat, row.note, row.sinc, row.chek }); _ = try stm.step(); if (!evnt) return; var evs = try self.db.prep(SQ.eadd); defer evs.fini(); try bindAll(&evs, .{ row.kind, row.name, row.stat, row.note, row.chek }); _ = try evs.step(); }
pub fn runzAdd(self: *Out, nowz: i64, gren: usize, redz: usize, gone: usize) !void { var stm = try self.db.prep(SQ.radd); defer stm.fini(); try bindAll(&stm, .{ nowz, gren, redz, gone }); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try bindAll(&stm, .{ keyz, valu }); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var stm = db.prep(SQ.cnts) catch return error.OutSchema; defer stm.fini(); while (try stm.step()) { const stat = stm.colText(0); const cnt = stm.colInt(1); if (std.mem.eql(u8, stat, "gren")) outp.gren = cnt else if (std.mem.eql(u8, stat, "redz")) outp.redz = cnt else outp.gone += cnt; } var rcn = db.prep(SQ.rcnt) catch return error.OutSchema; defer rcn.fini(); if (try rcn.step()) { outp.evnt = rcn.colInt(0); outp.runz = rcn.colInt(1); outp.last = rcn.colInt(2); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, stat: []const u8, maxz: u32) ![]const Row { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ stat, maxz }); var outp: std.ArrayList(Row) = .empty; while (try stm.step()) try outp.append(allo, try rowOf(allo, &stm)); return outp.items; }
pub fn showOf(allo: std.mem.Allocator, path: [:0]const u8, name: []const u8) ![]const Row { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.show) catch return error.OutSchema; defer stm.fini(); try stm.bindText(1, name); var outp: std.ArrayList(Row) = .empty; while (try stm.step()) try outp.append(allo, try rowOf(allo, &stm)); return outp.items; }
pub fn histOf(allo: std.mem.Allocator, path: [:0]const u8, name: []const u8, maxz: u32) ![]const Evnt { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.hist) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ name, maxz }); var outp: std.ArrayList(Evnt) = .empty; while (try stm.step()) try outp.append(allo, .{ .rowi = stm.colInt(0), .kind = try dupe(allo, &stm, 1), .name = try dupe(allo, &stm, 2), .stat = try dupe(allo, &stm, 3), .note = try dupe(allo, &stm, 4), .made = stm.colInt(5) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
