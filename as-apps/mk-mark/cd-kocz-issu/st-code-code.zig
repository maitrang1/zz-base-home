// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Code table: insert, read, fill, retire, page, counts
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + Code (caller) > rows copied into the caller allocator
// ===================================================================
const std = @import("std"); const sqli = @import("st-code-sqli.zig"); const type3 = @import("st-code-type.zig");
pub const Code = type3.Code;
pub const Cnts = struct { act: i64 = 0, ret: i64 = 0 };
const SEL = "SELECT keyz,codz,plat,hand,camp,pctz,note,stat,cret,updt,rett FROM code ";
fn txtz(stmt: *sqli.Stmt, allo: std.mem.Allocator, indx: c_int) ![]const u8 { return allo.dupe(u8, stmt.colzText(indx)); }
fn rowRead(stmt: *sqli.Stmt, allo: std.mem.Allocator) !Code { return .{ .keyz = stmt.colzIntz(0), .codz = try txtz(stmt, allo, 1), .plat = try txtz(stmt, allo, 2), .hand = try txtz(stmt, allo, 3), .camp = try txtz(stmt, allo, 4), .pctz = stmt.colzIntz(5), .note = try txtz(stmt, allo, 6), .stat = try txtz(stmt, allo, 7), .cret = stmt.colzIntz(8), .updt = stmt.colzIntz(9), .rett = stmt.colzIntz(10) }; }
pub fn getKeyz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, keyz: i64) !?Code { var stmt = try dbzz.prep(SEL ++ "WHERE keyz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, keyz); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn getCodz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, codz: []const u8) !?Code { var stmt = try dbzz.prep(SEL ++ "WHERE codz=?1;"); defer stmt.fini(); try stmt.bindText(1, codz); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn getAct(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, plat: []const u8, hand: []const u8, camp: []const u8) !?Code { var stmt = try dbzz.prep(SEL ++ "WHERE plat=?1 AND hand=?2 AND camp=?3 AND stat='act';"); defer stmt.fini(); try stmt.bindText(1, plat); try stmt.bindText(2, hand); try stmt.bindText(3, camp); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn insert(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, cod: Code, nowz: i64) !i64 { var stmt = try dbzz.prep("INSERT INTO code(codz,plat,hand,camp,pctz,note,stat,cret,updt,rett) VALUES(?1,?2,?3,?4,?5,?6,'act',?7,?7,0);"); defer stmt.fini(); try stmt.bindText(1, cod.codz); try stmt.bindText(2, cod.plat); try stmt.bindText(3, cod.hand); try stmt.bindText(4, cod.camp); try stmt.bindIntz(5, cod.pctz); try stmt.bindText(6, cod.note); try stmt.bindIntz(7, nowz); _ = try stmt.step(); return (try getCodz(dbzz, allo, cod.codz)).?.keyz; }
pub fn setFill(dbzz: *sqli.Dbzz, keyz: i64, pctz: i64, note: []const u8, nowz: i64) !void { var stmt = try dbzz.prep("UPDATE code SET pctz=?2,note=?3,updt=?4 WHERE keyz=?1 AND stat='act';"); defer stmt.fini(); try stmt.bindIntz(1, keyz); try stmt.bindIntz(2, pctz); try stmt.bindText(3, note); try stmt.bindIntz(4, nowz); _ = try stmt.step(); }
pub fn setRetr(dbzz: *sqli.Dbzz, keyz: i64, note: []const u8, nowz: i64) !void { var stmt = try dbzz.prep("UPDATE code SET stat='ret',note=?2,updt=?3,rett=?3 WHERE keyz=?1 AND stat='act';"); defer stmt.fini(); try stmt.bindIntz(1, keyz); try stmt.bindText(2, note); try stmt.bindIntz(3, nowz); _ = try stmt.step(); }
pub fn page(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, stat: []const u8, plat: []const u8, hand: []const u8, lim: u32, skip: u32) ![]Code { var stmt = try dbzz.prep(SEL ++ "WHERE (?1='' OR stat=?1) AND (?2='' OR plat=?2) AND (?3='' OR hand=?3) ORDER BY updt DESC, keyz DESC LIMIT ?4 OFFSET ?5;"); defer stmt.fini(); try stmt.bindText(1, stat); try stmt.bindText(2, plat); try stmt.bindText(3, hand); try stmt.bindIntz(4, lim); try stmt.bindIntz(5, skip); var outp: std.ArrayList(Code) = .empty; while (try stmt.step()) try outp.append(allo, try rowRead(&stmt, allo)); return outp.items; }
pub fn counts(dbzz: *sqli.Dbzz) !Cnts { var stmt = try dbzz.prep("SELECT stat,COUNT(*) FROM code GROUP BY stat;"); defer stmt.fini(); var outp: Cnts = .{}; while (try stmt.step()) { const word = stmt.colzText(0); const numb = stmt.colzIntz(1); if (std.mem.eql(u8, word, "act")) outp.act = numb else if (std.mem.eql(u8, word, "ret")) outp.ret = numb; } return outp; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM code;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
