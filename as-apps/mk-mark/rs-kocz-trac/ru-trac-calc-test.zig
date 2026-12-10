// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-trac-calc: rounding, zero counts, big numbers, day text
// Flo: call each function > assert whole units
// I/O: none (pure)
// Run: zig build test -Dfile=ru-trac-calc-test.zig
// ===================================================================
const std = @import("std"); const calc = @import("ru-trac-calc.zig");
test "cost per lead and per order round half up" { try std.testing.expectEqual(@as(i64, 50), calc.cplz(100, 2)); try std.testing.expectEqual(@as(i64, 67), calc.cplz(200, 3)); try std.testing.expectEqual(@as(i64, 33), calc.cplz(99, 3)); try std.testing.expectEqual(@as(i64, 2), calc.cpoz(3, 2)); try std.testing.expectEqual(@as(i64, 0), calc.cpoz(0, 5)); }
test "cost per 1000 views" { try std.testing.expectEqual(@as(i64, 1000), calc.cpmz(1000, 1000)); try std.testing.expectEqual(@as(i64, 2), calc.cpmz(1, 500)); try std.testing.expectEqual(@as(i64, 0), calc.cpmz(1, 5000)); try std.testing.expectEqual(@as(i64, 15), calc.cpmz(3, 200)); }
test "no count or a negative input gives -1" { try std.testing.expectEqual(@as(i64, -1), calc.cplz(100, 0)); try std.testing.expectEqual(@as(i64, -1), calc.cpoz(100, 0)); try std.testing.expectEqual(@as(i64, -1), calc.cpmz(100, 0)); try std.testing.expectEqual(@as(i64, -1), calc.cplz(-1, 5)); try std.testing.expectEqual(@as(i64, -1), calc.cpoz(5, -2)); }
test "the biggest allowed numbers do not overflow" { try std.testing.expectEqual(@as(i64, 1000000), calc.cpmz(1000000000000, 1000000000)); try std.testing.expectEqual(@as(i64, 1000000000000), calc.cplz(1000000000000, 1)); }
test "showz prints a dash for -1 and digits otherwise" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectEqualStrings("-", try calc.showz(ar.allocator(), -1)); try std.testing.expectEqualStrings("0", try calc.showz(ar.allocator(), 0)); try std.testing.expectEqualStrings("42", try calc.showz(ar.allocator(), 42)); }
test "dayText formats epoch days" { var buff: [16]u8 = undefined; try std.testing.expectEqualStrings("1970-01-01", try calc.dayText(&buff, 0)); try std.testing.expectEqualStrings("2024-02-29", try calc.dayText(&buff, 19782)); try std.testing.expectEqualStrings("1970-01-01", try calc.dayText(&buff, -5)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
