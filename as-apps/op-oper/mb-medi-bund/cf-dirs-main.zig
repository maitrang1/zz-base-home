// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partner-folder paths: the pb-prod-bund DB and the Zalo store to read, our data folder, DB and media file root
// Flo: check part_iden + part_fold + niche id > join root/pn-part-data/fold/part/APPs-zzOWN.com/kind/app/data > 2 source paths + data folder + out DB + file root + the same data path under the trash root
// I/O: Conf + OS + home + niche id (caller) > Dirs (arena owned); pure, no disk access
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data", .zalk = "ch-chat", .zala = "za-zalo-mess", .zald = "st-mess-rawz.db", .pbzk = "op-oper", .pbza = "pb-prod-bund", .outk = "op-oper", .outa = "mb-medi-bund" };
// bunz = pb-prod-bund DB, srcz = Zalo store, data = our folder (DB + locks), outz = our DB, filz = media file root (data/<niche>), trsh = our data folder's mirror in the zz-dele-auto trash (files keep their path)
pub const Dirs = struct { bunz: [:0]const u8, srcz: [:0]const u8, data: []const u8, outz: [:0]const u8, filz: []const u8, trsh: []const u8 = "" };
fn rootOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, kind: []const u8, appz: []const u8) ![]u8 { return rootIn(allo, cfg, home, cfgz.dataRoot(cfg, windows), kind, appz); }
fn rootIn(allo: std.mem.Allocator, cfg: cfgz.Conf, home: []const u8, base: []const u8, kind: []const u8, appz: []const u8) ![]u8 { const tena = pexp.pathExpa(allo, home, base) catch return error.BadConfig; const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, kind, appz, CF.data }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; if (!cfgz.idOk(nich)) return error.BadUsage; const zald = try rootOf(allo, cfg, windows, home, CF.zalk, CF.zala); const pbzd = try rootOf(allo, cfg, windows, home, CF.pbzk, CF.pbza); const data = try rootOf(allo, cfg, windows, home, CF.outk, CF.outa);
return .{ .bunz = try std.fs.path.joinZ(allo, &.{ pbzd, try std.fmt.allocPrint(allo, "pb-prod-bund-{s}.db", .{nich}) }), .srcz = try std.fs.path.joinZ(allo, &.{ zald, CF.zald }), .data = data, .outz = try std.fs.path.joinZ(allo, &.{ data, try std.fmt.allocPrint(allo, "mb-medi-bund-{s}.db", .{nich}) }), .filz = try std.fs.path.join(allo, &.{ data, nich }), .trsh = try rootIn(allo, cfg, home, cfgz.deleRoot(cfg, windows), CF.outk, CF.outa) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
