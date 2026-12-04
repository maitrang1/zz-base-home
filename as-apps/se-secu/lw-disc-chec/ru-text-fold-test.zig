// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-text-fold: accents, symbols kept, NFD, phrase positions on word edges
// Flo: fold sample text > assert exact output; phrasePosi > assert offsets
// I/O: scratch text only
// Run: zig build test -Dfile=ru-text-fold-test.zig
// ===================================================================
const std = @import("std"); const fold = @import("ru-text-fold.zig");
fn want(text: []const u8, expz: []const u8) !void { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectEqualStrings(expz, try fold.fold(ar.allocator(), text)); }
fn posz(hayz: []const u8, need: []const u8, expz: []const usize) !void { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectEqualSlices(usize, expz, try fold.phrasePosi(ar.allocator(), hayz, need)); }
test "Vietnamese text folds to plain lowercase words" { try want("Chữa KHỎI mụn", "chua khoi mun"); try want("ĐỊA CHỈ ở đâu", "dia chi o dau"); try want("Số 1 Việt Nam", "so 1 viet nam"); }
test "NFD input folds the same as NFC" { try want("Gia\u{301} ba\u{323}n", "gia ban"); }
test "% and # stay in words; other punctuation and emoji become one gap" { try want("100% Cotton!!", "100% cotton"); try want("The #1 brand", "the #1 brand"); try want("ok!!! \u{1F600} giá...", "ok gia"); try want("  a,b;c/d  ", "a b c d"); try want("!!!", ""); try want("", ""); try want("giá\u{A0}rẻ", "gia re"); }
test "hidden chars vanish without a gap; fullwidth and look-alikes become ASCII" { try want("\xEF\xBB\xBFhi", "hi"); try want("cu\u{200B}re", "cure"); try want("cu\u{00AD}re", "cure"); try want("e\u{301}x", "ex"); try want("\u{FF43}\u{FF55}\u{FF52}\u{FF45} \u{FF05}", "cure %"); try want("\u{0441}\u{0430}\u{0440}", "cap"); try want("c\u{00FC}re na\u{00EF}ve", "cure naive"); try want("cure\u{2122}", "cure"); }
test "@ stays in words so a mention differs from the bare name; #ad never hits #adidas" { try want("Thanks @ZzOwn VN!", "thanks @zzown vn"); try want("\u{FF20}zzown", "@zzown"); try posz("thanks @zzown", "@zzown", &.{7}); try posz("thanks zzown", "@zzown", &.{}); try posz("mail@zzown com", "@zzown", &.{}); try posz("#adidas #ad", "#ad", &.{8}); }
test "handles: _ and an inner dot stay in the @handle; a trailing dot and a dot outside a handle are gaps" { try want("Hi @ZZ.Own_VN. ok", "hi @zz.own_vn. ok"); try want("end. Next a.b", "end next a b"); try want("mail@x.com", "mail@x com"); try posz("hi @zzown_vn", "@zzown", &.{}); try posz("hi @zzown.vn", "@zzown", &.{}); try posz("hi @zzown. ok", "@zzown", &.{3}); try posz("@zz.own", "@zz.own", &.{0}); try posz("@zz.own", "own", &.{}); }
test "a plain phrase also hits its #tag and @mention form, but not inside an email or a longer tag" { try posz("vs @brandx", "brandx", &.{4}); try posz("#brandx", "brandx", &.{1}); try posz("x@brandx", "brandx", &.{}); try posz("#mybrandx", "brandx", &.{}); try posz("@zzown", "@zzown", &.{0}); }
test "invalid UTF-8 is refused" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); try std.testing.expectError(error.BadText, fold.fold(ar.allocator(), "ab\xff")); try std.testing.expectError(error.BadText, fold.fold(ar.allocator(), "\xc3")); }
test "phrase positions: whole words only, every spot, both edges" { try posz("cure cure", "cure", &.{ 0, 5 }); try posz("secure cure", "cure", &.{7}); try posz("procure", "cure", &.{}); try posz("so 10 so 1", "so 1", &.{6}); try posz("cure", "cure", &.{0}); try posz("cur", "cure", &.{}); try posz("cure", "", &.{}); try posz("", "cure", &.{}); try posz("cure\u{4E2D}", "cure", &.{0}); try posz("x\u{4E2D}cure", "cure", &.{4}); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
