// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the job exit code ladder
// Flo: halt and blocked first > fail only when nothing was done > findings > ok
// I/O: ct-exit-code.zig
// ===================================================================
const std = @import("std"); const ext = @import("ct-exit-code.zig");
test "halt or blocked wins over everything" { try std.testing.expectEqual(@as(u8, 4), ext.jobCode(9, 9, 9, 0, true)); try std.testing.expectEqual(@as(u8, 4), ext.jobCode(9, 0, 0, 1, false)); }
test "all failed and nothing done is 1, some done with fails is 3" { try std.testing.expectEqual(@as(u8, 1), ext.jobCode(0, 1, 0, 0, false)); try std.testing.expectEqual(@as(u8, 3), ext.jobCode(1, 1, 0, 0, false)); }
test "skips alone are a finding, clean or empty is ok" { try std.testing.expectEqual(@as(u8, 3), ext.jobCode(0, 0, 1, 0, false)); try std.testing.expectEqual(@as(u8, 0), ext.jobCode(5, 0, 0, 0, false)); try std.testing.expectEqual(@as(u8, 0), ext.jobCode(0, 0, 0, 0, false)); }
test "counts at the u32 edge do not overflow" { try std.testing.expectEqual(@as(u8, 3), ext.jobCode(std.math.maxInt(u32), std.math.maxInt(u32), 0, 0, false)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
