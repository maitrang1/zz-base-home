// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths: the partner's pq-prod-queu DB per niche (read-only), the fb-face-webs accounts folder (read-only), our folder + report DB
// Flo: Conf + OS + home > expand ~ > <root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/<kind>/<app>/data
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data", .qpkd = "mk-mark", .qpap = "pq-prod-queu", .outk = "mn-moni", .outa = "wr-repo-week", .outd = "wr-repo-week.db" };
pub const Qpdb = struct { nich: []const u8, path: [:0]const u8 };
// qpzz = one qp DB per niche, fbac = fb-face-webs acct folder (one sub-folder per account), data = our folder (DB, lock), outz = our DB
pub const Dirs = struct { qpzz: []const Qpdb, fbac: []const u8, data: []const u8, outz: [:0]const u8 };
fn expa(allo: std.mem.Allocator, home: []const u8, path: []const u8) ![]u8 { return pexp.pathExpa(allo, home, path) catch error.BadConfig; }
fn appIn(allo: std.mem.Allocator, tena: []const u8, cfg: cfgz.Conf, kind: []const u8, appz: []const u8) ![]u8 { const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, kind, appz, CF.data }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; const tena = try expa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)); const qpdr = try appIn(allo, tena, cfg, CF.qpkd, CF.qpap); const data = try appIn(allo, tena, cfg, CF.outk, CF.outa);
var qpzz: std.ArrayList(Qpdb) = .empty; for (cfg.nich_list) |nich| try qpzz.append(allo, .{ .nich = nich, .path = try std.fs.path.joinZ(allo, &.{ qpdr, try std.fmt.allocPrint(allo, "pq-prod-queu-{s}.db", .{nich}) }) }); return .{ .qpzz = qpzz.items, .fbac = try expa(allo, home, cfgz.pick(windows, cfg.fbzz_acct_wind, cfg.fbzz_acct_unix)), .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, CF.outd }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
