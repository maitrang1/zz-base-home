// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths: the partner directory DB, the za-zalo-mess store (read-only), our folder + view DB
// Flo: Conf + OS + home > expand ~ > <root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/<kind>/<app>/data
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data", .srck = "ch-chat", .srca = "za-zalo-mess", .srcd = "st-mess-rawz.db", .outk = "sa-sale", .outa = "cm-cust-view", .outd = "cm-cust-view.db" };
// dire = partner directory, mess = za store, data = our folder (DB, lock), outz = our DB
pub const Dirs = struct { dire: [:0]const u8, mess: [:0]const u8, data: []const u8, outz: [:0]const u8 };
fn expa(allo: std.mem.Allocator, home: []const u8, path: []const u8) ![]u8 { return pexp.pathExpa(allo, home, path) catch error.BadConfig; }
fn appIn(allo: std.mem.Allocator, tena: []const u8, cfg: cfgz.Conf, kind: []const u8, appz: []const u8) ![]u8 { const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, kind, appz, CF.data }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; const tena = try expa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)); const srcd = try appIn(allo, tena, cfg, CF.srck, CF.srca); const data = try appIn(allo, tena, cfg, CF.outk, CF.outa); const dire = try expa(allo, home, cfgz.pick(windows, cfg.dire_dbzz_wind, cfg.dire_dbzz_unix));
return .{ .dire = try std.fs.path.joinZ(allo, &.{dire}), .mess = try std.fs.path.joinZ(allo, &.{ srcd, CF.srcd }), .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, CF.outd }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
