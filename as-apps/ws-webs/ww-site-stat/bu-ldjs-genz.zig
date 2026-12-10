// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build JSON-LD structured data for each page
// Flo: pick nodes for the page kind > write each node as JSON (strings escaped by std.json) > one script body, </ made safe
// I/O: Bld, Ld{ kind, url, title, dates, author, image, lang, crumbs } > JSON text for <script type="application/ld+json">
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const he = @import("ec-html-esca.zig");
pub const CF = .{ .headline_max = @as(usize, 110) };
pub const Crumb = struct { name: []const u8, url: []const u8 };
pub const Kind = enum { home, post, list, page };
pub const Ld = struct { kind: Kind, url: []const u8, title: []const u8 = "", description: []const u8 = "", published: []const u8 = "", modified: []const u8 = "", author: []const u8 = "", image: []const u8 = "", lang: []const u8, crumbs: []const Crumb = &.{} };
pub fn js(a: std.mem.Allocator, s: []const u8) ![]const u8 {
return std.json.Stringify.valueAlloc(a, s, .{});
}
pub fn kv(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), k: []const u8, v: []const u8, first: *bool) !void {
if (!first.*) try out.append(a, ',');
first.* = false;
try out.print(a, "\"{s}\":{s}", .{ k, try js(a, v) });
}
pub fn raw(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), k: []const u8, v: []const u8, first: *bool) !void {
if (!first.*) try out.append(a, ',');
first.* = false;
try out.print(a, "\"{s}\":{s}", .{ k, v });
}
pub fn graph(b: *bc.Bld, l: Ld) ![]const u8 {
const a = b.a;
const home = b.abs("/");
const org_id = try std.mem.concat(a, u8, &.{ home, "#org" });
const web_id = try std.mem.concat(a, u8, &.{ home, "#website" });
const org_ref = try std.mem.concat(a, u8, &.{ "{\"@id\":", try js(a, org_id), "}" });
var nodes: std.ArrayListUnmanaged([]const u8) = .empty;
if (l.kind == .home) {
var o: std.ArrayListUnmanaged(u8) = .empty;
var f = true;
try o.append(a, '{');
try kv(a, &o, "@type", "Organization", &f);
try kv(a, &o, "@id", org_id, &f);
try kv(a, &o, "name", if (b.site.seo.org.name.len > 0) b.site.seo.org.name else b.site.domain.brand, &f);
try kv(a, &o, "url", home, &f);
if (b.site.seo.org.logo.len > 0) try kv(a, &o, "logo", if (b.site.seo.org.logo[0] == '/') b.abs(b.site.seo.org.logo) else b.site.seo.org.logo, &f);
if (b.site.seo.org.same_as.len > 0) try raw(a, &o, "sameAs", try std.json.Stringify.valueAlloc(a, b.site.seo.org.same_as, .{}), &f);
try o.append(a, '}');
try nodes.append(a, o.items);
var w: std.ArrayListUnmanaged(u8) = .empty;
f = true;
try w.append(a, '{');
try kv(a, &w, "@type", "WebSite", &f);
try kv(a, &w, "@id", web_id, &f);
try kv(a, &w, "url", home, &f);
try kv(a, &w, "name", b.site.domain.brand, &f);
try kv(a, &w, "inLanguage", l.lang, &f);
try raw(a, &w, "publisher", org_ref, &f);
try w.append(a, '}');
try nodes.append(a, w.items);
}
if (l.kind == .post) {
var p: std.ArrayListUnmanaged(u8) = .empty;
var f = true;
try p.append(a, '{');
try kv(a, &p, "@type", "BlogPosting", &f);
try kv(a, &p, "@id", try std.mem.concat(a, u8, &.{ l.url, "#article" }), &f);
try kv(a, &p, "headline", @import("io-outp-text.zig").utf8Cut(l.title, CF.headline_max), &f);
if (l.description.len > 0) try kv(a, &p, "description", l.description, &f);
if (l.published.len > 0) try kv(a, &p, "datePublished", l.published, &f);
if (l.modified.len > 0) try kv(a, &p, "dateModified", l.modified, &f);
if (l.author.len > 0) {
try raw(a, &p, "author", try std.mem.concat(a, u8, &.{ "{\"@type\":\"Person\",\"name\":", try js(a, l.author), "}" }), &f);
} else try raw(a, &p, "author", org_ref, &f);
if (l.image.len > 0) try raw(a, &p, "image", try std.mem.concat(a, u8, &.{ "[", try js(a, l.image), "]" }), &f);
try kv(a, &p, "mainEntityOfPage", l.url, &f);
try kv(a, &p, "inLanguage", l.lang, &f);
try raw(a, &p, "publisher", org_ref, &f);
try p.append(a, '}');
try nodes.append(a, p.items);
}
if (l.crumbs.len >= 2) {
var c: std.ArrayListUnmanaged(u8) = .empty;
try c.appendSlice(a, "{\"@type\":\"BreadcrumbList\",\"itemListElement\":[");
for (l.crumbs, 0..) |cr, i| {
if (i > 0) try c.append(a, ',');
try c.print(a, "{{\"@type\":\"ListItem\",\"position\":{d},\"name\":{s},\"item\":{s}}}", .{ i + 1, try js(a, cr.name), try js(a, cr.url) });
}
try c.appendSlice(a, "]}");
try nodes.append(a, c.items);
}
if (nodes.items.len == 0) return "";
var g: std.ArrayListUnmanaged(u8) = .empty;
try g.appendSlice(a, "{\"@context\":\"https://schema.org\",\"@graph\":[");
for (nodes.items, 0..) |n, i| {
if (i > 0) try g.append(a, ',');
try g.appendSlice(a, n);
}
try g.appendSlice(a, "]}");
return he.jsonInScript(a, g.items);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
