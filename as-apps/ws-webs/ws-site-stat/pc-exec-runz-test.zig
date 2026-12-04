// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pc-exec-runz.zig
// Flo: alias every decl of the source > run its tests
// I/O: pc-exec-runz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pc-exec-runz.zig");
const CF = zsrc.CF;
const Res = zsrc.Res;
const PRE_SPAWN = zsrc.PRE_SPAWN;
const preSpawn = zsrc.preSpawn;
const run = zsrc.run;
test "a missing program is reported as missing; a real one runs" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const m = run(std.testing.io, a, &.{"website-test-no-such-program-xyz"}, 5, null, "");
try std.testing.expect(m.missing and !m.started);
if (@import("builtin").os.tag != .windows) {
const r = run(std.testing.io, a, &.{ "sh", "-c", "echo hi; exit 3" }, 5, null, "");
try std.testing.expect(r.started);
try std.testing.expectEqual(@as(i32, 3), r.code);
try std.testing.expectEqualStrings("hi\n", r.out);
const k = run(std.testing.io, a, &.{ "sh", "-c", "kill -9 $$" }, 5, null, "");
try std.testing.expect(k.started and k.unsure);
}
try std.testing.expect(!preSpawn("StreamTooLong") and preSpawn("AccessDenied"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
