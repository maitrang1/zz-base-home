// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Outbox rows: one per captured event, no personal data
// Flo: insert one row > page by cursor in order > count
// I/O: Dbzz + Ntfy rows (caller) > pages, counts (lead.db table ntfy)
// ===================================================================
const std = @import("std"); const sqli = @import("st-lead-sqli.zig");
pub const Ntfy = struct { seqz: i64 = 0, kind: []const u8, leid: []const u8, srcz: []const u8, tagz: []const u8, purp: []const u8, phon_have: bool, mail_have: bool, timz: i64, runz: []const u8 = "" };
const SELC = "SELECT seqz,kind,leid,srcz,tagz,purp,phon_have,mail_have,timz,runz FROM ntfy ";
fn dupe(allo: std.mem.Allocator, stmt: *sqli.Stmt, indx: c_int) ![]const u8 { return allo.dupe(u8, stmt.colzText(indx)); }
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Ntfy { return .{ .seqz = stmt.colzIntz(0), .kind = try dupe(allo, stmt, 1), .leid = try dupe(allo, stmt, 2), .srcz = try dupe(allo, stmt, 3), .tagz = try dupe(allo, stmt, 4), .purp = try dupe(allo, stmt, 5), .phon_have = stmt.colzIntz(6) != 0, .mail_have = stmt.colzIntz(7) != 0, .timz = stmt.colzIntz(8), .runz = try dupe(allo, stmt, 9) }; }
pub fn insert(dbzz: *sqli.Dbzz, ntfy: Ntfy) !void { var stmt = try dbzz.prep("INSERT INTO ntfy(kind,leid,srcz,tagz,purp,phon_have,mail_have,timz,runz) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9);"); defer stmt.fini(); try stmt.bindText(1, ntfy.kind); try stmt.bindText(2, ntfy.leid); try stmt.bindText(3, ntfy.srcz); try stmt.bindText(4, ntfy.tagz); try stmt.bindText(5, ntfy.purp); try stmt.bindIntz(6, @intFromBool(ntfy.phon_have)); try stmt.bindIntz(7, @intFromBool(ntfy.mail_have)); try stmt.bindIntz(8, ntfy.timz); try stmt.bindText(9, ntfy.runz); _ = try stmt.step(); }
pub fn listAfter(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, afte: i64, limz: i64) ![]Ntfy { var stmt = try dbzz.prep(SELC ++ "WHERE seqz>?1 ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, afte); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Ntfy) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM ntfy;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
