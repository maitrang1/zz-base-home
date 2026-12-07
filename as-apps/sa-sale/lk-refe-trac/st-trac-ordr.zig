// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Order table: one row per order ref, matched or not against a referral code
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + Ordr (caller) > rows and counts
// ===================================================================
const std = @import("std"); const sqli = @import("st-trac-sqli.zig"); const type3 = @import("st-trac-type.zig");
pub const Ordr = type3.Ordr;
pub const Cnts = struct { pend: i64 = 0, conf: i64 = 0, unkn: i64 = 0, retd: i64 = 0 };
const SEL = "SELECT keyz,ordz,codz,cust,amnt,timz,matc FROM ordr ";
fn txtz(stmt: *sqli.Stmt, allo: std.mem.Allocator, indx: c_int) ![]const u8 { return allo.dupe(u8, stmt.colzText(indx)); }
fn rowRead(stmt: *sqli.Stmt, allo: std.mem.Allocator) !Ordr { return .{ .keyz = stmt.colzIntz(0), .ordz = try txtz(stmt, allo, 1), .codz = try txtz(stmt, allo, 2), .cust = try txtz(stmt, allo, 3), .amnt = stmt.colzIntz(4), .timz = stmt.colzIntz(5), .matc = try txtz(stmt, allo, 6) }; }
pub fn getOrdz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, ordz: []const u8) !?Ordr { var stmt = try dbzz.prep(SEL ++ "WHERE ordz=?1;"); defer stmt.fini(); try stmt.bindText(1, ordz); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn getKeyz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, keyz: i64) !?Ordr { var stmt = try dbzz.prep(SEL ++ "WHERE keyz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, keyz); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn insert(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, ord: Ordr) !i64 { var stmt = try dbzz.prep("INSERT INTO ordr(ordz,codz,cust,amnt,timz,matc) VALUES(?1,?2,?3,?4,?5,?6);"); defer stmt.fini(); try stmt.bindText(1, ord.ordz); try stmt.bindText(2, ord.codz); try stmt.bindText(3, ord.cust); try stmt.bindIntz(4, ord.amnt); try stmt.bindIntz(5, ord.timz); try stmt.bindText(6, ord.matc); _ = try stmt.step(); return (try getOrdz(dbzz, allo, ord.ordz)).?.keyz; }
pub fn setMatc(dbzz: *sqli.Dbzz, keyz: i64, matc: []const u8) !void { var stmt = try dbzz.prep("UPDATE ordr SET matc=?2 WHERE keyz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, keyz); try stmt.bindText(2, matc); _ = try stmt.step(); }
pub fn page(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, matc: []const u8, codz: []const u8, lim: u32, skip: u32) ![]Ordr { var stmt = try dbzz.prep(SEL ++ "WHERE (?1='' OR matc=?1) AND (?2='' OR codz=?2) ORDER BY timz DESC, keyz DESC LIMIT ?3 OFFSET ?4;"); defer stmt.fini(); try stmt.bindText(1, matc); try stmt.bindText(2, codz); try stmt.bindIntz(3, lim); try stmt.bindIntz(4, skip); var outp: std.ArrayList(Ordr) = .empty; while (try stmt.step()) try outp.append(allo, try rowRead(&stmt, allo)); return outp.items; }
pub fn counts(dbzz: *sqli.Dbzz) !Cnts { var stmt = try dbzz.prep("SELECT matc,COUNT(*) FROM ordr GROUP BY matc;"); defer stmt.fini(); var outp: Cnts = .{}; while (try stmt.step()) { const word = stmt.colzText(0); const numb = stmt.colzIntz(1); if (std.mem.eql(u8, word, "pend")) outp.pend = numb else if (std.mem.eql(u8, word, "conf")) outp.conf = numb else if (std.mem.eql(u8, word, "unkn")) outp.unkn = numb else if (std.mem.eql(u8, word, "retd")) outp.retd = numb; } return outp; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM ordr;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
