// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for one niche: every source database (read-only), our folder, the joined DB, the media folder
// Flo: Conf + OS + home + niche > expand ~ > partner folder <root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com > one path per source
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .kind = "op-oper", .self = "pj-prod-join", .mark = "{nich}" };
pub const Src = struct { name: []const u8, path: []const u8 };
// medi = the media keeper's data folder: its file paths are relative to it
pub const Dirs = struct { srcs: []const Src, data: []const u8, outz: [:0]const u8, medi: []const u8 };
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; const tena = pexp.pathExpa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)) catch return error.BadConfig; const fold = cfg.part_fold; const part = try std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps });
const srcs = try allo.alloc(Src, cfg.sorc_list.len); var medi: []const u8 = ""; for (cfg.sorc_list, srcs) |one, *dst| { const rela = try std.mem.replaceOwned(u8, allo, one.path, CF.mark, nich); dst.* = .{ .name = one.name, .path = try std.fs.path.join(allo, &.{ if (one.base == .part) part else tena, rela }) }; if (std.mem.eql(u8, one.name, "mb")) medi = std.fs.path.dirname(dst.path) orelse ""; }
const data = try std.fs.path.join(allo, &.{ part, CF.kind, CF.self, "data" }); return .{ .srcs = srcs, .data = data, .medi = medi, .outz = try std.fs.path.joinZ(allo, &.{ data, try std.fmt.allocPrint(allo, "pj-prod-join-{s}.db", .{nich}) }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
