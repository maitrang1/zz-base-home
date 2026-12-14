// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the sent log
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=st-post-sent-test.zig
// ===================================================================
const std = @import("std"); const sent = @import("st-post-sent.zig"); const T = std.testing;
test "done respects the floor; skip rows do not count as sends" { var store = try sent.Sent.open(T.allocator, ":memory:", 100); defer store.close(); try store.add("p1", "A", "text", "sent", 1000); try store.add("p1", "A", "f:1", "sent", 1100); try store.add("p2", "B", "text", "skip", 1200); try T.expect(try store.done("p1", "A", "text", 0)); try T.expect(!try store.done("p1", "A", "text", 1000)); try T.expect(!try store.done("p1", "B", "text", 0)); try T.expect(try store.done("p2", "B", "text", 0)); try T.expectEqual(@as(i64, 1100), try store.last("A")); try T.expectEqual(@as(i64, 0), try store.last("B")); try T.expectEqual(@as(u32, 1), try store.grouDay("A", 0)); try T.expectEqual(@as(u32, 1), try store.partDay(0)); try T.expectEqual(@as(u32, 0), try store.partDay(2000)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
