// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Work out every data path from the config
// Flo: data root (home expanded) > profile, database, outbox, lock, stop flag, consent file
// I/O: Conf + home dir + os flag (caller) > Dirs (arena owned strings, absolute)
// ===================================================================
const std = @import("std"); const cfgz = @import("cf-conf-load.zig");
pub const Dirs = struct { root: []const u8, prof: []const u8, dbzz: [:0]const u8, outb: []const u8, lock: []const u8, stop: []const u8, cons: []const u8 };
pub fn dirsOf(allo: std.mem.Allocator, cfg: cfgz.Conf, windows: bool, home: []const u8) !Dirs { const root = try cfgz.pathHome(allo, home, cfgz.dataRoot(cfg, windows)); const outb = if (cfg.outb_dirz_path.len > 0) try cfgz.pathHome(allo, home, cfg.outb_dirz_path) else try std.fs.path.join(allo, &.{ root, "outb" }); return .{ .root = root, .prof = try std.fs.path.join(allo, &.{ root, "prof" }), .dbzz = try std.fmt.allocPrintSentinel(allo, "{s}", .{try std.fs.path.join(allo, &.{ root, "stat", "mess.db" })}, 0), .outb = outb, .lock = try std.fs.path.join(allo, &.{ root, "stat", "lock.txt" }), .stop = try std.fs.path.join(allo, &.{ root, "stat", "stop.flag" }), .cons = try std.fs.path.join(allo, &.{ root, "stat", "consent.txt" }) }; }
pub fn dirsMake(iozz: std.Io, dirs: Dirs) !void { const cwdz = std.Io.Dir.cwd(); try cwdz.createDirPath(iozz, dirs.prof); try cwdz.createDirPath(iozz, std.fs.path.dirname(dirs.lock) orelse dirs.root); try cwdz.createDirPath(iozz, dirs.outb); }
pub fn consentOn(allo: std.mem.Allocator, iozz: std.Io, dirs: Dirs) bool { const txt = std.Io.Dir.cwd().readFileAlloc(iozz, dirs.cons, allo, .limited(256)) catch return false; defer allo.free(txt); return std.mem.startsWith(u8, txt, "accepted"); }
pub fn consentSet(iozz: std.Io, dirs: Dirs, nowz: i64) !void { var buf: [64]u8 = undefined; try std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = dirs.cons, .data = try std.fmt.bufPrint(&buf, "accepted {d}\n", .{nowz}) }); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
