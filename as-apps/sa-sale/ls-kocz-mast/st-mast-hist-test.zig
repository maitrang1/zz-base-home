// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-mast-hist: add, newest first, limit
// Flo: memory db > add rows > assert order
// I/O: memory db only
// Run: zig build test -Dfile=st-mast-hist-test.zig
// ===================================================================
const std = @import("std"); const fixt = @import("te-mast-fixt.zig"); const ksto = @import("st-mast-kocz.zig"); const hsto = @import("st-mast-hist.zig");
test "rows come back newest first, limited, per creator" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const aa = ar.allocator(); var dbzz = try fixt.memo(aa); defer dbzz.close(); const one = try ksto.insert(&dbzz, .{ .plat = "tiktok", .hand = "a" }, 1); const two = try ksto.insert(&dbzz, .{ .plat = "tiktok", .hand = "b" }, 1); const sq1 = try hsto.add(&dbzz, .{ .kocz = one, .frmz = "", .toz = "pros", .whyz = "new", .timz = 1 }); const sq2 = try hsto.add(&dbzz, .{ .kocz = one, .frmz = "pros", .toz = "shor", .whyz = "kocz.shor", .note = "n", .timz = 2 }); _ = try hsto.add(&dbzz, .{ .kocz = two, .frmz = "", .toz = "pros", .whyz = "new", .timz = 3 }); try std.testing.expect(sq2 > sq1);
const rows = try hsto.last(&dbzz, aa, one, 10); try std.testing.expectEqual(@as(usize, 2), rows.len); try std.testing.expectEqualStrings("shor", rows[0].toz); try std.testing.expectEqualStrings("n", rows[0].note); try std.testing.expectEqual(@as(usize, 1), (try hsto.last(&dbzz, aa, one, 1)).len); try std.testing.expectEqual(@as(i64, 3), try hsto.countAll(&dbzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
