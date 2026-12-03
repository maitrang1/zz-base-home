// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: History table: one row per status change
// Flo: append only; read by order
// I/O: Dbzz (caller) > rows copied into the caller allocator
// ===================================================================
const std = @import("std"); const sqli = @import("st-ship-sqli.zig"); const type3 = @import("st-ship-type.zig");
pub fn add(dbzz: *sqli.Dbzz, ordr: i64, fromz: []const u8, toz: []const u8, whyz: []const u8, timz: i64) !void { var stmt = try dbzz.prep("INSERT INTO hist(ordr,fromz,toz,whyz,timz) VALUES(?1,?2,?3,?4,?5);"); defer stmt.fini(); try stmt.bindIntz(1, ordr); try stmt.bindText(2, fromz); try stmt.bindText(3, toz); try stmt.bindText(4, whyz); try stmt.bindIntz(5, timz); _ = try stmt.step(); }
pub fn forOrdr(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, ordr: i64) ![]type3.Hrow { var stmt = try dbzz.prep("SELECT seqz,fromz,toz,whyz,timz FROM hist WHERE ordr=?1 ORDER BY seqz;"); defer stmt.fini(); try stmt.bindIntz(1, ordr); var outp: std.ArrayList(type3.Hrow) = .empty; while (try stmt.step()) try outp.append(allo, .{ .seqz = stmt.colzIntz(0), .fromz = try allo.dupe(u8, stmt.colzText(1)), .toz = try allo.dupe(u8, stmt.colzText(2)), .whyz = try allo.dupe(u8, stmt.colzText(3)), .timz = stmt.colzIntz(4) }); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM hist;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
