// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build the home, blog index and tag list pages
// Flo: per lang: posts of that lang > home (home.md or home.<code>.md) > /<posts_path>/ + /<posts_path>/page/N/ > /tags/ + /tags/<tag>/ > 404 (404.md or 404.<code>.md) > outputs + URL rows
// I/O: Bld, posts, Media > outputs index.html, <posts_path>/..., tags/..., 404.html (and the same under <lang>/)
// ===================================================================
pub const std = @import("std");
pub const bc = @import("bu-buil-ctxz.zig");
pub const pb = @import("bu-post-buil.zig");
pub const fa = @import("fs-file-atom.zig");
pub const mf = @import("pa-mark-fron.zig");
pub const mh = @import("pa-mark-html.zig");
pub const ti = @import("bu-toke-inje.zig");
pub const pr = @import("bu-page-rend.zig");
pub const ip = @import("bu-imag-proc.zig");
pub const he = @import("ec-html-esca.zig");
pub const si = @import("bu-seoz-inje.zig");
pub const lj = @import("bu-ldjs-genz.zig");
pub const clk = @import("ti-cloc-util.zig");
pub const sdb = @import("bu-side-buil.zig");
pub const CF = .{ .max = @as(usize, 4 << 20) };
pub const MdPage = struct { title: []const u8, description: []const u8, html: []const u8, file: []const u8 };
pub fn mdPage(b: *bc.Bld, base_name: []const u8, lang: []const u8) !?MdPage {
const a = b.a;
var name = try std.mem.concat(a, u8, &.{ base_name, ".", lang, ".md" });
var found = try fa.readOpt(b.io, a, try b.srcPath(name), CF.max);
if (found == null and std.mem.eql(u8, lang, b.site.langs.default)) {
name = try std.mem.concat(a, u8, &.{ base_name, ".md" });
found = try fa.readOpt(b.io, a, try b.srcPath(name), CF.max);
}
const file = try std.mem.concat(a, u8, &.{ "source/", name });
const text = found orelse return null;
var d = mf.Diag{};
const front = mf.parse(a, text, &d) catch return b.fail("{s}:{d}: {s} {s}", .{ file, d.line, d.why, d.key });
if (ti.check(front.body)) |bad| return b.fail("{s}:{d}: unknown token {s}", .{ file, bad.line + front.body_line - 1, bad.token });
const md = try mh.render(a, front.body, .{ .raw_html = b.site.markdown.raw_html, .tokens = true, .ids = true, .highlight = true });
const pv = [_]ti.Var{ .{ .k = "page.title", .v = front.title }, .{ .k = "page.description", .v = front.description } };
const html = try pr.render(b, .{ .text = md.html, .lang = lang, .file = file, .src_text = front.body, .line_base = front.body_line - 1, .post_dir = b.src_dir, .vars = &pv });
return .{ .title = front.title, .description = front.description, .html = html, .file = file };
}
pub fn cards(b: *bc.Bld, lang: []const u8, posts: []const pb.Post) ![]const u8 {
const a = b.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
if (posts.len == 0) {
try out.appendSlice(a, "<p class=\"empty\">");
try he.put(a, &out, b.i18n.get(lang, "list.empty") orelse "No posts yet.");
try out.appendSlice(a, "</p>");
return out.toOwnedSlice(a);
}
try out.appendSlice(a, "<ul class=\"cards\">");
for (posts) |p| {
try out.appendSlice(a, "<li><h2><a href=\"");
try he.put(a, &out, b.path(p.path));
try out.appendSlice(a, "\">");
try he.put(a, &out, p.front.title);
try out.appendSlice(a, "</a></h2><p class=\"meta\">");
if (p.date_s > 0) {
var db: [10]u8 = undefined;
try out.appendSlice(a, clk.day(&db, p.date_s));
try out.appendSlice(a, " &middot; ");
}
try out.print(a, "{d} ", .{p.reading});
try he.put(a, &out, b.i18n.get(lang, "post.read_min") orelse "min read");
try out.appendSlice(a, "</p><p>");
try he.put(a, &out, p.excerpt);
try out.appendSlice(a, "</p></li>");
}
try out.appendSlice(a, "</ul>");
return out.toOwnedSlice(a);
}
pub fn pageUrl(a: std.mem.Allocator, pre: []const u8, base_dir: []const u8, n: usize) ![]const u8 {
if (n == 1) return std.mem.concat(a, u8, &.{ pre, base_dir });
return std.fmt.allocPrint(a, "{s}{s}page/{d}/", .{ pre, base_dir, n });
}
pub fn pager(b: *bc.Bld, lang: []const u8, base_dir: []const u8, n: usize, total: usize) ![]const u8 {
if (total <= 1) return "";
const a = b.a;
const pre = b.i18n.prefix(lang);
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.appendSlice(a, "<nav class=\"pager\"><span>");
if (n > 1) {
try out.appendSlice(a, "<a rel=\"prev\" href=\"");
try he.put(a, &out, b.path(try pageUrl(a, pre, base_dir, n - 1)));
try out.appendSlice(a, "\">");
try he.put(a, &out, b.i18n.get(lang, "list.newer") orelse "Newer");
try out.appendSlice(a, "</a>");
}
try out.appendSlice(a, "</span><span>");
try he.put(a, &out, b.i18n.get(lang, "list.page") orelse "Page");
try out.print(a, " {d} / {d}</span><span>", .{ n, total });
if (n < total) {
try out.appendSlice(a, "<a rel=\"next\" href=\"");
try he.put(a, &out, b.path(try pageUrl(a, pre, base_dir, n + 1)));
try out.appendSlice(a, "\">");
try he.put(a, &out, b.i18n.get(lang, "list.older") orelse "Older");
try out.appendSlice(a, "</a>");
}
try out.appendSlice(a, "</span></nav>");
return out.toOwnedSlice(a);
}
pub fn pageCards(b: *bc.Bld, lang: []const u8) ![]const u8 {
const a = b.a;
var items: std.ArrayListUnmanaged(bc.PageItem) = .empty;
for (b.page_items.items) |it| if (std.mem.eql(u8, it.lang, lang)) try items.append(a, it);
std.mem.sort(bc.PageItem, items.items, b.site.pages_order, sdb.pageLess);
var out: std.ArrayListUnmanaged(u8) = .empty;
if (items.items.len == 0) {
try out.appendSlice(a, "<p class=\"empty\">");
try he.put(a, &out, b.i18n.get(lang, "list.no_pages") orelse "No pages yet.");
try out.appendSlice(a, "</p>");
return out.toOwnedSlice(a);
}
try out.appendSlice(a, "<ul class=\"cards\">");
for (items.items) |it| {
try out.appendSlice(a, "<li><h2><a href=\"");
try he.put(a, &out, b.path(it.path));
try out.appendSlice(a, "\">");
try he.put(a, &out, it.title);
try out.appendSlice(a, "</a></h2>");
if (it.desc.len > 0) {
try out.appendSlice(a, "<p>");
try he.put(a, &out, it.desc);
try out.appendSlice(a, "</p>");
}
try out.appendSlice(a, "</li>");
}
try out.appendSlice(a, "</ul>");
return out.toOwnedSlice(a);
}
pub const zemit1 = @import("bu-list-emit.zig");
pub const Emit = zemit1.Emit;
pub const emit = zemit1.emit;
pub const altsFor = zemit1.altsFor;
pub const TagRow = zemit1.TagRow;
pub const langSets = zemit1.langSets;
pub const run = zemit1.run;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
