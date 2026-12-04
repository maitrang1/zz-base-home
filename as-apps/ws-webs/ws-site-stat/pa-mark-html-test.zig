// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for pa-mark-html.zig
// Flo: alias every decl of the source > run its tests
// I/O: pa-mark-html.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("pa-mark-html.zig");
const nd = zsrc.nd;
const mp = zsrc.mp;
const mc = zsrc.mc;
const Node = zsrc.Node;
const CF = zsrc.CF;
const Opts = zsrc.Opts;
const Heading = zsrc.Heading;
const Counts = zsrc.Counts;
const Out = zsrc.Out;
const W = zsrc.W;
const firstWord = zsrc.firstWord;
const unsafeUrl = zsrc.unsafeUrl;
const render = zsrc.render;
const Example = struct { markdown: []const u8, html: []const u8, example: u32, start_line: u32 = 0, end_line: u32 = 0, section: []const u8 };
test "basic blocks render like the reference renderer" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const r = try render(a, "# Hi *there*\n\n- a\n- b\n\n> q\n\n```zig\nconst x = 1;\n```\n", .{});
try std.testing.expectEqualStrings("<h1>Hi <em>there</em></h1>\n<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n<blockquote>\n<p>q</p>\n</blockquote>\n<pre><code class=\"language-zig\">const x = 1;\n</code></pre>\n", r.html);
}
test "site mode: ids, toc, tables, components, inert braces in code" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const r = try render(a, "## Intro\n\nHello {{site.brand}}, `{{x}}`\n\n{{c:video src=\"https://youtu.be/x\"}}\n\n| a | b |\n|:--|--:|\n| 1 | 2 |\n\n## Intro\n", .{ .tokens = true, .ids = true });
try std.testing.expectEqualStrings("<h2 id=\"intro\">Intro</h2>\n<p>Hello {{site.brand}}, <code>&#123;&#123;x&#125;&#125;</code></p>\n{{c:video src=\"https://youtu.be/x\"}}\n<table>\n<thead>\n<tr>\n<th align=\"left\">a</th>\n<th align=\"right\">b</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n<td align=\"left\">1</td>\n<td align=\"right\">2</td>\n</tr>\n</tbody>\n</table>\n<h2 id=\"intro-2\">Intro</h2>\n", r.html);
try std.testing.expectEqual(@as(usize, 2), r.headings.len);
try std.testing.expectEqual(@as(usize, 1), r.counts.components);
try std.testing.expectEqual(@as(usize, 1), r.counts.tables);
}
test "raw HTML off: tags omitted, javascript links dropped" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const r = try render(a, "<script>x</script>\n\n[a](javascript:alert(1)) <b>x</b>\n", .{ .raw_html = false });
try std.testing.expectEqualStrings("<!-- raw HTML omitted -->\n<p><a href=\"\">a</a> <!-- raw HTML omitted -->x<!-- raw HTML omitted --></p>\n", r.html);
}
test "CommonMark 0.31.2 spec examples: all 652 pass" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const spec = @embedFile("tests/fixtures/commonmark-0.31.2.json");
const ex = try std.json.parseFromSliceLeaky([]Example, a, spec, .{ .ignore_unknown_fields = true, .allocate = .alloc_always });
var failed: usize = 0;
var first: u32 = 0;
for (ex) |e| {
const r = render(a, e.markdown, .{ .tables = false }) catch {
failed += 1;
continue;
};
if (!std.mem.eql(u8, r.html, e.html)) {
if (first == 0) first = e.example;
failed += 1;
}
}
try std.testing.expectEqual(@as(u32, 0), first);
try std.testing.expectEqual(@as(usize, 0), failed);
try std.testing.expectEqual(@as(usize, 652), ex.len);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
