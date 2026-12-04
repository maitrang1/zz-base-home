// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Write files with parent folders, copy a folder tree
// Flo: make parent folders > write temp file > rename over target; walk source tree > copy each file
// I/O: Io + path + bytes (caller) > file on disk; src dir + dst dir > copied files, count
// ===================================================================
const std = @import("std");
pub fn writeP(iozz: std.Io, allo: std.mem.Allocator, path: []const u8, data: []const u8) !void { if (std.fs.path.dirname(path)) |dirz| try std.Io.Dir.cwd().createDirPath(iozz, dirz); const part = try std.fmt.allocPrint(allo, "{s}.part", .{path}); try std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = part, .data = data }); try std.Io.Dir.cwd().rename(part, std.Io.Dir.cwd(), path, iozz); }
pub fn fileHave(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
pub fn copyTree(iozz: std.Io, allo: std.mem.Allocator, srcz: []const u8, dstz: []const u8, live: bool) !usize { var dirz = std.Io.Dir.cwd().openDir(iozz, srcz, .{ .iterate = true }) catch return 0; defer dirz.close(iozz); var walk = try dirz.walk(allo); defer walk.deinit(); var cnt: usize = 0; while (try walk.next(iozz)) |ent| { if (ent.kind != .file) continue; if (!live) { cnt += 1; continue; } const dest = try std.fs.path.join(allo, &.{ dstz, ent.path }); if (std.fs.path.dirname(dest)) |par| try std.Io.Dir.cwd().createDirPath(iozz, par); try ent.dir.copyFile(ent.basename, std.Io.Dir.cwd(), dest, iozz, .{}); cnt += 1; } return cnt; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
