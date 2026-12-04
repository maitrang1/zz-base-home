// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: AI call log: one row per AI attempt, counted for the daily cap
// Flo: insert one row per attempt (tool, ok) > count attempts since the start of a UTC day
// I/O: Dbzz + values (caller) > counts
// ===================================================================
const std = @import("std"); const sqli = @import("st-repl-sqli.zig");
pub const DAYZ: i64 = 86400000;
pub fn insert(dbzz: *sqli.Dbzz, evid: []const u8, tool: []const u8, okay: bool, timz: i64, runz: []const u8) !void { var stmt = try dbzz.prep("INSERT INTO aicl(evid,tool,okay,timz,runz) VALUES(?1,?2,?3,?4,?5);"); defer stmt.fini(); try stmt.bindText(1, evid); try stmt.bindText(2, tool); try stmt.bindIntz(3, if (okay) 1 else 0); try stmt.bindIntz(4, timz); try stmt.bindText(5, runz); _ = try stmt.step(); }
pub fn dayStart(nowz: i64) i64 { return nowz - @mod(nowz, DAYZ); }
pub fn countToday(dbzz: *sqli.Dbzz, nowz: i64) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM aicl WHERE timz>=?1 AND timz<?2;"); defer stmt.fini(); try stmt.bindIntz(1, dayStart(nowz)); try stmt.bindIntz(2, dayStart(nowz) + DAYZ); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM aicl;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
