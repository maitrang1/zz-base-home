// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for this run: our data folder + alert DB, the hb-apps-stat DB (read-only)
// Flo: Conf + OS + home > expand ~ > join
// I/O: Conf (caller) > Dirs (arena owned); BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .dbnm = "ax-aler-dedu.db" };
// data = our folder (DB, lock), outz = our DB, hbdb = the board DB we read
pub const Dirs = struct { data: []const u8, outz: [:0]const u8, hbdb: [:0]const u8 };
fn expa(allo: std.mem.Allocator, home: []const u8, path: []const u8) ![]const u8 { return pexp.pathExpa(allo, home, path) catch error.BadConfig; }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) !Dirs { const data = try expa(allo, home, cfgz.pick(windows, cfg.data_dirz_wind, cfg.data_dirz_unix)); const hbdb = try expa(allo, home, cfgz.pick(windows, cfg.hb_dbzz_wind, cfg.hb_dbzz_unix)); return .{ .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, CF.dbnm }), .hbdb = try std.fs.path.joinZ(allo, &.{hbdb}) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
