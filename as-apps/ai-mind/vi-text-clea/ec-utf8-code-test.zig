// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for UTF-8 decode and encode: good text, BOM, bad bytes, truncated tail, surrogates
// Flo: decode samples > count bad bytes > encode back
// I/O: none (pure)
// Run: zig build test -Dfile=ec-utf8-code-test.zig
// ===================================================================
const std = @import("std"); const utf8 = @import("ec-utf8-code.zig");
test "good text round trips, BOM is dropped" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); var cnt: u32 = 0; const got = try utf8.decode(allo, "\xEF\xBB\xBFXin chào 😀", true, &cnt); try std.testing.expectEqual(@as(u32, 0), cnt); try std.testing.expectEqualStrings("Xin chào 😀", try utf8.encode(allo, got)); }
test "bad bytes: replaced when keep, dropped when not, counted both ways" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); var cnt: u32 = 0; const kept = try utf8.decode(allo, "a\xFFb\x80c", true, &cnt); try std.testing.expectEqual(@as(u32, 2), cnt); try std.testing.expectEqual(@as(usize, 5), kept.len); try std.testing.expectEqual(utf8.FFFD, kept[1]); var cn2: u32 = 0; const drop = try utf8.decode(allo, "a\xFFb\x80c", false, &cn2); try std.testing.expectEqualStrings("abc", try utf8.encode(allo, drop)); try std.testing.expectEqual(@as(u32, 2), cn2); }
test "truncated tail and a surrogate are bad bytes, never a crash" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); var cnt: u32 = 0; const got = try utf8.decode(allo, "ok\xE1\xBA", false, &cnt); try std.testing.expectEqualStrings("ok", try utf8.encode(allo, got)); try std.testing.expect(cnt >= 1); var cn2: u32 = 0; _ = try utf8.decode(allo, "\xED\xA0\x80", true, &cn2); try std.testing.expect(cn2 >= 1); }
test "empty and encode skips invalid code points" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); var cnt: u32 = 0; try std.testing.expectEqual(@as(usize, 0), (try utf8.decode(allo, "", true, &cnt)).len); try std.testing.expectEqualStrings("a", try utf8.encode(allo, &[_]u21{ 'a', 0xD800 })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
