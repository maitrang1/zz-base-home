// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-jobz-main.zig
// Flo: built-in job > real child (echo) > exit code > missing exe > time limit > output cap
// I/O: JobDef > Outz
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const jobz = @import("ru-jobz-main.zig"); const cfgz = @import("cf-conf-load.zig");
fn arenNew() std.heap.ArenaAllocator { return std.heap.ArenaAllocator.init(std.testing.allocator); }
const WIN = builtin.os.tag == .windows;
test "a job with no argv is the built-in log job" { var aren = arenNew(); defer aren.deinit(); const outz = jobz.jobRun(aren.allocator(), std.testing.io, .{ .name = "ping" }, 1024); try std.testing.expectEqual(@as(i32, 0), outz.code); try std.testing.expect(std.mem.startsWith(u8, outz.out, "ok ping at ")); }
test "a real child runs and its output comes back" { var aren = arenNew(); defer aren.deinit(); const argv: []const []const u8 = if (WIN) &.{ "cmd.exe", "/d", "/c", "echo", "hello-runner" } else &.{ "echo", "hello-runner" }; const outz = jobz.jobRun(aren.allocator(), std.testing.io, .{ .name = "t", .argv = argv }, 1024); try std.testing.expectEqual(@as(i32, 0), outz.code); try std.testing.expect(std.mem.indexOf(u8, outz.out, "hello-runner") != null); }
test "a non-zero exit code is returned" { var aren = arenNew(); defer aren.deinit(); const argv: []const []const u8 = if (WIN) &.{ "cmd.exe", "/d", "/c", "exit", "3" } else &.{ "sh", "-c", "exit 3" }; const outz = jobz.jobRun(aren.allocator(), std.testing.io, .{ .name = "t", .argv = argv }, 1024); try std.testing.expectEqual(@as(i32, 3), outz.code); }
test "a missing program gives -1 and no crash" { var aren = arenNew(); defer aren.deinit(); const outz = jobz.jobRun(aren.allocator(), std.testing.io, .{ .name = "t", .argv = &.{"zz-no-such-program-zz"} }, 1024); try std.testing.expectEqual(@as(i32, -1), outz.code); try std.testing.expect(outz.out.len > 0); }
test "the time limit kills a slow child" { var aren = arenNew(); defer aren.deinit(); const argv: []const []const u8 = if (WIN) &.{ "ping", "-n", "30", "127.0.0.1" } else &.{ "sleep", "30" }; const outz = jobz.jobRun(aren.allocator(), std.testing.io, .{ .name = "t", .argv = argv, .time_seco = 1 }, 1024); try std.testing.expectEqual(@as(i32, -3), outz.code); }
test "output is cut to the cap" { var aren = arenNew(); defer aren.deinit(); const argv: []const []const u8 = if (WIN) &.{ "cmd.exe", "/d", "/c", "echo", "0123456789012345678901234567890123456789" } else &.{ "echo", "0123456789012345678901234567890123456789" }; const outz = jobz.jobRun(aren.allocator(), std.testing.io, .{ .name = "t", .argv = argv }, 256); try std.testing.expect(outz.out.len <= 256); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
