// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the Vietnamese lower-case helper
// Flo: fold ASCII, accented capitals, Đ and Ơ > bytes that are not UTF-8 stay
// I/O: text > lower-case text; no disk
// Run: zig build test -Dfile=ut-text-lowr-test.zig
// ===================================================================
const std = @import("std"); const low = @import("ut-text-lowr.zig");
const tt = std.testing;
test "ASCII, Vietnamese capitals and marks fold to lower case" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); try tt.expectEqualStrings("ghế da, cửa sổ trời", try low.foldLow(aa, "GHẾ DA, Cửa Sổ Trời")); try tt.expectEqualStrings("đẹp ơi ăn", try low.foldLow(aa, "ĐẸP Ơi ĂN")); try tt.expectEqualStrings("camera 360", try low.foldLow(aa, "Camera 360")); try tt.expectEqualStrings("", try low.foldLow(aa, "")); }
test "text that is not UTF-8 stays as it is" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); try tt.expectEqualStrings("\xff\xfeAB", try low.foldLow(ar.allocator(), "\xff\xfeAB")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
