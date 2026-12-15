// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Paths for one niche: the pool's joined DB (pd-prod-data) to read; the partner's folder, DB and settings file
// Flo: Conf + OS + home + niche > expand ~ > folder root/pn-part-data/fold/part/APPs-zzOWN.com/kind/app (source: pool_*; ours: part_*)
// I/O: Conf (caller) > Dirs (arena owned); NoPart when the partner is not set, BadConfig when a path cannot be expanded
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data", .conf = "aa-conf-main.json" };
pub const Dirs = struct { dbin: [:0]const u8, data: []const u8, outz: [:0]const u8, txtz: []const u8, rawz: []const u8 };
fn appIn(allo: std.mem.Allocator, tena: []const u8, iden: []const u8, fold: []const u8, kind: []const u8, appz: []const u8, leaf: []const u8) ![]u8 { return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], iden, CF.apps, kind, appz, leaf }); }
fn tenaOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) ![]const u8 { return pexp.pathExpa(allo, home, cfgz.pick(windows, cfg.data_loca_wind, cfg.data_loca_unix)) catch return error.BadConfig; }
// where the partner named by part_iden / part_fold keeps its own categories
pub fn partFile(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) ![]const u8 { if (!cfgz.partReady(cfg)) return error.NoPart; return appIn(allo, try tenaOf(allo, cfg, windows, home), cfg.part_iden, cfg.part_fold, "op-oper", "pp-prod-part", CF.conf); }
fn dbOf(allo: std.mem.Allocator, dirz: []const u8, appz: []const u8, nich: []const u8) ![:0]const u8 { return std.fs.path.joinZ(allo, &.{ dirz, try std.fmt.allocPrint(allo, "{s}-{s}.db", .{ appz, nich }) }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg) or cfg.pool_iden.len == 0) return error.NoPart; const tena = try tenaOf(allo, cfg, windows, home);
const data = try appIn(allo, tena, cfg.part_iden, cfg.part_fold, "op-oper", "pp-prod-part", CF.data);
return .{ .dbin = try dbOf(allo, try appIn(allo, tena, cfg.pool_iden, cfg.pool_fold, "op-oper", "pd-prod-data", CF.data), "pd-prod-data", nich), .data = data, .outz = try dbOf(allo, data, "pp-prod-part", nich), .txtz = try std.fs.path.join(allo, &.{ data, try std.fmt.allocPrint(allo, "desc-{s}.txt", .{nich}) }), .rawz = try std.fs.path.join(allo, &.{ data, try std.fmt.allocPrint(allo, "raw-{s}", .{nich}) }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
