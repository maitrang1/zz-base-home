// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Render post pages: TOC, share, crumbs, fill
// Flo: load: folders > header + Markdown (tokens checked by line) > drafts skipped > order ; media: copy own files ; render: content tokens > relative links fixed > images > layout "post" > output + URL row
// I/O: Bld, Media (images) > Post list (for lists, feeds, search, sitemap), outputs under <posts_path>/ and <lang>/<posts_path>/
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const mh = @import("pa-mark-html.zig");
pub const ti = @import("bu-toke-inje.zig");
pub const pr = @import("bu-page-rend.zig");
pub const ha = @import("pa-html-attr.zig");
pub const ip = @import("bu-imag-proc.zig");
pub const he = @import("ec-html-esca.zig");
pub const si = @import("bu-seoz-inje.zig");
pub const sm = @import("bu-shar-menu.zig");
pub const lj = @import("bu-ldjs-genz.zig");
const zhome = @import("bu-post-buil.zig");
const CF = zhome.CF;
const Post = zhome.Post;
const rfc = zhome.rfc;
const dayText = zhome.dayText;
const setText = zhome.setText;
const ofLang = zhome.ofLang;
const LinkCtx = zhome.LinkCtx;
const fixLink = zhome.fixLink;
const coverUrl = zhome.coverUrl;
pub fn tocHtml(b: *bc.Bld, p: Post) ![]const u8 {
return tocOf(b, p.lang, p.md.headings);
}
pub fn tocOf(b: *bc.Bld, lang: []const u8, heads: []const mh.Heading) ![]const u8 {
const a = b.a;
var n: usize = 0;
for (heads) |h| {
if (h.level == 2 or h.level == 3) n += 1;
}
if (n < CF.toc_min) return "";
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.appendSlice(a, "<nav class=\"toc\" aria-label=\"toc\"><p>");
try he.put(a, &out, b.i18n.get(lang, "toc.title") orelse "Contents");
try out.appendSlice(a, "</p><ol>");
for (heads) |h| {
if (h.level != 2 and h.level != 3) continue;
try out.print(a, "<li class=\"toc-{d}\"><a href=\"#", .{h.level});
try he.put(a, &out, h.id);
try out.appendSlice(a, "\">");
try he.put(a, &out, h.text);
try out.appendSlice(a, "</a></li>");
}
try out.appendSlice(a, "</ol></nav>");
return out.toOwnedSlice(a);
}
pub fn enc(a: std.mem.Allocator, s: []const u8) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
for (s) |c| {
if (std.ascii.isAlphanumeric(c) or c == '-' or c == '_' or c == '.' or c == '~') try out.append(a, c) else try out.print(a, "%{X:0>2}", .{c});
}
return out.toOwnedSlice(a);
}
pub fn shareHtml(b: *bc.Bld, p: Post, url: []const u8) ![]const u8 {
const a = b.a;
const ct = b.site.contact;
const l = p.lang;
return sm.row(a, ct.social, ct.email, .{ .google = ct.review_url, .facebook = ct.reviews.facebook, .trustpilot = ct.reviews.trustpilot, .yelp = ct.reviews.yelp }, try enc(a, url), try enc(a, p.front.title), .{
.review = b.i18n.get(l, "footer.review") orelse "Review",
.follow = b.i18n.get(l, "share.follow") orelse "Follow",
.share = b.i18n.get(l, "post.share") orelse "Share",
.email = b.i18n.get(l, "contact.email") orelse "Email",
.copied = b.i18n.get(l, "share.copied") orelse "Link copied",
.more = b.i18n.get(l, "share.more") orelse "More...",
.less = b.i18n.get(l, "share.less") orelse "Less",
});
}
pub fn linkTo(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), p: Post) !void {
try out.appendSlice(b.a, "<a href=\"");
try he.put(b.a, out, b.path(p.path));
try out.appendSlice(b.a, "\">");
try he.put(b.a, out, p.front.title);
try out.appendSlice(b.a, "</a>");
}
pub fn crumbsHtml(b: *bc.Bld, items: []const lj.Crumb) ![]const u8 {
const a = b.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.appendSlice(a, "<nav class=\"crumbs\" aria-label=\"breadcrumb\"><ol>");
for (items, 0..) |c, i| {
try out.appendSlice(a, "<li>");
if (i + 1 < items.len) {
try out.appendSlice(a, "<a href=\"");
try he.put(a, &out, if (std.mem.startsWith(u8, c.url, b.origin)) c.url[b.origin.len..] else c.url);
try out.appendSlice(a, "\">");
try he.put(a, &out, c.name);
try out.appendSlice(a, "</a>");
} else try he.put(a, &out, c.name);
try out.appendSlice(a, "</li>");
}
try out.appendSlice(a, "</ol></nav>");
return out.toOwnedSlice(a);
}
pub fn fillAll(b: *bc.Bld, posts: []Post) ![]const []const u8 {
const a = b.a;
const out = try a.alloc([]const u8, posts.len);
for (posts, 0..) |*p, i| {
const pv = [_]ti.Var{ .{ .k = "page.title", .v = p.front.title }, .{ .k = "page.description", .v = p.front.description }, .{ .k = "page.url", .v = b.abs(p.path) }, .{ .k = "page.slug", .v = p.slug } };
out[i] = try pr.render(b, .{ .text = p.md.html, .lang = p.lang, .file = p.file, .src_text = p.front.body, .line_base = p.front.body_line - 1, .post_dir = p.dir, .toc_html = try tocHtml(b, p.*), .vars = &pv });
try setText(a, p, out[i]);
}
return out;
}
pub fn renderAll(b: *bc.Bld, posts: []Post, media: *ip.Media) !void {
const a = b.a;
const filled = try fillAll(b, posts);
for (b.i18n.langs) |lang| {
const list = try ofLang(a, posts, lang);
for (list, 0..) |p, idx| {
const url = b.abs(p.path);
const toc = try tocHtml(b, p);
var content: []const u8 = "";
for (posts, filled) |q, f| if (std.mem.eql(u8, q.slug, p.slug) and std.mem.eql(u8, q.lang, p.lang)) {
content = f;
};
var lc = LinkCtx{ .b = b, .slug = p.slug, .file = p.file };
content = try ha.eachUrl(a, content, &lc, fixLink);
const cover = try coverUrl(b, p);
var cover_html: []const u8 = "";
var preload: []const u8 = "";
if (cover.len > 0) {
var ch: std.ArrayListUnmanaged(u8) = .empty;
try ch.appendSlice(a, "<figure class=\"cover\"><img src=\"");
try he.put(a, &ch, cover);
try ch.appendSlice(a, "\" alt=\"");
try he.put(a, &ch, p.front.title);
try ch.appendSlice(a, "\"></figure>");
const d = try ip.rewrite(media, ch.items, cover, false);
cover_html = d.html;
preload = d.preload;
}
const done = try ip.rewrite(media, content, "", cover.len > 0);
content = done.html;
if (preload.len == 0) preload = done.preload;
var meta: std.ArrayListUnmanaged(u8) = .empty;
if (p.date_s > 0) {
try meta.print(a, "<time datetime=\"{s}\">{s}</time> &middot; ", .{ try rfc(a, p.date_s), try dayText(a, p.date_s) });
}
try meta.print(a, "{d} ", .{p.reading});
try he.put(a, &meta, b.i18n.get(lang, "post.read_min") orelse "min read");
if (p.front.author.len > 0) {
try meta.appendSlice(a, " &middot; ");
try he.put(a, &meta, p.front.author);
}
var tags: std.ArrayListUnmanaged(u8) = .empty;
if (p.front.tags.len > 0) {
try tags.appendSlice(a, "<ul class=\"tags\">");
for (p.front.tags, p.tag_slugs) |t, s| {
try tags.appendSlice(a, "<li><a href=\"");
try he.put(a, &tags, b.path(try std.mem.concat(a, u8, &.{ b.i18n.prefix(lang), "/tags/", s, "/" })));
try tags.appendSlice(a, "\">#");
try he.put(a, &tags, t);
try tags.appendSlice(a, "</a></li>");
}
try tags.appendSlice(a, "</ul>");
}
var pn: std.ArrayListUnmanaged(u8) = .empty;
if (list.len > 1) {
try pn.appendSlice(a, "<nav class=\"prev-next\"><span>");
if (idx + 1 < list.len) try linkTo(b, &pn, list[idx + 1]);
try pn.appendSlice(a, "</span><span>");
if (idx > 0) try linkTo(b, &pn, list[idx - 1]);
try pn.appendSlice(a, "</span></nav>");
}
var rel: std.ArrayListUnmanaged(u8) = .empty;
if (p.tag_slugs.len > 0 and b.site.lists.related > 0) {
const Score = struct { i: usize, n: usize };
var scores: std.ArrayListUnmanaged(Score) = .empty;
for (list, 0..) |q, qi| {
if (qi == idx) continue;
var n: usize = 0;
for (q.tag_slugs) |x| for (p.tag_slugs) |y| {
if (std.mem.eql(u8, x, y)) n += 1;
};
if (n > 0) try scores.append(a, .{ .i = qi, .n = n });
}
std.mem.sort(Score, scores.items, {}, struct {
fn lt(_: void, x: Score, y: Score) bool {
return if (x.n != y.n) x.n > y.n else x.i < y.i;
}
}.lt);
if (scores.items.len > 0) {
try rel.appendSlice(a, "<section class=\"related\"><h2>");
try he.put(a, &rel, b.i18n.get(lang, "post.related") orelse "Related posts");
try rel.appendSlice(a, "</h2><ul>");
for (scores.items[0..@min(scores.items.len, b.site.lists.related)]) |s| {
try rel.appendSlice(a, "<li>");
try linkTo(b, &rel, list[s.i]);
try rel.appendSlice(a, "</li>");
}
try rel.appendSlice(a, "</ul></section>");
}
}
var alts: std.ArrayListUnmanaged(pr.Alt) = .empty;
for (posts) |q| if (std.mem.eql(u8, q.slug, p.slug)) try alts.append(a, .{ .lang = q.lang, .path = q.path });
const home_name = b.i18n.get(lang, "nav.home") orelse "Home";
const blog_name = b.i18n.get(lang, "nav.blog") orelse "Blog";
const crumbs = [_]lj.Crumb{ .{ .name = home_name, .url = b.abs(try std.mem.concat(a, u8, &.{ b.homePrefix(lang), "/" })) }, .{ .name = blog_name, .url = b.abs(try std.mem.concat(a, u8, &.{ b.blogPrefix(lang), "/", b.postsPath(), "/" })) }, .{ .name = p.front.title, .url = url } };
const og = if (p.front.og.len > 0) p.front.og else cover;
const ld = try lj.graph(b, .{ .kind = .post, .url = url, .title = p.front.title, .description = p.excerpt, .published = if (p.date_s > 0) try rfc(a, p.date_s) else "", .modified = if (p.upd_s > 0) try rfc(a, p.upd_s) else "", .author = p.front.author, .image = si.absUrl(b, og), .lang = lang, .crumbs = &crumbs });
const head = try si.head(b, .{ .title = p.front.title, .description = p.excerpt, .path = p.path, .canonical = p.front.canonical, .lang = lang, .og_type = "article", .og_image = og, .preload = preload, .ldjson = ld, .published = if (p.date_s > 0) try rfc(a, p.date_s) else "" });
const vars = [_]ti.Var{
.{ .k = "page.title", .v = p.front.title },
.{ .k = "page.description", .v = p.excerpt },
.{ .k = "page.url", .v = url },
.{ .k = "page.head", .v = head, .raw = true },
.{ .k = "page.content", .v = content, .raw = true },
.{ .k = "page.toc", .v = toc, .raw = true },
.{ .k = "page.meta", .v = meta.items, .raw = true },
.{ .k = "page.cover", .v = cover_html, .raw = true },
.{ .k = "page.breadcrumbs", .v = try crumbsHtml(b, &crumbs), .raw = true },
.{ .k = "page.tags", .v = tags.items, .raw = true },
.{ .k = "page.share", .v = try shareHtml(b, p, url), .raw = true },
.{ .k = "page.prev_next", .v = pn.items, .raw = true },
.{ .k = "page.related", .v = rel.items, .raw = true },
.{ .k = "page.langs", .v = try pr.switcher(b, lang, alts.items), .raw = true },
};
const html = try pr.render(b, .{ .layout = "post", .lang = lang, .file = p.file, .vars = &vars });
const out_rel = try std.mem.concat(a, u8, &.{ p.path[1..], "index.html" });
try b.outs.add(out_rel, html, "posts", .html, p.file);
try b.urls.append(a, .{ .path = b.path(p.path), .url = url, .lang = lang, .kind = "post", .key = try std.mem.concat(a, u8, &.{ "post:", p.slug }), .lastmod = if (p.upd_s > 0) try rfc(a, p.upd_s) else "" });
}
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
