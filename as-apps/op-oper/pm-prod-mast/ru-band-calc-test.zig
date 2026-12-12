// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-band-calc: median (odd, even, unsorted, empty), typo (over, under, edge, no price)
// Flo: lists > medi / typo > expected values
// I/O: none (pure)
// Run: zig build test -Dfile=ru-band-calc-test.zig
// ===================================================================
const std = @import("std"); const bc = @import("ru-band-calc.zig"); const tt = std.testing;
test "median: odd, even (mean of the two middles), unsorted, one, empty" { const aa = tt.allocator; try tt.expectEqual(@as(i64, 500), try bc.medi(aa, &.{ 900, 500, 100 })); try tt.expectEqual(@as(i64, 450), try bc.medi(aa, &.{ 600, 100, 300, 900 })); try tt.expectEqual(@as(i64, 7), try bc.medi(aa, &.{7})); try tt.expectEqual(@as(i64, 0), try bc.medi(aa, &.{})); const list = [_]i64{ 3, 1, 2 }; _ = try bc.medi(aa, &list); try tt.expectEqual(@as(i64, 3), list[0]); }
test "typo: over or under the factor; the edge is not a typo; no price or no median never is" { try tt.expect(bc.typo(5_000_000_001, 500_000_000, 10)); try tt.expect(!bc.typo(5_000_000_000, 500_000_000, 10)); try tt.expect(bc.typo(49_999_999, 500_000_000, 10)); try tt.expect(!bc.typo(50_000_000, 500_000_000, 10)); try tt.expect(!bc.typo(0, 500, 10)); try tt.expect(!bc.typo(500, 0, 10)); }
test "drop: a price under 1/10 of the one before is money off; with nothing before, under 30 million is none" { try tt.expectEqual(@as(i64, 470_000_000), bc.drop(490_000_000, 20_000_000)); try tt.expectEqual(@as(i64, 470_000_000), bc.drop(490_000_000, 470_000_000)); try tt.expectEqual(@as(i64, 49_000_000), bc.drop(490_000_000, 49_000_000)); try tt.expectEqual(@as(i64, 0), bc.drop(0, 20_000_000)); try tt.expectEqual(@as(i64, 30_000_000), bc.drop(0, 30_000_000)); try tt.expectEqual(@as(i64, 0), bc.drop(490_000_000, 0)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
