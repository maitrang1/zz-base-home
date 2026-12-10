// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for this run: our data folder + board DB, the repo root (app exes), the hub log folder; the exe path of one app
// Flo: Conf + OS + home > expand ~ > join
// I/O: Conf (caller) > Dirs (arena owned); BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .dbnm = "hb-apps-stat.db" };
// data = our folder (DB, lock), outz = our DB, repo = repo root, logz = hub task-log folder
pub const Dirs = struct { data: []const u8, outz: [:0]const u8, repo: []const u8, logz: []const u8 };
fn expa(allo: std.mem.Allocator, home: []const u8, path: []const u8) ![]const u8 { return pexp.pathExpa(allo, home, path) catch error.BadConfig; }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) !Dirs { const data = try expa(allo, home, cfgz.pick(windows, cfg.data_dirz_wind, cfg.data_dirz_unix)); return .{ .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, CF.dbnm }), .repo = try expa(allo, home, cfgz.pick(windows, cfg.repo_wind, cfg.repo_unix)), .logz = try expa(allo, home, cfgz.pick(windows, cfg.hub_logz_wind, cfg.hub_logz_unix)) }; }
// <repo>/<app path>/zig-out/bin/<last part of the path>(.exe)
pub fn exeOf(allo: std.mem.Allocator, repo: []const u8, path: []const u8, windows: bool) ![]const u8 { const base = std.fs.path.basename(path); const name = if (windows) try std.fmt.allocPrint(allo, "{s}.exe", .{base}) else base; return std.fs.path.join(allo, &.{ repo, path, "zig-out", "bin", name }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
