// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Order rows: one per shop order ref, current pay-link state
// Flo: find by order ref or payOS code > save (insert or update) > list by state newest first > counts
// I/O: Dbzz + Ordr rows (caller) > rows, counts (link.db table ordr)
// ===================================================================
const std = @import("std"); const sqli = @import("st-link-sqli.zig");
pub const Ordr = struct { ordr: []const u8, chan: []const u8, cidz: []const u8, stat: []const u8, amnt: i64, paid: i64 = 0, dscr: []const u8 = "", urlz: []const u8 = "", code: i64 = 0, expi: i64 = 0, sinz: i64, roun: i64 = 1 };
const SELC = "SELECT ordr,chan,cidz,stat,amnt,paid,dscr,urlz,coalesce(code,0),expi,sinz,roun FROM ordr ";
fn dupe(allo: std.mem.Allocator, stmt: *sqli.Stmt, indx: c_int) ![]const u8 { return allo.dupe(u8, stmt.colzText(indx)); }
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Ordr { return .{ .ordr = try dupe(allo, stmt, 0), .chan = try dupe(allo, stmt, 1), .cidz = try dupe(allo, stmt, 2), .stat = try dupe(allo, stmt, 3), .amnt = stmt.colzIntz(4), .paid = stmt.colzIntz(5), .dscr = try dupe(allo, stmt, 6), .urlz = try dupe(allo, stmt, 7), .code = stmt.colzIntz(8), .expi = stmt.colzIntz(9), .sinz = stmt.colzIntz(10), .roun = stmt.colzIntz(11) }; }
pub fn byOrdr(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, ordr: []const u8) !?Ordr { var stmt = try dbzz.prep(SELC ++ "WHERE ordr=?1;"); defer stmt.fini(); try stmt.bindText(1, ordr); if (!try stmt.step()) return null; return try rowzRead(allo, &stmt); }
pub fn byCode(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, code: i64) !?Ordr { var stmt = try dbzz.prep(SELC ++ "WHERE code=?1;"); defer stmt.fini(); try stmt.bindIntz(1, code); if (!try stmt.step()) return null; return try rowzRead(allo, &stmt); }
pub fn save(dbzz: *sqli.Dbzz, ordr: Ordr) !void { var stmt = try dbzz.prep("INSERT INTO ordr(ordr,chan,cidz,stat,amnt,paid,dscr,urlz,code,expi,sinz,roun) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?11,?12) ON CONFLICT(ordr) DO UPDATE SET chan=excluded.chan,cidz=excluded.cidz,stat=excluded.stat,amnt=excluded.amnt,paid=excluded.paid,dscr=excluded.dscr,urlz=excluded.urlz,code=excluded.code,expi=excluded.expi,sinz=excluded.sinz,roun=excluded.roun;"); defer stmt.fini(); try stmt.bindText(1, ordr.ordr); try stmt.bindText(2, ordr.chan); try stmt.bindText(3, ordr.cidz); try stmt.bindText(4, ordr.stat); try stmt.bindIntz(5, ordr.amnt); try stmt.bindIntz(6, ordr.paid); try stmt.bindText(7, ordr.dscr); try stmt.bindText(8, ordr.urlz); if (ordr.code > 0) try stmt.bindIntz(9, ordr.code) else try stmt.bindNull(9); try stmt.bindIntz(10, ordr.expi); try stmt.bindIntz(11, ordr.sinz); try stmt.bindIntz(12, ordr.roun); _ = try stmt.step(); }
pub fn listStat(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, stat: []const u8, chan: []const u8, limz: i64) ![]Ordr { var stmt = try dbzz.prep(SELC ++ "WHERE (?1='' OR stat=?1) AND (?2='' OR chan=?2) ORDER BY sinz DESC,ordr LIMIT ?3;"); defer stmt.fini(); try stmt.bindText(1, stat); try stmt.bindText(2, chan); try stmt.bindIntz(3, limz); var outp: std.ArrayList(Ordr) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM ordr;"); }
pub fn countStat(dbzz: *sqli.Dbzz, stat: []const u8) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM ordr WHERE stat=?1;"); defer stmt.fini(); try stmt.bindText(1, stat); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn sumzPaid(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT coalesce(sum(paid),0) FROM ordr WHERE stat IN ('paid','misz');"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
