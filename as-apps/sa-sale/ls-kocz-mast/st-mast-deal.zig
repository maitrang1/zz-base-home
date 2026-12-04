// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Deal table: one deal per creator and campaign; insert, update, list, deals ending soon, sums
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + Deal (caller) > rows copied into the caller allocator
// ===================================================================
const std = @import("std"); const sqli = @import("st-mast-sqli.zig"); const type3 = @import("st-mast-type.zig");
pub const Deal = type3.Deal;
pub const Due = struct { deal: Deal, plat: []const u8, hand: []const u8 };
pub const Sums = struct { open: i64 = 0, fee: i64 = 0 };
const SEL = "SELECT d.keyz,d.kocz,d.camp,d.kind,d.star,d.endd,d.fee,d.dlvr,d.note,d.stat,d.cret,d.updt FROM deal d ";
fn rowRead(stmt: *sqli.Stmt, allo: std.mem.Allocator) !Deal { return .{ .keyz = stmt.colzIntz(0), .kocz = stmt.colzIntz(1), .camp = try allo.dupe(u8, stmt.colzText(2)), .kind = try allo.dupe(u8, stmt.colzText(3)), .star = stmt.colzIntz(4), .endd = stmt.colzIntz(5), .fee = stmt.colzIntz(6), .dlvr = stmt.colzIntz(7), .note = try allo.dupe(u8, stmt.colzText(8)), .stat = try allo.dupe(u8, stmt.colzText(9)), .cret = stmt.colzIntz(10), .updt = stmt.colzIntz(11) }; }
pub fn getCamp(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, kocz: i64, camp: []const u8) !?Deal { var stmt = try dbzz.prep(SEL ++ "WHERE d.kocz=?1 AND d.camp=?2;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); try stmt.bindText(2, camp); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
fn bindAll(stmt: *sqli.Stmt, dea: Deal) !void { try stmt.bindIntz(1, dea.kocz); try stmt.bindText(2, dea.camp); try stmt.bindText(3, dea.kind); try stmt.bindIntz(4, dea.star); try stmt.bindIntz(5, dea.endd); try stmt.bindIntz(6, dea.fee); try stmt.bindIntz(7, dea.dlvr); try stmt.bindText(8, dea.note); try stmt.bindText(9, dea.stat); }
pub fn insert(dbzz: *sqli.Dbzz, dea: Deal, nowz: i64) !i64 { var stmt = try dbzz.prep("INSERT INTO deal(kocz,camp,kind,star,endd,fee,dlvr,note,stat,cret,updt) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?10) RETURNING keyz;"); defer stmt.fini(); try bindAll(&stmt, dea); try stmt.bindIntz(10, nowz); if (!try stmt.step()) return error.SqliStep; return stmt.colzIntz(0); }
pub fn update(dbzz: *sqli.Dbzz, keyz: i64, dea: Deal, nowz: i64) !void { var stmt = try dbzz.prep("UPDATE deal SET kind=?3,star=?4,endd=?5,fee=?6,dlvr=?7,note=?8,stat=?9,updt=?10 WHERE keyz=?11 AND kocz=?1 AND camp=?2;"); defer stmt.fini(); try bindAll(&stmt, dea); try stmt.bindIntz(10, nowz); try stmt.bindIntz(11, keyz); _ = try stmt.step(); }
pub fn ofKocz(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, kocz: i64) ![]Deal { var stmt = try dbzz.prep(SEL ++ "WHERE d.kocz=?1 ORDER BY d.star DESC, d.keyz DESC;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); var outp: std.ArrayList(Deal) = .empty; while (try stmt.step()) try outp.append(allo, try rowRead(&stmt, allo)); return outp.items; }
pub fn dues(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, untl: i64, lim: u32) ![]Due { var stmt = try dbzz.prep("SELECT d.keyz,d.kocz,d.camp,d.kind,d.star,d.endd,d.fee,d.dlvr,d.note,d.stat,d.cret,d.updt,k.plat,k.hand FROM deal d JOIN kocz k ON k.keyz=d.kocz WHERE d.stat='open' AND d.endd>0 AND d.endd<=?1 ORDER BY d.endd, d.keyz LIMIT ?2;"); defer stmt.fini(); try stmt.bindIntz(1, untl); try stmt.bindIntz(2, lim); var outp: std.ArrayList(Due) = .empty; while (try stmt.step()) try outp.append(allo, .{ .deal = try rowRead(&stmt, allo), .plat = try allo.dupe(u8, stmt.colzText(12)), .hand = try allo.dupe(u8, stmt.colzText(13)) }); return outp.items; }
pub fn sums(dbzz: *sqli.Dbzz, kocz: i64) !Sums { var stmt = try dbzz.prep("SELECT COALESCE(SUM(stat='open'),0),COALESCE(SUM(CASE WHEN stat<>'canc' THEN fee ELSE 0 END),0) FROM deal WHERE kocz=?1;"); defer stmt.fini(); try stmt.bindIntz(1, kocz); if (!try stmt.step()) return .{}; return .{ .open = stmt.colzIntz(0), .fee = stmt.colzIntz(1) }; }
pub fn countOpen(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM deal WHERE stat='open';"); }
pub fn countAll(dbzz: *sqli.Dbzz) !i64 { return dbzz.pragGet("SELECT COUNT(*) FROM deal;"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
