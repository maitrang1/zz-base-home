// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Usage table: one row per click, signup or order, unique per code and ref
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + usage values (caller) > rows and totals
// ===================================================================
const std = @import("std"); const sqli = @import("st-refe-sqli.zig"); const type3 = @import("st-refe-type.zig");
pub const Usez = type3.Usez; pub const Tots = type3.Tots;
pub fn getRefz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, code: i64, kind: []const u8, refz: []const u8) !?Usez { var stmt = try dbzz.prep("SELECT seqz,code,refz,kind,qtyz,amnt,timz FROM usez WHERE code=?1 AND kind=?3 AND refz=?2;"); defer stmt.fini(); try stmt.bindIntz(1, code); try stmt.bindText(2, refz); try stmt.bindText(3, kind); if (!try stmt.step()) return null; return .{ .seqz = stmt.colzIntz(0), .code = stmt.colzIntz(1), .refz = try allo.dupe(u8, stmt.colzText(2)), .kind = try allo.dupe(u8, stmt.colzText(3)), .qtyz = stmt.colzIntz(4), .amnt = stmt.colzIntz(5), .timz = stmt.colzIntz(6) }; }
pub fn add(dbzz: *sqli.Dbzz, use: Usez) !void { var stmt = try dbzz.prep("INSERT INTO usez(code,refz,kind,qtyz,amnt,timz) VALUES(?1,?2,?3,?4,?5,?6);"); defer stmt.fini(); try stmt.bindIntz(1, use.code); try stmt.bindText(2, use.refz); try stmt.bindText(3, use.kind); try stmt.bindIntz(4, use.qtyz); try stmt.bindIntz(5, use.amnt); try stmt.bindIntz(6, use.timz); _ = try stmt.step(); }
pub fn totals(dbzz: *sqli.Dbzz, code: i64) !Tots { var stmt = try dbzz.prep("SELECT kind,SUM(qtyz),SUM(amnt) FROM usez WHERE code=?1 GROUP BY kind;"); defer stmt.fini(); try stmt.bindIntz(1, code); var outp: Tots = .{}; while (try stmt.step()) { const word = stmt.colzText(0); const qtyz = stmt.colzIntz(1); const amnt = stmt.colzIntz(2); if (std.mem.eql(u8, word, "clik")) outp.clik = qtyz else if (std.mem.eql(u8, word, "sign")) outp.sign = qtyz else if (std.mem.eql(u8, word, "ordr")) { outp.ordr = qtyz; outp.revn = amnt; } else if (std.mem.eql(u8, word, "retn")) { outp.retn = qtyz; outp.refd = amnt; } } return outp; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM usez;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
