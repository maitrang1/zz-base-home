// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick DB access: open + migrate + profile check, picked ids, counts per day and slot, add a pick, run rows; read-only brief and list
// Flo: open > migr STEP > metz.prof = pr-prod-rank > pickHas / dayCount / slotCount / pickAdd / runzAdd
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-rank-schm.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "pr-prod-rank" };
pub const Pick = struct { priv: []const u8, code: []const u8, name: []const u8, dayz: []const u8, slot: i64, scor: i64, whyz: []const u8, made: i64 = 0 };
pub const Brief = struct { pick: i64 = 0, days: i64 = 0, runz: i64 = 0, last: i64 = 0 };
const SQ = .{ .has = "SELECT 1 FROM pick WHERE prod_priv=?1;", .dcnt = "SELECT COUNT(*) FROM pick WHERE dayz=?1;", .scnt = "SELECT COUNT(*) FROM pick WHERE dayz=?1 AND slot=?2;", .padd = "INSERT INTO pick VALUES(?1,?2,?3,?4,?5,?6,?7,?8);", .radd = "INSERT INTO runz(time_made, live, cand, pick) VALUES(?,?,?,?);", .meg = "SELECT valu FROM metz WHERE keyz=?;", .mes = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;", .brf1 = "SELECT COUNT(*), COUNT(DISTINCT dayz) FROM pick;", .brf2 = "SELECT COUNT(*), COALESCE(MAX(time_made),0) FROM runz;", .list = "SELECT prod_priv, prod_publ, name, dayz, slot, scor, whyz, time_made FROM pick_fina LIMIT ?1;" };
fn cnt1(db: *sq.Db, sqlz: [:0]const u8, text: []const u8, slot: ?i64) !i64 { var stm = try db.prep(sqlz); defer stm.fini(); try stm.bindText(1, text); if (slot) |ss| try stm.bindInt(2, ss); if (!try stm.step()) return 0; return stm.colInt(0); }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn pickHas(self: *Out, priv: []const u8) !bool { return try cnt1(&self.db, SQ.has, priv, null) != 0; }
pub fn dayCount(self: *Out, dayz: []const u8) !i64 { return cnt1(&self.db, SQ.dcnt, dayz, null); }
pub fn slotCount(self: *Out, dayz: []const u8, slot: i64) !i64 { return cnt1(&self.db, SQ.scnt, dayz, slot); }
pub fn pickAdd(self: *Out, one: Pick) !void { var stm = try self.db.prep(SQ.padd); defer stm.fini(); try stm.bindText(1, one.priv); try stm.bindText(2, one.code); try stm.bindText(3, one.name); try stm.bindText(4, one.dayz); try stm.bindInt(5, one.slot); try stm.bindInt(6, one.scor); try stm.bindText(7, one.whyz); try stm.bindInt(8, one.made); _ = try stm.step(); }
pub fn runzAdd(self: *Out, nowz: i64, live: bool, cand: usize, pick: usize) !void { var stm = try self.db.prep(SQ.radd); defer stm.fini(); try stm.bindInt(1, nowz); try stm.bindInt(2, @intFromBool(live)); try stm.bindInt(3, @intCast(cand)); try stm.bindInt(4, @intCast(pick)); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.meg); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return allo.dupe(u8, stm.colText(0)); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mes); defer stm.fini(); try stm.bindText(1, keyz); try stm.bindText(2, valu); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) { outp.pick = st1.colInt(0); outp.days = st1.colInt(1); } var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) { outp.runz = st2.colInt(0); outp.last = st2.colInt(1); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, maxz: u32) ![]const Pick { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try stm.bindInt(1, maxz); var outp: std.ArrayList(Pick) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try allo.dupe(u8, stm.colText(0)), .code = try allo.dupe(u8, stm.colText(1)), .name = try allo.dupe(u8, stm.colText(2)), .dayz = try allo.dupe(u8, stm.colText(3)), .slot = stm.colInt(4), .scor = stm.colInt(5), .whyz = try allo.dupe(u8, stm.colText(6)), .made = stm.colInt(7) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
