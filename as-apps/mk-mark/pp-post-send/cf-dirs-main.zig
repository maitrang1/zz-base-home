// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for one niche: the partner's pq-prod-queu DB and pm-prod-mast DB + mb-medi-bund's photo folder (all read-only), the tool exes, our folder + send ledger DB
// Flo: Conf + OS + home + niche > expand ~ > <root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/<kind>/<app>/data
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data" };
// pqdb / pmdb = source DBs, mbdr = mb-medi-bund data folder (photo paths in pm's medi.file are under it), fbex / pqex / pmex / mbex = tool exes, data = our folder, outz = our DB
pub const Dirs = struct { pqdb: [:0]const u8, pmdb: [:0]const u8, mbdr: []const u8, fbex: []const u8, pqex: []const u8, pmex: []const u8, mbex: []const u8, data: []const u8, outz: [:0]const u8 };
fn expa(allo: std.mem.Allocator, home: []const u8, path: []const u8) ![]u8 { return pexp.pathExpa(allo, home, path) catch error.BadConfig; }
fn appIn(allo: std.mem.Allocator, tena: []const u8, cfg: cfgz.Conf, kind: []const u8, appz: []const u8) ![]u8 { const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, kind, appz, CF.data }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; const tena = try expa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)); const pqdr = try appIn(allo, tena, cfg, "mk-mark", "pq-prod-queu"); const pmdr = try appIn(allo, tena, cfg, "op-oper", "pm-prod-mast"); const data = try appIn(allo, tena, cfg, "mk-mark", "pp-post-send");
return .{ .pqdb = try std.fs.path.joinZ(allo, &.{ pqdr, try std.fmt.allocPrint(allo, "pq-prod-queu-{s}.db", .{nich}) }), .pmdb = try std.fs.path.joinZ(allo, &.{ pmdr, try std.fmt.allocPrint(allo, "pm-prod-mast-{s}.db", .{nich}) }), .mbdr = try appIn(allo, tena, cfg, "op-oper", "mb-medi-bund"), .mbex = try expa(allo, home, cfgz.pick(windows, cfg.mbzz_exez_wind, cfg.mbzz_exez_unix)), .fbex = try expa(allo, home, cfgz.pick(windows, cfg.fbzz_exez_wind, cfg.fbzz_exez_unix)), .pqex = try expa(allo, home, cfgz.pick(windows, cfg.pqzz_exez_wind, cfg.pqzz_exez_unix)), .pmex = try expa(allo, home, cfgz.pick(windows, cfg.pmzz_exez_wind, cfg.pmzz_exez_unix)), .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, try std.fmt.allocPrint(allo, "pp-post-send-{s}.db", .{nich}) }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
