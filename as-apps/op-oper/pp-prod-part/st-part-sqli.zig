// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Our DB: schema, save every membership in one transaction, read-only load
// Flo: live: open > migr STEP > metz.prof = pp-prod-part > all memb here=0 > upsert the current ones > runz row; readers open read-only, never migrate
// I/O: SQLite file (caller path) > Memb rows (arena owned); OutSchema when it is not ours or newer
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig");
// append only, never edit a step. memb = one row per product + category + value; here 0 = no longer true; view memb_fina = the current ones
pub const STEP = [_][:0]const u8{
\\CREATE TABLE memb(prod_priv TEXT NOT NULL, prod_publ TEXT NOT NULL, cate TEXT NOT NULL, valu TEXT NOT NULL, here INTEGER NOT NULL, time_made INTEGER NOT NULL, PRIMARY KEY(prod_priv, cate, valu)) WITHOUT ROWID; CREATE INDEX memb_cate ON memb(cate, valu);
\\CREATE TABLE runz(rowi INTEGER PRIMARY KEY AUTOINCREMENT, time_made INTEGER NOT NULL, prod INTEGER NOT NULL, memb INTEGER NOT NULL);
\\CREATE TABLE metz(keyz TEXT NOT NULL PRIMARY KEY, valu TEXT NOT NULL) WITHOUT ROWID;
\\CREATE VIEW memb_fina AS SELECT prod_priv, prod_publ, cate, valu, time_made FROM memb WHERE here=1;
};
const CF = .{ .prof = "pp-prod-part" };
pub const Memb = struct { priv: []const u8, publ: []const u8, cate: []const u8, valu: []const u8 };
pub const Brief = struct { prod: i64 = 0, memb: i64 = 0, runz: i64 = 0, last: i64 = 0 };
const SQ = .{ .zero = "UPDATE memb SET here=0 WHERE here=1;", .madd = "INSERT INTO memb(prod_priv, prod_publ, cate, valu, here, time_made) VALUES(?1,?2,?3,?4,1,?5) ON CONFLICT(prod_priv, cate, valu) DO UPDATE SET prod_publ=excluded.prod_publ, here=1;", .radd = "INSERT INTO runz(time_made, prod, memb) VALUES(?1,?2,?3);", .meg = "SELECT valu FROM metz WHERE keyz='prof';", .mes = "INSERT INTO metz VALUES('prof', ?1);", .load = "SELECT prod_priv, prod_publ, cate, valu FROM memb_fina ORDER BY prod_priv, cate, valu;", .brf1 = "SELECT COUNT(DISTINCT prod_priv), COUNT(*) FROM memb_fina;", .brf2 = "SELECT COUNT(*), COALESCE(MAX(time_made),0) FROM runz;" };
fn profGet(allo: std.mem.Allocator, db: *sq.Db) ![]const u8 { var stm = db.prep(SQ.meg) catch return error.OutSchema; defer stm.fini(); if (!try stm.step()) return ""; return allo.dupe(u8, stm.colText(0)); }
pub fn save(allo: std.mem.Allocator, path: [:0]const u8, rows: []const Memb, prod: i64, nowz: i64) !void { var db = sq.Db.open(path) catch return error.OutSchema; defer db.close(); if ((db.verGet() catch return error.OutSchema) > STEP.len) return error.OutSchema; db.migr(allo, &STEP) catch return error.OutSchema; const prof = try profGet(allo, &db); if (prof.len == 0) { var stm = try db.prep(SQ.mes); defer stm.fini(); try stm.bindText(1, CF.prof); _ = try stm.step(); } else if (!std.mem.eql(u8, prof, CF.prof)) return error.OutSchema;
try db.exec("BEGIN IMMEDIATE;"); errdefer db.exec("ROLLBACK;") catch {}; try db.exec(SQ.zero); { var stm = try db.prep(SQ.madd); defer stm.fini(); for (rows) |one| { try stm.bindText(1, one.priv); try stm.bindText(2, one.publ); try stm.bindText(3, one.cate); try stm.bindText(4, one.valu); try stm.bindInt(5, nowz); _ = try stm.step(); stm.reset(); } }
{ var run = try db.prep(SQ.radd); defer run.fini(); try run.bindInt(1, nowz); try run.bindInt(2, prod); try run.bindInt(3, @intCast(rows.len)); _ = try run.step(); } try db.exec("COMMIT;"); }
fn roOpen(allo: std.mem.Allocator, path: [:0]const u8) !sq.Db { var db = sq.Db.openRo(path) catch return error.OutSchema; errdefer db.close(); if ((db.verGet() catch return error.OutSchema) > STEP.len) return error.OutSchema; if (!std.mem.eql(u8, try profGet(allo, &db), CF.prof)) return error.OutSchema; return db; }
pub fn briefOf(allo: std.mem.Allocator, path: [:0]const u8) !Brief { var db = try roOpen(allo, path); defer db.close(); var outp: Brief = .{}; var st1 = db.prep(SQ.brf1) catch return error.OutSchema; defer st1.fini(); if (try st1.step()) { outp.prod = st1.colInt(0); outp.memb = st1.colInt(1); } var st2 = db.prep(SQ.brf2) catch return error.OutSchema; defer st2.fini(); if (try st2.step()) { outp.runz = st2.colInt(0); outp.last = st2.colInt(1); } return outp; }
pub fn load(allo: std.mem.Allocator, path: [:0]const u8) ![]const Memb { var db = try roOpen(allo, path); defer db.close(); var stm = db.prep(SQ.load) catch return error.OutSchema; defer stm.fini(); var outp: std.ArrayList(Memb) = .empty; while (try stm.step()) try outp.append(allo, .{ .priv = try allo.dupe(u8, stm.colText(0)), .publ = try allo.dupe(u8, stm.colText(1)), .cate = try allo.dupe(u8, stm.colText(2)), .valu = try allo.dupe(u8, stm.colText(3)) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
