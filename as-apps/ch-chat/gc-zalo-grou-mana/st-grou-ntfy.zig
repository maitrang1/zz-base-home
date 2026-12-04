// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Outbox rows: one per finished action (post sent/fail, rules sent, pinned, member in/out/depu/fail); no post text
// Flo: insert inside the same transaction as the change > page by cursor (seqz)
// I/O: Dbzz + values (ru, ct layers) > Ntfy rows
// ===================================================================
const std = @import("std"); const sqli = @import("st-grou-sqli.zig");
pub const Ntfy = struct { seqz: i64 = 0, kind: []const u8, gidz: []const u8, refz: []const u8, stat: []const u8, timz: i64, runz: []const u8 = "" };
pub fn insert(dbzz: *sqli.Dbzz, ntfy: Ntfy) !void { var stmt = try dbzz.prep("INSERT INTO ntfy(kind,gidz,refz,stat,timz,runz) VALUES(?1,?2,?3,?4,?5,?6);"); defer stmt.fini(); try stmt.bindText(1, ntfy.kind); try stmt.bindText(2, ntfy.gidz); try stmt.bindText(3, ntfy.refz); try stmt.bindText(4, ntfy.stat); try stmt.bindIntz(5, ntfy.timz); try stmt.bindText(6, ntfy.runz); _ = try stmt.step(); }
pub fn listAfter(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, afte: i64, limz: i64) ![]Ntfy { var stmt = try dbzz.prep("SELECT seqz,kind,gidz,refz,stat,timz,runz FROM ntfy WHERE seqz>?1 ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, afte); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Ntfy) = .empty; while (try stmt.step()) try outp.append(allo, .{ .seqz = stmt.colzIntz(0), .kind = try allo.dupe(u8, stmt.colzText(1)), .gidz = try allo.dupe(u8, stmt.colzText(2)), .refz = try allo.dupe(u8, stmt.colzText(3)), .stat = try allo.dupe(u8, stmt.colzText(4)), .timz = stmt.colzIntz(5), .runz = try allo.dupe(u8, stmt.colzText(6)) }); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM ntfy;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
