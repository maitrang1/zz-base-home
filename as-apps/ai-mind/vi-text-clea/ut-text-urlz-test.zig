// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for link spotting: urls, emails, domains yes; prices, versions, plain words no
// Flo: UTF-8 token in > code points > urlLike
// I/O: none (pure)
// Run: zig build test -Dfile=ut-text-urlz-test.zig
// ===================================================================
const std = @import("std"); const urlz = @import("ut-text-urlz.zig"); const utf8 = @import("ec-utf8-code.zig");
fn isUrl(aren: std.mem.Allocator, text: []const u8) !bool { var bad: u32 = 0; return urlz.urlLike(try utf8.decode(aren, text, true, &bad)); }
test "links, emails, domains are url-like" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); for ([_][]const u8{ "https://zzown.com/a", "www.zzown.com", "ko@gmail.com", "zzown.com", "m.facebook.com", "a/b", "facebook.com/groups/1" }) |item| try std.testing.expect(try isUrl(allo, item)); }
test "plain words, prices, versions, sentences glued by a dot are not" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); for ([_][]const u8{ "xe", "350k", "1.5k", "2.0", "v1.2", "ok.", "...", "đẹp,", "Hà.Nội" }) |item| try std.testing.expect(!(try isUrl(allo, item))); }
test "tokOf: the chunk between spaces or newlines around a position" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); var bad: u32 = 0; const src = try utf8.decode(allo, "ab www.x.com\ncd", true, &bad); const tok = urlz.tokOf(src, 5); try std.testing.expectEqualStrings("www.x.com", try utf8.encode(allo, tok)); try std.testing.expectEqualStrings("ab", try utf8.encode(allo, urlz.tokOf(src, 0))); try std.testing.expectEqualStrings("cd", try utf8.encode(allo, urlz.tokOf(src, src.len - 1))); }
test "urlAt agrees with urlLike(tokOf) at every position, memo or not" { var aren = std.heap.ArenaAllocator.init(std.testing.allocator); defer aren.deinit(); const allo = aren.allocator(); var bad: u32 = 0; const src = try utf8.decode(allo, "ko www.x.com đẹp a/b\nxe 350k ko@x.vn ok", true, &bad); var memo: urlz.Memo = .{}; for (0..src.len) |pos| { if (src[pos] == ' ' or src[pos] == '\n') continue; try std.testing.expectEqual(urlz.urlLike(urlz.tokOf(src, pos)), urlz.urlAt(&memo, src, pos)); } var back: urlz.Memo = .{}; var pos: usize = src.len; while (pos > 0) { pos -= 1; if (src[pos] == ' ' or src[pos] == '\n') continue; try std.testing.expectEqual(urlz.urlLike(urlz.tokOf(src, pos)), urlz.urlAt(&back, src, pos)); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
