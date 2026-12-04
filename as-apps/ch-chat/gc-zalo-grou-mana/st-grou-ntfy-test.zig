// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-grou-ntfy: outbox paging by cursor
// Flo: memory db > outbox rows > assert pages in order
// I/O: memory db (tests) > pass or fail
// Run: zig build test -Dfile=st-grou-ntfy-test.zig
// ===================================================================
const std = @import("std"); const ntfy = @import("st-grou-ntfy.zig"); const fixt = @import("te-grou-fixt.zig"); const T = std.testing; const B = fixt.BASE;
test "outbox pages by cursor, in order" { var ar = std.heap.ArenaAllocator.init(T.allocator); defer ar.deinit(); const aa = ar.allocator(); var dbzz = try fixt.memo(aa); defer dbzz.close(); for (0..5) |indx| try ntfy.insert(&dbzz, .{ .kind = "post", .gidz = "g1", .refz = try std.fmt.allocPrint(aa, "p{d}", .{indx}), .stat = "sent", .timz = B }); const one = try ntfy.listAfter(&dbzz, aa, 0, 2); try T.expectEqual(@as(usize, 2), one.len); try T.expectEqualStrings("p0", one[0].refz); const two = try ntfy.listAfter(&dbzz, aa, one[1].seqz, 10); try T.expectEqual(@as(usize, 3), two.len); try T.expectEqualStrings("p4", two[2].refz); try T.expectEqual(@as(i64, 5), try ntfy.countAll(&dbzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
