// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partner paths: the za-zalo-mess store (read-only) and our folder + digest DB
// Flo: Conf (root, part_fold, part_iden) + OS + home > expand ~ > <root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/<kind>/<app>/data
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data", .kind = "ch-chat", .srca = "za-zalo-mess", .srcd = "st-mess-rawz.db", .outa = "gp-chat-dige", .outd = "gp-chat-dige.db" };
// mess = za store, data = our folder (DB, lock), outz = our DB
pub const Dirs = struct { mess: [:0]const u8, data: []const u8, outz: [:0]const u8 };
fn rootIn(allo: std.mem.Allocator, cfg: cfgz.Conf, home: []const u8, base: []const u8, appz: []const u8) ![]u8 { const tena = pexp.pathExpa(allo, home, base) catch return error.BadConfig; const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, CF.kind, appz, CF.data }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; const root = cfgz.dataRoot(cfg, windows); const srcd = try rootIn(allo, cfg, home, root, CF.srca); const data = try rootIn(allo, cfg, home, root, CF.outa); return .{ .mess = try std.fs.path.joinZ(allo, &.{ srcd, CF.srcd }), .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, CF.outd }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
