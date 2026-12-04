// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Render the Markdown tree to HTML like CommonMark
// Flo: md-parse.parse > walk tree > tags + escaped text (code {{ }} made inert) > Out{ html, headings, counts }
// I/O: arena, Markdown text, Opts > Out{ html, headings[], counts }
// ===================================================================
pub const std = @import("std");
pub const nd = @import("pa-mark-node.zig");
pub const mp = @import("pa-mark-pars.zig");
pub const mc = @import("pa-mark-code.zig");
pub const Node = nd.Node;
pub const CF = .{ .max_depth = @as(usize, 256) };
pub const Opts = struct { raw_html: bool = true, tokens: bool = false, ids: bool = false, tables: bool = true, highlight: bool = false };
pub const Heading = struct { level: u8, text: []const u8, id: []const u8 };
pub const Counts = struct { headings: usize = 0, links: usize = 0, images: usize = 0, code_blocks: usize = 0, components: usize = 0, tables: usize = 0 };
pub const Out = struct { html: []const u8, headings: []const Heading, counts: Counts };
pub const W = struct {
a: std.mem.Allocator,
buf: std.ArrayListUnmanaged(u8) = .empty,
opts: Opts,
disable_tags: usize = 0,
heads: std.ArrayListUnmanaged(Heading) = .empty,
ids: std.StringHashMapUnmanaged(usize) = .empty,
counts: Counts = .{},
fn lit(w: *W, s: []const u8) !void {
try w.buf.appendSlice(w.a, s);
}
fn cr(w: *W) !void {
if (w.buf.items.len > 0 and w.buf.items[w.buf.items.len - 1] != '\n') try w.lit("\n");
}
fn tag(w: *W, s: []const u8) !void {
if (w.disable_tags > 0) return;
try w.lit(s);
}
fn esc(w: *W, s: []const u8) !void {
for (s) |c| switch (c) {
'&' => try w.lit("&amp;"),
'<' => try w.lit("&lt;"),
'>' => try w.lit("&gt;"),
'"' => try w.lit("&quot;"),
else => try w.buf.append(w.a, c),
};
}
fn escCode(w: *W, s: []const u8) !void {
if (!w.opts.tokens) return w.esc(s);
for (s) |c| switch (c) {
'{' => try w.lit("&#123;"),
'}' => try w.lit("&#125;"),
else => try w.esc(&.{c}),
};
}
fn escText(w: *W, s: []const u8) !void {
if (!w.opts.tokens or std.mem.indexOf(u8, s, "{{") == null) return w.esc(s);
var i: usize = 0;
while (i < s.len) : (i += 1) {
if (s[i] == '{') try w.lit("&#123;") else try w.esc(s[i .. i + 1]);
}
}
fn url(w: *W, s: []const u8) !void {
if (!w.opts.raw_html and unsafeUrl(s)) return;
try w.esc(s);
}
fn plain(w: *W, n: *Node, out: *std.ArrayListUnmanaged(u8)) !void {
var c = n.first;
while (c) |ch| : (c = ch.next) switch (ch.kind) {
.text, .code => try out.appendSlice(w.a, ch.literal),
.softbreak, .linebreak => try out.append(w.a, ' '),
else => try w.plain(ch, out),
};
}
fn slugOf(w: *W, text: []const u8) ![]const u8 {
const folded = try @import("ec-text-fold.zig").slug(w.a, text);
const base = if (folded.len == 0) "section" else folded;
const gop = try w.ids.getOrPut(w.a, base);
if (!gop.found_existing) {
gop.value_ptr.* = 1;
return base;
}
gop.value_ptr.* += 1;
return std.fmt.allocPrint(w.a, "{s}-{d}", .{ base, gop.value_ptr.* });
}
fn children(w: *W, n: *Node, depth: usize) anyerror!void {
var c = n.first;
while (c) |ch| : (c = ch.next) try w.node(ch, depth + 1);
}
fn node(w: *W, n: *Node, depth: usize) anyerror!void {
if (depth > CF.max_depth) return;
switch (n.kind) {
.document => try w.children(n, depth),
.paragraph => {
const tight = if (n.parent) |p| (if (p.parent) |g| g.kind == .list and g.list.tight else false) else false;
if (tight) return w.children(n, depth);
try w.cr();
try w.tag("<p>");
try w.children(n, depth);
try w.tag("</p>");
try w.cr();
},
.heading => {
w.counts.headings += 1;
var b: [8]u8 = undefined;
try w.cr();
if (w.opts.ids) {
var pt: std.ArrayListUnmanaged(u8) = .empty;
try w.plain(n, &pt);
const id = try w.slugOf(pt.items);
try w.heads.append(w.a, .{ .level = n.level, .text = pt.items, .id = id });
try w.lit(try std.fmt.bufPrint(&b, "<h{d}", .{n.level}));
try w.lit(" id=\"");
try w.esc(id);
try w.lit("\">");
} else try w.lit(try std.fmt.bufPrint(&b, "<h{d}>", .{n.level}));
try w.children(n, depth);
try w.lit(try std.fmt.bufPrint(&b, "</h{d}>", .{n.level}));
try w.cr();
},
.thematic_break => {
try w.cr();
try w.lit("<hr />");
try w.cr();
},
.block_quote => {
try w.cr();
try w.lit("<blockquote>");
try w.cr();
try w.children(n, depth);
try w.cr();
try w.lit("</blockquote>");
try w.cr();
},
.list => {
try w.cr();
if (n.list.ordered) {
if (n.list.start != 1) {
var b: [32]u8 = undefined;
try w.lit(try std.fmt.bufPrint(&b, "<ol start=\"{d}\">", .{n.list.start}));
} else try w.lit("<ol>");
} else try w.lit("<ul>");
try w.cr();
try w.children(n, depth);
try w.cr();
try w.lit(if (n.list.ordered) "</ol>" else "</ul>");
try w.cr();
},
.item => {
try w.lit("<li>");
try w.children(n, depth);
try w.lit("</li>");
try w.cr();
},
.code_block => {
w.counts.code_blocks += 1;
try w.cr();
const word = firstWord(n.info);
try w.lit("<pre><code");
if (word.len > 0) {
try w.lit(" class=\"language-");
try w.esc(word);
try w.lit("\"");
}
try w.lit(">");
const done = w.opts.highlight and word.len > 0 and try mc.highlight(w.a, &w.buf, word, n.literal);
if (!done) try w.escCode(n.literal);
try w.lit("</code></pre>");
try w.cr();
},
.html_block => {
try w.cr();
if (w.opts.raw_html) try w.lit(n.literal) else try w.lit("<!-- raw HTML omitted -->");
try w.cr();
},
.token_block => {
if (std.mem.startsWith(u8, n.literal, "{{c:")) w.counts.components += 1;
try w.cr();
try w.lit(n.literal);
try w.cr();
},
.table => try w.table(n, depth),
.text => try w.escText(n.literal),
.softbreak => try w.lit("\n"),
.linebreak => {
try w.tag("<br />");
try w.cr();
},
.code => {
try w.tag("<code>");
try w.escCode(n.literal);
try w.tag("</code>");
},
.emph => {
try w.tag("<em>");
try w.children(n, depth);
try w.tag("</em>");
},
.strong => {
try w.tag("<strong>");
try w.children(n, depth);
try w.tag("</strong>");
},
.link => {
w.counts.links += 1;
if (w.disable_tags == 0) {
try w.lit("<a href=\"");
try w.url(n.dest);
if (n.title.len > 0) {
try w.lit("\" title=\"");
try w.esc(n.title);
}
try w.lit("\">");
}
try w.children(n, depth);
try w.tag("</a>");
},
.image => {
w.counts.images += 1;
if (w.disable_tags == 0) {
try w.lit("<img src=\"");
try w.url(n.dest);
try w.lit("\" alt=\"");
}
w.disable_tags += 1;
try w.children(n, depth);
w.disable_tags -= 1;
if (w.disable_tags == 0) {
if (n.title.len > 0) {
try w.lit("\" title=\"");
try w.esc(n.title);
}
try w.lit("\" />");
}
},
.html_inline => {
if (w.opts.raw_html or std.mem.startsWith(u8, n.literal, "&#")) try w.lit(n.literal) else try w.lit("<!-- raw HTML omitted -->");
},
.token_inline => {
if (std.mem.startsWith(u8, n.literal, "{{c:")) w.counts.components += 1;
try w.lit(n.literal);
},
}
}
fn table(w: *W, n: *Node, depth: usize) !void {
w.counts.tables += 1;
try w.cr();
try w.lit("<table>\n<thead>\n<tr>\n");
for (n.cell_nodes, 0..) |row, ri| {
if (ri == 1) try w.lit("</tr>\n</thead>\n<tbody>\n<tr>\n") else if (ri > 1) try w.lit("<tr>\n");
const cell_tag = if (ri == 0) "th" else "td";
for (row, 0..) |cell, ci| {
try w.lit("<");
try w.lit(cell_tag);
const al = if (ci < n.aligns.len) n.aligns[ci] else .none;
switch (al) {
.left => try w.lit(" align=\"left\""),
.center => try w.lit(" align=\"center\""),
.right => try w.lit(" align=\"right\""),
.none => {},
}
try w.lit(">");
try w.children(cell, depth);
try w.lit("</");
try w.lit(cell_tag);
try w.lit(">\n");
}
if (ri > 0) try w.lit("</tr>\n");
}
if (n.cell_nodes.len <= 1) try w.lit("</tr>\n</thead>\n") else try w.lit("</tbody>\n");
try w.lit("</table>");
try w.cr();
}
};
pub fn firstWord(info: []const u8) []const u8 {
const t = std.mem.trim(u8, info, " \t");
const e = std.mem.indexOfAny(u8, t, " \t") orelse t.len;
return t[0..e];
}
pub fn unsafeUrl(u: []const u8) bool {
var b: [16]u8 = undefined;
const n = @min(u.len, b.len);
const low = std.ascii.lowerString(&b, u[0..n]);
if (std.mem.startsWith(u8, low, "javascript:") or std.mem.startsWith(u8, low, "vbscript:") or std.mem.startsWith(u8, low, "file:")) return true;
if (std.mem.startsWith(u8, low, "data:")) return !(std.mem.startsWith(u8, low, "data:image/png") or std.mem.startsWith(u8, low, "data:image/gif") or std.mem.startsWith(u8, low, "data:image/jpe") or std.mem.startsWith(u8, low, "data:image/web"));
return false;
}
pub fn render(a: std.mem.Allocator, text: []const u8, opts: Opts) !Out {
const doc = try mp.parse(a, text, .{ .tables = opts.tables, .tokens = opts.tokens });
var w = W{ .a = a, .opts = opts };
try w.node(doc, 0);
return .{ .html = try w.buf.toOwnedSlice(a), .headings = try w.heads.toOwnedSlice(a), .counts = w.counts };
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
