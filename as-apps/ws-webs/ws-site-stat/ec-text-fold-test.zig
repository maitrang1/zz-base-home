// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ec-text-fold.zig
// Flo: alias every decl of the source > run its tests
// I/O: ec-text-fold.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ec-text-fold.zig");
const LATIN1 = zsrc.LATIN1;
const EXT_A = zsrc.EXT_A;
const foldCp = zsrc.foldCp;
const slug = zsrc.slug;
test "Vietnamese and Latin accents fold to plain slugs" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("xe-dien-2026", try slug(a, "Xe Điện  2026!"));
try std.testing.expectEqualStrings("tieng-viet-co-dau", try slug(a, "Tiếng Việt có dấu"));
try std.testing.expectEqualStrings("uu-dai-thang-muoi", try slug(a, "Ưu đãi tháng mười"));
try std.testing.expectEqualStrings("cafe-creme", try slug(a, "Café Crème"));
try std.testing.expectEqualStrings("日本", try slug(a, "日本"));
try std.testing.expectEqualStrings("", try slug(a, "!!"));
try std.testing.expectEqualStrings("2-3", try slug(a, "2×3"));
try std.testing.expectEqual(@as(usize, 64), LATIN1.len);
try std.testing.expectEqual(@as(usize, 128), EXT_A.len);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
