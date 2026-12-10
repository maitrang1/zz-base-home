// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Find every SQLite DB under the data root: *.db *.sqlite *.sqlite3 whose first 16 bytes are the SQLite header; skipped folder names, our own folder, the backup folder and symlinks never count
// Flo: walk the data root > folder: skip by name or path > file: extension? > header? > list, sorted by path
// I/O: data root + skip names + own paths > Find (arena owned); read-only
// ===================================================================
const std = @import("std");
const CF = .{ .head = "SQLite format 3\x00", .extz = [_][]const u8{ ".db", ".sqlite", ".sqlite3" } };
// rela = path under the data root with '/' (log + target), absz = full path, size in bytes
pub const Dbzz = struct { rela: []const u8, absz: []const u8, size: u64 };
pub const Find = struct { dbzz: []const Dbzz = &.{}, nots: usize = 0 };
fn extOk(name: []const u8) bool { for (CF.extz) |one| { if (std.ascii.endsWithIgnoreCase(name, one)) return true; } return false; }
fn skipName(skip: []const []const u8, name: []const u8) bool { for (skip) |one| { if (std.ascii.eqlIgnoreCase(one, name)) return true; } return false; }
fn samePath(one: []const u8, two: []const u8) bool { return std.ascii.eqlIgnoreCase(std.mem.trimEnd(u8, one, "/\\"), std.mem.trimEnd(u8, two, "/\\")); }
pub fn headOk(iozz: std.Io, path: []const u8) bool { var file = std.Io.Dir.cwd().openFile(iozz, path, .{}) catch return false; defer file.close(iozz); var buff: [16]u8 = undefined; const got = file.readPositionalAll(iozz, &buff, 0) catch return false; return got == buff.len and std.mem.eql(u8, &buff, CF.head); }
fn byRela(_: void, one: Dbzz, two: Dbzz) bool { return std.mem.lessThan(u8, one.rela, two.rela); }
pub fn findDbzz(allo: std.mem.Allocator, iozz: std.Io, root: []const u8, skip: []const []const u8, owns: []const []const u8) !Find { var outp: Find = .{}; var dirz = try std.Io.Dir.cwd().openDir(iozz, root, .{ .iterate = true }); defer dirz.close(iozz); var walk = try dirz.walk(allo); defer walk.deinit(); var list: std.ArrayList(Dbzz) = .empty;
while (try walk.next(iozz)) |ent| { if (ent.kind == .directory) { var drop = skipName(skip, ent.basename); if (!drop) { const absz = try std.fs.path.join(allo, &.{ root, ent.path }); for (owns) |own| { if (samePath(absz, own)) drop = true; } } if (drop) walk.leave(iozz); continue; } if (ent.kind != .file or !extOk(ent.basename)) continue; const absz = try std.fs.path.join(allo, &.{ root, ent.path }); if (!headOk(iozz, absz)) { outp.nots += 1; continue; }
const stat = ent.dir.statFile(iozz, ent.basename, .{ .follow_symlinks = false }) catch continue; if (stat.kind != .file) continue; const rela = try allo.dupe(u8, ent.path); std.mem.replaceScalar(u8, rela, '\\', '/'); try list.append(allo, .{ .rela = rela, .absz = absz, .size = stat.size }); }
std.mem.sort(Dbzz, list.items, {}, byRela); outp.dbzz = list.items; return outp; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
