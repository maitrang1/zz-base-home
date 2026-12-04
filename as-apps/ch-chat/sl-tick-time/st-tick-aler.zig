// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Alert ledger (the outbox): one row per chat wait and level, cursor pages, counts
// Flo: highest level already raised for a wait > insert a new higher level once > page after a cursor > count breaches in a window
// I/O: Dbzz + values (caller) > Aler rows (arena owned), counts
// ===================================================================
const std = @import("std"); const sqli = @import("st-tick-sqli.zig");
pub const Aler = struct { seqz: i64, chan: []const u8, cidz: []const u8, wait: i64, levl: i64, elap: i64, targ: i64, timz: i64, runz: []const u8 };
const SELC = "SELECT seqz,chan,cidz,wait,levl,elap,targ,timz,runz FROM aler ";
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Aler { return .{ .seqz = stmt.colzIntz(0), .chan = try allo.dupe(u8, stmt.colzText(1)), .cidz = try allo.dupe(u8, stmt.colzText(2)), .wait = stmt.colzIntz(3), .levl = stmt.colzIntz(4), .elap = stmt.colzIntz(5), .targ = stmt.colzIntz(6), .timz = stmt.colzIntz(7), .runz = try allo.dupe(u8, stmt.colzText(8)) }; }
pub fn levlMax(dbzz: *sqli.Dbzz, chan: []const u8, cidz: []const u8, wait: i64) !i64 { var stmt = try dbzz.prep("SELECT COALESCE(MAX(levl),0) FROM aler WHERE chan=?1 AND cidz=?2 AND wait=?3;"); defer stmt.fini(); try stmt.bindText(1, chan); try stmt.bindText(2, cidz); try stmt.bindIntz(3, wait); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn insert(dbzz: *sqli.Dbzz, aler: Aler) !void { var stmt = try dbzz.prep("INSERT INTO aler(chan,cidz,wait,levl,elap,targ,timz,runz) VALUES(?1,?2,?3,?4,?5,?6,?7,?8);"); defer stmt.fini(); try stmt.bindText(1, aler.chan); try stmt.bindText(2, aler.cidz); try stmt.bindIntz(3, aler.wait); try stmt.bindIntz(4, aler.levl); try stmt.bindIntz(5, aler.elap); try stmt.bindIntz(6, aler.targ); try stmt.bindIntz(7, aler.timz); try stmt.bindText(8, aler.runz); _ = try stmt.step(); }
pub fn listAfter(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, afte: i64, limz: i64) ![]Aler { var stmt = try dbzz.prep(SELC ++ "WHERE seqz>?1 ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, afte); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Aler) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM aler;"); }
pub fn countWind(dbzz: *sqli.Dbzz, chan: []const u8, levl: i64, from: i64, upto: i64) !i64 { var stmt = try dbzz.prep("SELECT count(DISTINCT chan||'|'||cidz||'|'||wait) FROM aler WHERE levl>=?1 AND wait>=?2 AND wait<?3 AND (?4='' OR chan=?4);"); defer stmt.fini(); try stmt.bindIntz(1, levl); try stmt.bindIntz(2, from); try stmt.bindIntz(3, upto); try stmt.bindText(4, chan); _ = try stmt.step(); return stmt.colzIntz(0); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
