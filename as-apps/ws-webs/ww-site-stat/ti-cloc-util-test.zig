// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ti-cloc-util.zig
// Flo: alias every decl of the source > run its tests
// I/O: ti-cloc-util.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ti-cloc-util.zig");
const ep = zsrc.ep;
const nowMs = zsrc.nowMs;
const Civil = zsrc.Civil;
const civil = zsrc.civil;
const rfc3339 = zsrc.rfc3339;
const day = zsrc.day;
const fileStamp = zsrc.fileStamp;
const num = zsrc.num;
const daysFrom = zsrc.daysFrom;
const parse = zsrc.parse;
test "rfc3339 and day print UTC; parse reads them back" {
const t: i64 = 1793007000;
var b: [20]u8 = undefined;
try std.testing.expectEqualStrings("2026-10-26T09:30:00Z", rfc3339(&b, t));
var d: [10]u8 = undefined;
try std.testing.expectEqualStrings("2026-10-26", day(&d, t));
var f: [13]u8 = undefined;
try std.testing.expectEqualStrings("261026_093000", fileStamp(&f, t));
try std.testing.expectEqual(@as(?i64, t), parse("2026-10-26T09:30:00Z"));
try std.testing.expectEqual(@as(?i64, t), parse("2026-10-26 09:30"));
try std.testing.expectEqual(@as(?i64, t - 34200), parse("2026-10-26"));
}
test "parse refuses bad dates" {
try std.testing.expectEqual(@as(?i64, null), parse("2026-02-30"));
try std.testing.expectEqual(@as(?i64, null), parse("26-10-2026"));
try std.testing.expectEqual(@as(?i64, null), parse("2026-10-26T25:00"));
try std.testing.expectEqual(@as(?i64, null), parse("2026-1_-26"));
try std.testing.expectEqual(@as(?i64, 0), parse("1970-01-01"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
