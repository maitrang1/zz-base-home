// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for grouping + pric_lowe: chains join, group id = earliest, lowest valid price wins, typo prices skipped, ties to the earliest, sold groups and singles have no winner
// Flo: Membs + Edges > clusMake > Grup per listing
// I/O: in-memory only
// Run: zig build test -Dfile=ru-clus-make-test.zig
// ===================================================================
const std = @import("std"); const cm = @import("ru-clus-make.zig");
const tt = std.testing; const eqs = tt.expectEqualStrings;
test "a-b, b-c chain = one group named by its earliest listing; the lowest price wins; d stays alone without a winner" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const membs = [_]cm.Memb{ .{ .iden = "c", .frst = 30, .pric = 500 }, .{ .iden = "a", .frst = 10, .pric = 520 }, .{ .iden = "b", .frst = 20, .pric = 480 }, .{ .iden = "d", .frst = 5, .pric = 100 } };
const grps = try cm.clusMake(aa, &membs, &.{ .{ .one = 1, .two = 2 }, .{ .one = 2, .two = 0 } }, 3); for (grps[0..3]) |one| { try eqs("a", one.clus); try tt.expectEqual(@as(u32, 3), one.size); } try tt.expect(grps[2].lowe and !grps[0].lowe and !grps[1].lowe); try eqs("d", grps[3].clus); try tt.expectEqual(@as(u32, 1), grps[3].size); try tt.expect(!grps[3].lowe); }
test "typo price (over 3x off the median) and no price never win; a tie goes to the earliest" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const membs = [_]cm.Memb{ .{ .iden = "a", .frst = 10, .pric = 550 }, .{ .iden = "b", .frst = 20, .pric = 55 }, .{ .iden = "c", .frst = 30, .pric = 0 }, .{ .iden = "d", .frst = 5, .pric = 550 }, .{ .iden = "e", .frst = 1, .pric = 560 } };
const grps = try cm.clusMake(aa, &membs, &.{ .{ .one = 0, .two = 1 }, .{ .one = 1, .two = 2 }, .{ .one = 2, .two = 3 }, .{ .one = 3, .two = 4 } }, 3); try tt.expect(grps[1].typo and !grps[1].lowe); try tt.expect(!grps[2].lowe and !grps[2].typo); try tt.expect(grps[3].lowe and !grps[0].lowe); try eqs("e", grps[0].clus); }
test "a group with a sold listing is sold and has no winner; no edges = all single" { var ar = std.heap.ArenaAllocator.init(tt.allocator); defer ar.deinit(); const aa = ar.allocator(); const membs = [_]cm.Memb{ .{ .iden = "a", .frst = 1, .pric = 500, .sold = true }, .{ .iden = "b", .frst = 2, .pric = 400 } }; var grps = try cm.clusMake(aa, &membs, &.{.{ .one = 0, .two = 1 }}, 3); try tt.expect(grps[0].sold and grps[1].sold and !grps[0].lowe and !grps[1].lowe);
grps = try cm.clusMake(aa, &membs, &.{}, 3); try tt.expect(!grps[1].sold and grps[0].sold and !grps[1].lowe); try eqs("b", grps[1].clus); try tt.expect(cm.typoIs(10, 100, 3) and cm.typoIs(400, 100, 3) and !cm.typoIs(300, 100, 3) and !cm.typoIs(0, 100, 3)); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
