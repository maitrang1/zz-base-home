// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pa-mark-node.zig
// Flo: alias every decl of the source > run its tests
// I/O: pa-mark-node.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pa-mark-node.zig");
const Kind = zsrc.Kind;
const ListData = zsrc.ListData;
const Align = zsrc.Align;
const Node = zsrc.Node;
test "append, insertAfter, unlink keep links consistent" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const doc = try Node.new(a, .document);
const x = try Node.new(a, .paragraph);
const y = try Node.new(a, .paragraph);
const z = try Node.new(a, .paragraph);
doc.appendChild(x);
doc.appendChild(z);
x.insertAfter(y);
try std.testing.expectEqual(y, x.next.?);
try std.testing.expectEqual(z, doc.last.?);
y.unlink();
try std.testing.expectEqual(z, x.next.?);
z.unlink();
try std.testing.expectEqual(x, doc.last.?);
x.unlink();
try std.testing.expectEqual(@as(?*Node, null), doc.first);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
