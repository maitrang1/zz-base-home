// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-find-brie: versions, same body, sorted list
// Flo: memory db > put and read briefs > assert
// I/O: memory db only (tests) > pass or fail
// Run: zig build test -Dfile=st-find-brie-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-find-fixt.zig"); const brie = @import("st-find-brie.zig");
const allo = std.testing.allocator;
test "brief: created v1, same body is same, new body bumps the version" { var dbzz = try fixt.memo(allo); defer dbzz.close(); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); const aa = ar.allocator(); const one = try brie.put(&dbzz, aa, "shop", "{\"a\":1}", fixt.BASE); try std.testing.expectEqual(brie.Kind.created, one.kind); try std.testing.expectEqual(@as(i64, 1), one.verz); const two = try brie.put(&dbzz, aa, "shop", "{\"a\":1}", fixt.BASE + 1); try std.testing.expectEqual(brie.Kind.same, two.kind); try std.testing.expectEqual(@as(i64, 1), two.verz); const tre = try brie.put(&dbzz, aa, "shop", "{\"a\":2}", fixt.BASE + 2); try std.testing.expectEqual(brie.Kind.updated, tre.kind); try std.testing.expectEqual(@as(i64, 2), tre.verz); const got = (try brie.get(&dbzz, aa, "shop")).?; try std.testing.expectEqualStrings("{\"a\":2}", got.body); try std.testing.expectEqual(@as(i64, 2), got.verz); try std.testing.expect((try brie.get(&dbzz, aa, "none")) == null); }
test "brief list is sorted by name and counted" { var dbzz = try fixt.memo(allo); defer dbzz.close(); var ar = std.heap.ArenaAllocator.init(allo); defer ar.deinit(); const aa = ar.allocator(); _ = try brie.put(&dbzz, aa, "zeta", "{}", fixt.BASE); _ = try brie.put(&dbzz, aa, "alfa", "{}", fixt.BASE); const lis = try brie.all(&dbzz, aa); try std.testing.expectEqual(@as(usize, 2), lis.len); try std.testing.expectEqualStrings("alfa", lis[0].name); try std.testing.expectEqual(@as(i64, 2), try brie.countAll(&dbzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
