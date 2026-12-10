// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with one partner folder, a fake pn-part-dire DB (2 live partners + 1 deleted) and a fake za-zalo-mess store (a seller who posts a partner's phone, a sender named like a partner, a stranger, the store's own 'me' rows), runz runner, DB reader
// Flo: init > direPut / storePut > runz (dry, live) > cntz on the view DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite files; never the real sources
// Run: used by ru-cust-main-test.zig, te-exez-cust-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rc = @import("ru-cust-main.zig");
pub const PART = "pa_test01"; pub const FOLD = "a001/b002/c003";
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", data: []const u8 = "", dire: []const u8 = "",
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); self.data = try std.fs.path.join(aa, &.{ absz, "root" }); self.dire = try std.fs.path.join(aa, &.{ absz, "dire.db" });
self.conf = .{ .data_loca_wind = self.data, .data_loca_unix = self.data, .part_iden = PART, .part_fold = FOLD, .dire_dbzz_wind = self.dire, .dire_dbzz_unix = self.dire, .utcz_mins = 420 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
pub fn direPut(self: *Fx) !void { var db = try sq.Db.open(self.dirz.dire); defer db.close(); try db.exec("CREATE TABLE part(keyz INTEGER PRIMARY KEY, pubi TEXT NOT NULL, name TEXT NOT NULL, phon TEXT NOT NULL, stat TEXT NOT NULL); INSERT INTO part VALUES(1,'pa_one','Ann Lee','+84912345678','active'),(2,'pa_two','BÌNH TRẦN','','pending'),(3,'pa_gone','Old One','+84900000009','deleted');"); }
// u1 posts Ann's phone; u2 is named like the second partner; u3 a stranger in a 1-1 chat; 'me' = the store's own account
pub fn storePut(self: *Fx, verz: u8) !void { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(self.dirz.mess).?); var db = try sq.Db.open(self.dirz.mess); defer db.close(); try db.exec("CREATE TABLE thre(acct TEXT NOT NULL, iden TEXT NOT NULL, name TEXT NOT NULL, grpz INTEGER NOT NULL, numm INTEGER NOT NULL, tsms INTEGER NOT NULL, PRIMARY KEY(acct, iden)) WITHOUT ROWID; CREATE TABLE mess(acct TEXT NOT NULL, thre_iden TEXT NOT NULL, mess_iden TEXT NOT NULL, from_iden TEXT NOT NULL, from_name TEXT NOT NULL, time_sent INTEGER NOT NULL, time_capt INTEGER NOT NULL, kind TEXT NOT NULL, text TEXT NOT NULL, quot TEXT NOT NULL, vers TEXT NOT NULL, PRIMARY KEY(acct, thre_iden, mess_iden)) WITHOUT ROWID;");
try db.exec("INSERT INTO thre VALUES('a1','g1','Cars',1,0,0),('a1','d1','Cường',0,0,0); INSERT INTO mess VALUES('a1','g1','m1','u1','Seller X',1000,1000,'text','xe đẹp lh 0912 345 678','',''),('a1','g1','m2','u1','Seller X',2000,2000,'photo','','',''),('a1','g1','m3','u2','Bình Trần',3000,3000,'text','chào','',''),('a1','d1','m4','u3','Cường',4000,4000,'text','hello','',''),('a1','d1','m5','me','me',5000,5000,'text','0987654321','','');");
try db.exec(try std.fmt.allocPrintSentinel(self.ar.allocator(), "PRAGMA user_version={d};", .{verz}, 0)); }
pub fn runz(self: *Fx, live: bool, nowz: i64) !rc.Resu { return rc.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .live = live, .nowz = nowz }); }
pub fn cntz(self: *Fx, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
