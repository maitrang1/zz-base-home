// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths: our data folder + log DB, the data root, the backup folder, the trash folder
// Flo: Conf + OS + home > expand ~ > Dirs
// I/O: Conf (caller) > Dirs (arena owned); BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .dbnm = "db-data-back.db" };
// data = our folder (DB, lock), outz = our DB, tena = the data root to back up, back = where the daily sets go, trsh = the one zz-dele-auto
pub const Dirs = struct { data: []const u8, outz: [:0]const u8, tena: []const u8, back: []const u8, trsh: []const u8 };
fn expa(allo: std.mem.Allocator, home: []const u8, path: []const u8) ![]const u8 { return pexp.pathExpa(allo, home, path) catch error.BadConfig; }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) !Dirs { const data = try expa(allo, home, cfgz.pick(windows, cfg.data_dirz_wind, cfg.data_dirz_unix)); return .{ .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, CF.dbnm }), .tena = try expa(allo, home, cfgz.pick(windows, cfg.tena_root_wind, cfg.tena_root_unix)), .back = try expa(allo, home, cfgz.pick(windows, cfg.back_dirz_wind, cfg.back_dirz_unix)), .trsh = try expa(allo, home, cfgz.pick(windows, cfg.trsh_dirz_wind, cfg.trsh_dirz_unix)) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
