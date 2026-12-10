// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for quiet hours and due time: window across midnight, same-day window, no window, local offset, due = made + debounce or the window end
// Flo: inQuiet / dueOf cases
// I/O: none
// Run: zig build test -Dfile=ru-quie-time-test.zig
// ===================================================================
const std = @import("std"); const qt = @import("ru-quie-time.zig"); const tt = std.testing; const eq = tt.expectEqual;
const M: i64 = 60_000; const D: i64 = 1440 * M; const DAY: i64 = 20_000 * D;
fn at(hour: i64, mins: i64) i64 { return DAY + (hour * 60 + mins) * M; }
test "in quiet" { try tt.expect(qt.inQuiet(at(23, 0), 0, 22, 7)); try tt.expect(qt.inQuiet(at(3, 0), 0, 22, 7)); try tt.expect(!qt.inQuiet(at(7, 0), 0, 22, 7)); try tt.expect(qt.inQuiet(at(22, 0), 0, 22, 7)); try tt.expect(!qt.inQuiet(at(21, 59), 0, 22, 7)); try tt.expect(qt.inQuiet(at(13, 0), 0, 12, 14)); try tt.expect(!qt.inQuiet(at(14, 0), 0, 12, 14)); try tt.expect(!qt.inQuiet(at(3, 0), 0, 5, 5)); try tt.expect(qt.inQuiet(at(16, 0), 420, 22, 7)); try tt.expect(!qt.inQuiet(at(1, 0), 420, 22, 7)); }
test "due" { try eq(at(10, 10), qt.dueOf(at(10, 0), 10, 0, 22, 7)); try eq(at(7, 0), qt.dueOf(at(3, 0), 0, 0, 22, 7)); try eq(at(7, 0) + D, qt.dueOf(at(21, 55), 10, 0, 22, 7)); try eq(at(14, 0), qt.dueOf(at(12, 30), 0, 0, 12, 14)); try eq(at(3, 0), qt.dueOf(at(3, 0), 0, 0, 0, 0)); try eq(at(0, 0) + D, qt.dueOf(at(16, 30), 0, 420, 22, 7)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
