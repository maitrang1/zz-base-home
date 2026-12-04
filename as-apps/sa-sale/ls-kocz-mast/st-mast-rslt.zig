// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Result table: one row per creator, counters fed by inbox events
// Flo: ensure the row > one UPDATE per change; the caller owns the transaction
// I/O: Dbzz + creator id + values (caller) > Rslt
// ===================================================================
const std = @import("std"); const sqli = @import("st-mast-sqli.zig"); const type3 = @import("st-mast-type.zig");
pub const Rslt = type3.Rslt;
pub const Col = enum { shor, ship, dlvd, fail, issu, retr };
fn ensure(dbzz: *sqli.Dbzz, kocz: i64) !void { var stmt = try dbzz.prep("INSERT INTO rslt(kocz) VALUES(?1) ON CONFLICT(kocz) DO NOTHING;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); _ = try stmt.step(); }
pub fn get(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, kocz: i64) !Rslt { var stmt = try dbzz.prep("SELECT kocz,scor,brie,shor,ship,dlvd,fail,issu,retr,codz,last FROM rslt WHERE kocz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); if (!try stmt.step()) return .{ .kocz = kocz }; return .{ .kocz = stmt.colzIntz(0), .scor = stmt.colzIntz(1), .brie = try allo.dupe(u8, stmt.colzText(2)), .shor = stmt.colzIntz(3), .ship = stmt.colzIntz(4), .dlvd = stmt.colzIntz(5), .fail = stmt.colzIntz(6), .issu = stmt.colzIntz(7), .retr = stmt.colzIntz(8), .codz = try allo.dupe(u8, stmt.colzText(9)), .last = stmt.colzIntz(10) }; }
pub fn incr(dbzz: *sqli.Dbzz, kocz: i64, comptime col: Col, timz: i64) !void { try ensure(dbzz, kocz); var stmt = try dbzz.prep("UPDATE rslt SET " ++ @tagName(col) ++ "=" ++ @tagName(col) ++ "+1,last=MAX(last,?2) WHERE kocz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); try stmt.bindIntz(2, timz); _ = try stmt.step(); }
pub fn scorSet(dbzz: *sqli.Dbzz, kocz: i64, scor: i64, brie: []const u8) !void { try ensure(dbzz, kocz); var stmt = try dbzz.prep("UPDATE rslt SET scor=?2,brie=?3 WHERE kocz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); try stmt.bindIntz(2, scor); try stmt.bindText(3, brie); _ = try stmt.step(); }
pub fn codzSet(dbzz: *sqli.Dbzz, kocz: i64, codz: []const u8) !void { try ensure(dbzz, kocz); var stmt = try dbzz.prep("UPDATE rslt SET codz=?2 WHERE kocz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); try stmt.bindText(2, codz); _ = try stmt.step(); }
pub fn codzDrop(dbzz: *sqli.Dbzz, kocz: i64, codz: []const u8) !void { var stmt = try dbzz.prep("UPDATE rslt SET codz='' WHERE kocz=?1 AND codz=?2;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); try stmt.bindText(2, codz); _ = try stmt.step(); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
