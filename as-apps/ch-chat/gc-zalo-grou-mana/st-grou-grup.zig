// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Group rows: find, add, change, rules sent/pinned versions, list, counts
// Flo: SQL on table grup > Grup structs (allocator owned)
// I/O: Dbzz + values (ru, ct layers) > Grup rows, change counts
// ===================================================================
const std = @import("std"); const sqli = @import("st-grou-sqli.zig");
pub const Grup = struct { seqz: i64 = 0, gidz: []const u8, name: []const u8, audi: []const u8 = "othr", acct: []const u8 = "main", rule: []const u8 = "", rulv: i64 = 0, rusv: i64 = 0, rupv: i64 = 0, stat: []const u8 = "actv", runz: []const u8 = "", cret: i64 = 0, updz: i64 = 0, verz: i64 = 0 };
const SELC = "SELECT seqz,gidz,name,audi,acct,rule,rulv,rusv,rupv,stat,runz,cret,updz,verz FROM grup ";
fn dupz(allo: std.mem.Allocator, stmt: *sqli.Stmt, indx: c_int) ![]const u8 { return allo.dupe(u8, stmt.colzText(indx)); }
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Grup { return .{ .seqz = stmt.colzIntz(0), .gidz = try dupz(allo, stmt, 1), .name = try dupz(allo, stmt, 2), .audi = try dupz(allo, stmt, 3), .acct = try dupz(allo, stmt, 4), .rule = try dupz(allo, stmt, 5), .rulv = stmt.colzIntz(6), .rusv = stmt.colzIntz(7), .rupv = stmt.colzIntz(8), .stat = try dupz(allo, stmt, 9), .runz = try dupz(allo, stmt, 10), .cret = stmt.colzIntz(11), .updz = stmt.colzIntz(12), .verz = stmt.colzIntz(13) }; }
pub fn findGidz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, gidz: []const u8) !?Grup { var stmt = try dbzz.prep(SELC ++ "WHERE gidz=?1;"); defer stmt.fini(); try stmt.bindText(1, gidz); if (!try stmt.step()) return null; return try rowzRead(allo, &stmt); }
pub fn insert(dbzz: *sqli.Dbzz, grup: Grup) !void { var stmt = try dbzz.prep("INSERT INTO grup(gidz,name,audi,acct,rule,rulv,stat,runz,cret,updz) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?9);"); defer stmt.fini(); try stmt.bindText(1, grup.gidz); try stmt.bindText(2, grup.name); try stmt.bindText(3, grup.audi); try stmt.bindText(4, grup.acct); try stmt.bindText(5, grup.rule); try stmt.bindIntz(6, grup.rulv); try stmt.bindText(7, grup.stat); try stmt.bindText(8, grup.runz); try stmt.bindIntz(9, grup.cret); _ = try stmt.step(); }
pub fn update(dbzz: *sqli.Dbzz, grup: Grup, updz: i64) !i64 { var stmt = try dbzz.prep("UPDATE grup SET name=?2,audi=?3,acct=?4,rule=?5,rulv=?6,stat=?7,updz=?8,verz=verz+1 WHERE gidz=?1;"); defer stmt.fini(); try stmt.bindText(1, grup.gidz); try stmt.bindText(2, grup.name); try stmt.bindText(3, grup.audi); try stmt.bindText(4, grup.acct); try stmt.bindText(5, grup.rule); try stmt.bindIntz(6, grup.rulv); try stmt.bindText(7, grup.stat); try stmt.bindIntz(8, updz); _ = try stmt.step(); return dbzz.cha2(); }
// rules version sent / pinned only ever move up
pub fn setRusv(dbzz: *sqli.Dbzz, gidz: []const u8, vers: i64) !i64 { var stmt = try dbzz.prep("UPDATE grup SET rusv=?2 WHERE gidz=?1 AND rusv<?2 AND rulv>=?2;"); defer stmt.fini(); try stmt.bindText(1, gidz); try stmt.bindIntz(2, vers); _ = try stmt.step(); return dbzz.cha2(); }
pub fn setRupv(dbzz: *sqli.Dbzz, gidz: []const u8, vers: i64) !i64 { var stmt = try dbzz.prep("UPDATE grup SET rupv=?2 WHERE gidz=?1 AND rupv<?2 AND rusv>=?2;"); defer stmt.fini(); try stmt.bindText(1, gidz); try stmt.bindIntz(2, vers); _ = try stmt.step(); return dbzz.cha2(); }
pub fn listAll(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, gidz: []const u8, limz: i64) ![]Grup { var stmt = try dbzz.prep(SELC ++ "WHERE (?1='' OR gidz=?1) ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindText(1, gidz); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Grup) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countStat(dbzz: *sqli.Dbzz, stat: []const u8) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM grup WHERE stat=?1;"); defer stmt.fini(); try stmt.bindText(1, stat); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM grup;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
