// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for st-hand-ntfy: insert, cursor pages, counts
// Flo: memory db > insert notify rows > assert page order + cursor, fields kept
// I/O: memory db only
// Run: zig build test -Dfile=st-hand-ntfy-test.zig
// ===================================================================
const std = @import("std"); const ntfy = @import("st-hand-ntfy.zig"); const fixt = @import("te-hand-fixt.zig");
const B = fixt.BASE; const eq = std.testing.expectEqual;
fn one(chan: []const u8, cidz: []const u8, stat: []const u8, ownr: []const u8, rsnz: []const u8) ntfy.Ntfy { return .{ .seqz = 0, .chan = chan, .cidz = cidz, .stat = stat, .ownr = ownr, .rsnz = rsnz, .timz = B, .runz = "t" }; }
test "pages follow the cursor in order and keep every field" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); var dbzz = try fixt.memo(std.testing.allocator); defer dbzz.close(); try ntfy.insert(&dbzz, one("msgr", "a", "open", "", "angry")); try ntfy.insert(&dbzz, one("zalo", "b", "take", "ana", "")); try ntfy.insert(&dbzz, one("site", "c", "done", "ana", "")); const pag1 = try ntfy.listAfter(&dbzz, ar.allocator(), 0, 2); try eq(@as(usize, 2), pag1.len); try std.testing.expectEqualStrings("a", pag1[0].cidz); try std.testing.expectEqualStrings("angry", pag1[0].rsnz); try std.testing.expectEqualStrings("ana", pag1[1].ownr); const pag2 = try ntfy.listAfter(&dbzz, ar.allocator(), pag1[1].seqz, 2); try eq(@as(usize, 1), pag2.len); try std.testing.expectEqualStrings("site", pag2[0].chan); try eq(@as(usize, 0), (try ntfy.listAfter(&dbzz, ar.allocator(), pag2[0].seqz, 2)).len); try eq(@as(i64, 3), try ntfy.countAll(&dbzz)); }
test "no rows yet gives an empty page, not an error" { var ar = std.heap.ArenaAllocator.init(std.testing.allocator); defer ar.deinit(); var dbzz = try fixt.memo(std.testing.allocator); defer dbzz.close(); try eq(@as(usize, 0), (try ntfy.listAfter(&dbzz, ar.allocator(), 0, 10)).len); try eq(@as(i64, 0), try ntfy.countAll(&dbzz)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
