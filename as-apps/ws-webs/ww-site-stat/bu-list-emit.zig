// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Emit list pages and tag sets
// Flo: per lang: posts of that lang > home (home.md or home.<code>.md) > /<posts_path>/ + /<posts_path>/page/N/ > /tags/ + /tags/<tag>/ > 404 (404.md or 404.<code>.md) > outputs + URL rows
// I/O: Bld, posts, Media > outputs index.html, <posts_path>/..., tags/..., 404.html (and the same under <lang>/)
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const pb = @import("bu-post-buil.zig");
pub const fa = @import("fs-file-atom.zig");
pub const ti = @import("bu-toke-inje.zig");
pub const pr = @import("bu-page-rend.zig");
pub const ip = @import("bu-imag-proc.zig");
pub const he = @import("ec-html-esca.zig");
pub const si = @import("bu-seoz-inje.zig");
pub const lj = @import("bu-ldjs-genz.zig");
const zhome = @import("bu-list-buil.zig");
const MdPage = zhome.MdPage;
const mdPage = zhome.mdPage;
const cards = zhome.cards;
const pageUrl = zhome.pageUrl;
const pager = zhome.pager;
const pageCards = zhome.pageCards;
pub const Emit = struct { path: []const u8, title: []const u8, description: []const u8 = "", lang: []const u8, layout: []const u8, kind: []const u8, key: []const u8, list: []const u8 = "", pager: []const u8 = "", content: []const u8 = "", crumbs: []const lj.Crumb = &.{}, alts: []const pr.Alt = &.{}, ld_kind: lj.Kind = .list, sitemap: bool = true, file: []const u8, out_rel: []const u8 = "" };
pub fn emit(b: *bc.Bld, media: *ip.Media, e: Emit) !void {
const a = b.a;
const url = b.abs(e.path);
var content = e.content;
var preload: []const u8 = "";
if (content.len > 0) {
const d = try ip.rewrite(media, content, "", false);
content = d.html;
preload = d.preload;
}
const ld = try lj.graph(b, .{ .kind = e.ld_kind, .url = url, .title = e.title, .lang = e.lang, .crumbs = e.crumbs });
const is_home = e.ld_kind == .home;
const head = try si.head(b, .{ .title = e.title, .description = e.description, .path = e.path, .lang = e.lang, .preload = preload, .ldjson = ld, .is_home = is_home, .noindex = !e.sitemap });
const vars = [_]ti.Var{
.{ .k = "page.title", .v = e.title },
.{ .k = "page.description", .v = e.description },
.{ .k = "page.url", .v = url },
.{ .k = "page.head", .v = head, .raw = true },
.{ .k = "page.content", .v = content, .raw = true },
.{ .k = "page.list", .v = e.list, .raw = true },
.{ .k = "page.pager", .v = e.pager, .raw = true },
.{ .k = "page.breadcrumbs", .v = if (e.crumbs.len >= 2) try pb.crumbsHtml(b, e.crumbs) else "", .raw = true },
.{ .k = "page.langs", .v = try pr.switcher(b, e.lang, e.alts), .raw = true },
};
const html = try pr.render(b, .{ .layout = e.layout, .lang = e.lang, .file = e.file, .vars = &vars });
const rel = if (e.out_rel.len > 0) e.out_rel else try std.mem.concat(a, u8, &.{ e.path[1..], "index.html" });
try b.outs.add(rel, html, "lists", .html, e.file);
if (e.sitemap) try b.urls.append(a, .{ .path = b.path(e.path), .url = url, .lang = e.lang, .kind = e.kind, .key = e.key });
}
pub fn altsFor(b: *bc.Bld, have: []const []const u8, tail: []const u8) ![]const pr.Alt {
var out: std.ArrayListUnmanaged(pr.Alt) = .empty;
for (have) |l| try out.append(b.a, .{ .lang = l, .path = try std.mem.concat(b.a, u8, &.{ b.i18n.prefix(l), tail }) });
return out.toOwnedSlice(b.a);
}
pub const TagRow = struct { slug: []const u8, name: []const u8, posts: std.ArrayListUnmanaged(pb.Post) = .empty };
pub fn langSets(b: *bc.Bld, posts: []const pb.Post) !void {
const a = b.a;
var blog: std.ArrayListUnmanaged([]const u8) = .empty;
var home: std.ArrayListUnmanaged([]const u8) = .empty;
for (b.i18n.langs) |l| {
const is_def = std.mem.eql(u8, l, b.site.langs.default);
var any = false;
for (posts) |p| if (std.mem.eql(u8, p.lang, l)) {
any = true;
};
if (any or is_def) try blog.append(a, l);
if (is_def or fa.exists(b.io, try b.srcPath(try std.mem.concat(a, u8, &.{ "home.", l, ".md" })))) try home.append(a, l);
}
b.blog_langs = blog.items;
b.home_langs = home.items;
}
pub fn run(b: *bc.Bld, posts: []const pb.Post, media: *ip.Media) !void {
const a = b.a;
const def = b.site.langs.default;
const blog_langs = b.blog_langs;
const home_langs = b.home_langs;
var homes: std.StringHashMapUnmanaged(?MdPage) = .empty;
for (b.i18n.langs) |l| try homes.put(a, l, if (b.hasHome(l)) try mdPage(b, "home", l) else null);
for (b.i18n.langs) |lang| {
const pre = b.i18n.prefix(lang);
const lp = try pb.ofLang(a, posts, lang);
const home_name = b.i18n.get(lang, "nav.home") orelse "Home";
const home_crumb = lj.Crumb{ .name = home_name, .url = b.abs(try std.mem.concat(a, u8, &.{ b.homePrefix(lang), "/" })) };
if (homes.get(lang).?) |hp| {
try emit(b, media, .{ .path = try std.mem.concat(a, u8, &.{ pre, "/" }), .title = if (hp.title.len > 0) hp.title else b.site.domain.brand, .description = if (hp.description.len > 0) hp.description else b.site.seo.description, .lang = lang, .layout = "home", .kind = "home", .key = "home", .content = hp.html, .list = try cards(b, lang, lp[0..@min(lp.len, b.site.lists.home_recent)]), .alts = try altsFor(b, home_langs, "/"), .ld_kind = .home, .file = hp.file });
} else if (std.mem.eql(u8, lang, def)) {
try emit(b, media, .{ .path = "/", .title = b.site.domain.brand, .description = b.site.seo.description, .lang = lang, .layout = "home", .kind = "home", .key = "home", .list = try cards(b, lang, lp[0..@min(lp.len, b.site.lists.home_recent)]), .alts = try altsFor(b, home_langs, "/"), .ld_kind = .home, .file = "kit/templates/home.html" });
}
var in_blog = false;
for (blog_langs) |l| if (std.mem.eql(u8, l, lang)) {
in_blog = true;
};
if (in_blog) {
const per = b.site.lists.per_page;
const total = @max(1, (lp.len + per - 1) / per);
const blog_name = b.i18n.get(lang, "list.title") orelse "Blog";
const base_dir = try std.mem.concat(a, u8, &.{ "/", b.postsPath(), "/" });
var n: usize = 1;
while (n <= total) : (n += 1) {
const from = (n - 1) * per;
const path = try pageUrl(a, pre, base_dir, n);
const title = if (n == 1) blog_name else try std.fmt.allocPrint(a, "{s} - {s} {d}", .{ blog_name, b.i18n.get(lang, "list.page") orelse "Page", n });
const crumbs = [_]lj.Crumb{ home_crumb, .{ .name = blog_name, .url = b.abs(path) } };
try emit(b, media, .{ .path = path, .title = title, .lang = lang, .layout = "list", .kind = "list", .key = try std.fmt.allocPrint(a, "blog:{d}", .{n}), .list = try cards(b, lang, lp[from..@min(lp.len, from + per)]), .pager = try pager(b, lang, base_dir, n, total), .crumbs = &crumbs, .alts = if (n == 1) try altsFor(b, blog_langs, base_dir) else &.{}, .file = "kit/templates/list.html" });
}
var tags: std.ArrayListUnmanaged(TagRow) = .empty;
for (lp) |p| for (p.front.tags, p.tag_slugs) |name, slug| {
var found: ?*TagRow = null;
for (tags.items) |*t| if (std.mem.eql(u8, t.slug, slug)) {
found = t;
};
if (found == null) {
try tags.append(a, .{ .slug = slug, .name = name });
found = &tags.items[tags.items.len - 1];
}
try found.?.posts.append(a, p);
};
std.mem.sort(TagRow, tags.items, {}, struct {
fn lt(_: void, x: TagRow, y: TagRow) bool {
return std.mem.lessThan(u8, x.slug, y.slug);
}
}.lt);
const tags_name = b.i18n.get(lang, "tags.title") orelse "Tags";
const tags_path = try std.mem.concat(a, u8, &.{ pre, "/tags/" });
var idx: std.ArrayListUnmanaged(u8) = .empty;
try idx.appendSlice(a, "<ul class=\"tags\">");
for (tags.items) |t| {
try idx.appendSlice(a, "<li><a href=\"");
try he.put(a, &idx, b.path(try std.mem.concat(a, u8, &.{ tags_path, t.slug, "/" })));
try idx.appendSlice(a, "\">#");
try he.put(a, &idx, t.name);
try idx.print(a, " ({d})</a></li>", .{t.posts.items.len});
}
try idx.appendSlice(a, "</ul>");
const tcrumbs = [_]lj.Crumb{ home_crumb, .{ .name = tags_name, .url = b.abs(tags_path) } };
try emit(b, media, .{ .path = tags_path, .title = tags_name, .lang = lang, .layout = "list", .kind = "tags", .key = "tags", .list = idx.items, .crumbs = &tcrumbs, .alts = try altsFor(b, blog_langs, "/tags/"), .file = "kit/templates/list.html" });
for (tags.items) |t| {
const path = try std.mem.concat(a, u8, &.{ tags_path, t.slug, "/" });
var talts: std.ArrayListUnmanaged(pr.Alt) = .empty;
for (b.i18n.langs) |ol| {
for (posts) |p| if (std.mem.eql(u8, p.lang, ol)) {
var hit = false;
for (p.tag_slugs) |s| if (std.mem.eql(u8, s, t.slug)) {
hit = true;
};
if (hit) {
try talts.append(a, .{ .lang = ol, .path = try std.mem.concat(a, u8, &.{ b.i18n.prefix(ol), "/tags/", t.slug, "/" }) });
break;
}
};
}
const title = try std.mem.concat(a, u8, &.{ "#", t.name });
const crumbs = [_]lj.Crumb{ home_crumb, .{ .name = tags_name, .url = b.abs(tags_path) }, .{ .name = title, .url = b.abs(path) } };
try emit(b, media, .{ .path = path, .title = title, .lang = lang, .layout = "list", .kind = "tag", .key = try std.mem.concat(a, u8, &.{ "tag:", t.slug }), .list = try cards(b, lang, t.posts.items), .crumbs = &crumbs, .alts = talts.items, .file = "kit/templates/list.html" });
}
}
if (in_blog) {
const arch_name = b.i18n.get(lang, "side.archive") orelse "Archive";
var done: std.ArrayListUnmanaged([]const u8) = .empty;
for (lp) |p0| {
const m = pb.month(p0) orelse continue;
var seen = false;
for (done.items) |d| if (std.mem.eql(u8, d, m)) {
seen = true;
};
if (seen) continue;
try done.append(a, m);
var in_m: std.ArrayListUnmanaged(pb.Post) = .empty;
for (lp) |p| if (pb.month(p)) |pm| if (std.mem.eql(u8, pm, m)) try in_m.append(a, p);
const path = try std.mem.concat(a, u8, &.{ pre, "/archive/", m, "/" });
const title = try std.mem.concat(a, u8, &.{ arch_name, " ", m });
const crumbs = [_]lj.Crumb{ home_crumb, .{ .name = title, .url = b.abs(path) } };
try emit(b, media, .{ .path = path, .title = title, .lang = lang, .layout = "list", .kind = "archive", .key = try std.mem.concat(a, u8, &.{ "archive:", m }), .list = try cards(b, lang, in_m.items), .crumbs = &crumbs, .alts = &.{}, .file = "kit/templates/list.html" });
}
}
for (b.page_langs) |pl| if (std.mem.eql(u8, pl, lang)) {
const pages_name = b.i18n.get(lang, "nav.pages") orelse "Pages";
const ppath = try std.mem.concat(a, u8, &.{ pre, "/pages/" });
const pcrumbs = [_]lj.Crumb{ home_crumb, .{ .name = pages_name, .url = b.abs(ppath) } };
try emit(b, media, .{ .path = ppath, .title = pages_name, .lang = lang, .layout = "list", .kind = "pages", .key = "pages", .list = try pageCards(b, lang), .crumbs = &pcrumbs, .alts = try altsFor(b, b.page_langs, "/pages/"), .file = "kit/templates/list.html" });
};
const nf = try mdPage(b, "404", lang);
if (nf != null or std.mem.eql(u8, lang, def)) {
const title = if (nf) |n| n.title else (b.i18n.get(lang, "notfound.title") orelse "Page not found");
const content = if (nf) |n| n.html else "";
const out_rel = if (pre.len == 0) "404.html" else try std.mem.concat(a, u8, &.{ pre[1..], "/404.html" });
try emit(b, media, .{ .path = try std.mem.concat(a, u8, &.{ pre, "/404.html" }), .title = title, .lang = lang, .layout = "404", .kind = "404", .key = "404", .content = content, .sitemap = false, .file = if (nf) |n| n.file else "kit/templates/404.html", .out_rel = out_rel });
}
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
