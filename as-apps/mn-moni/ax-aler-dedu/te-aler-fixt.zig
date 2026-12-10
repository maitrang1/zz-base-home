// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a fake hb-apps-stat DB (metz.prof, evnt) in a scratch folder, a test conf (utcz 0, debounce 10, escalate 60, quiet 22-7), event writer, runz runner, DB readers
// Flo: init > evAdd > runz (dry, live) > cntz / textOf on our DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite files; never the real hb DB
// Run: used by ru-aler-main-test.zig, te-exez-aler-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rm = @import("ru-aler-main.zig");
const HSCH = "CREATE TABLE evnt(rowi INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT NOT NULL, name TEXT NOT NULL, stat TEXT NOT NULL, note TEXT NOT NULL, time_made INTEGER NOT NULL); CREATE TABLE metz(keyz TEXT PRIMARY KEY, valu TEXT NOT NULL); INSERT INTO metz VALUES('prof', 'hb-apps-stat');";
pub const M: i64 = 60_000; pub const D: i64 = 1440 * M; pub const BASE: i64 = 20_000 * D + 10 * 60 * M;
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, hbdb: sq.Db, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", nowz: i64 = BASE,
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); self.nowz = BASE; const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const data = try std.fs.path.join(aa, &.{ absz, "data" }); const hbpz = try std.fs.path.join(aa, &.{ absz, "hb.db" }); self.conf = .{ .data_dirz_wind = data, .data_dirz_unix = data, .hb_dbzz_wind = hbpz, .hb_dbzz_unix = hbpz, .utcz_mins = 0, .dbnc_mins = 10, .esca_mins = 60, .quie_from = 22, .quie_toto = 7 }; self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h"); self.hbdb = try sq.Db.open(self.dirz.hbdb); try self.hbdb.exec(HSCH); }
pub fn deinit(self: *Fx) void { self.hbdb.close(); self.tmpz.cleanup(); self.ar.deinit(); }
pub fn evAdd(self: *Fx, name: []const u8, stat: []const u8, made: i64) !void { var stm = try self.hbdb.prep("INSERT INTO evnt(kind, name, stat, note, time_made) VALUES('app', ?, ?, 'exit 4', ?);"); defer stm.fini(); try stm.bindText(1, name); try stm.bindText(2, stat); try stm.bindInt(3, made); _ = try stm.step(); }
pub fn runz(self: *Fx, live: bool) !rm.Resu { return rm.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = self.nowz }); }
pub fn cntz(self: *Fx, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn textOf(self: *Fx, sqlz: [:0]const u8) ![]const u8 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return ""; return self.ar.allocator().dupe(u8, stm.colText(0)); }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
