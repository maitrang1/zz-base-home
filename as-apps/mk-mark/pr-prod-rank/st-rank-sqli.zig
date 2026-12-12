// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pick DB access: open + migrate + profile check, a product's earlier picks, counts per day, slot and model, add a pick, run rows; read-only brief and list
// Flo: live: open > migr STEP > metz.prof = pr-prod-rank > histOf / dayCount / slotCount / kindCount / pickAdd / runzAdd · dry-run: open read-only, never migrates
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-rank-schm.zig");
pub const STEP = schm.STEP;
// verz = the schema version from which a pick row has a price and a model key
const CF = .{ .prof = "pr-prod-rank", .verz = 3 };
pub const Pick = struct { priv: []const u8, code: []const u8, name: []const u8, dayz: []const u8, slot: i64, scor: i64, whyz: []const u8, made: i64 = 0, pric: i64 = 0, kind: []const u8 = "" };
// cntz = times picked; last = time of the newest pick; pric = the public price then (0 = not known)
pub const Hist = struct { cntz: i64 = 0, last: i64 = 0, pric: i64 = 0 };
pub const Brief = struct { pick: i64 = 0, days: i64 = 0, runz: i64 = 0, last: i64 = 0 };
const SQ = .{ .hist = "SELECT COUNT(*), COALESCE(MAX(time_made),0), COALESCE((SELECT pric FROM pick WHERE prod_priv=?1 ORDER BY time_made DESC LIMIT 1),0) FROM pick WHERE prod_priv=?1;", .hold = "SELECT COUNT(*), COALESCE(MAX(time_made),0), 0 FROM pick WHERE prod_priv=?1;", .dcnt = "SELECT COUNT(*) FROM pick WHERE dayz=?1;", .scnt = "SELECT COUNT(*) FROM pick WHERE dayz=?1 AND slot=?2;", .kcnt = "SELECT COUNT(*) FROM pick WHERE dayz=?1 AND slot=?2 AND kind=?3;", .padd = "INSERT INTO pick(prod_priv, prod_publ, name, dayz, slot, scor, whyz, time_made, pric, kind) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10);", .radd = "INSERT INTO runz(time_made, live, cand, pick) VALUES(?,?,?,?);", .meg = "SELECT valu FROM metz WHERE keyz=?;", .mes = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;", .brf1 = "SELECT COUNT(*), COUNT(DISTINCT dayz) FROM pick;", .brf2 = "SELECT COUNT(*), COALESCE(MAX(time_made),0) FROM runz;", .list = "SELECT prod_priv, prod_publ, name, dayz, slot, scor, whyz, time_made FROM pick_fina LIMIT ?1;" };
fn cnt1(db: *sq.Db, sqlz: [:0]const u8, text: []const u8, slot: ?i64) !i64 { var stm = try db.prep(sqlz); defer stm.fini(); try stm.bindText(1, text); if (slot) |ss| try stm.bindInt(2, ss); if (!try stm.step()) return 0; return stm.colInt(0); }
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
// a read-only open still refuses a database that is not ours
fn profChek(db: *sq.Db) !void { var stm = db.prep(SQ.meg) catch return error.OutSchema; defer stm.fini(); try stm.bindText(1, "prof"); if (try stm.step()) { if (!std.mem.eql(u8, stm.colText(0), CF.prof)) return error.OutSchema; } }
pub const Out = struct { db: sq.Db, verz: i64 = CF.verz,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
// dry-run: read-only, so an older file is read as it is
pub fn openRo(path: [:0]const u8) !Out { var db = try roOpen(path); errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; try profChek(&db); return .{ .db = db, .verz = verz }; }
pub fn close(self: *Out) void { self.db.close(); }
pub fn histOf(self: *Out, priv: []const u8) !Hist { var stm = try self.db.prep(if (self.verz < CF.verz) SQ.hold else SQ.hist); defer stm.fini(); try stm.bindText(1, priv); if (!try stm.step()) return .{}; return .{ .cntz = stm.colInt(0), .last = stm.colInt(1), .pric = stm.colInt(2) }; }
pub fn dayCount(self: *Out, dayz: []const u8) !i64 { return cnt1(&self.db, SQ.dcnt, dayz, null); }
pub fn slotCount(self: *Out, dayz: []const u8, slot: i64) !i64 { return cnt1(&self.db, SQ.scnt, dayz, slot); }
pub fn kindCount(self: *Out, dayz: []const u8, slot: i64, kind: []const u8) !i64 { if (self.verz < CF.verz) return 0; var stm = try self.db.prep(SQ.kcnt); defer stm.fini(); try stm.bindText(1, dayz); try stm.bindInt(2, slot); try stm.bindText(3, kind); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn pickAdd(self: *Out, one: Pick) !void { var stm = try self.db.prep(SQ.padd); defer stm.fini(); try stm.bindText(1, one.priv); try stm.bindText(2, one.code); try stm.bindText(3, one.name); try stm.bindText(4, one.dayz); try stm.bindInt(5, one.slot); try stm.bindInt(6, one.scor); try stm.bindText(7, one.whyz); try stm.bindInt(8, one.made); try stm.bindInt(9, one.pric); try stm.bindText(10, one.kind); _ = try stm.step(); }
pub fn runzAdd(self: *Out, nowz: i64, live: bool, cand: usize, pick: usize) !void { var stm = try self.db.prep(SQ.radd); defer stm.fini(); try stm.bindInt(1, nowz); try stm.bindInt(2, @intFromBool(live)); try stm.bindInt(3, @intCast(cand)); try stm.bindInt(4, @intCast(pick)); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.meg); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return allo.dupe(u8, stm.colText(0)); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mes); defer stm.fini(); try stm.bindText(1, keyz); try stm.bindText(2, valu); _ = try stm.step(); } };
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) { outp.pick = st1.colInt(0); outp.days = st1.colInt(1); } var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) { outp.runz = st2.colInt(0); outp.last = st2.colInt(1); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, maxz: u32) ![]const Pick { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try stm.bindInt(1, maxz); var outp: std.ArrayList(Pick) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try allo.dupe(u8, stm.colText(0)), .code = try allo.dupe(u8, stm.colText(1)), .name = try allo.dupe(u8, stm.colText(2)), .dayz = try allo.dupe(u8, stm.colText(3)), .slot = stm.colInt(4), .scor = stm.colInt(5), .whyz = try allo.dupe(u8, stm.colText(6)), .made = stm.colInt(7) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
