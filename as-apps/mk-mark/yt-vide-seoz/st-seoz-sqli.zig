// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: SEO DB access: open + migrate + profile check, when a product was done, add or rewrite a row (old one kept), run rows; read-only brief, list and one row
// Flo: open > migr STEP > metz.prof = yt-vide-seoz > seoMade / seoAdd / runzAdd
// I/O: SQLite file (caller path) > rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const schm = @import("st-seoz-schm.zig");
pub const STEP = schm.STEP;
const CF = .{ .prof = "yt-vide-seoz" };
pub const Row = struct { priv: []const u8, code: []const u8, titl: []const u8, desc: []const u8, tags: []const u8, chap: []const u8, made: i64 = 0 };
pub const Brief = struct { seoz: i64 = 0, runz: i64 = 0, last: i64 = 0 };
const COLS = "prod_priv, prod_publ, titl, desc, tags, chap, time_made";
const SQ = .{ .has = "SELECT time_made FROM seoz WHERE prod_priv=?1;", .keep = "INSERT INTO seoz_hist SELECT prod_priv, prod_publ, titl, desc, tags, chap, time_made FROM seoz WHERE prod_priv=?1;", .padd = "INSERT INTO seoz VALUES(?1,?2,?3,?4,?5,?6,?7) ON CONFLICT(prod_priv) DO UPDATE SET prod_publ=excluded.prod_publ, titl=excluded.titl, desc=excluded.desc, tags=excluded.tags, chap=excluded.chap, time_made=excluded.time_made;", .radd = "INSERT INTO runz(time_made, picks, todo, made, skip) VALUES(?,?,?,?,?);", .meg = "SELECT valu FROM metz WHERE keyz=?;", .mes = "INSERT INTO metz VALUES(?,?) ON CONFLICT(keyz) DO UPDATE SET valu=excluded.valu;", .brf1 = "SELECT COUNT(*) FROM seoz;", .brf2 = "SELECT COUNT(*), COALESCE(MAX(time_made),0) FROM runz;", .list = "SELECT " ++ COLS ++ " FROM seoz_fina LIMIT ?1;", .show = "SELECT " ++ COLS ++ " FROM seoz_fina WHERE prod_publ=?1;" };
fn rowRead(allo: std.mem.Allocator, stm: *sq.Stmt) !Row { return .{ .priv = try allo.dupe(u8, stm.colText(0)), .code = try allo.dupe(u8, stm.colText(1)), .titl = try allo.dupe(u8, stm.colText(2)), .desc = try allo.dupe(u8, stm.colText(3)), .tags = try allo.dupe(u8, stm.colText(4)), .chap = try allo.dupe(u8, stm.colText(5)), .made = stm.colInt(6) }; }
pub const Out = struct { db: sq.Db,
pub fn open(allo: std.mem.Allocator, path: [:0]const u8) !Out { var db = sq.Db.open(path) catch return error.OutSchema; errdefer db.close(); const verz = db.verGet() catch return error.OutSchema; if (verz > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; var self: Out = .{ .db = db }; const prof = try self.metaGet(allo, "prof"); if (prof.len == 0) { try self.metaSet("prof", CF.prof); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema; return self; }
// dry-run: read-only, never migrates
pub fn openRo(path: [:0]const u8) !Out { var db = try roOpen(path); errdefer db.close(); try profChek(&db); return .{ .db = db }; }
pub fn close(self: *Out) void { self.db.close(); }
// when the saved text was made; null = none yet
pub fn seoMade(self: *Out, priv: []const u8) !?i64 { var stm = try self.db.prep(SQ.has); defer stm.fini(); try stm.bindText(1, priv); if (!try stm.step()) return null; return stm.colInt(0); }
// a rewrite keeps the old text in seoz_hist
pub fn seoAdd(self: *Out, one: Row) !void { { var old = try self.db.prep(SQ.keep); defer old.fini(); try old.bindText(1, one.priv); _ = try old.step(); } var stm = try self.db.prep(SQ.padd); defer stm.fini(); try stm.bindText(1, one.priv); try stm.bindText(2, one.code); try stm.bindText(3, one.titl); try stm.bindText(4, one.desc); try stm.bindText(5, one.tags); try stm.bindText(6, one.chap); try stm.bindInt(7, one.made); _ = try stm.step(); }
pub fn runzAdd(self: *Out, nowz: i64, picks: usize, todo: usize, made: usize, skip: usize) !void { var stm = try self.db.prep(SQ.radd); defer stm.fini(); try stm.bindInt(1, nowz); try stm.bindInt(2, @intCast(picks)); try stm.bindInt(3, @intCast(todo)); try stm.bindInt(4, @intCast(made)); try stm.bindInt(5, @intCast(skip)); _ = try stm.step(); }
pub fn metaGet(self: *Out, allo: std.mem.Allocator, keyz: []const u8) ![]const u8 { var stm = try self.db.prep(SQ.meg); defer stm.fini(); try stm.bindText(1, keyz); if (!try stm.step()) return ""; return allo.dupe(u8, stm.colText(0)); }
pub fn metaSet(self: *Out, keyz: []const u8, valu: []const u8) !void { var stm = try self.db.prep(SQ.mes); defer stm.fini(); try stm.bindText(1, keyz); try stm.bindText(2, valu); _ = try stm.step(); } };
fn roOpen(path: [:0]const u8) !sq.Db { return sq.Db.openRo(path) catch error.OutSchema; }
// a read-only open still refuses a database that is not ours
fn profChek(db: *sq.Db) !void { var stm = db.prep(SQ.meg) catch return error.OutSchema; defer stm.fini(); try stm.bindText(1, "prof"); if (try stm.step()) { if (!std.mem.eql(u8, stm.colText(0), CF.prof)) return error.OutSchema; } }
pub fn briefOf(path: [:0]const u8) !Brief { var db = try roOpen(path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) outp.seoz = st1.colInt(0); var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) { outp.runz = st2.colInt(0); outp.last = st2.colInt(1); } return outp; }
pub fn listOf(allo: std.mem.Allocator, path: [:0]const u8, maxz: u32) ![]const Row { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.list) catch return error.OutSchema; defer stm.fini(); try stm.bindInt(1, maxz); var outp: std.ArrayList(Row) = .empty; while (try stm.step()) try outp.append(allo, try rowRead(allo, &stm)); return outp.items; }
pub fn showOf(allo: std.mem.Allocator, path: [:0]const u8, code: []const u8) !Row { var db = try roOpen(path); defer db.close(); var stm = db.prep(SQ.show) catch return error.OutSchema; defer stm.fini(); try stm.bindText(1, code); if (!try stm.step()) return error.NoShow; return rowRead(allo, &stm); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
