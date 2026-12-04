// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the fresh check
// Flo: no photos = stale > newest day wins > the limit edge > cover seen > Google dates read > a future date counts as today
// I/O: ru-fres-chek.zig + ut-date-calc.zig
// Run: zig build test -Dfile=ru-fres-chek-test.zig
// ===================================================================
const std = @import("std"); const fres = @import("ru-fres-chek.zig"); const datz = @import("ut-date-calc.zig");
fn dn(text: []const u8) i64 { return datz.dayNum(datz.parse(text) catch unreachable); }
test "no photo at all is stale with no age" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const row = try fres.judge(ar.allocator(), .{}, "main", "ledger", &.{}, dn("2027-01-31"), 4); try std.testing.expect(row.stale); try std.testing.expect(row.age_days == null); try std.testing.expectEqualStrings("", row.newest); try std.testing.expectEqual(@as(usize, 4), row.queue); }
test "the newest photo decides; 30 days is fresh, 31 is stale; cover is seen" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); const seen = [_]fres.Seen{ .{ .dayn = dn("2026-11-01"), .cate = "COVER" }, .{ .dayn = dn("2027-01-01"), .cate = "INTERIOR" }, .{ .dayn = dn("2026-12-15"), .cate = "" } }; const one = try fres.judge(ar.allocator(), .{}, "main", "google", &seen, dn("2027-01-31"), 0); try std.testing.expect(!one.stale); try std.testing.expectEqual(@as(?i64, 30), one.age_days); try std.testing.expectEqualStrings("2027-01-01", one.newest); try std.testing.expect(one.cover); try std.testing.expectEqual(@as(usize, 3), one.photos); const two = try fres.judge(ar.allocator(), .{}, "main", "google", &seen, dn("2027-02-01"), 0); try std.testing.expect(two.stale); const tre = try fres.judge(ar.allocator(), .{}, "main", "google", seen[1..], dn("2027-01-02"), 0); try std.testing.expect(!tre.cover); const fut = try fres.judge(ar.allocator(), .{}, "main", "google", &seen, dn("2026-12-31"), 0); try std.testing.expectEqual(@as(?i64, 0), fut.age_days); }
test "Google create times turn into days; junk does not" { try std.testing.expectEqual(dn("2001-09-05"), fres.rfcDay("2001-09-05T03:00:00.123Z").?); try std.testing.expectEqual(dn("2027-02-28"), fres.rfcDay("2027-02-28").?); try std.testing.expect(fres.rfcDay("") == null); try std.testing.expect(fres.rfcDay("2027-13-01T00:00:00Z") == null); try std.testing.expect(fres.rfcDay("yesterday") == null); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
