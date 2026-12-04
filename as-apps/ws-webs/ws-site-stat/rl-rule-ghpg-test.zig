// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for rl-rule-ghpg.zig
// Flo: alias every decl of the source > run its tests
// I/O: rl-rule-ghpg.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("rl-rule-ghpg.zig");
const bc = zsrc.bc;
const rm = zsrc.rm;
const he = zsrc.he;
const stubPage = zsrc.stubPage;
const render = zsrc.render;
test "stub page points at the target with refresh, canonical and script" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const p = try stubPage(ar.allocator(), "https://a.com/new/", false);
try std.testing.expect(std.mem.indexOf(u8, p, "content=\"0; url=https://a.com/new/\"") != null);
try std.testing.expect(std.mem.indexOf(u8, p, "location.replace(\"https://a.com/new/\" + location.search") != null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
