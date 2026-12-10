// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fake-score table: one row per creator; insert, update, page (filters, sorts), counts per verdict
// Flo: one SQL per function; the caller owns the transaction
// I/O: Dbzz + Fake (caller) > rows copied into the caller allocator
// ===================================================================
const std = @import("std"); const sqli = @import("st-scor-sqli.zig"); const type3 = @import("st-scor-type.zig");
pub const Fake = type3.Fake;
pub const Sort = enum { last, risk, foll };
pub const Filt = struct { plat: []const u8 = "", verd: []const u8 = "" };
pub const Cnts = struct { all: i64 = 0, clea: i64 = 0, warn: i64 = 0, risk: i64 = 0, unkn: i64 = 0 };
const COLS = "keyz,plat,hand,foll,folg,post,acct,like,comm,uniq,spam,grow,bio,pic,note,scor,verd,know,reas,cret,updt";
fn rowRead(stmt: *sqli.Stmt, allo: std.mem.Allocator) !Fake { return .{ .keyz = stmt.colzIntz(0), .plat = try allo.dupe(u8, stmt.colzText(1)), .hand = try allo.dupe(u8, stmt.colzText(2)), .foll = stmt.colzIntz(3), .folg = stmt.colzIntz(4), .post = stmt.colzIntz(5), .acct = stmt.colzIntz(6), .like = stmt.colzIntz(7), .comm = stmt.colzIntz(8), .uniq = stmt.colzIntz(9), .spam = stmt.colzIntz(10), .grow = stmt.colzIntz(11), .bio = stmt.colzIntz(12), .pic = stmt.colzIntz(13), .note = try allo.dupe(u8, stmt.colzText(14)), .scor = stmt.colzIntz(15), .verd = try allo.dupe(u8, stmt.colzText(16)), .know = stmt.colzIntz(17), .reas = try allo.dupe(u8, stmt.colzText(18)), .cret = stmt.colzIntz(19), .updt = stmt.colzIntz(20) }; }
pub fn getKey(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, plat: []const u8, hand: []const u8) !?Fake { var stmt = try dbzz.prep("SELECT " ++ COLS ++ " FROM fake WHERE plat=?1 AND hand=?2;"); defer stmt.fini(); try stmt.bindText(1, plat); try stmt.bindText(2, hand); if (!try stmt.step()) return null; return try rowRead(&stmt, allo); }
fn bindAll(stmt: *sqli.Stmt, fak: Fake) !void { try stmt.bindText(1, fak.plat); try stmt.bindText(2, fak.hand); try stmt.bindIntz(3, fak.foll); try stmt.bindIntz(4, fak.folg); try stmt.bindIntz(5, fak.post); try stmt.bindIntz(6, fak.acct); try stmt.bindIntz(7, fak.like); try stmt.bindIntz(8, fak.comm); try stmt.bindIntz(9, fak.uniq); try stmt.bindIntz(10, fak.spam); try stmt.bindIntz(11, fak.grow); try stmt.bindIntz(12, fak.bio); try stmt.bindIntz(13, fak.pic); try stmt.bindText(14, fak.note); try stmt.bindIntz(15, fak.scor); try stmt.bindText(16, fak.verd); try stmt.bindIntz(17, fak.know); try stmt.bindText(18, fak.reas); }
pub fn insert(dbzz: *sqli.Dbzz, fak: Fake, nowz: i64) !i64 { var stmt = try dbzz.prep("INSERT INTO fake(plat,hand,foll,folg,post,acct,like,comm,uniq,spam,grow,bio,pic,note,scor,verd,know,reas,cret,updt) VALUES(?1,?2,?3,?4,?5,?6,?7,?8,?9,?10,?11,?12,?13,?14,?15,?16,?17,?18,?19,?19) RETURNING keyz;"); defer stmt.fini(); try bindAll(&stmt, fak); try stmt.bindIntz(19, nowz); if (!try stmt.step()) return error.SqliStep; return stmt.colzIntz(0); }
pub fn update(dbzz: *sqli.Dbzz, keyz: i64, fak: Fake, nowz: i64) !void { var stmt = try dbzz.prep("UPDATE fake SET plat=?1,hand=?2,foll=?3,folg=?4,post=?5,acct=?6,like=?7,comm=?8,uniq=?9,spam=?10,grow=?11,bio=?12,pic=?13,note=?14,scor=?15,verd=?16,know=?17,reas=?18,updt=?19 WHERE keyz=?20;"); defer stmt.fini(); try bindAll(&stmt, fak); try stmt.bindIntz(19, nowz); try stmt.bindIntz(20, keyz); _ = try stmt.step(); }
fn pageSql(sort: Sort) [:0]const u8 { return switch (sort) {
.last => "SELECT " ++ COLS ++ " FROM fake WHERE (?1='' OR plat=?1) AND (?2='' OR verd=?2) ORDER BY updt DESC, keyz DESC LIMIT ?3 OFFSET ?4;",
.risk => "SELECT " ++ COLS ++ " FROM fake WHERE (?1='' OR plat=?1) AND (?2='' OR verd=?2) ORDER BY scor DESC, keyz LIMIT ?3 OFFSET ?4;",
.foll => "SELECT " ++ COLS ++ " FROM fake WHERE (?1='' OR plat=?1) AND (?2='' OR verd=?2) ORDER BY foll DESC, keyz LIMIT ?3 OFFSET ?4;" }; }
pub fn page(dbzz: *sqli.Dbzz, allo: std.mem.Allocator, fil: Filt, sort: Sort, lim: u32, skip: u32) ![]Fake { var stmt = try dbzz.prep(pageSql(sort)); defer stmt.fini(); try stmt.bindText(1, fil.plat); try stmt.bindText(2, fil.verd); try stmt.bindIntz(3, lim); try stmt.bindIntz(4, skip); var outp: std.ArrayList(Fake) = .empty; while (try stmt.step()) try outp.append(allo, try rowRead(&stmt, allo)); return outp.items; }
pub fn counts(dbzz: *sqli.Dbzz) !Cnts { return .{ .all = try dbzz.pragGet("SELECT COUNT(*) FROM fake;"), .clea = try dbzz.pragGet("SELECT COUNT(*) FROM fake WHERE verd='clea';"), .warn = try dbzz.pragGet("SELECT COUNT(*) FROM fake WHERE verd='warn';"), .risk = try dbzz.pragGet("SELECT COUNT(*) FROM fake WHERE verd='risk';"), .unkn = try dbzz.pragGet("SELECT COUNT(*) FROM fake WHERE verd='unkn';") }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
