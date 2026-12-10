// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-plan-pin.zig
// Flo: put, replace, list in order, counts
// I/O: none
// Run: zig build test -Dfile=st-plan-pin-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-plan-fixt.zig"); const dsto = @import("st-plan-sess.zig"); const psto = @import("st-plan-pin.zig");
const allo = std.testing.allocator;
test "put adds a pin; the same order replaces it; list is ordered; counts agree" { var dbzz = try fixt.memo(allo); defer dbzz.close(); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); const aa = ar.allocator(); const k1 = try dsto.insert(&dbzz, aa, .{ .host = "a", .chan = "tkvn", .titl = "t", .star = fixt.BASE + 10, .endz = fixt.BASE + 20 }, fixt.BASE); const k2 = try dsto.insert(&dbzz, aa, .{ .host = "b", .chan = "tkvn", .titl = "t", .star = fixt.BASE + 10, .endz = fixt.BASE + 20 }, fixt.BASE); try psto.put(&dbzz, .{ .sess = k1, .ordz = 2, .skuz = "p2", .offs = 10, .scrp = "two" }); try psto.put(&dbzz, .{ .sess = k1, .ordz = 1, .skuz = "p1", .offs = 0 }); try psto.put(&dbzz, .{ .sess = k2, .ordz = 1, .skuz = "p9", .offs = 1 }); const lst = try psto.list(&dbzz, aa, k1); try std.testing.expectEqual(@as(usize, 2), lst.len); try std.testing.expectEqualStrings("p1", lst[0].skuz); try std.testing.expectEqualStrings("two", lst[1].scrp); try psto.put(&dbzz, .{ .sess = k1, .ordz = 2, .skuz = "p3", .offs = 11, .scrp = "new" }); const got = (try psto.get(&dbzz, aa, k1, 2)).?; try std.testing.expectEqualStrings("p3", got.skuz); try std.testing.expectEqual(@as(i64, 11), got.offs); try std.testing.expectEqual(@as(i64, 2), try psto.countOf(&dbzz, k1)); try std.testing.expectEqual(@as(i64, 3), try psto.countAll(&dbzz)); try std.testing.expect((try psto.get(&dbzz, aa, k1, 9)) == null); try std.testing.expectEqual(@as(usize, 0), (try psto.list(&dbzz, aa, 99)).len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
