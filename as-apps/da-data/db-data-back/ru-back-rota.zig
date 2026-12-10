// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Rotation: list the daily sets (yyMMdd folders) in the backup folder, keep the newest N, move the older ones whole into the trash with their path kept (never deleted)
// Flo: list yyMMdd folders > newest first > past keep_sets > trash target (path kept) > rename that refuses to replace > taken: <set>_<stamp>, then -2
// I/O: backup folder + keep > set names (arena owned); moveSet renames one folder
// ===================================================================
const std = @import("std"); const rm = @import("ru-name-stam.zig");
const CF = .{ .trys = 50 };
pub fn setName(name: []const u8) bool { if (name.len != 6) return false; for (name) |chr| { if (!std.ascii.isDigit(chr)) return false; } return true; }
fn newer(_: void, one: []const u8, two: []const u8) bool { return std.mem.lessThan(u8, two, one); }
// all yyMMdd folders, newest first; a missing backup folder = none
pub fn setsOf(allo: std.mem.Allocator, iozz: std.Io, back: []const u8) ![]const []const u8 { var dirz = std.Io.Dir.cwd().openDir(iozz, back, .{ .iterate = true }) catch |err3| switch (err3) { error.FileNotFound => return &.{}, else => return err3 }; defer dirz.close(iozz); var list: std.ArrayList([]const u8) = .empty; var iter = dirz.iterate(); while (try iter.next(iozz)) |ent| { if (ent.kind == .directory and setName(ent.name)) try list.append(allo, try allo.dupe(u8, ent.name)); } std.mem.sort([]const u8, list.items, {}, newer); return list.items; }
// today's set counts as the newest even on a dry-run (not on disk yet), when there is a DB to back up
pub fn withToday(allo: std.mem.Allocator, sets: []const []const u8, sett: []const u8, adds: bool) ![]const []const u8 { if (!adds) return sets; for (sets) |one| { if (std.mem.eql(u8, one, sett)) return sets; } var list: std.ArrayList([]const u8) = .empty; try list.append(allo, sett); try list.appendSlice(allo, sets); std.mem.sort([]const u8, list.items, {}, newer); return list.items; }
pub fn oldSets(sets: []const []const u8, keep: u32) []const []const u8 { return if (sets.len > keep) sets[keep..] else &.{}; }
// backup folder under the data root: <trash>/<data root name>/<path under it>/<set>; else <trash>/<backup folder name>/<set>
pub fn trshFor(allo: std.mem.Allocator, trsh: []const u8, tena: []const u8, back: []const u8, sett: []const u8) ![]const u8 { const root = std.mem.trimEnd(u8, tena, "/\\"); if (back.len > root.len + 1 and std.ascii.startsWithIgnoreCase(back, root) and std.fs.path.isSep(back[root.len])) return std.fs.path.join(allo, &.{ trsh, std.fs.path.basename(root), back[root.len + 1 ..], sett }); return std.fs.path.join(allo, &.{ trsh, std.fs.path.basename(back), sett }); }
pub fn moveSet(allo: std.mem.Allocator, iozz: std.Io, from: []const u8, dest: []const u8, stamp: []const u8) ![]const u8 { const cwdz = std.Io.Dir.cwd(); try cwdz.createDirPath(iozz, std.fs.path.dirname(dest) orelse return error.BadPath); var numz: u32 = 0; while (numz < CF.trys) : (numz += 1) { const name = if (numz == 0) dest else try rm.clashName(allo, dest, stamp, numz);
cwdz.renamePreserve(from, cwdz, name, iozz) catch |err3| switch (err3) { error.PathAlreadyExists => continue, error.OperationUnsupported => { _ = cwdz.statFile(iozz, name, .{ .follow_symlinks = false }) catch { try cwdz.rename(from, cwdz, name, iozz); return name; }; continue; }, else => return err3 }; return name; } return error.TooManyClashes; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
