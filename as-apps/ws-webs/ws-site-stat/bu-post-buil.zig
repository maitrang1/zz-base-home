// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build blog posts, translations and their media
// Flo: load: folders > header + Markdown (tokens checked by line) > drafts skipped > order ; media: copy own files ; render: content tokens > relative links fixed > images > layout "post" > output + URL row
// I/O: Bld, Media (images) > Post list (for lists, feeds, search, sitemap), outputs under <posts_path>/ and <lang>/<posts_path>/
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const fa = @import("fs-file-atom.zig");
pub const sc = @import("cf-site-conf.zig");
pub const mf = @import("pa-mark-fron.zig");
pub const mh = @import("pa-mark-html.zig");
pub const ti = @import("bu-toke-inje.zig");
pub const pr = @import("bu-page-rend.zig");
pub const ha = @import("pa-html-attr.zig");
pub const ip = @import("bu-imag-proc.zig");
pub const he = @import("ec-html-esca.zig");
pub const si = @import("bu-seoz-inje.zig");
pub const sm = @import("bu-shar-menu.zig");
pub const lj = @import("bu-ldjs-genz.zig");
pub const clk = @import("ti-cloc-util.zig");
pub const ot = @import("io-outp-text.zig");
pub const CF = .{ .max = @as(usize, 8 << 20), .wpm = @as(usize, 200), .excerpt = @as(usize, 160), .toc_min = @as(usize, 2) };
pub const Post = struct {
slug: []const u8,
lang: []const u8,
file: []const u8,
dir: []const u8,
front: mf.Front,
md: mh.Out,
date_s: i64,
upd_s: i64,
path: []const u8,
reading: usize,
plain: []const u8,
excerpt: []const u8,
tag_slugs: []const []const u8,
};
pub fn month(p: Post) ?[]const u8 {
const d = p.front.date;
if (p.date_s <= 0 or d.len < 7 or d[4] != '-') return null;
return d[0..7];
}
pub fn tagSlug(a: std.mem.Allocator, tag: []const u8) ![]const u8 {
return @import("ec-text-fold.zig").slug(a, tag);
}
pub fn rfc(a: std.mem.Allocator, s: i64) ![]const u8 {
var b: [20]u8 = undefined;
return a.dupe(u8, clk.rfc3339(&b, s));
}
pub fn dayText(a: std.mem.Allocator, s: i64) ![]const u8 {
var b: [10]u8 = undefined;
return a.dupe(u8, clk.day(&b, s));
}
pub fn loadOne(b: *bc.Bld, slug: []const u8, dir: []const u8, name: []const u8, lang: []const u8) !?Post {
const a = b.a;
const file = try std.mem.concat(a, u8, &.{ "source/posts/", slug, "/", name });
const text = try fa.read(b.io, a, try fa.under(a, dir, name), CF.max);
var d = mf.Diag{};
const front = mf.parse(a, text, &d) catch return b.fail("{s}:{d}: {s} {s}", .{ file, d.line, d.why, d.key });
if (front.draft) return null;
if (front.title.len == 0) return b.fail("{s}: the header needs a title", .{file});
if (ti.check(front.body)) |bad| return b.fail("{s}:{d}: unknown token {s}", .{ file, bad.line + front.body_line - 1, bad.token });
const md = try mh.render(a, front.body, .{ .raw_html = b.site.markdown.raw_html, .tokens = true, .ids = true, .highlight = true });
const date_s = if (front.date.len > 0) clk.parse(front.date).? else 0;
if (front.date.len == 0) b.warn("{s}: no date in the header (sorted last)", .{file});
const upd_s = if (front.updated.len > 0) clk.parse(front.updated).? else date_s;
var tags: std.ArrayListUnmanaged([]const u8) = .empty;
for (front.tags) |t| {
const s = try tagSlug(a, t);
if (s.len == 0) return b.fail("{s}: tag '{s}' has no letters or digits", .{ file, t });
try tags.append(a, s);
}
return .{ .slug = slug, .lang = lang, .file = file, .dir = dir, .front = front, .md = md, .date_s = date_s, .upd_s = upd_s, .path = try std.mem.concat(a, u8, &.{ b.i18n.prefix(lang), "/", b.postsPath(), "/", slug, "/" }), .reading = 1, .plain = "", .excerpt = "", .tag_slugs = try tags.toOwnedSlice(a) };
}
pub fn setText(a: std.mem.Allocator, p: *Post, content: []const u8) !void {
p.plain = try he.plain(a, content);
var words: usize = 0;
var it = std.mem.tokenizeAny(u8, p.plain, " ");
while (it.next()) |_| words += 1;
p.reading = @max(1, (words + CF.wpm - 1) / CF.wpm);
p.excerpt = if (p.front.excerpt.len > 0) p.front.excerpt else if (p.front.description.len > 0) p.front.description else blk: {
const cut = ot.utf8Cut(p.plain, CF.excerpt);
break :blk if (cut.len < p.plain.len) try std.mem.concat(a, u8, &.{ std.mem.trimEnd(u8, cut, " "), "..." }) else cut;
};
}
pub fn rank(order: []const []const u8, slug: []const u8) usize {
for (order, 0..) |o, i| if (std.mem.eql(u8, o, slug)) return i;
return order.len;
}
pub const Sorter = struct { order: []const []const u8 };
pub fn postLess(s: Sorter, x: Post, y: Post) bool {
const rx = rank(s.order, x.slug);
const ry = rank(s.order, y.slug);
if (rx != ry) return rx < ry;
if (x.date_s != y.date_s) return x.date_s > y.date_s;
if (!std.mem.eql(u8, x.slug, y.slug)) return std.mem.lessThan(u8, x.slug, y.slug);
return std.mem.lessThan(u8, x.lang, y.lang);
}
pub fn load(b: *bc.Bld) ![]Post {
const a = b.a;
const root = try b.srcPath("posts");
var posts: std.ArrayListUnmanaged(Post) = .empty;
var dir = std.Io.Dir.cwd().openDir(b.io, root, .{ .iterate = true }) catch |e| switch (e) {
error.FileNotFound => return posts.toOwnedSlice(a),
else => return e,
};
defer dir.close(b.io);
var slugs: std.ArrayListUnmanaged([]const u8) = .empty;
var it = dir.iterate();
while (try it.next(b.io)) |e| {
if (e.kind == .directory) try slugs.append(a, try a.dupe(u8, e.name));
}
std.mem.sort([]const u8, slugs.items, {}, struct {
fn lt(_: void, x: []const u8, y: []const u8) bool {
return std.mem.lessThan(u8, x, y);
}
}.lt);
for (slugs.items) |slug| {
if (!sc.nameOk(slug)) return b.fail("source/posts/{s}: a post folder name must be a-z 0-9 - _ (it becomes the URL)", .{slug});
const pdir = try fa.under(a, root, slug);
if (!fa.exists(b.io, try fa.under(a, pdir, "index.md"))) return b.fail("source/posts/{s}: no index.md", .{slug});
if (try loadOne(b, slug, pdir, "index.md", b.site.langs.default)) |p| try posts.append(a, p) else continue;
for (b.i18n.langs[1..]) |l| {
const name = try std.mem.concat(a, u8, &.{ l, ".md" });
if (!fa.exists(b.io, try fa.under(a, pdir, name))) continue;
if (try loadOne(b, slug, pdir, name, l)) |p| try posts.append(a, p);
}
for (try fa.list(b.io, a, pdir, &.{})) |f| {
if (std.mem.endsWith(u8, f.rel, ".md")) continue;
if (!fa.relSafe(f.rel)) return b.fail("source/posts/{s}/{s}: file name not allowed", .{ slug, f.rel });
const rel = try std.mem.concat(a, u8, &.{ b.postsPath(), "/", slug, "/", f.rel });
try b.outs.addCopy(rel, try fa.under(a, pdir, f.rel), f.size, "posts", .media, try std.mem.concat(a, u8, &.{ "source/posts/", slug, "/", f.rel }));
}
}
std.mem.sort(Post, posts.items, Sorter{ .order = b.site.posts_order }, postLess);
return posts.toOwnedSlice(a);
}
pub fn ofLang(a: std.mem.Allocator, posts: []const Post, lang: []const u8) ![]const Post {
var out: std.ArrayListUnmanaged(Post) = .empty;
for (posts) |p| if (std.mem.eql(u8, p.lang, lang)) try out.append(a, p);
return out.toOwnedSlice(a);
}
pub const LinkCtx = struct { b: *bc.Bld, slug: []const u8, file: []const u8 };
pub fn fixLink(ctx: *anyopaque, a: std.mem.Allocator, _: []const u8, _: []const u8, url: []const u8) anyerror!?[]const u8 {
const c: *LinkCtx = @ptrCast(@alignCast(ctx));
if (!ha.isRelative(url)) return null;
const q = std.mem.indexOfAny(u8, url, "?#") orelse url.len;
const ref = if (std.mem.startsWith(u8, url[0..q], "./")) url[2..q] else url[0..q];
const rel = try std.mem.concat(a, u8, &.{ c.b.postsPath(), "/", c.slug, "/", ref });
if (!c.b.outs.has(rel)) {
c.b.warn("{s}: link to '{s}' is not a file in the post folder", .{ c.file, url });
return null;
}
return c.b.path(try std.mem.concat(a, u8, &.{ "/", rel, url[q..] }));
}
pub fn coverUrl(b: *bc.Bld, p: Post) ![]const u8 {
const c = p.front.cover;
if (c.len == 0) return "";
if (std.mem.startsWith(u8, c, "http://") or std.mem.startsWith(u8, c, "https://")) return c;
if (c[0] == '/') return b.path(c);
return b.path(try std.mem.concat(b.a, u8, &.{ "/", b.postsPath(), "/", p.slug, "/", c }));
}
pub const zrend1 = @import("bu-post-rend.zig");
pub const tocHtml = zrend1.tocHtml;
pub const tocOf = zrend1.tocOf;
pub const enc = zrend1.enc;
pub const shareHtml = zrend1.shareHtml;
pub const linkTo = zrend1.linkTo;
pub const crumbsHtml = zrend1.crumbsHtml;
pub const fillAll = zrend1.fillAll;
pub const renderAll = zrend1.renderAll;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
