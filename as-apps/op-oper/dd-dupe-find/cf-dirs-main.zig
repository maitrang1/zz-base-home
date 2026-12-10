// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partner-folder paths: the pb-prod-bund and mb-medi-bund DBs to read, our data folder and DB
// Flo: check part_iden + part_fold + niche id > join root/pn-part-data/fold/part/APPs-zzOWN.com/kind/app/data > 2 source paths + data folder + out DB
// I/O: Conf + OS + home + niche id (caller) > Dirs (arena owned); pure, no disk access
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data", .kind = "op-oper", .pbza = "pb-prod-bund", .mbza = "mb-medi-bund", .outa = "dd-dupe-find" };
// bunz = pb-prod-bund DB (bundles, fields, sold events), medz = mb-medi-bund DB (photo links + sha256), data = our folder (DB + locks), outz = our DB
pub const Dirs = struct { bunz: [:0]const u8, medz: [:0]const u8, data: []const u8, outz: [:0]const u8 };
fn rootOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, appz: []const u8) ![]u8 { const tena = pexp.pathExpa(allo, home, cfgz.dataRoot(cfg, windows)) catch return error.BadConfig; const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, CF.kind, appz, CF.data }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; if (!cfgz.idOk(nich)) return error.BadUsage; const pbzd = try rootOf(allo, cfg, windows, home, CF.pbza); const mbzd = try rootOf(allo, cfg, windows, home, CF.mbza); const data = try rootOf(allo, cfg, windows, home, CF.outa);
return .{ .bunz = try std.fs.path.joinZ(allo, &.{ pbzd, try std.fmt.allocPrint(allo, "pb-prod-bund-{s}.db", .{nich}) }), .medz = try std.fs.path.joinZ(allo, &.{ mbzd, try std.fmt.allocPrint(allo, "mb-medi-bund-{s}.db", .{nich}) }), .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, try std.fmt.allocPrint(allo, "dd-dupe-find-{s}.db", .{nich}) }) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
