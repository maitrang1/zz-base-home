// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Test helper for the exe tests: find which folder holds a partner's file
// Flo: walk <data>/aNNN/bNNN/cNNN > the folder that has <id>.db
// I/O: scratch data dir + public id (tests) > folder name aNNN/bNNN/cNNN (arena owned); FileNotFound if no folder has it
// ===================================================================
const std = @import("std");
fn subz(allo: std.mem.Allocator, path: []const u8, lett: u8) ![]const []const u8 { var outp: std.ArrayList([]const u8) = .empty; var dirz = std.Io.Dir.cwd().openDir(std.testing.io, path, .{ .iterate = true }) catch return outp.items; defer dirz.close(std.testing.io); var itrz = dirz.iterate(); while (try itrz.next(std.testing.io)) |ent| { if (ent.kind == .directory and ent.name.len == 4 and ent.name[0] == lett) try outp.append(allo, try allo.dupe(u8, ent.name)); } return outp.items; }
pub fn foldOf(allo: std.mem.Allocator, datr: []const u8, idzz: []const u8) ![]const u8 { for (try subz(allo, datr, 'a')) |aaaa| { const pa = try std.fmt.allocPrint(allo, "{s}/{s}", .{ datr, aaaa }); for (try subz(allo, pa, 'b')) |bbbb| { const pb = try std.fmt.allocPrint(allo, "{s}/{s}", .{ pa, bbbb }); for (try subz(allo, pb, 'c')) |cccc| { const pthz = try std.fmt.allocPrint(allo, "{s}/{s}/{s}.db", .{ pb, cccc, idzz }); if (std.Io.Dir.cwd().statFile(std.testing.io, pthz, .{})) |_| return std.fmt.allocPrint(allo, "{s}/{s}/{s}", .{ aaaa, bbbb, cccc }) else |_| {} } } } return error.FileNotFound; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
