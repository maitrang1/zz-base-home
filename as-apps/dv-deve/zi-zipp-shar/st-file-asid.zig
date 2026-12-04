// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Move a file or folder aside into <data>/zz-dele-auto (never delete), plus atomic file write
// Flo: stamp yymmdd_HHMMSS > move to zz-dele-auto/<name>_<stamp> > writeP = write .part then rename
// I/O: paths (caller) > new path; the app never removes a file
// ===================================================================
const std = @import("std"); const logz = @import("lo-logz-line.zig");
const CF = .{ .trsh = "zz-dele-auto" };
pub fn stampTxt(allo: std.mem.Allocator, iozz: std.Io) ![]const u8 { const secs: u64 = @intCast(@max(@divFloor(@as(i64, @intCast(std.Io.Clock.real.now(iozz).toMilliseconds())), 1000), 0)); const epsz: std.time.epoch.EpochSeconds = .{ .secs = secs }; const yday = epsz.getEpochDay().calculateYearDay(); const mday = yday.calculateMonthDay(); const dsec = epsz.getDaySeconds(); return std.fmt.allocPrint(allo, "{d:0>2}{d:0>2}{d:0>2}_{d:0>2}{d:0>2}{d:0>2}", .{ @mod(yday.year, 100), mday.month.numeric(), mday.day_index + 1, dsec.getHoursIntoDay(), dsec.getMinutesIntoHour(), dsec.getSecondsIntoMinute() }); }
pub fn have(iozz: std.Io, path: []const u8) bool { _ = std.Io.Dir.cwd().statFile(iozz, path, .{}) catch return false; return true; }
pub fn moveAside(allo: std.mem.Allocator, iozz: std.Io, datz: []const u8, path: []const u8) ![]const u8 { const dest = try std.fmt.allocPrint(allo, "{s}/{s}/{s}_{s}", .{ datz, CF.trsh, std.fs.path.basename(path), try stampTxt(allo, iozz) }); try std.Io.Dir.cwd().createDirPath(iozz, std.fs.path.dirname(dest).?); std.Io.Dir.rename(std.Io.Dir.cwd(), path, std.Io.Dir.cwd(), dest, iozz) catch |err3| { logz.logz("move", .erro, "move aside failed", path, "move it by hand into zz-dele-auto"); return err3; }; return dest; }
pub fn writeP(iozz: std.Io, allo: std.mem.Allocator, path: []const u8, data: []const u8) !void { if (std.fs.path.dirname(path)) |dirz| try std.Io.Dir.cwd().createDirPath(iozz, dirz); const part = try std.fmt.allocPrint(allo, "{s}.part", .{path}); try std.Io.Dir.cwd().writeFile(iozz, .{ .sub_path = part, .data = data }); try std.Io.Dir.cwd().rename(part, std.Io.Dir.cwd(), path, iozz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
