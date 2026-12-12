// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with fake pr-prod-rank (pick_fina), de-desc-gene (copy_fina) and pm-prod-mast (prod_fina) DBs, run helper
// Flo: init > seed > run (dry, live) > counts on the SEO DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite files; never the real data root
// Run: used by ru-seoz-main-test.zig, te-exez-seoz-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rs = @import("ru-seoz-main.zig");
pub const PART = "pa_test01"; pub const FOLD = "a000/b000/c000"; pub const NOW: i64 = 1_796_817_600_000;
// a 150-character script line (>= 10 s at the default reading speed)
pub const LONG = "Mời anh chị xem chiếc xe này, xe đẹp, nội thất sạch, máy êm, giấy tờ đầy đủ, chủ xe bán thẳng, giá mềm, liên hệ sớm để xem xe và lái thử ngay hôm nay nhé.";
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", absz: []const u8 = "",
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); self.absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const tena = try std.fs.path.join(aa, &.{ self.absz, "part" });
self.conf = .{ .data_loca_wind = tena, .data_loca_unix = tena, .part_iden = PART, .part_fold = FOLD, .utcz_mins = 0 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h", "cars"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
pub fn dbAt(self: *Fx, path: []const u8) !sq.Db { try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); return sq.Db.open(try self.ar.allocator().dupeSentinel(u8, path, 0)); }
// picks p1..p4 in order
pub fn rfSeed(self: *Fx) !void { var db = try self.dbAt(self.dirz.rfdb); defer db.close(); try db.exec("CREATE TABLE pick(prod_priv TEXT, prod_publ TEXT, name TEXT, dayz TEXT, slot INTEGER, scor INTEGER, time_made INTEGER DEFAULT 1); CREATE VIEW pick_fina AS SELECT * FROM pick; INSERT INTO pick(prod_priv, prod_publ, name, dayz, slot, scor) VALUES('p1','C_p1','Kia Morning 2020','2026-12-09',9,80),('p2','C_p2','Honda City','2026-12-09',9,70),('p3','C_p3','Ford Ranger','2026-12-09',13,60),('p4','C_p4','Mazda 3','2026-12-09',13,50);"); }
// p1: long title + 3 long script lines; p2: short script (no chapters); p3: no Short copy (only fbmp); p4: fine copy but no pm row
pub fn deSeed(self: *Fx) !void { var db = try self.dbAt(self.dirz.dedb); defer db.close(); const aa = self.ar.allocator(); try db.exec("CREATE TABLE copy(prod_priv TEXT, prod_publ TEXT, chan TEXT, vers INTEGER, titl TEXT, capt TEXT, scri TEXT, time_updt INTEGER, stat TEXT); CREATE VIEW copy_fina AS SELECT prod_priv, prod_publ, chan, vers, titl, capt, scri, time_updt FROM copy WHERE stat='curr';");
try db.exec(try std.fmt.allocPrintSentinel(aa, "INSERT INTO copy VALUES('p1','C_p1','long',1,'Kia Morning 2020 - xe gia đình đẹp, số tự động, một chủ từ đầu, giá chỉ 285 triệu, xem xe ngay hôm nay','Kia Morning 2020, odo 39.000 km, giá 285 triệu.','{s}\n{s}\n{s}',1,'curr'),('p2','C_p2','long',1,'Honda City 2021 - 459 triệu','Honda City 2021.','Xin chào\nXe đẹp\nGiá tốt',1,'curr'),('p3','C_p3','fbmp',1,'Ford Ranger','x','',1,'curr'),('p4','C_p4','long',1,'Mazda 3 2019','Mazda 3 2019 đẹp.','',1,'curr');", .{ LONG, LONG, LONG }, 0)); }
pub fn pmSeed(self: *Fx) !void { var db = try self.dbAt(self.dirz.pmdb); defer db.close(); try db.exec("CREATE TABLE prod(prod_priv TEXT, bran TEXT, modl TEXT, year INTEGER); CREATE VIEW prod_fina AS SELECT * FROM prod; INSERT INTO prod VALUES('p1','Kia','Morning',2020),('p2','Honda','City',0),('p3','Ford','Ranger',2022);"); }
pub fn all(self: *Fx) !void { try self.rfSeed(); try self.deSeed(); try self.pmSeed(); }
pub fn run(self: *Fx, live: bool) !rs.Resu { return rs.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = NOW }); }
pub fn cntz(_: *Fx, path: [:0]const u8, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(path); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn has(_: *Fx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
