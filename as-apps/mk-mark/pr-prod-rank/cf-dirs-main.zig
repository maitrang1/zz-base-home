// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for one niche: the partner's pm-prod-mast DB (read-only), our folder + pick DB
// Flo: Conf + OS + home + niche > expand ~ > <root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/<kind>/<app>/data
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data" };
pub const Dirs = struct { pmdb: [:0]const u8, mbdb: [:0]const u8, data: []const u8, outz: [:0]const u8 };
fn appIn(allo: std.mem.Allocator, tena: []const u8, cfg: cfgz.Conf, kind: []const u8, appz: []const u8) ![]u8 { const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, kind, appz, CF.data }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; const tena = pexp.pathExpa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)) catch return error.BadConfig; const pmdr = try appIn(allo, tena, cfg, "op-oper", "pm-prod-mast"); const mbdr = try appIn(allo, tena, cfg, "op-oper", "mb-medi-bund"); const data = try appIn(allo, tena, cfg, "mk-mark", "pr-prod-rank");
return .{ .pmdb = try std.fs.path.joinZ(allo, &.{ pmdr, try std.fmt.allocPrint(allo, "pm-prod-mast-{s}.db", .{nich}) }), .mbdb = try std.fs.path.joinZ(allo, &.{ mbdr, try std.fmt.allocPrint(allo, "mb-medi-bund-{s}.db", .{nich}) }), .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, try std.fmt.allocPrint(allo, "pr-prod-rank-{s}.db", .{nich}) }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
