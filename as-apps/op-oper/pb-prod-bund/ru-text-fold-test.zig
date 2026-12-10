// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for text folding, sold words and repost normalization
// Flo: real sold lines and captions > fold / hasAny / normText > expected text or bool
// I/O: text > pass or fail
// Run: zig build test -Dfile=ru-text-fold-test.zig
// ===================================================================
const std = @import("std"); const fd = @import("ru-text-fold.zig");
test "fold drops case and marks, đ becomes d" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); try std.testing.expectEqualStrings("ngung giao dich kia", try fd.foldText(aa, "Ngừng Giao Dịch KIA")); try std.testing.expectEqualStrings("da ban", try fd.foldText(aa, "ĐÃ BÁN")); }
test "sold words match whole words and phrases only" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const words = try fd.foldList(aa, &.{ "ngừng giao dịch", "đã bán", "sold" }); try std.testing.expect(try fd.hasAny(aa, "Ngừng giao dịch Kia Seltos 1.4AT Premium 2023", words)); try std.testing.expect(try fd.hasAny(aa, "xe ĐÃ BÁN rồi ạ", words)); try std.testing.expect(try fd.hasAny(aa, "SOLD!", words)); try std.testing.expect(!try fd.hasAny(aa, "Toyota Camry 2.0Q 2021 Odo 7 vạn", words)); try std.testing.expect(!try fd.hasAny(aa, "soldier", words)); try std.testing.expect(!try fd.hasAny(aa, "", words)); try std.testing.expect(!try fd.hasAny(aa, "đã bán", &.{})); }
test "normalized caption: same text with other case, marks, spaces or emoji is equal" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); const one = try fd.normText(aa, "🚘 Toyota Veloz  Sx 2024 1.5 TOP, Cá nhân 1 chủ"); const two = try fd.normText(aa, "toyota veloz sx 2024 1 5 top ca nhan 1 chu"); try std.testing.expectEqualStrings("toyota veloz sx 2024 1 5 top ca nhan 1 chu", two); try std.testing.expectEqualStrings(two, one); try std.testing.expectEqualStrings("", try fd.normText(aa, " ,.! ")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
