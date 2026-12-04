// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Write sitemap.xml with hreflang pairs
// Flo: rows (sitemap:true) sorted > groups by key > reciprocity check > XML (escaped) > split if over limits ; robots: stage = Disallow all ; saveUrls: sorted JSON in the site folder
// I/O: Bld (URL rows, limits, stage flag) > outputs sitemap.xml (+ sitemap-N.xml), robots.txt; sites/<id>/00-urls.json
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const he = @import("ec-html-esca.zig");
pub const fa = @import("fs-file-atom.zig");
pub const sr = @import("st-site-regi.zig");
pub const CF = .{ .ns = "xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\" xmlns:xhtml=\"http://www.w3.org/1999/xhtml\"" };
pub fn rowLess(_: void, x: bc.UrlRow, y: bc.UrlRow) bool {
return std.mem.lessThan(u8, x.path, y.path);
}
pub fn sortedRows(b: *bc.Bld) []bc.UrlRow {
std.mem.sort(bc.UrlRow, b.urls.items, {}, rowLess);
return b.urls.items;
}
pub fn entry(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), r: bc.UrlRow, group: []const bc.UrlRow) !void {
const a = b.a;
try out.appendSlice(a, "<url><loc>");
try he.put(a, out, r.url);
try out.appendSlice(a, "</loc>");
if (r.lastmod.len > 0) {
try out.appendSlice(a, "<lastmod>");
try out.appendSlice(a, r.lastmod);
try out.appendSlice(a, "</lastmod>");
}
if (group.len >= 2) {
var xdef: bc.UrlRow = group[0];
for (group) |g| if (std.mem.eql(u8, g.lang, b.site.langs.default)) {
xdef = g;
};
for (group) |g| {
try out.appendSlice(a, "<xhtml:link rel=\"alternate\" hreflang=\"");
try out.appendSlice(a, g.lang);
try out.appendSlice(a, "\" href=\"");
try he.put(a, out, g.url);
try out.appendSlice(a, "\"/>");
}
try out.appendSlice(a, "<xhtml:link rel=\"alternate\" hreflang=\"x-default\" href=\"");
try he.put(a, out, xdef.url);
try out.appendSlice(a, "\"/>");
}
try out.appendSlice(a, "</url>\n");
}
pub fn run(b: *bc.Bld) !void {
if (b.stage) return;
const a = b.a;
const rows = sortedRows(b);
var groups: std.StringHashMapUnmanaged(std.ArrayListUnmanaged(bc.UrlRow)) = .empty;
for (rows) |r| {
if (!r.sitemap) continue;
const gop = try groups.getOrPut(a, r.key);
if (!gop.found_existing) gop.value_ptr.* = .empty;
for (gop.value_ptr.items) |g| if (std.mem.eql(u8, g.lang, r.lang)) return b.fail("hreflang: {s} has two {s} pages ({s} and {s})", .{ r.key, r.lang, g.path, r.path });
try gop.value_ptr.append(a, r);
}
var entries: std.ArrayListUnmanaged([]const u8) = .empty;
for (rows) |r| {
if (!r.sitemap) continue;
var e: std.ArrayListUnmanaged(u8) = .empty;
try entry(b, &e, r, groups.get(r.key).?.items);
try entries.append(a, e.items);
}
const max_urls = b.cfg.limits.sitemap_urls;
const max_bytes = @as(usize, b.cfg.limits.sitemap_mib) << 20;
const head = try std.mem.concat(a, u8, &.{ "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<urlset ", CF.ns, ">\n" });
const tail = "</urlset>\n";
var files: std.ArrayListUnmanaged([]const u8) = .empty;
var cur: std.ArrayListUnmanaged(u8) = .empty;
var n: usize = 0;
try cur.appendSlice(a, head);
for (entries.items) |e| {
if (n > 0 and (n >= max_urls or cur.items.len + e.len + tail.len > max_bytes)) {
try cur.appendSlice(a, tail);
try files.append(a, cur.items);
cur = .empty;
try cur.appendSlice(a, head);
n = 0;
}
try cur.appendSlice(a, e);
n += 1;
}
try cur.appendSlice(a, tail);
try files.append(a, cur.items);
if (files.items.len == 1) {
try b.outs.add("sitemap.xml", files.items[0], "sitemap", .data, "sitemap");
return;
}
var idx: std.ArrayListUnmanaged(u8) = .empty;
try idx.appendSlice(a, "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<sitemapindex xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n");
for (files.items, 1..) |f, i| {
const name = try std.fmt.allocPrint(a, "sitemap-{d}.xml", .{i});
try b.outs.add(name, f, "sitemap", .data, "sitemap");
try idx.appendSlice(a, "<sitemap><loc>");
try he.put(a, &idx, b.abs(try std.mem.concat(a, u8, &.{ "/", name })));
try idx.appendSlice(a, "</loc></sitemap>\n");
}
try idx.appendSlice(a, "</sitemapindex>\n");
try b.outs.add("sitemap.xml", idx.items, "sitemap", .data, "sitemap");
}
pub fn robots(b: *bc.Bld) !void {
const a = b.a;
if (b.stage) {
const t = "User-agent: *\nDisallow: /\n";
if (b.outs.has("robots.txt")) b.outs.setData("robots.txt", t) else try b.outs.add("robots.txt", t, "robots", .data, "stage");
return;
}
if (b.outs.has("robots.txt")) return;
const t = try std.mem.concat(a, u8, &.{ "User-agent: *\nAllow: /\n\nSitemap: ", b.abs("/sitemap.xml"), "\n" });
try b.outs.add("robots.txt", t, "robots", .data, "robots");
}
pub const UrlFile = struct { v: u32 = 1, origin: []const u8, base: []const u8, urls: []const bc.UrlRow };
pub fn saveUrls(b: *bc.Bld) !void {
const a = b.a;
const rows = sortedRows(b);
const body = try std.json.Stringify.valueAlloc(a, UrlFile{ .origin = b.origin, .base = b.base, .urls = rows }, .{ .whitespace = .indent_1 });
_ = try fa.writeIfChanged(b.io, a, try sr.urlsPath(a, b.root, b.id), try std.mem.concat(a, u8, &.{ body, "\n" }));
}
pub fn loadUrls(io: std.Io, a: std.mem.Allocator, root: []const u8, id: []const u8) !?UrlFile {
const text = (try fa.readOpt(io, a, try sr.urlsPath(a, root, id), 64 << 20)) orelse return null;
return try std.json.parseFromSliceLeaky(UrlFile, a, text, .{ .allocate = .alloc_always, .ignore_unknown_fields = true });
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
