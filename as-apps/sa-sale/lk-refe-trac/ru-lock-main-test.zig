// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the stale-safe run lock
// ===================================================================
const std = @import("std"); const lock = @import("ru-lock-main.zig"); const fixt = @import("te-trac-fixt.zig");
test "take then release" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try fixt.dirOf(allo, &tmpz); var lk = try lock.take(allo, std.testing.io, dirz); lk.release(); var lk2 = try lock.take(allo, std.testing.io, dirz); lk2.release(); }
test "second take while held is Locked" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try fixt.dirOf(allo, &tmpz); var lk = try lock.take(allo, std.testing.io, dirz); defer lk.release(); try std.testing.expectError(error.Locked, lock.take(allo, std.testing.io, dirz)); }
test "stale lock (dead pid) is taken over" { var tmpz = std.testing.tmpDir(.{}); defer tmpz.cleanup(); var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const allo = ar.allocator(); const dirz = try fixt.dirOf(allo, &tmpz); try fixt.writTxt(allo, dirz, "trac.lock", "999999999"); var lk = try lock.take(allo, std.testing.io, dirz); lk.release(); }
test "pidAlive zero is false" { try std.testing.expect(!lock.pidAlive(0)); }
test "pidAlive self is true" { try std.testing.expect(lock.pidAlive(lock.pidSelf())); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
