// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the event table
// ===================================================================
const std = @import("std"); const sche = @import("st-trac-sche.zig"); const esto = @import("st-trac-evnt.zig");
test "add once per id, repeat is ignored" { var dbzz = try sche.memoOpen(std.testing.allocator, .{}); defer dbzz.close(); try std.testing.expect(try esto.add(&dbzz, "k1", "kind", "{}", 1)); try std.testing.expect(!try esto.add(&dbzz, "k1", "kind", "{}", 2)); const cnt = try esto.counts(&dbzz); try std.testing.expectEqual(@as(i64, 1), cnt.pend); }
test "pending in sequence order, capped" { var dbzz = try sche.memoOpen(std.testing.allocator, .{}); defer dbzz.close(); _ = try esto.add(&dbzz, "a", "k", "1", 1); _ = try esto.add(&dbzz, "b", "k", "2", 2); _ = try esto.add(&dbzz, "c", "k", "3", 3); const rows = try esto.pending(&dbzz, std.testing.allocator, 2); try std.testing.expectEqual(@as(usize, 2), rows.len); try std.testing.expectEqualStrings("a", rows[0].idkz); try std.testing.expectEqualStrings("b", rows[1].idkz); }
test "markSent marks up to a sequence, counts move" { var dbzz = try sche.memoOpen(std.testing.allocator, .{}); defer dbzz.close(); _ = try esto.add(&dbzz, "a", "k", "1", 1); _ = try esto.add(&dbzz, "b", "k", "2", 2); const changed = try esto.markSent(&dbzz, 1); try std.testing.expectEqual(@as(i64, 1), changed); const cnt = try esto.counts(&dbzz); try std.testing.expectEqual(@as(i64, 1), cnt.pend); try std.testing.expectEqual(@as(i64, 1), cnt.sent); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
