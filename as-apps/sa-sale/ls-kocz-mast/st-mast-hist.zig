// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: History table: one row per status change, never edited
// Flo: insert > newest rows per creator
// I/O: Dbzz + Hist (caller) > sequence number, rows
// ===================================================================
const std = @import("std"); const sqli = @import("st-mast-sqli.zig"); const type3 = @import("st-mast-type.zig");
pub const Hist = type3.Hist;
pub fn add(dbzz: *sqli.Dbzz, his: Hist) !i64 { var stmt = try dbzz.prep("INSERT INTO hist(kocz,frmz,toz,whyz,note,timz) VALUES(?1,?2,?3,?4,?5,?6) RETURNING seqz;"); defer stmt.fini(); try stmt.bindIntz(1, his.kocz); try stmt.bindText(2, his.frmz); try stmt.bindText(3, his.toz); try stmt.bindText(4, his.whyz); try stmt.bindText(5, his.note); try stmt.bindIntz(6, his.timz); if (!try stmt.step()) return error.SqliStep; return stmt.colzIntz(0); }
pub fn last(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, kocz: i64, lim: u32) ![]Hist { var stmt = try dbzz.prep("SELECT seqz,kocz,frmz,toz,whyz,note,timz FROM hist WHERE kocz=?1 ORDER BY seqz DESC LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); try stmt.bindIntz(2, lim); var outp: std.ArrayList(Hist) = .empty; while (try stmt.step()) try outp.append(allo, .{ .seqz = stmt.colzIntz(0), .kocz = stmt.colzIntz(1), .frmz = try allo.dupe(u8, stmt.colzText(2)), .toz = try allo.dupe(u8, stmt.colzText(3)), .whyz = try allo.dupe(u8, stmt.colzText(4)), .note = try allo.dupe(u8, stmt.colzText(5)), .timz = stmt.colzIntz(6) }); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM hist;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
