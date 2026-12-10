// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-site-chek.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-site-chek.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-site-chek.zig");
const os = zsrc.os;
const ha = zsrc.ha;
const Finding = zsrc.Finding;
const Ctx = zsrc.Ctx;
const targetOk = zsrc.targetOk;
const seeUrl = zsrc.seeUrl;
const links = zsrc.links;
test "a link to a missing page is a finding; dir links and files are fine" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const files = [_]os.OutFile{
.{ .rel = "index.html", .data = "<a href=\"/blogs/x/\">x</a><a href=\"/nope/\">n</a><img src=\"/m/a.png\"><a href=\"https://x.test/\">e</a><a href=\"/blogs/x/#top\">t</a>", .size = 1, .step = "lists", .class = .html },
.{ .rel = "blogs/x/index.html", .data = "<a href=\"/\">home</a>", .size = 1, .step = "posts", .class = .html },
.{ .rel = "m/a.png", .src = "x", .size = 1, .step = "files", .class = .media },
};
const f = try links(a, &files, "");
try std.testing.expectEqual(@as(usize, 1), f.len);
try std.testing.expectEqualStrings("/nope/", f[0].link);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
