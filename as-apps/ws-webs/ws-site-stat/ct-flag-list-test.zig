// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ct-flag-list.zig
// Flo: alias every decl of the source > run its tests
// I/O: ct-flag-list.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ct-flag-list.zig");
const SWITCHES = zsrc.SWITCHES;
const VALUES = zsrc.VALUES;
test "no flag is listed twice or in both lists" {
const all = SWITCHES ++ VALUES;
for (all, 0..) |x, i| for (all[i + 1 ..]) |y| try std.testing.expect(!std.mem.eql(u8, x, y));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
