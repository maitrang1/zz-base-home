// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build independent landing pages with their own assets
// Flo: folders > page.json (strict) > own files: copy (content-hashed names unless fingerprint:false) > per language: tokens > relative refs -> /<slug>/<file> > images > head merged before </head> > output + URL row
// I/O: Bld, Media > outputs pages/<slug>/index.html and <lang>/pages/<slug>/index.html (+ the shared header and footer unless page.json "header" / "footer" is false), URL rows
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const fa = @import("fs-file-atom.zig");
pub const sc = @import("cf-site-conf.zig");
pub const jl = @import("pa-json-load.zig");
pub const ti = @import("bu-toke-inje.zig");
pub const pr = @import("bu-page-rend.zig");
pub const ha = @import("pa-html-attr.zig");
pub const ip = @import("bu-imag-proc.zig");
pub const si = @import("bu-seoz-inje.zig");
pub const lj = @import("bu-ldjs-genz.zig");
pub const ah = @import("bu-asse-hash.zig");
pub const clk = @import("ti-cloc-util.zig");
pub const mp = @import("bu-mark-page.zig");
pub const CF = .{ .max = @as(usize, 16 << 20), .hash_len = @as(usize, 10) };
pub const PageJson = struct { title: []const u8 = "", desc: []const u8 = "", og: []const u8 = "", canonical: []const u8 = "", date: []const u8 = "", robots: []const u8 = "index", sitemap: bool = true, langs: []const []const u8 = &.{}, fingerprint: bool = true, header: bool = true, footer: bool = true };
pub const Ref = struct { b: *bc.Bld, slug: []const u8, map: *const std.StringHashMapUnmanaged([]const u8) };
pub fn fixRef(ctx: *anyopaque, a: std.mem.Allocator, _: []const u8, _: []const u8, url: []const u8) anyerror!?[]const u8 {
const r: *Ref = @ptrCast(@alignCast(ctx));
if (!ha.isRelative(url)) return null;
const q = std.mem.indexOfAny(u8, url, "?#") orelse url.len;
var ref = url[0..q];
if (std.mem.startsWith(u8, ref, "./")) ref = ref[2..];
while (std.mem.startsWith(u8, ref, "../")) ref = ref[3..];
const out = r.map.get(ref) orelse return null;
return try std.mem.concat(a, u8, &.{ r.b.path(try std.mem.concat(a, u8, &.{ "/", out })), url[q..] });
}
pub fn ownTitle(html: []const u8) []const u8 {
const s = std.mem.indexOf(u8, html, "<title>") orelse return "";
const e = std.mem.indexOfPos(u8, html, s, "</title>") orelse return "";
return std.mem.trim(u8, html[s + 7 .. e], " \t\r\n");
}
pub const DescCtx = struct { v: []const u8 = "" };
pub fn seeDesc(ctx: *anyopaque, _: std.mem.Allocator, t: ha.Tag) anyerror!?[]const u8 {
const c: *DescCtx = @ptrCast(@alignCast(ctx));
if (c.v.len == 0 and std.ascii.eqlIgnoreCase(t.name, "meta")) {
if (std.ascii.eqlIgnoreCase(ha.get(t, "name") orelse "", "description")) c.v = std.mem.trim(u8, ha.get(t, "content") orelse "", " \t\r\n");
}
return null;
}
pub fn ownDesc(a: std.mem.Allocator, html: []const u8) []const u8 {
var c = DescCtx{};
_ = ha.eachTag(a, html, &c, seeDesc) catch return "";
return c.v;
}
pub fn withShell(a: std.mem.Allocator, html: []const u8, header: bool, footer: bool) !?[]const u8 {
const bs = std.ascii.findIgnoreCase(html, "<body") orelse return null;
const be = std.mem.indexOfScalarPos(u8, html, bs, '>') orelse return null;
const ce = std.ascii.findIgnoreCasePos(html, be, "</body>") orelse return null;
return try std.mem.concat(a, u8, &.{ html[0 .. be + 1], if (header) "{{partial:header}}" else "", html[be + 1 .. ce], if (footer) "{{partial:footer}}" else "", if (header) "{{page.scripts}}" else "", html[ce..] });
}
pub fn isLangDir(b: *bc.Bld, rel: []const u8) bool {
const slash = std.mem.indexOfScalar(u8, rel, '/') orelse return false;
const first = rel[0..slash];
for (b.i18n.langs[1..]) |l| if (std.mem.eql(u8, l, first)) return true;
return false;
}
pub const TitleDesc = struct { title: []const u8, desc: []const u8 };
pub fn titleDesc(b: *bc.Bld, pj: PageJson, raw: []const u8, lang: []const u8, slug: []const u8) TitleDesc {
const own_t = ownTitle(raw);
const own_d = ownDesc(b.a, raw);
const is_def = std.mem.eql(u8, lang, b.site.langs.default);
return .{
.title = if (!is_def and own_t.len > 0) own_t else if (pj.title.len > 0) pj.title else if (own_t.len > 0) own_t else slug,
.desc = if (!is_def and own_d.len > 0) own_d else pj.desc,
};
}
pub fn versionLangs(b: *bc.Bld, pdir: []const u8, pj: PageJson) ![]const []const u8 {
var out: std.ArrayListUnmanaged([]const u8) = .empty;
for (b.i18n.langs) |l| {
if (pj.langs.len > 0) {
var want = false;
for (pj.langs) |x| if (std.mem.eql(u8, x, l)) {
want = true;
};
if (!want) continue;
}
const is_def = std.mem.eql(u8, l, b.site.langs.default);
if (!is_def and !fa.exists(b.io, try fa.under(b.a, pdir, try std.mem.concat(b.a, u8, &.{ l, "/index.html" })))) continue;
try out.append(b.a, l);
}
return out.toOwnedSlice(b.a);
}
pub fn wantedLangs(b: *bc.Bld, pj: PageJson) ![]const []const u8 {
var out: std.ArrayListUnmanaged([]const u8) = .empty;
for (b.i18n.langs) |l| {
if (pj.langs.len > 0) {
var want = false;
for (pj.langs) |x| if (std.mem.eql(u8, x, l)) {
want = true;
};
if (!want) continue;
}
try out.append(b.a, l);
}
return out.toOwnedSlice(b.a);
}
pub fn listed(pj: PageJson) bool {
return pj.sitemap and !std.mem.eql(u8, pj.robots, "noindex");
}
pub fn scanLangs(b: *bc.Bld) !void {
const a = b.a;
const root = try b.srcPath("pages");
var have: std.ArrayListUnmanaged([]const u8) = .empty;
try have.append(a, b.site.langs.default);
for (try fa.list(b.io, a, root, &.{})) |f| {
if (!std.mem.endsWith(u8, f.rel, "/index.html") or std.mem.count(u8, f.rel, "/") != 1) continue;
const pdir = try fa.under(a, root, f.rel[0 .. f.rel.len - "/index.html".len]);
var pj = PageJson{};
if (fa.readOpt(b.io, a, try fa.under(a, pdir, "page.json"), CF.max) catch null) |t| {
var d = jl.Diag{};
pj = jl.parse(PageJson, a, t, &d) catch continue;
}
if (!listed(pj)) continue;
const slug = f.rel[0 .. f.rel.len - "/index.html".len];
for (try versionLangs(b, pdir, pj)) |l| {
var dup = false;
for (have.items) |h| if (std.mem.eql(u8, h, l)) {
dup = true;
};
if (!dup) try have.append(a, l);
const is_def = std.mem.eql(u8, l, b.site.langs.default);
const raw = (fa.readOpt(b.io, a, try fa.under(a, pdir, if (is_def) "index.html" else try std.mem.concat(a, u8, &.{ l, "/index.html" })), CF.max) catch null) orelse continue;
const td = titleDesc(b, pj, raw, l, slug);
try b.page_items.append(a, .{ .slug = try a.dupe(u8, slug), .lang = l, .path = try std.mem.concat(a, u8, &.{ b.i18n.prefix(l), "/pages/", slug, "/" }), .title = td.title, .desc = td.desc, .date_s = if (pj.date.len > 0) (clk.parse(pj.date) orelse 0) else 0 });
}
}
try mp.scan(b, &have);
b.page_langs = have.items;
}
pub fn run(b: *bc.Bld, media: *ip.Media) !void {
const a = b.a;
const root = try b.srcPath("pages");
var dir = std.Io.Dir.cwd().openDir(b.io, root, .{ .iterate = true }) catch |e| switch (e) {
error.FileNotFound => return,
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
if (!sc.nameOk(slug)) return b.fail("source/pages/{s}: a page folder name must be a-z 0-9 - _ (it becomes the URL)", .{slug});
const pdir = try fa.under(a, root, slug);
const file = try std.mem.concat(a, u8, &.{ "source/pages/", slug, "/index.html" });
const index = (try fa.readOpt(b.io, a, try fa.under(a, pdir, "index.html"), CF.max)) orelse {
if (fa.exists(b.io, try fa.under(a, pdir, "index.md"))) continue;
return b.fail("source/pages/{s}: no index.html (landing page) and no index.md (Markdown page)", .{slug});
};
var pj = PageJson{};
if (try fa.readOpt(b.io, a, try fa.under(a, pdir, "page.json"), CF.max)) |t| {
var d = jl.Diag{};
pj = jl.parse(PageJson, a, t, &d) catch {
var buf: [512]u8 = undefined;
return b.fail("source/pages/{s}/page.json: {s}", .{ slug, d.text(&buf) });
};
if (!std.mem.eql(u8, pj.robots, "index") and !std.mem.eql(u8, pj.robots, "noindex")) return b.fail("source/pages/{s}/page.json: robots must be index or noindex", .{slug});
}
var map: std.StringHashMapUnmanaged([]const u8) = .empty;
var abs_map: std.StringHashMapUnmanaged([]const u8) = .empty;
const own = try fa.list(b.io, a, pdir, &.{});
for ([_]bool{ false, true }) |css_pass| for (own) |f| {
if (std.mem.eql(u8, f.rel, "index.html") or std.mem.eql(u8, f.rel, "page.json") or isLangDir(b, f.rel)) continue;
if (std.mem.endsWith(u8, f.rel, ".css") != css_pass) continue;
if (!fa.relSafe(f.rel)) return b.fail("source/pages/{s}/{s}: file name not allowed", .{ slug, f.rel });
const src = try fa.under(a, pdir, f.rel);
const from = try std.mem.concat(a, u8, &.{ "source/pages/", slug, "/", f.rel });
var data: ?[]const u8 = null;
if (css_pass) data = try ah.rewriteCss(a, try fa.read(b.io, a, src, CF.max), f.rel, &abs_map);
var out_name = f.rel;
if (pj.fingerprint) {
const h = if (data) |d| fa.sha256Hex(d) else try fa.sha256File(b.io, src, @as(u64, b.cfg.max_file_mib) << 20);
const ext = std.fs.path.extension(f.rel);
out_name = try std.mem.concat(a, u8, &.{ f.rel[0 .. f.rel.len - ext.len], ".", h[0..CF.hash_len], ext });
}
const rel = if (pj.fingerprint) try std.mem.concat(a, u8, &.{ "assets/p/", slug, "/", out_name }) else try std.mem.concat(a, u8, &.{ slug, "/", out_name });
const class: @import("fs-outp-setz.zig").Class = if (pj.fingerprint) .asset else .media;
if (data) |d| try b.outs.add(rel, d, "pages", class, from) else try b.outs.addCopy(rel, src, f.size, "pages", class, from);
try map.put(a, f.rel, rel);
try abs_map.put(a, f.rel, b.path(try std.mem.concat(a, u8, &.{ "/", rel })));
};
var versions: std.ArrayListUnmanaged(pr.Alt) = .empty;
var texts: std.ArrayListUnmanaged([]const u8) = .empty;
for (try versionLangs(b, pdir, pj)) |l| {
const t = if (std.mem.eql(u8, l, b.site.langs.default)) index else ((try fa.readOpt(b.io, a, try fa.under(a, pdir, try std.mem.concat(a, u8, &.{ l, "/index.html" })), CF.max)) orelse continue);
try versions.append(a, .{ .lang = l, .path = try std.mem.concat(a, u8, &.{ b.i18n.prefix(l), "/pages/", slug, "/" }) });
try texts.append(a, t);
}
var menu: std.ArrayListUnmanaged(pr.Alt) = .empty;
for (try wantedLangs(b, pj)) |l| {
var have_it = false;
for (versions.items) |v| if (std.mem.eql(u8, v.lang, l)) {
have_it = true;
try menu.append(a, v);
};
if (have_it) continue;
var in_pages = false;
for (b.page_langs) |pl| if (std.mem.eql(u8, pl, l)) {
in_pages = true;
};
try menu.append(a, .{ .lang = l, .path = try std.mem.concat(a, u8, &.{ b.i18n.prefix(l), if (in_pages) "/pages/" else "/" }) });
b.warn("source/pages/{s}: no {s} version (add {s}/index.html); the language menu links to the {s} page list instead", .{ slug, l, l, l });
}
for (versions.items, texts.items) |v, raw| {
const vfile = if (std.mem.eql(u8, v.lang, b.site.langs.default)) file else try std.mem.concat(a, u8, &.{ "source/pages/", slug, "/", v.lang, "/index.html" });
const td = titleDesc(b, pj, raw, v.lang, slug);
const title = td.title;
const desc = td.desc;
const pv = [_]ti.Var{ .{ .k = "page.title", .v = title }, .{ .k = "page.description", .v = desc }, .{ .k = "page.langs", .v = try pr.switcher(b, v.lang, menu.items), .raw = true } };
const text = if (pj.header or pj.footer) (try withShell(a, raw, pj.header, pj.footer)) orelse return b.fail("{s}: a landing page needs <body> ... </body> for the shared header and footer (or set \"header\": false and \"footer\": false in page.json)", .{vfile}) else raw;
var html = try pr.render(b, .{ .text = text, .lang = v.lang, .file = vfile, .src_text = text, .post_dir = pdir, .vars = &pv });
var rc = Ref{ .b = b, .slug = slug, .map = &map };
html = try ha.eachUrl(a, html, &rc, fixRef);
const done = try ip.rewrite(media, html, "", false);
html = done.html;
const url = b.abs(v.path);
const home_name = b.i18n.get(v.lang, "nav.home") orelse "Home";
const pages_name = b.i18n.get(v.lang, "nav.pages") orelse "Page";
const list_pre = b.pagesPrefix(v.lang) orelse b.i18n.prefix(v.lang);
const crumbs = [_]lj.Crumb{ .{ .name = home_name, .url = b.abs(try std.mem.concat(a, u8, &.{ b.homePrefix(v.lang), "/" })) }, .{ .name = pages_name, .url = b.abs(try std.mem.concat(a, u8, &.{ list_pre, "/pages/" })) }, .{ .name = title, .url = url } };
const ld = try lj.graph(b, .{ .kind = .page, .url = url, .title = title, .lang = v.lang, .crumbs = &crumbs });
const og = if (pj.og.len > 0) pj.og else "";
const noindex = std.mem.eql(u8, pj.robots, "noindex");
const head = try si.head(b, .{ .title = title, .description = desc, .path = v.path, .canonical = pj.canonical, .lang = v.lang, .og_image = og, .noindex = noindex, .preload = done.preload, .ldjson = ld, .css = false, .header = pj.header or pj.footer });
html = (try si.intoPage(a, html, head)) orelse return b.fail("{s}: a landing page needs a <head> ... </head>", .{vfile});
try b.outs.add(try std.mem.concat(a, u8, &.{ v.path[1..], "index.html" }), html, "pages", .html, vfile);
if (pj.sitemap and !noindex) try b.urls.append(a, .{ .path = b.path(v.path), .url = url, .lang = v.lang, .kind = "page", .key = try std.mem.concat(a, u8, &.{ "page:", slug }) });
}
}
try mp.run(b, media);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
