// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-ship-hist: append and read by order
// Flo: memory db > add rows > assert order and counts
// I/O: memory db only (tests) > pass or fail
// ===================================================================
const std = @import("std"); const fixt = @import("te-ship-fixt.zig"); const osto = @import("st-ship-ordr.zig"); const hsto = @import("st-ship-hist.zig");
const allo = std.testing.allocator;
test "history rows come back in order per order, and do not mix between orders" { var dbzz = try fixt.memo(allo); defer dbzz.close(); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); const aa = ar.allocator(); const one = try osto.insert(&dbzz, aa, .{ .refz = "r:1", .plat = "tiktok", .hand = "a", .sku = "s", .rond = "r1" }, fixt.BASE); const two = try osto.insert(&dbzz, aa, .{ .refz = "r:2", .plat = "tiktok", .hand = "b", .sku = "s", .rond = "r1" }, fixt.BASE); try hsto.add(&dbzz, one, "new", "pack", "hand", fixt.BASE + 1); try hsto.add(&dbzz, two, "new", "canc", "hand", fixt.BASE + 2); try hsto.add(&dbzz, one, "pack", "ship", "ghn T1234", fixt.BASE + 3); const lis = try hsto.forOrdr(&dbzz, aa, one); try std.testing.expectEqual(@as(usize, 2), lis.len); try std.testing.expectEqualStrings("pack", lis[0].toz); try std.testing.expectEqualStrings("ship", lis[1].toz); try std.testing.expectEqualStrings("ghn T1234", lis[1].whyz); try std.testing.expectEqual(fixt.BASE + 3, lis[1].timz); try std.testing.expectEqual(@as(usize, 1), (try hsto.forOrdr(&dbzz, aa, two)).len); try std.testing.expectEqual(@as(i64, 3), try hsto.countAll(&dbzz)); try std.testing.expectEqual(@as(usize, 0), (try hsto.forOrdr(&dbzz, aa, 99)).len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
