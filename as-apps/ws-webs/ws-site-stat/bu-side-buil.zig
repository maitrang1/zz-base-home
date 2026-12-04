// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build the sidebar of every kit page
// Flo: per lang: posts of that lang > recent (lists.side_recent) > landing pages of that lang > tags (counted, by name) > html blocks > Bld.sidebars[lang]
// I/O: Bld (site config, i18n, page_items from the pages scan), posts > b.sidebars: lang -> html for the {{page.sidebar}} token (empty string = no sidebar content)
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const pb = @import("bu-post-buil.zig");
pub const he = @import("ec-html-esca.zig");
pub const sm = @import("bu-shar-menu.zig");
pub const fb = @import("bu-form-buil.zig");
pub const TagCount = struct { slug: []const u8, name: []const u8, n: usize };
pub fn heading(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8, key: []const u8, fallback: []const u8) !void {
try out.appendSlice(b.a, "<h2>");
try he.put(b.a, out, b.i18n.get(lang, key) orelse fallback);
try out.appendSlice(b.a, "</h2>");
}
pub fn lbl(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8, key: []const u8, fallback: []const u8) !void {
try out.appendSlice(b.a, "<li><span class=\"k-side-lbl\">");
try he.put(b.a, out, b.i18n.get(lang, key) orelse fallback);
try out.appendSlice(b.a, ":</span> ");
}
pub fn link(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), path: []const u8, text: []const u8) !void {
try out.appendSlice(b.a, "<li><a href=\"");
try he.put(b.a, out, b.path(path));
try out.appendSlice(b.a, "\" title=\"");
try he.put(b.a, out, text);
try out.appendSlice(b.a, "\">");
try he.put(b.a, out, text);
try out.appendSlice(b.a, "</a></li>");
}
pub fn tagLess(_: void, x: TagCount, y: TagCount) bool {
return std.mem.lessThan(u8, x.slug, y.slug);
}
pub fn has(b: *bc.Bld, name: []const u8) bool {
for (b.site.lists.side_blocks) |n| if (std.mem.eql(u8, n, name)) return true;
return false;
}
pub fn open(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8, key: []const u8, fallback: []const u8) !void {
try out.appendSlice(b.a, "<nav class=\"k-side-block\" aria-label=\"");
try he.put(b.a, out, b.i18n.get(lang, key) orelse fallback);
try out.appendSlice(b.a, "\">");
}
pub fn run(b: *bc.Bld, posts: []const pb.Post) !void {
const a = b.a;
for (b.i18n.langs) |lang| {
const lp = try pb.ofLang(a, posts, lang);
var out: std.ArrayListUnmanaged(u8) = .empty;
const names = b.site.lists.side_blocks;
for (names) |name| {
const at = out.items.len;
if (std.mem.eql(u8, name, "recent")) try recent(b, &out, lang, lp);
if (std.mem.eql(u8, name, "pages")) try pages(b, &out, lang);
if (std.mem.eql(u8, name, "archive")) try archive(b, &out, lang, lp);
if (std.mem.eql(u8, name, "review")) try chips(b, &out, lang, "review");
if (std.mem.eql(u8, name, "follow")) try chips(b, &out, lang, "follow");
if (std.mem.eql(u8, name, "contact")) try contact(b, &out, lang);
if (std.mem.eql(u8, name, "html")) try custom(b, &out, lang);
try wrap(b, &out, at, name);
}
if (has(b, "tags")) {
const at = out.items.len;
try tagBlock(b, &out, lang, lp);
try wrap(b, &out, at, "tags");
}
if (out.items.len > 0 and b.site.lists.side_cols.len == 2) {
var m: std.ArrayListUnmanaged(u8) = .empty;
try m.appendSlice(a, "<i hidden data-side-cols=\"");
for (b.site.lists.side_cols, 0..) |col, ci| {
if (ci > 0) try m.append(a, '|');
for (col, 0..) |n, ni| {
if (ni > 0) try m.append(a, ',');
try m.appendSlice(a, n);
}
}
try m.appendSlice(a, "\"></i>");
try m.appendSlice(a, out.items);
out = m;
}
try b.sidebars.put(a, lang, out.items);
}
}
pub fn wrap(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), at: usize, name: []const u8) !void {
if (out.items.len == at) return;
const a = b.a;
const body = try a.dupe(u8, out.items[at..]);
out.items.len = at;
try out.appendSlice(a, "<div data-b=\"");
try out.appendSlice(a, name);
try out.appendSlice(a, "\">");
try out.appendSlice(a, body);
try out.appendSlice(a, "</div>");
}
pub fn recent(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8, lp: []const pb.Post) !void {
const n = @min(lp.len, b.site.lists.side_recent);
if (n == 0) return;
try open(b, out, lang, "side.recent", "Recent posts");
try heading(b, out, lang, "side.recent", "Recent posts");
try out.appendSlice(b.a, "<ul>");
for (lp[0..n]) |p| try link(b, out, p.path, p.front.title);
try out.appendSlice(b.a, "</ul></nav>");
}
pub fn pages(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8) !void {
const a = b.a;
var rows: std.ArrayListUnmanaged(bc.PageItem) = .empty;
for (b.page_items.items) |it| if (std.mem.eql(u8, it.lang, lang)) try rows.append(a, it);
if (rows.items.len == 0) return;
std.mem.sort(bc.PageItem, rows.items, b.site.pages_order, pageLess);
try open(b, out, lang, "side.pages", "Pages");
try heading(b, out, lang, "side.pages", "Pages");
try out.appendSlice(a, "<ul>");
for (rows.items) |it| try link(b, out, it.path, it.title);
try out.appendSlice(a, "</ul></nav>");
}
pub fn archive(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8, lp: []const pb.Post) !void {
if (!b.hasBlog(lang)) return;
const a = b.a;
var months: std.ArrayListUnmanaged(TagCount) = .empty;
for (lp) |p| {
const m = pb.month(p) orelse continue;
var hit = false;
for (months.items) |*t| if (std.mem.eql(u8, t.slug, m)) {
t.n += 1;
hit = true;
};
if (!hit) try months.append(a, .{ .slug = m, .name = m, .n = 1 });
}
if (months.items.len == 0) return;
try open(b, out, lang, "side.archive", "Archive");
try heading(b, out, lang, "side.archive", "Archive");
try out.appendSlice(a, "<ul>");
for (months.items) |t| {
const label = try std.fmt.allocPrint(a, "{s} ({d})", .{ t.name, t.n });
try link(b, out, try std.mem.concat(a, u8, &.{ b.blogPrefix(lang), "/archive/", t.slug, "/" }), label);
}
try out.appendSlice(a, "</ul></nav>");
}
pub fn chips(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8, which: []const u8) !void {
const a = b.a;
const ct = b.site.contact;
const is_review = std.mem.eql(u8, which, "review");
const rev = sm.Review{ .google = ct.review_url, .facebook = ct.reviews.facebook, .trustpilot = ct.reviews.trustpilot, .yelp = ct.reviews.yelp };
const t = sm.Text{
.email = b.i18n.get(lang, "contact.email") orelse "Email",
.title = "",
.follow = "",
.review = "",
.copied = "",
.more = b.i18n.get(lang, "share.more") orelse "More...",
};
const key = if (is_review) "footer.review" else "share.follow";
const fallback = if (is_review) "Review" else "Follow";
try out.appendSlice(a, "<div class=\"k-side-block\">");
try heading(b, out, lang, key, fallback);
try out.appendSlice(a, if (is_review) try sm.sideReview(a, rev) else try sm.sideFollow(a, ct.social, ct.email, t));
try out.appendSlice(a, "</div>");
}
pub fn contact(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8) !void {
const a = b.a;
const ct = b.site.contact;
const f = try fb.html(b, lang);
if (ct.phone.len == 0 and ct.email.len == 0 and f.len == 0) return;
try open(b, out, lang, "footer.contact", "Contact");
try heading(b, out, lang, "footer.contact", "Contact");
if (f.len > 0) {
try out.appendSlice(a, "<div class=\"k-side-form\">");
try out.appendSlice(a, f);
try out.appendSlice(a, "</div>");
}
try out.appendSlice(a, "<ul>");
if (ct.phone.len > 0) {
try lbl(b, out, lang, "side.hotline", "Hotline");
try out.appendSlice(a, "<a href=\"tel:");
for (if (ct.tel.len > 0) ct.tel else ct.phone) |ch| if (ch == '+' or std.ascii.isDigit(ch)) try out.append(a, ch);
try out.appendSlice(a, "\">");
try he.put(a, out, ct.phone);
try out.appendSlice(a, "</a></li>");
}
if (ct.email.len > 0) {
try lbl(b, out, lang, "side.email", "Email");
try out.appendSlice(a, "<a href=\"mailto:");
try he.put(a, out, ct.email);
try out.appendSlice(a, "\">");
try he.put(a, out, ct.email);
try out.appendSlice(a, "</a></li>");
}
try out.appendSlice(a, "</ul></nav>");
}
pub fn custom(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8) !void {
const a = b.a;
for (b.site.side_html) |h| {
if (!std.mem.eql(u8, h.lang, lang) or h.html.len == 0) continue;
try out.appendSlice(a, "<div class=\"k-side-block k-side-custom\">");
if (h.title.len > 0) {
try out.appendSlice(a, "<h2>");
try he.put(a, out, h.title);
try out.appendSlice(a, "</h2>");
}
try out.appendSlice(a, h.html);
try out.appendSlice(a, "</div>");
}
}
pub fn tagBlock(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8, lp: []const pb.Post) !void {
const a = b.a;
var tags: std.ArrayListUnmanaged(TagCount) = .empty;
for (lp) |p| for (p.front.tags, p.tag_slugs) |name, slug| {
var hit = false;
for (tags.items) |*t| if (std.mem.eql(u8, t.slug, slug)) {
t.n += 1;
hit = true;
};
if (!hit) try tags.append(a, .{ .slug = slug, .name = name, .n = 1 });
};
if (tags.items.len == 0) return;
std.mem.sort(TagCount, tags.items, {}, tagLess);
try open(b, out, lang, "tags.title", "Tags");
try heading(b, out, lang, "tags.title", "Tags");
try out.appendSlice(a, "<ul class=\"k-side-tags\">");
for (tags.items) |t| {
const label = try std.fmt.allocPrint(a, "#{s} ({d})", .{ t.name, t.n });
try link(b, out, try std.mem.concat(a, u8, &.{ b.blogPrefix(lang), "/tags/", t.slug, "/" }), label);
}
try out.appendSlice(a, "</ul></nav>");
}
pub fn pageLess(order: []const []const u8, x: bc.PageItem, y: bc.PageItem) bool {
const rx = rank(order, x.slug);
const ry = rank(order, y.slug);
if (rx != ry) return rx < ry;
if (x.date_s != y.date_s) return x.date_s > y.date_s;
return std.mem.lessThan(u8, x.slug, y.slug);
}
pub fn rank(order: []const []const u8, slug: []const u8) usize {
for (order, 0..) |s, i| if (std.mem.eql(u8, s, slug)) return i;
return order.len;
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
