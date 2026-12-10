// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root (2 real DBs, a fake .db, a DB under a skipped folder, our own folder inside it), a scratch trash, runz runner, file and DB readers
// Flo: init > tree > runz (dry, live) > has / cntz on the scratch tree and the backup log
// I/O: scratch folder under .zig-cache/tmp (test) > files + SQLite files; never the real data root or trash
// Run: used by ru-back-main-test.zig, te-exez-back-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rb = @import("ru-back-main.zig");
// NOW = 2026-11-30 00:53:20 UTC: today's set is 261130 (utcz_mins 0)
pub const NOW: i64 = 1_796_000_000_000; pub const SETT = "261130";
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", absz: []const u8 = "",
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); self.absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const data = try self.at("part/own"); const tena = try self.at("part"); const back = try self.at("part/own/back"); const trsh = try self.at("repo/zz-dele-auto");
try std.Io.Dir.cwd().createDirPath(std.testing.io, trsh); try std.Io.Dir.cwd().createDirPath(std.testing.io, tena); self.conf = .{ .data_dirz_wind = data, .data_dirz_unix = data, .tena_root_wind = tena, .tena_root_unix = tena, .back_dirz_wind = back, .back_dirz_unix = back, .trsh_dirz_wind = trsh, .trsh_dirz_unix = trsh, .utcz_mins = 0 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
// absolute path of a '/' path under the scratch folder
pub fn at(self: *Fx, rela: []const u8) ![]const u8 { const aa = self.ar.allocator(); var part: std.ArrayList([]const u8) = .empty; try part.append(aa, self.absz); var iter = std.mem.splitScalar(u8, rela, '/'); while (iter.next()) |one| try part.append(aa, one); return std.fs.path.join(aa, part.items); }
fn mkdir(self: *Fx, path: []const u8) !void { _ = self; try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); }
// a real SQLite DB (WAL, one table, rows rows) at rela
pub fn mkdb(self: *Fx, rela: []const u8, rows: u32) !void { const path = try self.at(rela); try self.mkdir(path); var db = try sq.Db.open(try self.ar.allocator().dupeSentinel(u8, path, 0)); defer db.close(); try db.exec("CREATE TABLE t(x INTEGER, y BLOB);"); var numz: u32 = 0; while (numz < rows) : (numz += 1) try db.exec("INSERT INTO t VALUES(1, randomblob(100));"); }
pub fn put(self: *Fx, rela: []const u8, data: []const u8) !void { const path = try self.at(rela); try self.mkdir(path); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = data }); }
// found: a/x.db, b/c/y.sqlite · not SQLite: a/fake.db · skipped: prof/z.db (skip_list), own/old.db (our folder)
pub fn tree(self: *Fx) !void { try self.mkdb("part/a/x.db", 3); try self.mkdb("part/b/c/y.sqlite", 2); try self.put("part/a/fake.db", "hello, not a DB"); try self.mkdb("part/prof/z.db", 1); try self.mkdb("part/own/old.db", 1); }
pub fn has(self: *Fx, rela: []const u8) bool { const path = self.at(rela) catch return false; _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn runz(self: *Fx, live: bool) !rb.Resu { return rb.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = NOW }); }
pub fn cntz(_: *Fx, path: [:0]const u8, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(path); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
