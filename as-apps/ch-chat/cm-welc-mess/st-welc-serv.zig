// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Served-welcome ledger: idempotent by event id, outbox cursor, misses
// Flo: find by evid > insert once (unique evid) > last welcome per chat > page after a cursor > group fallbacks
// I/O: Dbzz + values (caller) > Serv rows (arena owned), counts
// ===================================================================
const std = @import("std"); const sqli = @import("st-welc-sqli.zig");
pub const Serv = struct { seqz: i64, evid: []const u8, cidz: []const u8, chan: []const u8, tagz: []const u8, tkey: i64, levl: i64, timz: i64, runz: []const u8, inpt: []const u8, outp: []const u8 };
pub const Miss = struct { tagz: []const u8, chan: []const u8, levl: i64, cntz: i64, lastz: i64 };
const SELC = "SELECT seqz,evid,cidz,chan,tagz,tkey,levl,timz,runz,inpt,outp FROM serv ";
fn rowzRead(allo: std.mem.Allocator, stmt: *sqli.Stmt) !Serv { return .{ .seqz = stmt.colzIntz(0), .evid = try allo.dupe(u8, stmt.colzText(1)), .cidz = try allo.dupe(u8, stmt.colzText(2)), .chan = try allo.dupe(u8, stmt.colzText(3)), .tagz = try allo.dupe(u8, stmt.colzText(4)), .tkey = stmt.colzIntz(5), .levl = stmt.colzIntz(6), .timz = stmt.colzIntz(7), .runz = try allo.dupe(u8, stmt.colzText(8)), .inpt = try allo.dupe(u8, stmt.colzText(9)), .outp = try allo.dupe(u8, stmt.colzText(10)) }; }
pub fn findEvid(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, evid: []const u8) !?Serv { var stmt = try dbzz.prep(SELC ++ "WHERE evid=?1;"); defer stmt.fini(); try stmt.bindText(1, evid); if (!try stmt.step()) return null; return try rowzRead(allo, &stmt); }
pub fn insert(dbzz: *sqli.Dbzz, serv: Serv) !void { var stmt = try dbzz.prep("INSERT INTO serv(evid,cidz,chan,tagz,tkey,levl,timz,runz,inpt,outp) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10);"); defer stmt.fini(); try stmt.bindText(1, serv.evid); try stmt.bindText(2, serv.cidz); try stmt.bindText(3, serv.chan); try stmt.bindText(4, serv.tagz); try stmt.bindIntz(5, serv.tkey); try stmt.bindIntz(6, serv.levl); try stmt.bindIntz(7, serv.timz); try stmt.bindText(8, serv.runz); try stmt.bindText(9, serv.inpt); try stmt.bindText(10, serv.outp); _ = try stmt.step(); }
pub fn lastChat(dbzz: *sqli.Dbzz, cidz: []const u8, chan: []const u8) !?i64 { if (cidz.len == 0) return null; var stmt = try dbzz.prep("SELECT max(timz) FROM serv WHERE cidz=?1 AND chan=?2;"); defer stmt.fini(); try stmt.bindText(1, cidz); try stmt.bindText(2, chan); if (!try stmt.step()) return null; const text = stmt.colzText(0); if (text.len == 0) return null; return stmt.colzIntz(0); }
pub fn listAfter(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, afte: i64, limz: i64) ![]Serv { var stmt = try dbzz.prep(SELC ++ "WHERE seqz>?1 ORDER BY seqz LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, afte); try stmt.bindIntz(2, limz); var outp: std.ArrayList(Serv) = .empty; while (try stmt.step()) try outp.append(allo, try rowzRead(allo, &stmt)); return outp.items; }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM serv;"); }
pub fn countMiss(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT count(*) FROM serv WHERE levl>0;"); }
pub fn missList(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, limz: i64) ![]Miss { var stmt = try dbzz.prep("SELECT tagz,chan,levl,count(*),max(timz) FROM serv WHERE levl>0 GROUP BY tagz,chan,levl ORDER BY 4 DESC,1,2,3 LIMIT ?1;"); defer stmt.fini(); try stmt.bindIntz(1, limz); var outp: std.ArrayList(Miss) = .empty; while (try stmt.step()) try outp.append(allo, .{ .tagz = try allo.dupe(u8, stmt.colzText(0)), .chan = try allo.dupe(u8, stmt.colzText(1)), .levl = stmt.colzIntz(2), .cntz = stmt.colzIntz(3), .lastz = stmt.colzIntz(4) }); return outp.items; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
