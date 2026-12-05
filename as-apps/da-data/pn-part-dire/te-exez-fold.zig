// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper for the exe tests: find which folder holds a partner's file
// Flo: list <data>/part-0000/* > the folder that has <id>.db
// I/O: scratch data dir + public id (tests) > folder name (arena owned); FileNotFound if no folder has it
// ===================================================================
const std = @import("std");
pub fn foldOf(allo: std.mem.Allocator, datr: []const u8, idzz: []const u8) ![]const u8 { const pdir = try std.fmt.allocPrint(allo, "{s}/part-0000", .{datr}); var dirz = try std.Io.Dir.cwd().openDir(std.testing.io, pdir, .{ .iterate = true }); defer dirz.close(std.testing.io); var itrz = dirz.iterate(); while (try itrz.next(std.testing.io)) |ent| { const pthz = try std.fmt.allocPrint(allo, "{s}/{s}/{s}.db", .{ pdir, ent.name, idzz }); if (std.Io.Dir.cwd().statFile(std.testing.io, pthz, .{})) |_| return allo.dupe(u8, ent.name) else |_| {} } return error.FileNotFound; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
