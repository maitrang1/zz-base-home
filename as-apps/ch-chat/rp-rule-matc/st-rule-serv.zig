// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Answered-and-missed ledger: idempotent by event id, outbox cursor, miss report
// Flo: find by evid > insert once (unique evid) > page hits after a cursor > group misses by cleaned words
// I/O: Dbzz + values (caller) > Serv rows (arena owned), counts
// ===================================================================
const std = @import("std"); const sqli = @import("st-rule-sqli.zig");
pub const Serv = struct { seqz: i64, evid: []const u8, cidz: []const u8, chan: []const u8, matc: i64, rkey: i64, timz: i64, runz: []const u8, inpt: []const u8, mtxt: []const u8, outp: []const u8 };
pub const Miss = struct { mtxt: []const u8, chan: []const u8, cntz: i64, lastz: i64 };
const SELC = "SELECT seqz,evid,cidz,chan,matc,rkey,timz,runz,inpt,mtxt,outp FROM serv ";
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Serv { return .{ .seqz = stmt.colzIntz(0), .evid = try allo.dupe(u8, stmt.colzText(1)), .cidz = try allo.dupe(u8, stmt.colzText(2)), .chan = try allo.dupe(u8, stmt.colzText(3)), .matc = stmt.colzIntz(4), .rkey = stmt.colzIntz(5), .timz = stmt.colzIntz(6), .runz = try allo.dupe(u8, stmt.colzText(7)), .inpt = try allo.dupe(u8, stmt.colzText(8)), .mtxt = try allo.dupe(u8, stmt.colzText(9)), .outp = try allo.dupe(u8, stmt.colzText(10)) }; }
pub fn findEvid(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, evid: []const u8) !?Serv { var stmt = try dbzz.prep(SELC ++ "WHERE evid=?1;"); defer stmt.fini(); try stmt.bindText(1, evid); if (!try stmt.step()) return null; return try rowzRead(allo, &stmt); }
pub fn insert(dbzz: *sqli.Dbzz, serv: Serv) !void { var stmt = try dbzz.prep("INSERT INTO serv(evid,cidz,chan,matc,rkey,timz,runz,inpt,mtxt,outp) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10);"); defer stmt.fini(); try stmt.bindText(1, serv.evid); try stmt.bindText(2, serv.cidz); try stmt.bindText(3, serv.chan); try stmt.bindIntz(4, serv.matc); try stmt.bindIntz(5, serv.rkey); try stmt.bindIntz(6, serv.timz); try stmt.bindText(7, serv.runz); try stmt.bindText(8, serv.inpt); try stmt.bindText(9, serv.mtxt); try stmt.bindText(10, serv.outp); _ = try stmt.step(); }
pub fn listAfter(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, afte: i64, limz: i64) ![]Serv { var stmt = try dbzz.prep(SELC ++ "WHERE seqz>?1 AND matc=1 ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, afte); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Serv) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM serv;"); }
pub fn countMiss(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM serv WHERE matc=0;"); }
pub fn countRule(dbzz: *sqli.Dbzz, rkey: i64) !i64 { var stmt = try dbzz.prep("SELECT count(*) FROM serv WHERE matc=1 AND rkey=?1;"); defer stmt.fini(); try stmt.bindIntz(1, rkey); _ = try stmt.step(); return stmt.colzIntz(0); }
pub fn missList(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, chan: []const u8, limz: i64) ![]Miss { var stmt = try dbzz.prep("SELECT mtxt,chan,count(*),max(timz) FROM serv WHERE matc=0 AND (?1='' OR chan=?1) GROUP BY mtxt,chan ORDER BY 3 DESC,4 DESC,1,2 LIMIT ?2;"); defer stmt.fini(); try stmt.bindText(1, chan); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Miss) = .empty; while (try stmt.step()) try outp.append(allo, .{ .mtxt = try allo.dupe(u8, stmt.colzText(0)), .chan = try allo.dupe(u8, stmt.colzText(1)), .cntz = stmt.colzIntz(2), .lastz = stmt.colzIntz(3) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
