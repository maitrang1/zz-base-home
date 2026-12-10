// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Shared niche paths (not per partner): our data folder and the niche DB
// Flo: check niche id > data root (~ expanded) + as-apps/op-oper/pt-prod-temp > folder + pt-prod-temp-<niche>.db
// I/O: Conf + OS + home + niche id (caller) > Dirs (arena owned); pure, no disk access
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .appz = "as-apps", .kind = "op-oper", .name = "pt-prod-temp" };
// data = our folder (DB + lock), outz = the niche DB
pub const Dirs = struct { data: []const u8, outz: [:0]const u8 };
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.idOk(nich)) return error.BadUsage; const root = pexp.pathExpa(allo, home, cfgz.dataRoot(cfg, windows)) catch return error.BadConfig; const data = try std.fs.path.join(allo, &.{ root, CF.appz, CF.kind, CF.name }); return .{ .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, try std.fmt.allocPrint(allo, "pt-prod-temp-{s}.db", .{nich}) }) }; }
// one partner's dd-dupe-find DB (read-only source of spec sync): <root>/pn-part-data/<fold>/<part>/APPs-zzOWN.com/op-oper/dd-dupe-find/data/dd-dupe-find-<niche>.db
pub fn ddzPath(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, part: cfgz.Part, nich: []const u8) ![:0]const u8 { const root = pexp.pathExpa(allo, home, cfgz.dataRoot(cfg, windows)) catch return error.BadConfig; var segs: std.ArrayList([]const u8) = .empty; try segs.appendSlice(allo, &.{ root, "pn-part-data" }); var iter = std.mem.tokenizeScalar(u8, part.part_fold, '/'); while (iter.next()) |one| try segs.append(allo, one);
try segs.appendSlice(allo, &.{ part.part_iden, "APPs-zzOWN.com", CF.kind, "dd-dupe-find", "data", try std.fmt.allocPrint(allo, "dd-dupe-find-{s}.db", .{nich}) }); return std.fs.path.joinZ(allo, segs.items); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
