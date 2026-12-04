// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Notify ledger (the outbox): one row per draft-ready, sent or dropped change, never any text
// Flo: insert one row per change > page after a cursor > count
// I/O: Dbzz + values (caller) > Ntfy rows (arena owned), counts
// ===================================================================
const std = @import("std"); const sqli = @import("st-repl-sqli.zig");
pub const Ntfy = struct { seqz: i64 = 0, evid: []const u8, kind: []const u8, chan: []const u8, cidz: []const u8, stat: []const u8, srcz: []const u8 = "", aigz: i64 = 0, ownr: []const u8 = "", timz: i64, runz: []const u8 = "" };
const SELC = "SELECT seqz,evid,kind,chan,cidz,stat,srcz,aigz,ownr,timz,runz FROM ntfy ";
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Ntfy { return .{ .seqz = stmt.colzIntz(0), .evid = try allo.dupe(u8, stmt.colzText(1)), .kind = try allo.dupe(u8, stmt.colzText(2)), .chan = try allo.dupe(u8, stmt.colzText(3)), .cidz = try allo.dupe(u8, stmt.colzText(4)), .stat = try allo.dupe(u8, stmt.colzText(5)), .srcz = try allo.dupe(u8, stmt.colzText(6)), .aigz = stmt.colzIntz(7), .ownr = try allo.dupe(u8, stmt.colzText(8)), .timz = stmt.colzIntz(9), .runz = try allo.dupe(u8, stmt.colzText(10)) }; }
pub fn insert(dbzz: *sqli.Dbzz, ntfy: Ntfy) !void { var stmt = try dbzz.prep("INSERT INTO ntfy(evid,kind,chan,cidz,stat,srcz,aigz,ownr,timz,runz) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10);"); defer stmt.fini(); try stmt.bindText(1, ntfy.evid); try stmt.bindText(2, ntfy.kind); try stmt.bindText(3, ntfy.chan); try stmt.bindText(4, ntfy.cidz); try stmt.bindText(5, ntfy.stat); try stmt.bindText(6, ntfy.srcz); try stmt.bindIntz(7, ntfy.aigz); try stmt.bindText(8, ntfy.ownr); try stmt.bindIntz(9, ntfy.timz); try stmt.bindText(10, ntfy.runz); _ = try stmt.step(); }
pub fn listAfter(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, afte: i64, limz: i64) ![]Ntfy { var stmt = try dbzz.prep(SELC ++ "WHERE seqz>?1 ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, afte); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Ntfy) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM ntfy;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
