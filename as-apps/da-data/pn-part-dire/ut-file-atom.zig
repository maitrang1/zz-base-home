// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Atomic small file write: temp file then rename
// Flo: write <path>.part > rename over <path> > a kill at any line leaves a whole old or new file
// I/O: path + bytes (caller) > file on disk
// ===================================================================
const std = @import("std");
pub fn atomWrit(allo: std.mem.Allocator, iozz: std.Io, path: []const u8, data: []const u8) !void { const temp = try std.fmt.allocPrint(allo, "{s}.part", .{path}); defer allo.free(temp); const cwdz = std.Io.Dir.cwd(); try cwdz.writeFile(iozz, .{ .sub_path = temp, .data = data }); try std.Io.Dir.rename(cwdz, temp, cwdz, path, iozz); }
pub fn readSmal(allo: std.mem.Allocator, iozz: std.Io, path: []const u8, maxz: usize) ?[]u8 { return std.Io.Dir.cwd().readFileAlloc(iozz, path, allo, .limited(maxz)) catch null; }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
