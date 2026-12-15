// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for one niche: the joined DB of pd-prod-data (read-only), our folder, our DB, the work folder the AI reads from
// Flo: Conf + OS + home + niche > expand ~ > partner folder root/pn-part-data/fold/part/APPs-zzOWN.com/kind/app
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .kind = "op-oper", .data = "data", .work = "work" };
pub const Dirs = struct { dbin: [:0]const u8, data: []const u8, outz: [:0]const u8, work: []const u8 };
fn dbOf(allo: std.mem.Allocator, dirz: []const u8, appz: []const u8, nich: []const u8) ![:0]const u8 { return std.fs.path.joinZ(allo, &.{ dirz, try std.fmt.allocPrint(allo, "{s}-{s}.db", .{ appz, nich }) }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; const tena = pexp.pathExpa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)) catch return error.BadConfig; const fold = cfg.part_fold; const part = try std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, CF.kind });
const data = try std.fs.path.join(allo, &.{ part, "pi-prod-imgs", CF.data }); return .{ .dbin = try dbOf(allo, try std.fs.path.join(allo, &.{ part, "pd-prod-data", CF.data }), "pd-prod-data", nich), .data = data, .outz = try dbOf(allo, data, "pi-prod-imgs", nich), .work = try std.fs.path.join(allo, &.{ data, CF.work }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
