// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tool-run log: one row per action handed to a tool (ok, failed, blocked), read back for caps, gaps and tries
// Flo: insert after each run > counts per group or account inside a time window
// I/O: Dbzz + values (ru, ct layers) > counts, last time
// ===================================================================
const std = @import("std"); const sqli = @import("st-grou-sqli.zig");
pub const Okay = enum(i64) { fail = 0, okay = 1, bloc = 2 };
pub fn insert(dbzz: *sqli.Dbzz, kind: []const u8, gidz: []const u8, acct: []const u8, refz: []const u8, okay: Okay, code: i64, timz: i64, runz: []const u8) !void { var stmt = try dbzz.prep("INSERT INTO actl(kind,gidz,acct,refz,okay,code,timz,runz) VALUES(?1,?2,?3,?4,?5,?6,?7,?8);"); defer stmt.fini(); try stmt.bindText(1, kind); try stmt.bindText(2, gidz); try stmt.bindText(3, acct); try stmt.bindText(4, refz); try stmt.bindIntz(5, @intFromEnum(okay)); try stmt.bindIntz(6, code); try stmt.bindIntz(7, timz); try stmt.bindText(8, runz); _ = try stmt.step(); }
// posts (and rules posts) that went out in one group in [from, toz)
pub fn postCount(dbzz: *sqli.Dbzz, gidz: []const u8, from: i64, toz: i64) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM actl WHERE gidz=?1 AND kind IN ('post','rule') AND okay=1 AND timz>=?2 AND timz<?3;"); defer stmt.fini(); try stmt.bindText(1, gidz); try stmt.bindIntz(2, from); try stmt.bindIntz(3, toz); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn postLast(dbzz: *sqli.Dbzz, gidz: []const u8) !i64 { var stmt = try dbzz.prep("SELECT coalesce(max(timz),0) FROM actl WHERE gidz=?1 AND kind IN ('post','rule') AND okay=1;"); defer stmt.fini(); try stmt.bindText(1, gidz); _ = try stmt.step(); return stmt.colzIntz(0); }
// member actions one Zalo account ran (ok or failed; blocked ones did not run) in [from, toz)
pub fn membCount(dbzz: *sqli.Dbzz, acct: []const u8, from: i64, toz: i64) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM actl WHERE acct=?1 AND kind IN ('addm','delm','depu') AND okay IN (0,1) AND timz>=?2 AND timz<?3;"); defer stmt.fini(); try stmt.bindText(1, acct); try stmt.bindIntz(2, from); try stmt.bindIntz(3, toz); _ = try stmt.step(); return stmt.colzIntz(0); }
// failed runs of one kind in one group in [from, toz) (rules post and pin retry limit)
pub fn failCount(dbzz: *sqli.Dbzz, gidz: []const u8, kind: []const u8, from: i64, toz: i64) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM actl WHERE gidz=?1 AND kind=?2 AND okay=0 AND timz>=?3 AND timz<?4;"); defer stmt.fini(); try stmt.bindText(1, gidz); try stmt.bindText(2, kind); try stmt.bindIntz(3, from); try stmt.bindIntz(4, toz); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn countFrom(dbzz: *sqli.Dbzz, from: i64, toz: i64) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM actl WHERE timz>=?1 AND timz<?2;"); defer stmt.fini(); try stmt.bindIntz(1, from); try stmt.bindIntz(2, toz); _ = try stmt.step(); return stmt.colzIntz(0); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
