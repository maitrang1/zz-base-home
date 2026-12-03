// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests on the real fake program: ru-send-runn classes pass, code, nope, lost
// Flo: run sn-fake-prog with codes and a sleep > assert the class
// I/O: spawns zig-out/bin/sn-fake-prog only
// Run: zig build test -Dfile=te-exez-runn-test.zig
// ===================================================================
const std = @import("std"); const builtin = @import("builtin"); const runn = @import("ru-send-runn.zig");
fn fakeOf(allo: std.mem.Allocator) ![]const u8 { const cwdz = try std.process.currentPathAlloc(std.testing.io, allo); return std.fs.path.join(allo, &.{ cwdz, "zig-out", "bin", if (builtin.os.tag == .windows) "sn-fake-prog.exe" else "sn-fake-prog" }); }
test "exit 0 is pass, any other exit is code with that number" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const fake = try fakeOf(allo); const one = runn.runOnce(allo, std.testing.io, &.{ fake, "0", "0", "-" }, 5); try std.testing.expect(one.kind == .pass); const two = runn.runOnce(allo, std.testing.io, &.{ fake, "3", "0", "-" }, 5); try std.testing.expect(two.kind == .code); try std.testing.expectEqual(@as(i32, 3), two.code); const thr = runn.runOnce(allo, std.testing.io, &.{ fake, "1", "0", "-" }, 5); try std.testing.expectEqual(@as(i32, 1), thr.code); }
test "a program that cannot start is nope, never pass" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const outc = runn.runOnce(ar.allocator(), std.testing.io, &.{ "no-such-prog-zzz-1234", "x" }, 5); try std.testing.expect(outc.kind == .nope); }
test "a program slower than the limit is lost, never pass" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const fake = try fakeOf(allo); const outc = runn.runOnce(allo, std.testing.io, &.{ fake, "0", "8", "-" }, 1); try std.testing.expect(outc.kind == .lost); }
test "arguments reach the program as single items, no shell" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const fake = try fakeOf(allo); const cwdz = try std.process.currentPathAlloc(std.testing.io, allo); const logf = try std.fs.path.join(allo, &.{ cwdz, ".zig-cache", "tmp", &tmpz.sub_path, "a.log" }); const outc = runn.runOnce(allo, std.testing.io, &.{ fake, "0", "0", logf, "a b \"q\" ; & | x" }, 5); try std.testing.expect(outc.kind == .pass); const got = try std.Io.Dir.cwd().readFileAlloc(std.testing.io, logf, allo, .limited(4096)); try std.testing.expectEqualStrings("a b \"q\" ; & | x|\n", got); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
