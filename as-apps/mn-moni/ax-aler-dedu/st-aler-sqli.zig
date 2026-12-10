// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Alert DB access: open + migrate + profile check, incidents (find open, add, save, open list), alerts (add, open alert still waiting, set, release due), cursor in metz; read-only brief, list, show
// Flo: open > migr STEP > metz.prof = ax-aler-dedu > begin > reads / writes > commit or rollback
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-aler-schm.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "ax-aler-dedu" };
pub const Incd = struct { iden: i64 = 0, kind: []const u8, name: []const u8, stat: []const u8 = "open", note: []const u8 = "", hits: i64 = 1, esca: i64 = 0, open: i64 = 0, last: i64 = 0, clos: i64 = 0 };
pub const Aler = struct { rowi: i64, incd: i64, kind: []const u8, text: []const u8, stat: []const u8, made: i64, due: i64 };
pub const Brief = struct { open: i64 = 0, clos: i64 = 0, wait: i64 = 0, redy: i64 = 0, skip: i64 = 0, curs: i64 = 0 };
const ICOL = "iden, kind, name, stat, note, hits, esca, time_open, time_last, time_clos";
const ACOL = "rowi, incd, kind, text, stat, time_made, time_due";
const SQ = .{ .ifnd = "SELECT " ++ ICOL ++ " FROM incd WHERE kind=?1 AND name=?2 AND stat='open' ORDER BY iden DESC LIMIT 1;", .iadd = "INSERT INTO incd(kind, name, stat, note, hits, esca, time_open, time_last, time_clos) VALUES(?,?,?,?,?,?,?,?,?);", .iput = "UPDATE incd SET stat=?2, note=?3, hits=?4, esca=?5, time_last=?6, time_clos=?7 WHERE iden=?1;", .iesc = "SELECT " ++ ICOL ++ " FROM incd WHERE stat='open' AND esca=0 AND time_open <= ?1 ORDER BY iden;",
.aadd = "INSERT INTO aler(incd, kind, text, stat, time_made, time_due) VALUES(?,?,?,?,?,?);", .awai = "SELECT rowi FROM aler WHERE incd=?1 AND kind='open' AND stat='wait' LIMIT 1;", .aset = "UPDATE aler SET stat=?2 WHERE rowi=?1;", .arel = "UPDATE aler SET stat='redy' WHERE stat='wait' AND time_due <= ?1;", .mget = "SELECT valu FROM metz WHERE keyz=?;", .mset = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;",
.icnt = "SELECT stat, COUNT(*) FROM incd GROUP BY stat;", .acnt = "SELECT stat, COUNT(*) FROM aler GROUP BY stat;", .curs = "SELECT valu FROM metz WHERE keyz='hb_rowi';", .list = "SELECT " ++ ICOL ++ " FROM incd WHERE (?1='' OR stat=?1) ORDER BY iden DESC LIMIT ?2;", .ione = "SELECT " ++ ICOL ++ " FROM incd WHERE iden=?1;", .aone = "SELECT " ++ ACOL ++ " FROM aler WHERE incd=?1 ORDER BY rowi;" };
fn dupe(allo: std.mem.Allocator, stm: *sq.Stmt, col: c_int) ![]const u8 { return allo.dupe(u8, stm.colText(col)); }
fn bindAll(stm: *sq.Stmt, args: anytype) !void { inline for (args, 0..) |one, ix| { const T = @TypeOf(one); const at: c_int = ix + 1; if (comptime isText(T)) { try stm.bindText(at, one); } else try stm.bindInt(at, @intCast(one)); } }
fn isText(comptime T: type) bool { return switch (@typeInfo(T)) { .pointer => true, else => false }; }
fn incdOf(allo: std.mem.Allocator, stm: *sq.Stmt) !Incd { return .{ .iden = stm.colInt(0), .kind = try dupe(allo, stm, 1), .name = try dupe(allo, stm, 2), .stat = try dupe(allo, stm, 3), .note = try dupe(allo, stm, 4), .hits = stm.colInt(5), .esca = stm.colInt(6), .open = stm.colInt(7), .last = stm.colInt(8), .clos = stm.colInt(9) }; }
fn alerOf(allo: std.mem.Allocator, stm: *sq.Stmt) !Aler { return .{ .rowi = stm.colInt(0), .incd = stm.colInt(1), .kind = try dupe(allo, stm, 2), .text = try dupe(allo, stm, 3), .stat = try dupe(allo, stm, 4), .made = stm.colInt(5), .due = stm.colInt(6) }; }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn begin(self: *Out) !void { try self.db.exec("BEGIN IMMEDIATE;"); }
pub fn commit(self: *Out) !void { try self.db.exec("COMMIT;"); }
pub fn rollback(self: *Out) void { self.db.exec("ROLLBACK;") catch {}; }
pub fn incdFind(self: *Out, allo: std.mem.Allocator, kind: []const u8, name: []const u8) !?Incd { var stm = try self.db.prep(SQ.ifnd); defer stm.fini(); try bindAll(&stm, .{ kind, name }); if (!try stm.step()) return null; return try incdOf(allo, &stm); }
pub fn incdAdd(self: *Out, one: Incd) !i64 { var stm = try self.db.prep(SQ.iadd); defer stm.fini(); try bindAll(&stm, .{ one.kind, one.name, one.stat, one.note, one.hits, one.esca, one.open, one.last, one.clos }); _ = try stm.step(); var idz = try self.db.prep("SELECT last_insert_rowid();"); defer idz.fini(); _ = try idz.step(); return idz.colInt(0); }
pub fn incdSave(self: *Out, one: Incd) !void { var stm = try self.db.prep(SQ.iput); defer stm.fini(); try bindAll(&stm, .{ one.iden, one.stat, one.note, one.hits, one.esca, one.last, one.clos }); _ = try stm.step(); }
// open incidents opened at or before "upto", not escalated yet
pub fn incdEsca(self: *Out, allo: std.mem.Allocator, upto: i64) ![]const Incd { var stm = try self.db.prep(SQ.iesc); defer stm.fini(); try stm.bindInt(1, upto); var outp: std.ArrayList(Incd) = .empty; while (try stm.step()) try outp.append(allo, try incdOf(allo, &stm)); return outp.items; }
pub fn alerAdd(self: *Out, incd: i64, kind: []const u8, text: []const u8, stat: []const u8, made: i64, due: i64) !void { var stm = try self.db.prep(SQ.aadd); defer stm.fini(); try bindAll(&stm, .{ incd, kind, text, stat, made, due }); _ = try stm.step(); }
pub fn alerWait(self: *Out, incd: i64) !?i64 { var stm = try self.db.prep(SQ.awai); defer stm.fini(); try stm.bindInt(1, incd); if (!try stm.step()) return null; return stm.colInt(0); }
pub fn alerSet(self: *Out, rowi: i64, stat: []const u8) !void { var stm = try self.db.prep(SQ.aset); defer stm.fini(); try bindAll(&stm, .{ rowi, stat }); _ = try stm.step(); }
// waiting alerts whose time has come become ready; returns how many
pub fn alerFree(self: *Out, nowz: i64) !i64 { var stm = try self.db.prep(SQ.arel); defer stm.fini(); try stm.bindInt(1, nowz); _ = try stm.step(); return self.db.changes(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.mget); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return dupe(allo, &stm, 0); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mset); defer stm.fini(); try bindAll(&stm, .{ keyz, valu }); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var stm = db.prep(SQ.icnt) catch return error.OutSchema; defer stm.fini(); while (try stm.step()) { if (std.mem.eql(u8, stm.colText(0), "open")) outp.open = stm.colInt(1) else outp.clos += stm.colInt(1); } var acn = db.prep(SQ.acnt) catch return error.OutSchema; defer acn.fini(); while (try acn.step()) { const stat = acn.colText(0); const cnt = acn.colInt(1); if (std.mem.eql(u8, stat, "wait")) outp.wait = cnt else if (std.mem.eql(u8, stat, "redy")) outp.redy = cnt else outp.skip += cnt; } var cur = db.prep(SQ.curs) catch return error.OutSchema; defer cur.fini(); if (try cur.step()) outp.curs = std.fmt.parseInt(i64, cur.colText(0), 10) catch 0; return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, stat: []const u8, maxz: u32) ![]const Incd { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try bindAll(&stm, .{ stat, maxz }); var outp: std.ArrayList(Incd) = .empty; while (try stm.step()) try outp.append(allo, try incdOf(allo, &stm)); return outp.items; }
pub fn showOf(allo: std.mem.Allocator, path: [:0]const u8, iden: i64) !struct { incd: ?Incd, aler: []const Aler } { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.ione) catch return error.OutSchema; defer stm.fini(); try stm.bindInt(1, iden); const incd: ?Incd = if (try stm.step()) try incdOf(allo, &stm) else null; var als = db.prep(SQ.aone) catch return error.OutSchema; defer als.fini(); try als.bindInt(1, iden); var outp: std.ArrayList(Aler) = .empty; while (try als.step()) try outp.append(allo, try alerOf(allo, &als)); return .{ .incd = incd, .aler = outp.items }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
