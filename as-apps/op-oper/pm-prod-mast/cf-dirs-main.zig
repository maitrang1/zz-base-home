// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partner-folder paths: the dd-dupe-find, pb-prod-bund and mb-medi-bund DBs to read, our data folder and DB; the shared pt-prod-temp DB (spec sheets, not per partner)
// Flo: check part_iden + part_fold + niche id > join root/pn-part-data/fold/part/APPs-zzOWN.com/op-oper/app/data > 3 source DBs + ours + root/as-apps/op-oper/pt-prod-temp/pt-prod-temp-<niche>.db
// I/O: Conf + OS + home + niche id (caller) > Dirs (arena owned); pure, no disk access
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data", .kind = "op-oper", .ddza = "dd-dupe-find", .pbza = "pb-prod-bund", .mbza = "mb-medi-bund", .outa = "pm-prod-mast", .asap = "as-apps", .ptza = "pt-prod-temp" };
// dupz = dd DB (groups), bunz = pb DB (text, seller, fields), medz = mb DB (photo rows), data = our folder (DB, lock), outz = our DB, spcz = pt-prod-temp DB (shared by all partners, read-only)
pub const Dirs = struct { dupz: [:0]const u8, bunz: [:0]const u8, medz: [:0]const u8, data: []const u8, outz: [:0]const u8, spcz: [:0]const u8 };
fn rootIn(allo: std.mem.Allocator, cfg: cfgz.Conf, home: []const u8, base: []const u8, appz: []const u8) ![]u8 { const tena = pexp.pathExpa(allo, home, base) catch return error.BadConfig; const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, CF.kind, appz, CF.data }); }
fn dbOf(allo: std.mem.Allocator, dirz: []const u8, appz: []const u8, nich: []const u8) ![:0]const u8 { return std.fs.path.joinZ(allo, &.{ dirz, try std.fmt.allocPrint(allo, "{s}-{s}.db", .{ appz, nich }) }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; if (!cfgz.idOk(nich)) return error.BadUsage; const root = cfgz.dataRoot(cfg, windows); const ddzd = try rootIn(allo, cfg, home, root, CF.ddza); const pbzd = try rootIn(allo, cfg, home, root, CF.pbza); const mbzd = try rootIn(allo, cfg, home, root, CF.mbza); const data = try rootIn(allo, cfg, home, root, CF.outa);
return .{ .dupz = try dbOf(allo, ddzd, CF.ddza, nich), .bunz = try dbOf(allo, pbzd, CF.pbza, nich), .medz = try dbOf(allo, mbzd, CF.mbza, nich), .data = data, .outz = try dbOf(allo, data, CF.outa, nich), .spcz = try dbOf(allo, try std.fs.path.join(allo, &.{ pexp.pathExpa(allo, home, root) catch return error.BadConfig, CF.asap, CF.kind, CF.ptza }), CF.ptza, nich) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
