// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pa-mark-enti.zig
// Flo: alias every decl of the source > run its tests
// I/O: pa-mark-enti.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pa-mark-enti.zig");
const Ent = zsrc.Ent;
const lookup = zsrc.lookup;
const TABLE = zsrc.TABLE;
test "named entities resolve, unknown ones do not" {
try std.testing.expectEqual(@as(u21, 160), lookup("nbsp").?.a);
try std.testing.expectEqual(@as(u21, 824), lookup("NotEqualTilde").?.b);
try std.testing.expectEqual(@as(u21, 198), lookup("AElig").?.a);
try std.testing.expectEqual(@as(?Ent, null), lookup("MadeUpEntity"));
try std.testing.expectEqual(@as(usize, 2125), TABLE.len);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
