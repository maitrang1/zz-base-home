// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Inbox memory: event ids already applied, and outbox files read in full
// Flo: insert-or-ignore on the id > file row keyed by path with its size
// I/O: Dbzz + id or path (caller) > bool or size
// ===================================================================
const std = @import("std"); const sqli = @import("st-trac-sqli.zig");
pub fn have(dbzz: *sqli.Dbzz, idkz: []const u8) !bool { var stmt = try dbzz.prep("SELECT 1 FROM seen WHERE idkz=?1;"); defer stmt.fini(); try stmt.bindText(1, idkz); return stmt.step(); }
pub fn add(dbzz: *sqli.Dbzz, idkz: []const u8, kind: []const u8, nowz: i64) !void { var stmt = try dbzz.prep("INSERT OR IGNORE INTO seen(idkz,kind,timz) VALUES(?1,?2,?3);"); defer stmt.fini(); try stmt.bindText(1, idkz); try stmt.bindText(2, kind); try stmt.bindIntz(3, nowz); _ = try stmt.step(); }
pub fn fileSize(dbzz: *sqli.Dbzz, path: []const u8) !?i64 { var stmt = try dbzz.prep("SELECT size FROM inbf WHERE path=?1;"); defer stmt.fini(); try stmt.bindText(1, path); if (!try stmt.step()) return null; return stmt.colzIntz(0); }
pub fn fileDone(dbzz: *sqli.Dbzz, path: []const u8, size: i64, nowz: i64) !void { var stmt = try dbzz.prep("INSERT INTO inbf(path,size,timz) VALUES(?1,?2,?3) ON CONFLICT(path) DO UPDATE SET size=excluded.size,timz=excluded.timz;"); defer stmt.fini(); try stmt.bindText(1, path); try stmt.bindIntz(2, size); try stmt.bindIntz(3, nowz); _ = try stmt.step(); }
pub fn countSeen(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM seen;"); }
pub fn countFile(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM inbf;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
