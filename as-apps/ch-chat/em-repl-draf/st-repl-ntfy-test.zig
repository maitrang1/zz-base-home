// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-repl-ntfy: insert, cursor pages in order, count, no text column
// Flo: memory db > insert rows > page after cursors > assert
// I/O: memory db (tests) > pass or fail
// Run: zig build test -Dfile=st-repl-ntfy-test.zig
// ===================================================================
const std = @import("std"); const ntfy = @import("st-repl-ntfy.zig"); const fixt = @import("te-repl-fixt.zig"); const T = std.testing;
test "rows page by cursor in order with every field" { var ar = std.heap.ArenaAllocator.init(T.allocator); defer ar.deinit(); const aa = ar.allocator(); var dbzz = try fixt.memo(aa); defer dbzz.close(); try ntfy.insert(&dbzz, .{ .evid = "e1", .kind = "chat", .chan = "msgr", .cidz = "c1", .stat = "draf", .srcz = "clau", .aigz = 1, .timz = 10, .runz = "r" }); try ntfy.insert(&dbzz, .{ .evid = "e1", .kind = "chat", .chan = "msgr", .cidz = "c1", .stat = "sent", .srcz = "clau", .aigz = 1, .ownr = "ana", .timz = 20 }); try ntfy.insert(&dbzz, .{ .evid = "e2", .kind = "revi", .chan = "gbiz", .cidz = "r1", .stat = "drop", .ownr = "bob", .timz = 30 });
const all = try ntfy.listAfter(&dbzz, aa, 0, 10); try T.expectEqual(@as(usize, 3), all.len); try T.expectEqualStrings("draf", all[0].stat); try T.expectEqualStrings("clau", all[0].srcz); try T.expectEqual(@as(i64, 1), all[0].aigz); try T.expectEqualStrings("ana", all[1].ownr); try T.expectEqual(@as(i64, 30), all[2].timz); const page = try ntfy.listAfter(&dbzz, aa, all[0].seqz, 1); try T.expectEqual(@as(usize, 1), page.len); try T.expectEqualStrings("sent", page[0].stat); try T.expectEqual(@as(usize, 0), (try ntfy.listAfter(&dbzz, aa, all[2].seqz, 10)).len); try T.expectEqual(@as(i64, 3), try ntfy.countAll(&dbzz)); try T.expectEqual(@as(i64, 0), try dbzz.pragGet("SELECT count(*) FROM pragma_table_info('ntfy') WHERE name IN ('text','draf','ctxz');")); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
