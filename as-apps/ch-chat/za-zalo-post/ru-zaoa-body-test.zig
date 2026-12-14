// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the article builder
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test
// ===================================================================
const std = @import("std"); const body = @import("ru-zaoa-body.zig"); const T = std.testing; const LNK = [_][]const u8{ "https://example.com/a.jpg", "https://example.com/b.jpg" };
test "first line is the title, the rest paragraphs, first link the cover" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const got = try body.build(aren.allocator(), "Xe đẹp\n\nMàu trắng\nGiá tốt", &LNK, "Shop", "show"); try T.expectEqualStrings("Xe đẹp", got.title); try T.expectEqual(@as(usize, 2), got.paragraphs); try T.expect(std.mem.find(u8, got.json, "\"cover_type\":\"photo\",\"photo_url\":\"https://example.com/a.jpg\"") != null); try T.expect(std.mem.find(u8, got.json, "\"type\":\"image\",\"url\":\"https://example.com/b.jpg\"") != null); try T.expect(std.mem.find(u8, got.json, "\"description\":\"Màu trắng\"") != null); try T.expect(std.mem.find(u8, got.json, "null") == null); }
test "no link, a local path, plain http or a long title are refused" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const alo = aren.allocator(); try T.expectError(error.BadLink, body.build(alo, "t", &.{}, "a", "show")); try T.expectError(error.BadLink, body.build(alo, "t", &.{"car.jpg"}, "a", "show")); try T.expectError(error.BadLink, body.build(alo, "t", &.{"http://example.com/a.jpg"}, "a", "show")); const long = try alo.alloc(u8, 151); @memset(long, 'a'); try T.expectError(error.BadText, body.build(alo, long, &LNK, "a", "show")); try T.expect(!std.mem.eql(u8, &body.postId("pa_a", "t", &LNK), &body.postId("pa_a", "t", LNK[0..1]))); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
