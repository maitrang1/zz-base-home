// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Partner-folder paths for sync: the Zalo store to read, our own data folder and DB
// Flo: check part_iden + part_fold > join root/pn-part-data/fold/part/APPs-zzOWN.com/kind/app > source DB path + our data folder + out DB path
// I/O: Conf + OS + home (caller) > Dirs (arena owned); pure, no disk access
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig"); const pexp = @import("ut-path-expa.zig"); const nch = @import("cf-nich-load.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .srck = "ch-chat", .srca = "za-zalo-mess", .srcd = "st-mess-rawz.db", .outk = "ai-mind", .outa = "vi-text-clea", .outn = "te-text-clea.db", .data = "data" };
pub const Dirs = struct { srcz: [:0]const u8, data: []const u8, outz: [:0]const u8 };
fn rootOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, kind: []const u8, appz: []const u8) ![]u8 { const tena = pexp.pathExpa(allo, home, cfgz.dataRoot(cfg, windows)) catch return error.BadConfig; const fold = cfg.part_fold; return std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, kind, appz }); }
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8, nich: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; if (!cfgz.partOk(cfg.part_iden)) return error.BadConfig; if (nich.len > 0 and !nch.idOk(nich)) return error.BadConfig; const srcr = try rootOf(allo, cfg, windows, home, CF.srck, CF.srca); const outr = try rootOf(allo, cfg, windows, home, CF.outk, CF.outa); const data = try std.fs.path.join(allo, &.{ outr, CF.data }); const srcz = try std.fs.path.joinZ(allo, &.{ srcr, CF.data, CF.srcd }); const outn = if (nich.len == 0) CF.outn else try std.fmt.allocPrint(allo, "te-text-clea-{s}.db", .{nich}); const outz = try std.fs.path.joinZ(allo, &.{ data, outn }); return .{ .srcz = srcz, .data = data, .outz = outz }; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
