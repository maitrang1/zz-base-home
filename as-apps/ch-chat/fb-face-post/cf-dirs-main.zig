// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: One partner's paths: data, group list, ledger, tools
// Flo: Conf + OS + home + partner > expand ~ > <root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/ch-chat/fb-face-post/data
// I/O: Conf (caller) > Dirs (arena owned); BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .kind = "ch-chat", .appz = "fb-face-post", .data = "data", .grop = "grou-list.json", .dbfz = "fb-face-post.db" };
pub const Dirs = struct { data: []const u8, grop: []const u8, outz: [:0]const u8, fbex: []const u8, pdex: []const u8 };
fn expa(allo: std.mem.Allocator, home: []const u8, path: []const u8) ![]u8 { return pexp.pathExpa(allo, home, path) catch error.BadConfig; }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, part: cfgz.Part, windows: bool, home: []const u8) !Dirs { const tena = try expa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)); const fold = part.fold; const data = try std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], part.iden, CF.apps, CF.kind, CF.appz, CF.data }); return .{ .data = data, .grop = try std.fs.path.join(allo, &.{ data, CF.grop }), .outz = try std.fs.path.joinZ(allo, &.{ data, CF.dbfz }), .fbex = try expa(allo, home, cfgz.pick(windows, cfg.fbzz_exez_wind, cfg.fbzz_exez_unix)), .pdex = try expa(allo, home, cfgz.pick(windows, cfg.pdzz_exez_wind, cfg.pdzz_exez_unix)) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
