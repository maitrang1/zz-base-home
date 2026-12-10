// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for fs-tras-move.zig
// Flo: alias every decl of the source > run its tests
// I/O: fs-tras-move.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("fs-tras-move.zig");
const cl = zsrc.cl;
const fa = zsrc.fa;
const er = zsrc.er;
const clk = zsrc.clk;
const CF = zsrc.CF;
const Moved = zsrc.Moved;
const trashRoot = zsrc.trashRoot;
const moveOne = zsrc.moveOne;
const batch = zsrc.batch;
test "files move into the trash folder with their path; nothing is deleted" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
const base = try fa.under(a, root, "deploy");
try fa.writeAtomic(io, a, try fa.under(a, base, "old/a.html"), "a");
try fa.writeAtomic(io, a, try fa.under(a, base, "b.css"), "b");
const m = batch(io, a, .{}, root, "a.com", base, &.{ "old/a.html", "b.css", "gone.txt" }, 1793007000);
try std.testing.expectEqual(@as(usize, 2), m.moved);
try std.testing.expectEqual(@as(usize, 0), m.failed);
try std.testing.expect(!fa.exists(io, try fa.under(a, base, "b.css")));
try std.testing.expectEqualStrings("a", try fa.read(io, a, try fa.under(a, m.where, "old/a.html"), 10));
try std.testing.expect(std.mem.endsWith(u8, m.where, "261026_093000"));
try fa.writeAtomic(io, a, try fa.under(a, base, "b.css"), "b2");
const m2 = batch(io, a, .{}, root, "a.com", base, &.{"b.css"}, 1793007000);
try std.testing.expectEqual(@as(usize, 1), m2.moved);
try std.testing.expectEqualStrings("b2", try fa.read(io, a, try fa.under(a, m.where, "b_2.css"), 10));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
