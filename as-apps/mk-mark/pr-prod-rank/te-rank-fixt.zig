// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with a fake pp-post-send ledger (send) and a fake pm-prod-mast DB (prod + view prod_fina), run helper at a fixed local time
// Flo: init > seed > run (dry, live) at a time > counts on the pick DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite files; never the real data root
// Run: used by ru-rank-main-test.zig, te-exez-rank-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rr = @import("ru-rank-main.zig");
pub const PART = "pa_test01"; pub const FOLD = "a000/b000/c000"; pub const DAY: i64 = 86_400_000; pub const HOUR: i64 = 3_600_000;
// 2026-12-09 00:00 UTC; utcz_mins = 0 in tests, so hours are UTC
pub const MIDN: i64 = 1_796_774_400_000;
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", absz: []const u8 = "",
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); self.absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const tena = try std.fs.path.join(aa, &.{ self.absz, "part" });
self.conf = .{ .data_loca_wind = tena, .data_loca_unix = tena, .part_iden = PART, .part_fold = FOLD, .utcz_mins = 0 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h", "cars"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
fn dbAt(self: *Fx, path: []const u8) !sq.Db { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); return sq.Db.open(try self.ar.allocator().dupeSentinel(u8, path, 0)); }
// pp: p1..p5 sent on shor (p1 twice, the later post counts), p6 failed, p7 sent on another channel; base = the newest post time
pub fn ppSeed(self: *Fx, base: i64) !void { var db = try self.dbAt(self.dirz.ppdb); defer db.close(); try db.exec("CREATE TABLE send(prod_priv TEXT, chan TEXT, vers INTEGER, prod_publ TEXT, stat TEXT, qp_mark INTEGER, note TEXT, time_made INTEGER, time_updt INTEGER);");
const rows = [_]struct { []const u8, []const u8, []const u8, i64 }{ .{ "p1", "shor", "sent", base - 40 * DAY }, .{ "p1", "shor", "sent", base }, .{ "p2", "shor", "sent", base - 10 * DAY }, .{ "p3", "shor", "sent", base }, .{ "p4", "shor", "sent", base - 5 * DAY }, .{ "p5", "shor", "sent", base }, .{ "p6", "shor", "fail", base }, .{ "p7", "zlgr", "sent", base } };
for (rows, 0..) |one, ix| try db.exec(try std.fmt.allocPrintSentinel(self.ar.allocator(), "INSERT INTO send VALUES('{s}','{s}',{d},'C_{s}','{s}',1,'',{d},{d});", .{ one[0], one[1], ix, one[0], one[2], one[3], one[3] }, 0)); }
// pm: p1 20% under market and just down 20%, p2 at market without photos, p3 over market, p4 no market price, p5 sold, p6/p7 fine (not live)
pub fn pmSeed(self: *Fx) !void { var db = try self.dbAt(self.dirz.pmdb); defer db.close(); try db.exec("CREATE TABLE prod(prod_priv TEXT, prod_publ TEXT, stat TEXT, bran TEXT, modl TEXT, year INTEGER, pric_publ INTEGER, pric_mark INTEGER, medi INTEGER); CREATE VIEW prod_fina AS SELECT prod_priv, prod_publ, stat, bran, modl, year, pric_publ, pric_mark, medi AS medi_cntz FROM prod; CREATE TABLE pric(rowi INTEGER PRIMARY KEY AUTOINCREMENT, prod_priv TEXT, pric INTEGER, time_made INTEGER, kind TEXT); INSERT INTO pric(prod_priv, pric, time_made, kind) VALUES('p1',1000,1796774000000,'publ'),('p1',800,1796774400000,'publ'),('p1',100,1796774400000,'ask');" ++
"INSERT INTO prod VALUES('p1','C_p1','draf','Kia','Morning',2020,800,1000,5),('p2','C_p2','draf','Honda','City',2021,1000,1000,0),('p3','C_p3','redy','Ford','Ranger',0,1300,1000,20),('p4','C_p4','draf','Mazda','3',2019,500,0,3),('p5','C_p5','sold','VinFast','VF 8',2023,900,1000,10),('p6','C_p6','draf','A','B',2020,1,1,0),('p7','C_p7','draf','A','B',2020,1,1,0);"); }
pub fn pmExec(self: *Fx, sqlz: [:0]const u8) !void { var db = try self.dbAt(self.dirz.pmdb); defer db.close(); try db.exec(sqlz); }
pub fn run(self: *Fx, live: bool, nowz: i64) !rr.Resu { return rr.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = nowz }); }
pub fn cntz(_: *Fx, path: [:0]const u8, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(path); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn has(_: *Fx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
