// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-mast-rslt: empty default, counters, score, active code
// Flo: memory db > store calls > assert the result row
// I/O: memory db only
// Run: zig build test -Dfile=st-mast-rslt-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-mast-fixt.zig"); const ksto = @import("st-mast-kocz.zig"); const rsto = @import("st-mast-rslt.zig");
test "no row reads as zeros; counters add; last keeps the newest time; score and code set and clear" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); var dbzz = try fixt.memo(aa); defer dbzz.close(); const keyz = try ksto.insert(&dbzz, .{ .plat = "tiktok", .hand = "ann" }, fixt.BASE); const none = try rsto.get(&dbzz, aa, keyz); try std.testing.expectEqual(@as(i64, -1), none.scor); try std.testing.expectEqual(@as(i64, 0), none.ship);
try rsto.incr(&dbzz, keyz, .ship, 50); try rsto.incr(&dbzz, keyz, .ship, 20); try rsto.incr(&dbzz, keyz, .fail, 30); try rsto.scorSet(&dbzz, keyz, 81, "b1"); try rsto.codzSet(&dbzz, keyz, "KOCANN"); var res = try rsto.get(&dbzz, aa, keyz); try std.testing.expectEqual(@as(i64, 2), res.ship); try std.testing.expectEqual(@as(i64, 1), res.fail); try std.testing.expectEqual(@as(i64, 50), res.last); try std.testing.expectEqual(@as(i64, 81), res.scor); try std.testing.expectEqualStrings("b1", res.brie); try std.testing.expectEqualStrings("KOCANN", res.codz);
try rsto.codzDrop(&dbzz, keyz, "OTHER"); try std.testing.expectEqualStrings("KOCANN", (try rsto.get(&dbzz, aa, keyz)).codz); try rsto.codzDrop(&dbzz, keyz, "KOCANN"); res = try rsto.get(&dbzz, aa, keyz); try std.testing.expectEqualStrings("", res.codz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
