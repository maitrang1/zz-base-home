// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-date-calc: date shape, leap days, today in an offset
// Flo: samples > dateOkay true/false; fixed ms > todayOf exact text
// I/O: constants only
// Run: zig build test -Dfile=ru-date-calc-test.zig
// ===================================================================
const std = @import("std"); const datz = @import("ru-date-calc.zig");
test "good dates pass, bad shapes and impossible days fail" { const goods = [_][]const u8{ "2026-01-10", "2024-02-29", "2026-12-31", "1970-01-01" }; for (goods) |item| try std.testing.expect(datz.dateOkay(item)); const bads = [_][]const u8{ "2026-02-29", "2026-13-01", "2026-00-10", "2026-01-00", "2026-04-31", "26-01-10", "2026/01/10", "2026-1-10", "2026-01-1x", "", "1969-12-31", "+026-01-10" }; for (bads) |item| try std.testing.expect(!datz.dateOkay(item)); }
test "today shifts by the offset across midnight" { var buff: [10]u8 = undefined; const mill: i64 = 1767139200000; try std.testing.expectEqualStrings("2025-12-31", datz.todayOf(&buff, mill, 0)); try std.testing.expectEqualStrings("2025-12-31", datz.todayOf(&buff, mill + 16 * 3600 * 1000, 420)); try std.testing.expectEqualStrings("2026-01-01", datz.todayOf(&buff, mill + 17 * 3600 * 1000, 420)); try std.testing.expectEqualStrings("2025-12-30", datz.todayOf(&buff, mill, -60)); try std.testing.expectEqualStrings("1970-01-01", datz.todayOf(&buff, -5, 0)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
