// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root with a fake mb-medi-bund DB (medi) and master files: 2 real tiny JPEG XL photos (libjxl testdata, BSD-3), 1 broken file, 1 missing file, 3 rows that must be ignored
// Flo: init > seed > run (dry, live) > counts and files
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite files + photo files; never the real data root
// Run: used by ru-conv-main-test.zig, te-exez-conv-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rr = @import("ru-conv-main.zig");
pub const PART = "pa_test01"; pub const FOLD = "a000/b000/c000"; pub const NOWZ: i64 = 1_796_774_400_000;
// aa11 = 2048x2048 splines (newest), bb22 = 1088x64 HDR gradient, cc33 = broken bytes, dd44 = file missing; ee55 other mime, ff66 not done, gg77 trashed (all ignored)
const SPLN = @embedFile("te-conv-spln.jxl"); const PQGR = @embedFile("te-conv-pqgr.jxl");
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", absz: []const u8 = "",
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); self.absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const tena = try std.fs.path.join(aa, &.{ self.absz, "part" });
self.conf = .{ .data_loca_wind = tena, .data_loca_unix = tena, .part_iden = PART, .part_fold = FOLD, .utcz_mins = 0, .run_maxz = 100 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h", "cars"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
fn put(self: *Fx, rela: []const u8, byte: []const u8) !void { const path = try std.fs.path.join(self.ar.allocator(), &.{ self.dirz.mbdr, rela }); try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = byte }); }
pub fn mbSeed(self: *Fx) !void { try std.Io.Dir.cwd().createDirPath(std.testing.io, self.dirz.mbdr); var db = try sq.Db.open(self.dirz.mbdb); defer db.close(); try db.exec("CREATE TABLE medi(hash TEXT, file TEXT, time_sent INTEGER, mime TEXT, stat TEXT, time_dele INTEGER);" ++
"INSERT INTO medi VALUES('aa11','cars/aa/aa11.jxl',3000,'image/jxl','done',0),('bb22','cars/bb/bb22.jxl',2000,'image/jxl','done',0),('cc33','cars/cc/cc33.jxl',1000,'image/jxl','done',0),('dd44','cars/dd/dd44.jxl',500,'image/jxl','done',0),('ee55','cars/ee/ee55.jpg',400,'image/jpeg','done',0),('ff66','cars/ff/ff66.jxl',300,'image/jxl','pend',0),('gg77','cars/gg/gg77.jxl',200,'image/jxl','done',9);");
try self.put("cars/aa/aa11.jxl", SPLN); try self.put("cars/bb/bb22.jxl", PQGR); try self.put("cars/cc/cc33.jxl", "this is not a jpeg xl photo, only text"); }
// pm keeps aa11 (mb has it too) and hh88 (mb cleared it); a .jpg row is not a JPEG XL master
pub fn pmSeed(self: *Fx) !void { const aa = self.ar.allocator(); try std.Io.Dir.cwd().createDirPath(std.testing.io, self.dirz.pmdr); var db = try sq.Db.open(self.dirz.pmdb); defer db.close(); try db.exec("CREATE TABLE medi(prod_priv TEXT, hash TEXT, file TEXT, time_sent INTEGER);" ++
"INSERT INTO medi VALUES('p1','aa11','cars/aa/aa11.jxl',3000),('p1','hh88','cars/hh/hh88.jxl',100),('p2','jj99','cars/jj/jj99.jpg',50);"); const path = try std.fs.path.join(aa, &.{ self.dirz.pmdr, "cars/hh/hh88.jxl" }); try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = PQGR }); }
pub fn run(self: *Fx, live: bool) !rr.Resu { return rr.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = NOWZ }); }
pub fn cntz(_: *Fx, path: [:0]const u8, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(path); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn has(_: *Fx, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn jpgAt(self: *Fx, chan: []const u8, hash: []const u8) ![]const u8 { return rr.jpgPath(self.ar.allocator(), self.dirz.jpgz, chan, hash); }
pub fn head(self: *Fx, path: []const u8) ![]const u8 { const aa = self.ar.allocator(); const byte = try std.Io.Dir.cwd().readFileAlloc(std.testing.io, path, aa, .limited(1 << 24)); return byte[0..@min(byte.len, 3)]; }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
