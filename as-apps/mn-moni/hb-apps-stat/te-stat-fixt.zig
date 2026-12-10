// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper: a scratch folder (data, repo, hub logs), a test conf (apps good, flip, dead; jobs okay, fail, old, none), a fake app runner, log writer, runz runner, DB readers
// Flo: init > logPut > runz (dry, live) > cntz / textOf on the board DB
// I/O: scratch folder under .zig-cache/tmp (test) > SQLite file + log files; never the real hub logs or apps
// Run: used by ru-stat-main-test.zig, te-exez-stat-test.zig
// ===================================================================
const std = @import("std"); const sq = @import("st-stor-sqli.zig"); const cfgz = @import("cf-conf-load.zig"); const dirs = @import("cf-dirs-main.zig"); const rm = @import("ru-stat-main.zig"); const call = @import("ru-tool-call.zig");
pub const M: i64 = 60_000; pub const BASE: i64 = 20_000 * 86_400_000 + 10 * 3_600_000;
// the fake app: "flip" answers red while flip is true; "dead" never runs; anything else is green
pub var flip = true; pub var runs: usize = 0;
pub fn fake(allo: std.mem.Allocator, iozz: std.Io, argv: []const []const u8, stdn: []const u8, secs: u32, cwd: []const u8) anyerror!call.Outp { _ = allo; _ = iozz; _ = stdn; _ = secs; _ = cwd; runs += 1; const exe = argv[0]; if (std.mem.indexOf(u8, exe, "dead") != null) return error.ToolFail; if (std.mem.indexOf(u8, exe, "flip") != null and flip) return .{ .code = 4, .text = "{\"ok\":false,\"code\":\"locked\",\"msg\":\"another run\"}" }; return .{ .code = 0, .text = "{\"ok\":true,\"cmd\":\"stat\"}" }; }
pub const Fx = struct { ar: std.heap.ArenaAllocator, tmpz: std.testing.TmpDir, dirz: dirs.Dirs, conf: cfgz.Conf, root: []const u8 = "", nowz: i64 = BASE,
pub fn init(self: *Fx) !void { self.tmpz = std.testing.tmpDir(.{}); self.ar = std.heap.ArenaAllocator.init(std.testing.allocator); self.nowz = BASE; flip = true; runs = 0; const aa = self.ar.allocator(); self.root = try std.fmt.allocPrint(aa, ".zig-cache/tmp/{s}", .{self.tmpz.sub_path}); const absz = try std.Io.Dir.cwd().realPathFileAlloc(std.testing.io, self.root, aa); const data = try std.fs.path.join(aa, &.{ absz, "data" }); const logz = try std.fs.path.join(aa, &.{ absz, "logs" }); try std.Io.Dir.cwd().createDirPath(std.testing.io, logz);
self.conf = .{ .data_dirz_wind = data, .data_dirz_unix = data, .repo_wind = absz, .repo_unix = absz, .hub_logz_wind = logz, .hub_logz_unix = logz, .utcz_mins = 0 }; for ([_][]const u8{ "good", "flip", "dead" }) |name| try self.conf.appz_list.map.put(aa, name, .{ .path = try std.fmt.allocPrint(aa, "as-apps/xx-test/{s}", .{name}) }); for ([_][]const u8{ "okay", "fail", "oldz", "none" }) |name| try self.conf.jobz_list.map.put(aa, name, .{ .stal_mins = 30 });
self.dirz = try dirs.dirsOf(aa, self.conf, @import("builtin").os.tag == .windows, "/h"); }
pub fn deinit(self: *Fx) void { self.tmpz.cleanup(); self.ar.deinit(); }
// a task-log line at UTC ms "mill" (utcz 0 = local), exit "code"
pub fn logPut(self: *Fx, name: []const u8, mill: i64, code: i64) !void { const aa = self.ar.allocator(); const epsz: std.time.epoch.EpochSeconds = .{ .secs = @intCast(@divFloor(mill, 1000)) }; const yday = epsz.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); const dsec = epsz.getDaySeconds(); const line = try std.fmt.allocPrint(aa, "2000-01-01 00:00:00  exit:0  5ms  $ old line\n{d:0>4}-{d:0>2}-{d:0>2} {d:0>2}:{d:0>2}:{d:0>2}  exit:{d}  12ms  $ x.bat {s}\n", .{ yday.year, mday.month.numeric(), mday.day_index + 1, dsec.getHoursIntoDay(), dsec.getMinutesIntoHour(), dsec.getSecondsIntoMinute(), code, name }); try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = try std.fs.path.join(aa, &.{ self.dirz.logz, try std.fmt.allocPrint(aa, "{s}.log", .{name}) }), .data = line }); }
pub fn logsBase(self: *Fx) !void { try self.logPut("okay", self.nowz - 5 * M, 0); try self.logPut("fail", self.nowz - 5 * M, 1); try self.logPut("oldz", self.nowz - 90 * M, 0); }
pub fn runz(self: *Fx, live: bool) !rm.Resu { return rm.runzRun(.{ .allo = self.ar.allocator(), .iozz = std.testing.io, .dirs = self.dirz, .conf = self.conf, .live = live, .nowz = self.nowz, .windows = @import("builtin").os.tag == .windows, .run = fake }); }
pub fn cntz(self: *Fx, sqlz: [:0]const u8) !i64 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return 0; return stm.colInt(0); }
pub fn textOf(self: *Fx, sqlz: [:0]const u8) ![]const u8 { var db = try sq.Db.openRo(self.dirz.outz); defer db.close(); var stm = try db.prep(sqlz); defer stm.fini(); if (!try stm.step()) return ""; return self.ar.allocator().dupe(u8, stm.colText(0)); }
};
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
