// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Outbox rows: one per order state change, with the chat text to send
// Flo: insert one row > page by cursor in order > count
// I/O: Dbzz + Ntfy rows (caller) > pages, counts (link.db table ntfy)
// ===================================================================
const std = @import("std"); const sqli = @import("st-link-sqli.zig");
pub const Ntfy = struct { seqz: i64 = 0, kind: []const u8, ordr: []const u8, chan: []const u8, cidz: []const u8, amnt: i64, paid: i64 = 0, urlz: []const u8 = "", text: []const u8 = "", timz: i64, runz: []const u8 = "" };
const SELC = "SELECT seqz,kind,ordr,chan,cidz,amnt,paid,urlz,text,timz,runz FROM ntfy ";
fn dupe(allo: std.mem.Allocator, stmt: *sqli.Stmt, indx: c_int) ![]const u8 { return allo.dupe(u8, stmt.colzText(indx)); }
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Ntfy { return .{ .seqz = stmt.colzIntz(0), .kind = try dupe(allo, stmt, 1), .ordr = try dupe(allo, stmt, 2), .chan = try dupe(allo, stmt, 3), .cidz = try dupe(allo, stmt, 4), .amnt = stmt.colzIntz(5), .paid = stmt.colzIntz(6), .urlz = try dupe(allo, stmt, 7), .text = try dupe(allo, stmt, 8), .timz = stmt.colzIntz(9), .runz = try dupe(allo, stmt, 10) }; }
pub fn insert(dbzz: *sqli.Dbzz, ntfy: Ntfy) !void { var stmt = try dbzz.prep("INSERT INTO ntfy(kind,ordr,chan,cidz,amnt,paid,urlz,text,timz,runz) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10);"); defer stmt.fini(); try stmt.bindText(1, ntfy.kind); try stmt.bindText(2, ntfy.ordr); try stmt.bindText(3, ntfy.chan); try stmt.bindText(4, ntfy.cidz); try stmt.bindIntz(5, ntfy.amnt); try stmt.bindIntz(6, ntfy.paid); try stmt.bindText(7, ntfy.urlz); try stmt.bindText(8, ntfy.text); try stmt.bindIntz(9, ntfy.timz); try stmt.bindText(10, ntfy.runz); _ = try stmt.step(); }
pub fn listAfter(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, afte: i64, limz: i64) ![]Ntfy { var stmt = try dbzz.prep(SELC ++ "WHERE seqz>?1 ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, afte); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Ntfy) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM ntfy;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
