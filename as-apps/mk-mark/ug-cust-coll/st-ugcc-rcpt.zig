// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Receipt table: one row per adapter result, unique per req, phase, kind and ref
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + receipt values (caller) > rows and totals
// ===================================================================
const std = @import("std"); const sqli = @import("st-ugcc-sqli.zig"); const type3 = @import("st-ugcc-type.zig");
pub const Rcpt = type3.Rcpt; pub const Tots = type3.Tots;
pub fn getRefz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, req: i64, phas: []const u8, kind: []const u8, refz: []const u8) !?Rcpt { var stmt = try dbzz.prep("SELECT seqz,req,refz,phas,kind,remo,timz FROM rcpt WHERE req=?1 AND phas=?2 AND kind=?3 AND refz=?4;"); defer stmt.fini(); try stmt.bindIntz(1, req); try stmt.bindText(2, phas); try stmt.bindText(3, kind); try stmt.bindText(4, refz); if (!try stmt.step()) return null; return .{ .seqz = stmt.colzIntz(0), .req = stmt.colzIntz(1), .refz = try allo.dupe(u8, stmt.colzText(2)), .phas = try allo.dupe(u8, stmt.colzText(3)), .kind = try allo.dupe(u8, stmt.colzText(4)), .remo = try allo.dupe(u8, stmt.colzText(5)), .timz = stmt.colzIntz(6) }; }
pub fn add(dbzz: *sqli.Dbzz, rec: Rcpt) !void { var stmt = try dbzz.prep("INSERT INTO rcpt(req,refz,phas,kind,remo,timz) VALUES(?1,?2,?3,?4,?5,?6);"); defer stmt.fini(); try stmt.bindIntz(1, rec.req); try stmt.bindText(2, rec.refz); try stmt.bindText(3, rec.phas); try stmt.bindText(4, rec.kind); try stmt.bindText(5, rec.remo); try stmt.bindIntz(6, rec.timz); _ = try stmt.step(); }
pub fn totals(dbzz: *sqli.Dbzz, req: i64) !Tots { var stmt = try dbzz.prep("SELECT phas,kind,COUNT(*) FROM rcpt WHERE req=?1 GROUP BY phas,kind;"); defer stmt.fini(); try stmt.bindIntz(1, req); var outp: Tots = .{}; while (try stmt.step()) { const pha = stmt.colzText(0); const okay = std.mem.eql(u8, stmt.colzText(1), "okay"); const numb = stmt.colzIntz(2); if (std.mem.eql(u8, pha, "send")) { if (okay) outp.send_okay = numb else outp.send_fail = numb; } else if (std.mem.eql(u8, pha, "use")) { if (okay) outp.use_okay = numb else outp.use_fail = numb; } else { if (okay) outp.stop_okay = numb else outp.stop_fail = numb; } } return outp; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM rcpt;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
