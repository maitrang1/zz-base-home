// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-depl-smok.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-depl-smok.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-depl-smok.zig");
const hc = zsrc.hc;
const Smoke = zsrc.Smoke;
const one = zsrc.one;
const run = zsrc.run;
test "home 200, post 200, unknown 404 is a pass; a wrong answer fails" {
const ts = @import("te-test-serv.zig");
const good = [_]ts.Rule{ .{ .body = "home" }, .{ .body = "post" }, .{ .status = 404, .body = "nf" } };
const s1 = try ts.Srv.start(std.testing.io, &good);
var ub: [64]u8 = undefined;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const r1 = run(std.testing.io, ar.allocator(), s1.base(&ub), "/blogs/x/", "abc", 5);
s1.stop();
try std.testing.expect(r1.ok);
try std.testing.expectEqual(@as(usize, 3), r1.lines.len);
const bad = [_]ts.Rule{ .{ .body = "home" }, .{ .status = 200, .body = "soft 404" } };
const s2 = try ts.Srv.start(std.testing.io, &bad);
const r2 = run(std.testing.io, ar.allocator(), s2.base(&ub), "", "abc", 5);
s2.stop();
try std.testing.expect(!r2.ok);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
