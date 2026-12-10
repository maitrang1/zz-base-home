// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fill head tags: title, canonical, Open Graph, hreflang
// Flo: Head{...} > tags in a fixed order (escaped) > text ; landing page: drop the author's duplicates of title/description/canonical > insert before </head>
// I/O: Bld, Head > head HTML text / landing page HTML with the head filled
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const he = @import("ec-html-esca.zig");
pub const ti = @import("bu-toke-inje.zig");
pub const THEME_JS = "<script>var t;try{t=sessionStorage.getItem(\"theme\")}catch(e){}if(t!==\"light\"&&t!==\"dark\"){var h=new Date().getHours();t=h>=6&&h<18?\"light\":\"dark\"}document.documentElement.setAttribute(\"data-theme\",t)</script>\n";
pub const Head = struct {
title: []const u8,
description: []const u8 = "",
path: []const u8,
canonical: []const u8 = "",
lang: []const u8,
og_type: []const u8 = "website",
og_image: []const u8 = "",
noindex: bool = false,
preload: []const u8 = "",
ldjson: []const u8 = "",
is_home: bool = false,
css: bool = true,
header: bool = false,
published: []const u8 = "",
};
pub fn tag(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), comptime pre: []const u8, v: []const u8, comptime post: []const u8) !void {
try out.appendSlice(a, pre);
try he.put(a, out, v);
try out.appendSlice(a, post);
}
pub fn absUrl(b: *bc.Bld, u: []const u8) []const u8 {
if (u.len == 0) return "";
if (std.mem.startsWith(u8, u, "https://") or std.mem.startsWith(u8, u, "http://")) return u;
if (b.base.len > 0 and std.mem.startsWith(u8, u, b.base)) return std.mem.concat(b.a, u8, &.{ b.origin, u }) catch u;
return b.abs(u);
}
pub fn head(b: *bc.Bld, h: Head) ![]const u8 {
const a = b.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
const brand = b.site.domain.brand;
const full_title = if (h.is_home and (h.title.len == 0 or std.mem.eql(u8, h.title, brand))) brand else try std.mem.concat(a, u8, &.{ h.title, " | ", brand });
const canon = if (h.canonical.len > 0) absUrl(b, h.canonical) else b.abs(h.path);
try tag(a, &out, "<title>", full_title, "</title>\n");
if (h.description.len > 0) try tag(a, &out, "<meta name=\"description\" content=\"", h.description, "\">\n");
try tag(a, &out, "<link rel=\"canonical\" href=\"", canon, "\">\n");
if (h.noindex or b.stage) try out.appendSlice(a, "<meta name=\"robots\" content=\"noindex, nofollow\">\n");
try tag(a, &out, "<meta property=\"og:type\" content=\"", h.og_type, "\">\n");
try tag(a, &out, "<meta property=\"og:title\" content=\"", if (h.title.len > 0) h.title else brand, "\">\n");
if (h.description.len > 0) try tag(a, &out, "<meta property=\"og:description\" content=\"", h.description, "\">\n");
try tag(a, &out, "<meta property=\"og:url\" content=\"", canon, "\">\n");
try tag(a, &out, "<meta property=\"og:site_name\" content=\"", brand, "\">\n");
const locale = try a.dupe(u8, h.lang);
std.mem.replaceScalar(u8, locale, '-', '_');
try tag(a, &out, "<meta property=\"og:locale\" content=\"", locale, "\">\n");
const img = if (h.og_image.len > 0) h.og_image else b.site.seo.og_default;
if (img.len > 0) {
try tag(a, &out, "<meta property=\"og:image\" content=\"", absUrl(b, img), "\">\n");
try out.appendSlice(a, "<meta name=\"twitter:card\" content=\"summary_large_image\">\n");
} else try out.appendSlice(a, "<meta name=\"twitter:card\" content=\"summary\">\n");
if (h.published.len > 0) try tag(a, &out, "<meta property=\"article:published_time\" content=\"", h.published, "\">\n");
if (h.header) try out.appendSlice(a, THEME_JS);
if (ti.lookup(b.vars.items, "asset.favicon.webp")) |ic| try tag(a, &out, "<link rel=\"icon\" type=\"image/webp\" href=\"", ic.v, "\">\n");
if (h.css or h.header) if (ti.lookup(b.vars.items, "asset.header.css")) |css| try tag(a, &out, "<link rel=\"stylesheet\" href=\"", css.v, "\">\n");
if (h.css) if (ti.lookup(b.vars.items, "asset.main.css")) |css| try tag(a, &out, "<link rel=\"stylesheet\" href=\"", css.v, "\">\n");
if (h.css or h.header) for (b.site.base_css) |name| {
const v = ti.lookup(b.vars.items, try std.mem.concat(a, u8, &.{ "asset.", name })) orelse return b.fail("base_css names {s} but there is no such asset (kit/assets or source/assets)", .{name});
try tag(a, &out, "<link rel=\"stylesheet\" href=\"", v.v, "\">\n");
};
if (b.site.seo.feeds) {
const feed = b.path(try std.mem.concat(a, u8, &.{ b.i18n.prefix(h.lang), "/feed.xml" }));
try out.appendSlice(a, "<link rel=\"alternate\" type=\"application/atom+xml\" title=\"");
try he.put(a, &out, brand);
try tag(a, &out, "\" href=\"", feed, "\">\n");
}
if (h.preload.len > 0) {
try out.appendSlice(a, h.preload);
try out.append(a, '\n');
}
if (h.ldjson.len > 0) {
try out.appendSlice(a, "<script type=\"application/ld+json\">");
try out.appendSlice(a, h.ldjson);
try out.appendSlice(a, "</script>\n");
}
return out.toOwnedSlice(a);
}
pub fn findIgnoreCase(h: []const u8, n: []const u8, from: usize) ?usize {
var i = from;
while (i + n.len <= h.len) : (i += 1) if (std.ascii.eqlIgnoreCase(h[i .. i + n.len], n)) return i;
return null;
}
pub fn dropOwn(a: std.mem.Allocator, html: []const u8) ![]const u8 {
var out: std.ArrayListUnmanaged(u8) = .empty;
var i: usize = 0;
const head_end = findIgnoreCase(html, "</head>", 0) orelse return html;
while (i < head_end) {
const lt = std.mem.indexOfScalarPos(u8, html, i, '<') orelse break;
if (lt >= head_end) break;
const gt = std.mem.indexOfScalarPos(u8, html, lt, '>') orelse break;
const t = html[lt .. gt + 1];
var drop_to: usize = 0;
if (findIgnoreCase(t, "<title", 0) == @as(?usize, 0)) {
if (findIgnoreCase(html, "</title>", gt)) |e| drop_to = e + 8;
} else if (findIgnoreCase(t, "<meta", 0) == @as(?usize, 0) and (findIgnoreCase(t, "name=\"description\"", 0) != null or findIgnoreCase(t, "property=\"og:", 0) != null or findIgnoreCase(t, "name=\"twitter:", 0) != null or findIgnoreCase(t, "name=\"robots\"", 0) != null)) {
drop_to = gt + 1;
} else if (findIgnoreCase(t, "<link", 0) == @as(?usize, 0) and findIgnoreCase(t, "rel=\"canonical\"", 0) != null) {
drop_to = gt + 1;
}
if (drop_to > 0) {
try out.appendSlice(a, html[i..lt]);
i = drop_to;
while (i < html.len and (html[i] == '\n' or html[i] == '\r')) i += 1;
} else {
try out.appendSlice(a, html[i .. gt + 1]);
i = gt + 1;
}
}
try out.appendSlice(a, html[i..]);
return out.toOwnedSlice(a);
}
pub fn intoPage(a: std.mem.Allocator, html: []const u8, head_html: []const u8) !?[]const u8 {
const cleaned = try dropOwn(a, html);
const e = findIgnoreCase(cleaned, "</head>", 0) orelse return null;
return try std.mem.concat(a, u8, &.{ cleaned[0..e], head_html, cleaned[e..] });
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
