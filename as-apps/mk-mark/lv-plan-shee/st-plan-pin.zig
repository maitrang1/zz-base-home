// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Pin table: one row per pinned product of a session, ordered
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + Pin (caller) > rows copied into the caller allocator
// Run: zig build test -Dfile=st-plan-pin.zig
// ===================================================================
const std = @import("std"); const sqli = @import("st-plan-sqli.zig"); const type3 = @import("st-plan-type.zig");
pub const Pin = type3.Pin;
const SEL = "SELECT sess,ordz,skuz,offs,scrp FROM pin ";
fn rowRead(stmt: *sqli.Stmt, allo: std.mem.Allocator) !Pin { return .{ .sess = stmt.colzIntz(0), .ordz = stmt.colzIntz(1), .skuz = try allo.dupe(u8, stmt.colzText(2)), .offs = stmt.colzIntz(3), .scrp = try allo.dupe(u8, stmt.colzText(4)) }; }
pub fn get(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, sess: i64, ordz: i64) !?Pin { var stmt = try dbzz.prep(SEL ++ "WHERE sess=?1 AND ordz=?2;"); defer stmt.fini(); try stmt.bindIntz(1, sess); try stmt.bindIntz(2, ordz); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
pub fn put(dbzz: *sqli.Dbzz, pin: Pin) !void { var stmt = try dbzz.prep("INSERT INTO pin(sess,ordz,skuz,offs,scrp) VALUES(?1,?2,?3,?4,?5) ON CONFLICT(sess,ordz) DO UPDATE SET skuz=?3,offs=?4,scrp=?5;"); defer stmt.fini(); try stmt.bindIntz(1, pin.sess); try stmt.bindIntz(2, pin.ordz); try stmt.bindText(3, pin.skuz); try stmt.bindIntz(4, pin.offs); try stmt.bindText(5, pin.scrp); _ = try stmt.step(); }
pub fn list(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, sess: i64) ![]Pin { var stmt = try dbzz.prep(SEL ++ "WHERE sess=?1 ORDER BY ordz;"); defer stmt.fini(); try stmt.bindIntz(1, sess); var outp: std.ArrayList(Pin) = .empty; while (try stmt.step()) try outp.append(allo, try rowRead(&stmt, allo)); return outp.items; }
pub fn countOf(dbzz: *sqli.Dbzz, sess: i64) !i64 { var stmt = try dbzz.prep("SELECT COUNT(*) FROM pin WHERE sess=?1;"); defer stmt.fini(); try stmt.bindIntz(1, sess); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM pin;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
