// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for search lower case
// Flo: fold samples > compare bytes
// I/O: mixed case UTF-8 > lower case UTF-8
// ===================================================================
const std = @import("std"); const fold = @import("ut-text-fold.zig");
fn chek(give: []const u8, want: []const u8) !void { var buff: [128]u8 = undefined; @memcpy(buff[0..give.len], give); fold.foldz(buff[0..give.len]); try std.testing.expectEqualStrings(want, buff[0..give.len]); }
test "Vietnamese and other Latin capitals fold to lower case" { try chek("Đỗ Ánh ƯƠNG Ỹ Ăn Ôi", "đỗ ánh ương ỹ ăn ôi"); try chek("ABC xyz 09 @._-", "abc xyz 09 @._-"); try chek("Łódź Ñ ×", "łódź ñ ×"); }
test "broken or other text is left alone" { try chek("\xc4", "\xc4"); try chek("\xffA", "\xffa"); try chek("Привет 日本", "Привет 日本"); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
