// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Receipt table: one row per adapter result, unique per product, kind and ref
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + receipt values (caller) > rows and totals
// ===================================================================
const std = @import("std"); const sqli = @import("st-prod-sqli.zig"); const type3 = @import("st-prod-type.zig");
pub const Rcpt = type3.Rcpt; pub const Tots = type3.Tots;
pub fn getRefz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, item: i64, kind: []const u8, refz: []const u8) !?Rcpt { var stmt = try dbzz.prep("SELECT seqz,item,refz,kind,vers,remo,timz FROM rcpt WHERE item=?1 AND kind=?3 AND refz=?2;"); defer stmt.fini(); try stmt.bindIntz(1, item); try stmt.bindText(2, refz); try stmt.bindText(3, kind); if (!try stmt.step()) return null; return .{ .seqz = stmt.colzIntz(0), .item = stmt.colzIntz(1), .refz = try allo.dupe(u8, stmt.colzText(2)), .kind = try allo.dupe(u8, stmt.colzText(3)), .vers = stmt.colzIntz(4), .remo = try allo.dupe(u8, stmt.colzText(5)), .timz = stmt.colzIntz(6) }; }
pub fn add(dbzz: *sqli.Dbzz, rec: Rcpt) !void { var stmt = try dbzz.prep("INSERT INTO rcpt(item,refz,kind,vers,remo,timz) VALUES(?1,?2,?3,?4,?5,?6);"); defer stmt.fini(); try stmt.bindIntz(1, rec.item); try stmt.bindText(2, rec.refz); try stmt.bindText(3, rec.kind); try stmt.bindIntz(4, rec.vers); try stmt.bindText(5, rec.remo); try stmt.bindIntz(6, rec.timz); _ = try stmt.step(); }
pub fn totals(dbzz: *sqli.Dbzz, item: i64) !Tots { var stmt = try dbzz.prep("SELECT kind,COUNT(*) FROM rcpt WHERE item=?1 GROUP BY kind;"); defer stmt.fini(); try stmt.bindIntz(1, item); var outp: Tots = .{}; while (try stmt.step()) { const word = stmt.colzText(0); const numb = stmt.colzIntz(1); if (std.mem.eql(u8, word, "okay")) outp.okay = numb else if (std.mem.eql(u8, word, "fail")) outp.fail = numb; } return outp; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM rcpt;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
