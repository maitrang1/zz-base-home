// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Event rows: insert, find by id, payOS code reuse, per-order history
// Flo: insert one event > find by event id > code seen on any link > list an order's events > counts
// I/O: Dbzz + Even rows (caller) > rows, counts (link.db table even)
// ===================================================================
const std = @import("std"); const sqli = @import("st-link-sqli.zig");
pub const Even = struct { seqz: i64 = 0, evid: []const u8, kind: []const u8, ordr: []const u8, amnt: i64 = 0, urlz: []const u8 = "", code: i64 = 0, timz: i64, hash: []const u8, stat: []const u8, runz: []const u8 = "", cret: i64 = 0 };
const SELC = "SELECT seqz,evid,kind,ordr,amnt,urlz,code,timz,hash,stat,runz,cret FROM even ";
fn dupe(allo: std.mem.Allocator, stmt: *sqli.Stmt, indx: c_int) ![]const u8 { return allo.dupe(u8, stmt.colzText(indx)); }
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Even { return .{ .seqz = stmt.colzIntz(0), .evid = try dupe(allo, stmt, 1), .kind = try dupe(allo, stmt, 2), .ordr = try dupe(allo, stmt, 3), .amnt = stmt.colzIntz(4), .urlz = try dupe(allo, stmt, 5), .code = stmt.colzIntz(6), .timz = stmt.colzIntz(7), .hash = try dupe(allo, stmt, 8), .stat = try dupe(allo, stmt, 9), .runz = try dupe(allo, stmt, 10), .cret = stmt.colzIntz(11) }; }
pub fn findEvid(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, evid: []const u8) !?Even { var stmt = try dbzz.prep(SELC ++ "WHERE evid=?1;"); defer stmt.fini(); try stmt.bindText(1, evid); if (!try stmt.step()) return null; return try rowzRead(allo, &stmt); }
pub fn insert(dbzz: *sqli.Dbzz, even: Even) !void { var stmt = try dbzz.prep("INSERT INTO even(evid,kind,ordr,amnt,urlz,code,timz,hash,stat,runz,cret) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?11);"); defer stmt.fini(); try stmt.bindText(1, even.evid); try stmt.bindText(2, even.kind); try stmt.bindText(3, even.ordr); try stmt.bindIntz(4, even.amnt); try stmt.bindText(5, even.urlz); try stmt.bindIntz(6, even.code); try stmt.bindIntz(7, even.timz); try stmt.bindText(8, even.hash); try stmt.bindText(9, even.stat); try stmt.bindText(10, even.runz); try stmt.bindIntz(11, even.cret); _ = try stmt.step(); }
pub fn codeSeen(dbzz: *sqli.Dbzz, code: i64) !bool { var stmt = try dbzz.prep("SELECT count(*) FROM even WHERE kind='link' AND code=?1;"); defer stmt.fini(); try stmt.bindIntz(1, code); _ = try stmt.step(); return stmt.colzIntz(0) > 0; }
pub fn listOrdr(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, ordr: []const u8, limz: i64) ![]Even { var stmt = try dbzz.prep(SELC ++ "WHERE ordr=?1 ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindText(1, ordr); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Even) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countEven(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM even;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
