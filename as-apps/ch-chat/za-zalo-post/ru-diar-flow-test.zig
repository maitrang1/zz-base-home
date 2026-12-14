// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-diar-flow.zig
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=ru-diar-flow-test.zig
// ===================================================================
const std = @import("std"); const T = std.testing; const flow = @import("ru-diar-flow.zig");
test "the screen check skips emoji and keeps whole letters" { try T.expectEqualStrings("Xe đẹp", flow.probeOf("🚗 Xe đẹp 🔥 giá tốt")); try T.expectEqualStrings("Bán gấp", flow.probeOf("🔥\nBán gấp\nliên hệ")); try T.expectEqualStrings("", flow.probeOf("🔥🚗")); try T.expect(std.unicode.utf8ValidateSlice(flow.probeOf("a" ++ "đđđđđđđđđđ" ++ "đđđđđđđđđđ"))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
