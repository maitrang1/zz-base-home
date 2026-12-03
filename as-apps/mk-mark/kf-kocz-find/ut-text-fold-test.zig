// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ut-text-fold: Vietnamese fold, separators, word edges
// Flo: text samples > assert folded text and hasWord results
// I/O: strings (tests) > pass or fail
// Run: zig build test -Dfile=ut-text-fold-test.zig
// ===================================================================
const std = @import("std"); const fold = @import("ut-text-fold.zig");
fn chek(want: []const u8, text: []const u8) !void { const got = try fold.fold(std.testing.allocator, text); defer std.testing.allocator.free(got); try std.testing.expectEqualStrings(want, got); }
test "Vietnamese tones and the d-bar fold to ASCII" { try chek(" cham soc da ", "Chăm sóc DA"); try chek(" duong am ", "Dưỡng ẩm"); try chek(" nguyen thi hoa dong ", "Nguyễn Thị Hoa Đông"); try chek(" a e i o u y d ", "ặ Ế ĩ ỡ Ự ỹ đ"); }
test "decomposed marks (a + combining acute) fold the same as the single letter" { try chek(" cafe ", "cafe\xcc\x81"); try chek(" ba ", "ba\xcc\x80"); }
test "symbols, emoji and runs of space become one space; edges are padded" { try chek(" mua 1 tang 1 ", "  mua #1, tang 1!!  "); try chek(" ", ""); try chek(" ", "!!! ... ???"); try chek(" skin care ", "skin_care\xf0\x9f\x98\x80"); try chek(" a b ", "a\tb"); }
test "bad UTF-8 never crashes and becomes a separator" { try chek(" a b ", "a\xffb"); try chek(" a ", "a\xe1\xbb"); try chek(" a b ", "a\xc3b"); }
test "upper case ASCII is lowered and digits stay" { try chek(" abc 123 ", "ABC-123"); }
test "hasWord needs whole words and padded phrases" { const hayz = try fold.fold(std.testing.allocator, "Review kem chống nắng cho da dầu"); defer std.testing.allocator.free(hayz); const kw1 = try fold.fold(std.testing.allocator, "kem chống nắng"); defer std.testing.allocator.free(kw1); const kw2 = try fold.fold(std.testing.allocator, "chong"); defer std.testing.allocator.free(kw2); const kw3 = try fold.fold(std.testing.allocator, "nan"); defer std.testing.allocator.free(kw3); const kw4 = try fold.fold(std.testing.allocator, "da dau"); defer std.testing.allocator.free(kw4); const kw5 = try fold.fold(std.testing.allocator, "cho da"); defer std.testing.allocator.free(kw5); const kw6 = try fold.fold(std.testing.allocator, "da cho"); defer std.testing.allocator.free(kw6); try std.testing.expect(fold.hasWord(hayz, kw1)); try std.testing.expect(fold.hasWord(hayz, kw2)); try std.testing.expect(!fold.hasWord(hayz, kw3)); try std.testing.expect(fold.hasWord(hayz, kw4)); try std.testing.expect(fold.hasWord(hayz, kw5)); try std.testing.expect(!fold.hasWord(hayz, kw6)); }
test "an empty phrase never matches" { const hayz = try fold.fold(std.testing.allocator, "a b"); defer std.testing.allocator.free(hayz); try std.testing.expect(!fold.hasWord(hayz, " ")); try std.testing.expect(!fold.hasWord(hayz, "")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
