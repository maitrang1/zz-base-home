// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build plain Markdown pages from source pages
// Flo: folders with index.md > header + Markdown per language (index.md, <code>.md; tokens checked by line) > own files copied > content tokens > links + images > head + JSON-LD > kit templates/page.html > output + URL row
// I/O: Bld, Media > outputs pages/<slug>/index.html and <lang>/pages/<slug>/index.html, page list rows, URL rows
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
pub const lj = @import("bu-ldjs-genz.zig");
pub const pb = @import("bu-post-buil.zig");
pub const clk = @import("ti-cloc-util.zig");
pub const ot = @import("io-outp-text.zig");
pub const CF = .{ .max = @as(usize, 8 << 20), .excerpt = @as(usize, 160) };
pub const Ver = struct { lang: []const u8, file: []const u8, front: mf.Front, md: mh.Out, path: []const u8, date_s: i64, upd_s: i64 };
pub fn slugs(b: *bc.Bld) ![]const []const u8 {
const a = b.a;
const root = try b.srcPath("pages");
var out: std.ArrayListUnmanaged([]const u8) = .empty;
for (try fa.list(b.io, a, root, &.{})) |f| {
if (!std.mem.endsWith(u8, f.rel, "/index.md") or std.mem.count(u8, f.rel, "/") != 1) continue;
const slug = f.rel[0 .. f.rel.len - "/index.md".len];
if (!sc.nameOk(slug)) return b.fail("source/pages/{s}: a page folder name must be a-z 0-9 - _ (it becomes the URL)", .{slug});
if (fa.exists(b.io, try fa.under(a, root, try std.mem.concat(a, u8, &.{ slug, "/index.html" })))) return b.fail("source/pages/{s}: has both index.html (landing page) and index.md (Markdown page); keep one", .{slug});
try out.append(a, try a.dupe(u8, slug));
}
std.mem.sort([]const u8, out.items, {}, struct {
fn lt(_: void, x: []const u8, y: []const u8) bool {
return std.mem.lessThan(u8, x, y);
}
}.lt);
return out.toOwnedSlice(a);
}
pub fn loadOne(b: *bc.Bld, slug: []const u8, pdir: []const u8, name: []const u8, lang: []const u8) !?Ver {
const a = b.a;
const file = try std.mem.concat(a, u8, &.{ "source/pages/", slug, "/", name });
const text = try fa.read(b.io, a, try fa.under(a, pdir, name), CF.max);
var d = mf.Diag{};
const front = mf.parse(a, text, &d) catch return b.fail("{s}:{d}: {s} {s}", .{ file, d.line, d.why, d.key });
if (front.draft) return null;
if (front.title.len == 0) return b.fail("{s}: the header needs a title", .{file});
if (ti.check(front.body)) |bad| return b.fail("{s}:{d}: unknown token {s}", .{ file, bad.line + front.body_line - 1, bad.token });
const md = try mh.render(a, front.body, .{ .raw_html = b.site.markdown.raw_html, .tokens = true, .ids = true, .highlight = true });
const date_s = if (front.date.len > 0) clk.parse(front.date).? else 0;
const upd_s = if (front.updated.len > 0) clk.parse(front.updated).? else date_s;
return .{ .lang = lang, .file = file, .front = front, .md = md, .path = try std.mem.concat(a, u8, &.{ b.i18n.prefix(lang), "/pages/", slug, "/" }), .date_s = date_s, .upd_s = upd_s };
}
pub fn load(b: *bc.Bld, slug: []const u8) ![]const Ver {
const a = b.a;
const pdir = try fa.under(a, try b.srcPath("pages"), slug);
var out: std.ArrayListUnmanaged(Ver) = .empty;
if (try loadOne(b, slug, pdir, "index.md", b.site.langs.default)) |v| try out.append(a, v) else return out.toOwnedSlice(a);
for (b.i18n.langs[1..]) |l| {
const name = try std.mem.concat(a, u8, &.{ l, ".md" });
if (!fa.exists(b.io, try fa.under(a, pdir, name))) continue;
if (try loadOne(b, slug, pdir, name, l)) |v| try out.append(a, v);
}
return out.toOwnedSlice(a);
}
pub fn scan(b: *bc.Bld, have: *std.ArrayListUnmanaged([]const u8)) !void {
const a = b.a;
for (try slugs(b)) |slug| {
for (try load(b, slug)) |v| {
var dup = false;
for (have.items) |h| if (std.mem.eql(u8, h, v.lang)) {
dup = true;
};
if (!dup) try have.append(a, v.lang);
try b.page_items.append(a, .{ .slug = slug, .lang = v.lang, .path = v.path, .title = v.front.title, .desc = v.front.description, .date_s = v.date_s });
}
}
}
pub const LinkCtx = struct { b: *bc.Bld, slug: []const u8, file: []const u8 };
pub fn fixLink(ctx: *anyopaque, a: std.mem.Allocator, _: []const u8, _: []const u8, url: []const u8) anyerror!?[]const u8 {
const c: *LinkCtx = @ptrCast(@alignCast(ctx));
if (!ha.isRelative(url)) return null;
const q = std.mem.indexOfAny(u8, url, "?#") orelse url.len;
const ref = if (std.mem.startsWith(u8, url[0..q], "./")) url[2..q] else url[0..q];
const rel = try std.mem.concat(a, u8, &.{ "pages/", c.slug, "/", ref });
if (!c.b.outs.has(rel)) {
c.b.warn("{s}: link to '{s}' is not a file in the page folder", .{ c.file, url });
return null;
}
return c.b.path(try std.mem.concat(a, u8, &.{ "/", rel, url[q..] }));
}
pub fn excerpt(a: std.mem.Allocator, plain: []const u8) ![]const u8 {
const cut = ot.utf8Cut(plain, CF.excerpt);
return if (cut.len < plain.len) try std.mem.concat(a, u8, &.{ std.mem.trimEnd(u8, cut, " "), "..." }) else cut;
}
pub fn run(b: *bc.Bld, media: *ip.Media) !void {
const a = b.a;
const root = try b.srcPath("pages");
for (try slugs(b)) |slug| {
const pdir = try fa.under(a, root, slug);
if (fa.exists(b.io, try fa.under(a, pdir, "page.json"))) return b.fail("source/pages/{s}/page.json: a Markdown page takes its settings from the index.md header (title, description, og, canonical); page.json is for index.html landing pages", .{slug});
for (try fa.list(b.io, a, pdir, &.{})) |f| {
if (std.mem.endsWith(u8, f.rel, ".md")) continue;
if (!fa.relSafe(f.rel)) return b.fail("source/pages/{s}/{s}: file name not allowed", .{ slug, f.rel });
const rel = try std.mem.concat(a, u8, &.{ "pages/", slug, "/", f.rel });
try b.outs.addCopy(rel, try fa.under(a, pdir, f.rel), f.size, "pages", .media, try std.mem.concat(a, u8, &.{ "source/pages/", slug, "/", f.rel }));
}
const vs = try load(b, slug);
var alts: std.ArrayListUnmanaged(pr.Alt) = .empty;
for (vs) |v| try alts.append(a, .{ .lang = v.lang, .path = v.path });
for (vs) |v| {
const url = b.abs(v.path);
const toc = try pb.tocOf(b, v.lang, v.md.headings);
const pv = [_]ti.Var{ .{ .k = "page.title", .v = v.front.title }, .{ .k = "page.description", .v = v.front.description }, .{ .k = "page.url", .v = url }, .{ .k = "page.slug", .v = slug } };
var content = try pr.render(b, .{ .text = v.md.html, .lang = v.lang, .file = v.file, .src_text = v.front.body, .line_base = v.front.body_line - 1, .post_dir = pdir, .toc_html = toc, .vars = &pv });
var lc = LinkCtx{ .b = b, .slug = slug, .file = v.file };
content = try ha.eachUrl(a, content, &lc, fixLink);
const done = try ip.rewrite(media, content, "", false);
content = done.html;
const desc = if (v.front.description.len > 0) v.front.description else try excerpt(a, try he.plain(a, content));
const home_name = b.i18n.get(v.lang, "nav.home") orelse "Home";
const pages_name = b.i18n.get(v.lang, "nav.pages") orelse "Page";
const list_pre = b.pagesPrefix(v.lang) orelse b.i18n.prefix(v.lang);
const crumbs = [_]lj.Crumb{ .{ .name = home_name, .url = b.abs(try std.mem.concat(a, u8, &.{ b.homePrefix(v.lang), "/" })) }, .{ .name = pages_name, .url = b.abs(try std.mem.concat(a, u8, &.{ list_pre, "/pages/" })) }, .{ .name = v.front.title, .url = url } };
const ld = try lj.graph(b, .{ .kind = .page, .url = url, .title = v.front.title, .description = desc, .lang = v.lang, .crumbs = &crumbs });
const head = try si.head(b, .{ .title = v.front.title, .description = desc, .path = v.path, .canonical = v.front.canonical, .lang = v.lang, .og_image = v.front.og, .preload = done.preload, .ldjson = ld });
const vars = [_]ti.Var{
.{ .k = "page.title", .v = v.front.title },
.{ .k = "page.description", .v = desc },
.{ .k = "page.url", .v = url },
.{ .k = "page.head", .v = head, .raw = true },
.{ .k = "page.content", .v = content, .raw = true },
.{ .k = "page.toc", .v = toc, .raw = true },
.{ .k = "page.breadcrumbs", .v = try pb.crumbsHtml(b, &crumbs), .raw = true },
.{ .k = "page.langs", .v = try pr.switcher(b, v.lang, alts.items), .raw = true },
};
const html = try pr.render(b, .{ .layout = "page", .lang = v.lang, .file = v.file, .vars = &vars });
try b.outs.add(try std.mem.concat(a, u8, &.{ v.path[1..], "index.html" }), html, "pages", .html, v.file);
var lm: [20]u8 = undefined;
try b.urls.append(a, .{ .path = b.path(v.path), .url = url, .lang = v.lang, .kind = "page", .key = try std.mem.concat(a, u8, &.{ "page:", slug }), .lastmod = if (v.upd_s > 0) try a.dupe(u8, clk.rfc3339(&lm, v.upd_s)) else "" });
}
}
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
