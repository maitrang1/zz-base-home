// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Work out every data path from the config
// Flo: tena root (home expanded) > pn-part-data/aNNN/bNNN/cNNN/<pa_id> > profile per account, data, ndjs, lock, stop flag, consent file
// I/O: Conf + home dir + os flag (caller) > Dirs (arena owned strings, absolute)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
const CF = .{ .pnrt = "pn-part-data", .apps = "APPs-zzOWN.com", .kind = "ch-chat", .appz = "za-zalo-mess", .dbnm = "st-mess-rawz.db" };
pub const Dirs = struct { root: []const u8, prof: []const u8, data: []const u8, dbzz: [:0]const u8, ndjs: []const u8, lock: []const u8, stop: []const u8, cons: []const u8 };
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) !Dirs { if (!cfgz.partReady(cfg)) return error.NoPart; if (!cfgz.partOk(cfg.part_iden)) return error.BadConfig; const tena = try cfgz.pathHome(allo, home, cfgz.dataRoot(cfg, windows)); const fold = cfg.part_fold; const root = try std.fs.path.join(allo, &.{ tena, CF.pnrt, fold[0..4], fold[5..9], fold[10..14], cfg.part_iden, CF.apps, CF.kind, CF.appz }); const data = try std.fs.path.join(allo, &.{ root, "data" }); const ndjs = if (cfg.ndjs_dirz_path.len > 0) try cfgz.pathHome(allo, home, cfg.ndjs_dirz_path) else try std.fs.path.join(allo, &.{ root, "ndjs" }); const prof = if (cfg.prof_dirz_path.len > 0) try cfgz.pathHome(allo, home, cfg.prof_dirz_path) else try std.fs.path.join(allo, &.{ root, "prof" }); return .{ .root = root, .prof = prof, .data = data, .dbzz = try std.fmt.allocPrintSentinel(allo, "{s}", .{try std.fs.path.join(allo, &.{ data, CF.dbnm })}, 0), .ndjs = ndjs, .lock = try std.fs.path.join(allo, &.{ data, "lock.txt" }), .stop = try std.fs.path.join(allo, &.{ data, "stop.flag" }), .cons = try std.fs.path.join(allo, &.{ data, "consent.txt" }) }; }
pub fn profOf(allo: std.mem.Allocator, dirs: Dirs, acct: []const u8) ![]u8 { return std.fs.path.join(allo, &.{ dirs.prof, acct }); }
pub fn dirsMake(iozz: std.Io, dirs: Dirs) !void { const cwdz = std.Io.Dir.cwd(); try cwdz.createDirPath(iozz, dirs.prof); try cwdz.createDirPath(iozz, dirs.data); try cwdz.createDirPath(iozz, dirs.ndjs); }
pub fn profMake(allo: std.mem.Allocator, iozz: std.Io, dirs: Dirs, acct: []const u8) ![]u8 { const prof = try profOf(allo, dirs, acct); try std.Io.Dir.cwd().createDirPath(iozz, prof); return prof; }
pub fn consentOn(allo: std.mem.Allocator, iozz: std.Io, dirs: Dirs) bool { const txt = std.Io.Dir.cwd().readFileAlloc(iozz, dirs.cons, allo, .limited(256)) catch return false; defer allo.free(txt); return std.mem.startsWith(u8, txt, "accepted"); }
pub fn consentSet(iozz: std.Io, dirs: Dirs, nowz: i64) !void { var buf: [64]u8 = undefined; try std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = dirs.cons, .data = try std.fmt.bufPrint(&buf, "accepted {d}\n", .{nowz}) }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
