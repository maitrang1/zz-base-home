// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ru-andr-tree.zig
// Flo: build inputs > call > assert
// I/O: fixed inputs (tests) > pass or fail
// Run: zig build test -Dfile=ru-andr-tree-test.zig
// ===================================================================
const std = @import("std"); const T = std.testing; const tree = @import("ru-andr-tree.zig");
test "nodes get decoded labels and centres; empty boxes are dropped" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const alo = aren.allocator();
const nodes = try tree.parse(alo, "<hierarchy><node text=\"a &amp; b&#10;c\" resource-id=\"p:id/go\" content-desc=\"Đăng\" bounds=\"[10,20][30,60]\"><node text=\"x\" bounds=\"[0,0][0,0]\" /></node></hierarchy>"); try T.expectEqual(@as(usize, 1), nodes.len); try T.expectEqualStrings("a & b\nc", nodes[0].text); try T.expect(nodes[0].x == 20 and nodes[0].y == 40); try T.expect(tree.isHit(nodes[0], "Đăng") and tree.isHit(nodes[0], "id:go") and tree.isHit(nodes[0], "~& b") and !tree.isHit(nodes[0], "Đăn")); }
test "the first wanted word that hits wins" { var aren = std.heap.ArenaAllocator.init(T.allocator); defer aren.deinit(); const nodes = [_]tree.Node{ .{ .text = "Tiếp", .x = 1 }, .{ .text = "Xong", .x = 2 }, .{ .text = "Xong", .x = 2 } }; const got = try tree.hits(aren.allocator(), &nodes, &.{ "Xong", "Tiếp" }); try T.expectEqual(@as(usize, 1), got.len); try T.expectEqual(@as(u32, 2), got[0].x); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
