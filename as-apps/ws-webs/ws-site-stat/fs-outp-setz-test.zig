// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for fs-outp-setz.zig
// Flo: alias every decl of the source > run its tests
// I/O: fs-outp-setz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("fs-outp-setz.zig");
const fa = zsrc.fa;
const Class = zsrc.Class;
const OutFile = zsrc.OutFile;
const OutSet = zsrc.OutSet;
test "two sources for one path are refused with both names" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
var o = OutSet{ .a = ar.allocator() };
try o.add("b/index.html", "x", "posts", .html, "posts/b/index.md");
try o.add("a.css", "y", "assets", .asset, "kit");
try std.testing.expectError(error.OutputClash, o.add("b/index.html", "z", "pages", .html, "pages/b/index.html"));
try std.testing.expect(std.mem.indexOf(u8, o.clash, "posts/b/index.md") != null);
try std.testing.expectError(error.OutputClash, o.add("../x", "z", "pages", .html, "p"));
try std.testing.expectError(error.OutputClash, o.add("B/Index.html", "z", "pages", .html, "p"));
try std.testing.expect(std.mem.indexOf(u8, o.clash, "upper/lower case") != null);    const s = o.sorted();
try std.testing.expectEqualStrings("a.css", s[0].rel);
o.setData("b/index.html", "new");
try std.testing.expectEqualStrings("new", o.get("b/index.html").?.data.?);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
