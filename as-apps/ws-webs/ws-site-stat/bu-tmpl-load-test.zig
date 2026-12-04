// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-tmpl-load.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-tmpl-load.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-tmpl-load.zig");
const fa = zsrc.fa;
const kd = zsrc.kd;
const sc = zsrc.sc;
const ti = zsrc.ti;
const CF = zsrc.CF;
const Tpl = zsrc.Tpl;
test "site copy wins over the kit; unknown and unsafe names are null" {
var tmp = std.testing.tmpDir(.{});
defer tmp.cleanup();
const io = std.testing.io;
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var rb: [1024]u8 = undefined;
const root = try a.dupe(u8, rb[0..try tmp.dir.realPath(io, &rb)]);
try fa.writeAtomic(io, a, try fa.under(a, root, "partials/footer.html"), "mine");
var t = Tpl{ .io = io, .a = a, .src_dir = root, .kit_dir = "" };
const own = (try t.get("partials", "footer")).?;
try std.testing.expectEqualStrings("mine", own.text);
try std.testing.expectEqualStrings("source/partials/footer.html", own.file);
try std.testing.expect((try t.get("partials", "head")) != null);
try std.testing.expect((try t.get("partials", "nope")) == null);
try std.testing.expect((try t.get("partials", "../x")) == null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
