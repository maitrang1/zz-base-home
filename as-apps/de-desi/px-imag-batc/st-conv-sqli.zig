// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Conversion DB access: open + migrate + profile check, done/fail rows, run rows; read-only brief and list
// Flo: open > migr STEP > metz.prof = px-imag-batc > convHas / convAdd / runzAdd; briefOf / listOf read-only
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-conv-schm.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "px-imag-batc" };
pub const Row = struct { hash: []const u8, chan: []const u8, stat: []const u8, wide: i64, high: i64, byte: i64, note: []const u8, made: i64 };
pub const Brief = struct { done: i64 = 0, fail: i64 = 0, photos: i64 = 0, runz: i64 = 0, last: i64 = 0 };
const SQ = .{ .has = "SELECT 1 FROM conv WHERE hash=?1 AND chan=?2 AND stat='done';", .padd = "INSERT INTO conv VALUES(?1,?2,?3,?4,?5,?6,?7,?8) ON CONFLICT(hash, chan) DO UPDATE SET stat=excluded.stat, wide=excluded.wide, high=excluded.high, byte=excluded.byte, note=excluded.note, time_made=excluded.time_made;", .radd = "INSERT INTO runz(time_made, live, seen, todo, made, fail) VALUES(?,?,?,?,?,?);", .meg = "SELECT valu FROM metz WHERE keyz=?;", .mes = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;", .brf1 = "SELECT COALESCE(SUM(stat='done'),0), COALESCE(SUM(stat='fail'),0), COUNT(DISTINCT hash) FROM conv;", .brf2 = "SELECT COUNT(*), COALESCE(MAX(time_made),0) FROM runz;", .list = "SELECT hash, chan, stat, wide, high, byte, note, time_made FROM conv_fina LIMIT ?1;", .fail = "SELECT 1 FROM conv WHERE hash=?1 AND chan=?2 AND stat='fail';" };
fn has2(db: *sq.Db, sqlz: [:0]const u8, hash: []const u8, chan: []const u8) !bool { var stm = try db.prep(sqlz); defer stm.fini(); try stm.bindText(1, hash); try stm.bindText(2, chan); return try stm.step(); }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn convHas(self: *Out, hash: []const u8, chan: []const u8) !bool { return has2(&self.db, SQ.has, hash, chan); }
pub fn convFail(self: *Out, hash: []const u8, chan: []const u8) !bool { return has2(&self.db, SQ.fail, hash, chan); }
pub fn convAdd(self: *Out, one: Row) !void { var stm = try self.db.prep(SQ.padd); defer stm.fini(); try stm.bindText(1, one.hash); try stm.bindText(2, one.chan); try stm.bindText(3, one.stat); try stm.bindInt(4, one.wide); try stm.bindInt(5, one.high); try stm.bindInt(6, one.byte); try stm.bindText(7, one.note); try stm.bindInt(8, one.made); _ = try stm.step(); }
pub fn runzAdd(self: *Out, nowz: i64, live: bool, seen: usize, todo: usize, made: usize, fail: usize) !void { var stm = try self.db.prep(SQ.radd); defer stm.fini(); try stm.bindInt(1, nowz); try stm.bindInt(2, @intFromBool(live)); try stm.bindInt(3, @intCast(seen)); try stm.bindInt(4, @intCast(todo)); try stm.bindInt(5, @intCast(made)); try stm.bindInt(6, @intCast(fail)); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.meg); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return allo.dupe(u8, stm.colText(0)); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mes); defer stm.fini(); try stm.bindText(1, keyz); try stm.bindText(2, valu); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) { outp.done = st1.colInt(0); outp.fail = st1.colInt(1); outp.photos = st1.colInt(2); } var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) { outp.runz = st2.colInt(0); outp.last = st2.colInt(1); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, maxz: u32) ![]const Row { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try stm.bindInt(1, maxz); var outp: std.ArrayList(Row) = .empty; while (try stm.step()) try outp.append(allo, .{ .hash = try allo.dupe(u8, stm.colText(0)), .chan = try allo.dupe(u8, stm.colText(1)), .stat = try allo.dupe(u8, stm.colText(2)), .wide = stm.colInt(3), .high = stm.colInt(4), .byte = stm.colInt(5), .note = try allo.dupe(u8, stm.colText(6)), .made = stm.colInt(7) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
