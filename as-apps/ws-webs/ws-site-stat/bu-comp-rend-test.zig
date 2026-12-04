// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-comp-rend.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-comp-rend.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-comp-rend.zig");
const ti = zsrc.ti;
const tl = zsrc.tl;
const he = zsrc.he;
const fa = zsrc.fa;
const mc = zsrc.mc;
const CF = zsrc.CF;
const Comp = zsrc.Comp;
const BODY = zsrc.BODY;
const KNOWN = zsrc.KNOWN;
const hasBody = zsrc.hasBody;
const arg = zsrc.arg;
const bad = zsrc.bad;
const embedOf = zsrc.embedOf;
const caption = zsrc.caption;
const noPartial = zsrc.noPartial;
const noString = zsrc.noString;
const noComp = zsrc.noComp;
const fill = zsrc.fill;
const csvTable = zsrc.csvTable;
const postFile = zsrc.postFile;
const render = zsrc.render;
test "embed URLs, CSV tables, components through templates" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("https://www.youtube-nocookie.com/embed/abc_D-1", (try embedOf(a, "https://youtu.be/abc_D-1?t=3")).?);
try std.testing.expectEqualStrings("https://player.vimeo.com/video/42", (try embedOf(a, "https://vimeo.com/42")).?);
try std.testing.expect((try embedOf(a, "/media/clip.mp4")) == null);
try std.testing.expectEqualStrings("<table class=\"c-table\">\n<thead>\n<tr><th>a</th><th>b,c</th></tr>\n</thead>\n<tbody>\n<tr><td>1</td><td>say &quot;hi&quot;</td></tr>\n</tbody>\n</table>", try csvTable(a, "a,\"b,c\"\n1,\"say \"\"hi\"\"\"\n"));
var tpl = tl.Tpl{ .io = std.testing.io, .a = a, .src_dir = "/nonexistent-website-test", .kit_dir = "" };
var comp = Comp{ .io = std.testing.io, .a = a, .tpl = &tpl };
var err = ti.Err{};
const v = try render(&comp, "video", &.{.{ .k = "src", .v = "https://youtu.be/xyz" }}, null, &err);
try std.testing.expect(std.mem.indexOf(u8, v, "youtube-nocookie.com/embed/xyz") != null);
const f = try render(&comp, "video", &.{.{ .k = "src", .v = "/m/a.mp4" }}, null, &err);
try std.testing.expect(std.mem.indexOf(u8, f, "<video src=\"/m/a.mp4\"") != null);
const co = try render(&comp, "callout", &.{.{ .k = "type", .v = "warn" }}, "<p>x</p>", &err);
try std.testing.expect(std.mem.indexOf(u8, co, "c-warn") != null and std.mem.indexOf(u8, co, "<p>x</p>") != null);
try std.testing.expectError(ti.TokErro.Token, render(&comp, "callout", &.{.{ .k = "type", .v = "red" }}, "", &err));
try std.testing.expectError(ti.TokErro.Token, render(&comp, "nope", &.{}, null, &err));
try std.testing.expectError(ti.TokErro.Token, render(&comp, "table", &.{.{ .k = "src", .v = "../x.csv" }}, null, &err));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
