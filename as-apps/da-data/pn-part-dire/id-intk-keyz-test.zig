// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for id-intk-keyz: range, order, clock-back guard
// Flo: fixed clock > make keys > assert sign, order, epoch edges
// I/O: Io random (testing) > pass or fail
// Run: zig build test
// ===================================================================
const std = @import("std"); const intk = @import("id-intk-keyz.zig");
test "key is non-negative and carries the time" { var gene: intk.Gene = .{}; const nowz: i64 = intk.CF.epoc + 123456789; const keyz = try intk.intkFrom(&gene, std.testing.io, nowz); try std.testing.expect(keyz >= 0); try std.testing.expectEqual(nowz, intk.intkMill(keyz)); }
test "later ms always gives a bigger key" { var gene: intk.Gene = .{}; var prev: i64 = -1; var tick: i64 = 0; while (tick < 5000) : (tick += 1) { const keyz = try intk.intkFrom(&gene, std.testing.io, intk.CF.epoc + 1000 + tick); try std.testing.expect(keyz > prev); prev = keyz; } }
test "clock going back reuses the last ms" { var gene: intk.Gene = .{}; const aaaa = try intk.intkFrom(&gene, std.testing.io, intk.CF.epoc + 5000); const bbbb = try intk.intkFrom(&gene, std.testing.io, intk.CF.epoc + 4000); try std.testing.expectEqual(intk.intkMill(aaaa), intk.intkMill(bbbb)); }
test "before the epoch and past 139 years are errors" { var gene: intk.Gene = .{}; try std.testing.expectError(error.ClockBad, intk.intkFrom(&gene, std.testing.io, intk.CF.epoc - 1)); try std.testing.expectError(error.ClockBad, intk.intkFrom(&gene, std.testing.io, intk.CF.epoc + (@as(i64, 1) << 42))); }
test "the largest allowed key still fits 63 bits" { var gene: intk.Gene = .{}; const keyz = try intk.intkFrom(&gene, std.testing.io, intk.CF.epoc + (@as(i64, 1) << 42) - 1); try std.testing.expect(keyz > 0); try std.testing.expect(keyz <= std.math.maxInt(i64)); }
test "real clock makes a key" { var gene: intk.Gene = .{}; const keyz = try intk.intkMake(&gene, std.testing.io); try std.testing.expect(keyz > 0); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
