// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the AI copy guard: empty, too long, phone (any spacing), link, missing fact, the shop's own contact line allowed
// Flo: text + cap + contact + must > guard > null or the reason word
// I/O: none (pure)
// Run: zig build test -Dfile=ru-copy-guar-test.zig
// ===================================================================
const std = @import("std"); const guar = @import("ru-copy-guar.zig"); const tt = std.testing;
fn why(text: []const u8, maxz: usize, cont: []const u8, must: []const []const u8) !?[]const u8 { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const got = try guar.guard(ar.allocator(), text, maxz, cont, must); return if (got) |one| one else null; }
test "digit runs: spaced, dotted, dashed phones count whole; km and prices stay short" { try tt.expectEqual(@as(usize, 10), guar.digitRun("gọi 0912 345 678")); try tt.expectEqual(@as(usize, 10), guar.digitRun("0912.345.678")); try tt.expectEqual(@as(usize, 10), guar.digitRun("0912-345-678")); try tt.expectEqual(@as(usize, 6), guar.digitRun("Odo 110.000 km")); try tt.expectEqual(@as(usize, 5), guar.digitRun("2023, 50.000")); try tt.expectEqual(@as(usize, 0), guar.digitRun("")); }
test "ok text passes; each fault named" { try tt.expect((try why("Mazda CX-5 2018 giá 725 triệu", 100, "", &.{ "2018", "725 triệu" })) == null); try tt.expectEqualStrings("empty", (try why("  \n", 100, "", &.{})).?); try tt.expectEqualStrings("long", (try why("Liên hệ ngay", 5, "", &.{})).?); try tt.expectEqualStrings("phon", (try why("gọi 0912 345 678", 100, "", &.{})).?); try tt.expectEqualStrings("link", (try why("xem tại https://x.vn", 100, "", &.{})).?); try tt.expectEqualStrings("link", (try why("zalo.me/abc", 100, "", &.{})).?); try tt.expectEqualStrings("fact", (try why("Mazda 2019", 100, "", &.{"2018"})).?); try tt.expect((try why("x", 100, "", &.{""})) == null); }
test "the shop's own contact line may hold a phone and a link" { const cont = "Hotline 0900 111 222 · zalo.me/shop"; try tt.expect((try why("Mazda 2018\nHotline 0900 111 222 · zalo.me/shop", 200, cont, &.{"2018"})) == null); try tt.expectEqualStrings("phon", (try why("Mazda 2018 gọi 0911 222 333", 200, cont, &.{})).?); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
