// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for one niche: the pm-prod-mast, za-zalo-mess and pt-prod-temp DBs to read, our folder + DB
// Flo: Conf + OS + home + niche > expand ~ > partner folder root/pn-part-data/fold/part/APPs-zzOWN.com/kind/app/data; pt = root/as-apps/op-oper/pt-prod-temp (shared)
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .asap = "as-apps", .data = "data", .zadb = "st-mess-rawz.db" };
pub const Dirs = struct { pmdb: [:0]const u8, zadb: [:0]const u8, ptdb: [:0]const u8, data: []const u8, outz: [:0]const u8 };
fn appIn(allo: std.mem.Allocator, tena: []const u8, cfg: cfgz.Conf, kind: []const u8, appz: []const u8) ![]u8 { const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, kind, appz, CF.data }); }
fn dbOf(allo: std.mem.Allocator, dirz: []const u8, appz: []const u8, nich: []const u8) ![:0]const u8 { return std.fs.path.joinZ(allo, &.{ dirz, try std.fmt.allocPrint(allo, "{s}-{s}.db", .{ appz, nich }) }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; const tena = pexp.pathExpa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)) catch return error.BadConfig;
const data = try appIn(allo, tena, cfg, "op-oper", "pp-prod-part"); const spec = try std.fs.path.join(allo, &.{ tena, CF.asap, "op-oper", "pt-prod-temp" });
return .{ .pmdb = try dbOf(allo, try appIn(allo, tena, cfg, "op-oper", "pm-prod-mast"), "pm-prod-mast", nich), .zadb = try std.fs.path.joinZ(allo, &.{ try appIn(allo, tena, cfg, "ch-chat", "za-zalo-mess"), CF.zadb }), .ptdb = try dbOf(allo, spec, "pt-prod-temp", nich), .data = data, .outz = try dbOf(allo, data, "pp-prod-part", nich) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
