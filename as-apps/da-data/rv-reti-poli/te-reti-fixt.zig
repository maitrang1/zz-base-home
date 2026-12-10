// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch data root (old and new files, a live DB, a .git and a zz-dele-auto folder), a scratch trash, a rule conf, runz runner, file and DB readers
// Flo: init > put (path, age in days) > runz (dry, live) > has / cntz on the scratch tree and the move log
// I/O: scratch folder under .zig-cache/tmp (test) > files + SQLite file; never the real data root or trash
// Run: used by ru-reti-main-test.zig, te-exez-reti-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rr = @import("ru-reti-main.zig");
pub const DAY: i64 = 86_400_000; pub const NOW: i64 = 1_796_000_000_000;
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", absz: []const u8 = "",
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); self.absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const data = try self.at("data"); const tena = try self.at("part"); const trsh = try self.at("repo/zz-dele-auto");
try std.Io.Dir.cwd().createDirPath(std.testing.io, trsh); try std.Io.Dir.cwd().createDirPath(std.testing.io, tena); self.conf = .{ .data_dirz_wind = data, .data_dirz_unix = data, .tena_root_wind = tena, .tena_root_unix = tena, .trsh_dirz_wind = trsh, .trsh_dirz_unix = trsh, .utcz_mins = 0 }; try self.conf.rule_list.map.put(aa, "logs", .{ .fold = "logs/a", .patt = "*", .days = 30 }); self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
// absolute path of a '/' path under the scratch folder
pub fn at(self: *Fx, rela: []const u8) ![]const u8 { const aa = self.ar.allocator(); var part: std.ArrayList([]const u8) = .empty; try part.append(aa, self.absz); var iter = std.mem.splitScalar(u8, rela, '/'); while (iter.next()) |one| try part.append(aa, one); return std.fs.path.join(aa, part.items); }
// a file "rela" (under the scratch folder) with text = its name, last changed "days" before NOW
pub fn put(self: *Fx, rela: []const u8, days: i64) !void { const path = try self.at(rela); try std.Io.Dir.cwd().createDirPath(std.testing.io, std.fs.path.dirname(path).?); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = rela }); var file = try std.Io.Dir.cwd().openFile(std.testing.io, path, .{ .mode = .read_write }); defer file.close(std.testing.io); try file.setTimestamps(std.testing.io, .{ .modify_timestamp = .{ .new = .fromNanoseconds(@as(i96, NOW - days * DAY) * 1_000_000) } }); }
// old.log, old.jpg, sub/old2.log = old; new.log = 1 day; keep.db = old but never moved; .git and zz-dele-auto = skipped
pub fn tree(self: *Fx) !void { for ([_][]const u8{ "old.log", "old.jpg", "sub/old2.log", "keep.db", ".git/old.log", "zz-dele-auto/x.log" }) |one| try self.put(try std.fmt.allocPrint(self.ar.allocator(), "part/logs/a/{s}", .{one}), 40); try self.put("part/logs/a/new.log", 1); }
pub fn has(self: *Fx, rela: []const u8) bool { const path = self.at(rela) catch return false; _ = std.Io.Dir.cwd().statFile(std.testing.io, path, .{}) catch return false; return true; }
pub fn runz(self: *Fx, live: bool, only: []const u8) !rr.Resu { return rr.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = NOW, .only = only }); }
pub fn cntz(self: *Fx, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
