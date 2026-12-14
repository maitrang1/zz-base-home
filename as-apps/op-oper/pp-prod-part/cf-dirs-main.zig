// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for one niche: the pool's pm-prod-mast and za-zalo-mess DBs and pt-prod-temp to read; the partner's folder, DB and settings file
// Flo: Conf + OS + home + niche > expand ~ > folder root/pn-part-data/fold/part/APPs-zzOWN.com/kind/app (sources: pool_*; ours: part_*); pt = root/as-apps/op-oper/pt-prod-temp (shared)
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .asap = "as-apps", .data = "data", .zadb = "st-mess-rawz.db", .conf = "aa-conf-main.json" };
pub const Dirs = struct { pmdb: [:0]const u8, zadb: [:0]const u8, ptdb: [:0]const u8, data: []const u8, outz: [:0]const u8, cpdb: [:0]const u8, txtz: []const u8, pbdb: [:0]const u8, rawz: []const u8 };
fn appIn(allo: std.mem.Allocator, tena: []const u8, iden: []const u8, fold: []const u8, kind: []const u8, appz: []const u8, leaf: []const u8) ![]u8 { return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], iden, CF.apps, kind, appz, leaf }); }
fn tenaOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) ![]const u8 { return pexp.pathExpa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)) catch return error.BadConfig; }
// where the partner named by part_iden / part_fold keeps its own categories
pub fn partFile(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) ![]const u8 { if (!cfgz.partReady(cfg)) return error.NoPart; return appIn(allo, try tenaOf(allo, cfg, windows, home), cfg.part_iden, cfg.part_fold, "op-oper", "pp-prod-part", CF.conf); }
fn dbOf(allo: std.mem.Allocator, dirz: []const u8, appz: []const u8, nich: []const u8) ![:0]const u8 { return std.fs.path.joinZ(allo, &.{ dirz, try std.fmt.allocPrint(allo, "{s}-{s}.db", .{ appz, nich }) }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg) or cfg.pool_iden.len == 0) return error.NoPart; const tena = try tenaOf(allo, cfg, windows, home);
const data = try appIn(allo, tena, cfg.part_iden, cfg.part_fold, "op-oper", "pp-prod-part", CF.data); const spec = try std.fs.path.join(allo, &.{ tena, CF.asap, "op-oper", "pt-prod-temp" });
return .{ .pmdb = try dbOf(allo, try appIn(allo, tena, cfg.pool_iden, cfg.pool_fold, "op-oper", "pm-prod-mast", CF.data), "pm-prod-mast", nich), .zadb = try std.fs.path.joinZ(allo, &.{ try appIn(allo, tena, cfg.pool_iden, cfg.pool_fold, "ch-chat", "za-zalo-mess", CF.data), CF.zadb }), .ptdb = try dbOf(allo, spec, "pt-prod-temp", nich), .data = data, .outz = try dbOf(allo, data, "pp-prod-part", nich), .cpdb = try dbOf(allo, try appIn(allo, tena, cfg.pool_iden, cfg.pool_fold, "dc-docs", "pd-prod-desc", CF.data), "pd-prod-desc", nich), .txtz = try std.fs.path.join(allo, &.{ data, try std.fmt.allocPrint(allo, "desc-{s}.txt", .{nich}) }), .pbdb = try dbOf(allo, try appIn(allo, tena, cfg.pool_iden, cfg.pool_fold, "op-oper", "pb-prod-bund", CF.data), "pb-prod-bund", nich), .rawz = try std.fs.path.join(allo, &.{ data, try std.fmt.allocPrint(allo, "raw-{s}", .{nich}) }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
