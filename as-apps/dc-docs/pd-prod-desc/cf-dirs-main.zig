// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partner-folder paths: the pm-prod-mast DB to read, our data folder and DB, the joined pd-prod-data DB (scrb)
// Flo: check part_iden + part_fold + niche id > join root/pn-part-data/fold/part/APPs-zzOWN.com/<kind>/<app>/data > pm DB + our folder + our DB
// I/O: Conf + OS + home + niche id (caller) > Dirs (arena owned); pure, no disk access
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .data = "data", .pmkd = "op-oper", .pmza = "pm-prod-mast", .ourk = "dc-docs", .outa = "pd-prod-desc", .asap = "as-apps", .ptza = "pt-prod-temp", .pdza = "pd-prod-data", .ppza = "pp-prod-part" };
// prdz = pm DB (products, posts), spcz = pt-prod-temp DB (spec sheets; shared by all partners, read-only), data = our folder (DB, lock), outz = our DB
pub const Dirs = struct { prdz: [:0]const u8, spcz: [:0]const u8, data: []const u8, outz: [:0]const u8 };
fn rootIn(allo: std.mem.Allocator, cfg: cfgz.Conf, home: []const u8, base: []const u8, kind: []const u8, appz: []const u8) ![]u8 { const tena = pexp.pathExpa(allo, home, base) catch return error.BadConfig; const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, kind, appz, CF.data }); }
fn dbOf(allo: std.mem.Allocator, dirz: []const u8, appz: []const u8, nich: []const u8) ![:0]const u8 { return std.fs.path.joinZ(allo, &.{ dirz, try std.fmt.allocPrint(allo, "{s}-{s}.db", .{ appz, nich }) }); }
pub fn dataOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) ![]u8 { if (!cfgz.partReady(cfg)) return error.NoPart; return rootIn(allo, cfg, home, cfgz.dataRoot(cfg, windows), CF.ourk, CF.outa); }
pub fn joinOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) ![:0]const u8 { if (!cfgz.partReady(cfg)) return error.NoPart; if (!cfgz.idOk(nich)) return error.BadUsage; return dbOf(allo, try rootIn(allo, cfg, home, cfgz.dataRoot(cfg, windows), CF.pmkd, CF.pdza), CF.pdza, nich); }
pub fn sortOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) ![:0]const u8 { if (!cfgz.partReady(cfg)) return error.NoPart; if (!cfgz.idOk(nich)) return error.BadUsage; return dbOf(allo, try rootIn(allo, cfg, home, cfgz.dataRoot(cfg, windows), CF.pmkd, CF.ppza), CF.ppza, nich); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; if (!cfgz.idOk(nich)) return error.BadUsage; const root = cfgz.dataRoot(cfg, windows); const pmzd = try rootIn(allo, cfg, home, root, CF.pmkd, CF.pmza); const data = try dataOf(allo, cfg, windows, home); return .{ .prdz = try dbOf(allo, pmzd, CF.pmza, nich), .spcz = try dbOf(allo, try std.fs.path.join(allo, &.{ pexp.pathExpa(allo, home, root) catch return error.BadConfig, CF.asap, CF.pmkd, CF.ptza }), CF.ptza, nich), .data = data, .outz = try dbOf(allo, data, CF.outa, nich) }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
