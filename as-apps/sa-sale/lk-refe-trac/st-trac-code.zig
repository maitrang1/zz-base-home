// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Code mirror table: upsert from gv-refe-code's events, read, counts
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + Code (caller) > rows copied into the caller allocator
// ===================================================================
const std = @import("std"); const sqli = @import("st-trac-sqli.zig"); const type3 = @import("st-trac-type.zig");
pub const Code = type3.Code;
pub const Cnts = struct { act: i64 = 0, ret: i64 = 0 };
const SEL = "SELECT keyz,codz,plat,hand,camp,rfer,refe,stat,updt,rett FROM code ";
fn txtz(stmt: *sqli.Stmt, allo: std.mem.Allocator, indx: c_int) ![]const u8 { return allo.dupe(u8, stmt.colzText(indx)); }
fn rowRead(stmt: *sqli.Stmt, allo: std.mem.Allocator) !Code { return .{ .keyz = stmt.colzIntz(0), .codz = try txtz(stmt, allo, 1), .plat = try txtz(stmt, allo, 2), .hand = try txtz(stmt, allo, 3), .camp = try txtz(stmt, allo, 4), .rfer = stmt.colzIntz(5), .refe = stmt.colzIntz(6), .stat = try txtz(stmt, allo, 7), .updt = stmt.colzIntz(8), .rett = stmt.colzIntz(9) }; }
pub fn getKeyz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, keyz: i64) !?Code { var stmt = try dbzz.prep(SEL ++ "WHERE keyz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, keyz); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn getCodz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, codz: []const u8) !?Code { var stmt = try dbzz.prep(SEL ++ "WHERE codz=?1;"); defer stmt.fini(); try stmt.bindText(1, codz); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn upsert(dbzz: *sqli.Dbzz, cod: Code) !void { var stmt = try dbzz.prep("INSERT INTO code(codz,plat,hand,camp,rfer,refe,stat,updt,rett) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9) ON CONFLICT(codz) DO UPDATE SET plat=excluded.plat,hand=excluded.hand,camp=excluded.camp,rfer=excluded.rfer,refe=excluded.refe,stat=excluded.stat,updt=excluded.updt,rett=excluded.rett WHERE excluded.updt>=code.updt;"); defer stmt.fini(); try stmt.bindText(1, cod.codz); try stmt.bindText(2, cod.plat); try stmt.bindText(3, cod.hand); try stmt.bindText(4, cod.camp); try stmt.bindIntz(5, cod.rfer); try stmt.bindIntz(6, cod.refe); try stmt.bindText(7, cod.stat); try stmt.bindIntz(8, cod.updt); try stmt.bindIntz(9, cod.rett); _ = try stmt.step(); }
pub fn page(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, stat: []const u8, lim: u32, skip: u32) ![]Code { var stmt = try dbzz.prep(SEL ++ "WHERE (?1='' OR stat=?1) ORDER BY updt DESC, keyz DESC LIMIT ?2 OFFSET ?3;"); defer stmt.fini(); try stmt.bindText(1, stat); try stmt.bindIntz(2, lim); try stmt.bindIntz(3, skip); var outp: std.ArrayList(Code) = .empty; while (try stmt.step()) try outp.append(allo, try rowRead(&stmt, allo)); return outp.items; }
pub fn counts(dbzz: *sqli.Dbzz) !Cnts { var stmt = try dbzz.prep("SELECT stat,COUNT(*) FROM code GROUP BY stat;"); defer stmt.fini(); var outp: Cnts = .{}; while (try stmt.step()) { const word = stmt.colzText(0); const numb = stmt.colzIntz(1); if (std.mem.eql(u8, word, "act")) outp.act = numb else if (std.mem.eql(u8, word, "ret")) outp.ret = numb; } return outp; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM code;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
