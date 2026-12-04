// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fill a layout with tokens per page
// Flo: hooks (partial -> templates, i18n -> strings of this lang, c: -> comp-render) > vars (site + assets + common page + this page) > tok-inject > html
// I/O: Bld, Page{ layout or text, lang, file, vars, post folder, toc } > final HTML text
// ===================================================================
const std = @import("std");
const bc = @import("bu-buil-ctxz.zig");
const ti = @import("bu-toke-inje.zig");
const cr = @import("bu-comp-rend.zig");
const he = @import("ec-html-esca.zig");
const clock = @import("ti-cloc-util.zig");
const sm = @import("bu-shar-menu.zig");
const fb = @import("bu-form-buil.zig");
pub const Alt = struct { lang: []const u8, path: []const u8 };
pub const Page = struct {
layout: []const u8 = "",
text: []const u8 = "",
lang: []const u8,
file: []const u8,
src_text: []const u8 = "",
line_base: usize = 0,
post_dir: []const u8 = "",
toc_html: []const u8 = "",
vars: []const ti.Var = &.{},
};
fn footPage(b: *bc.Bld, out: *std.ArrayListUnmanaged(u8), lang: []const u8, slug: []const u8, key: []const u8, dflt: []const u8, cls: []const u8) !void {
const u = b.pageUrlOf(lang, slug) orelse return;
if (cls.len > 0) {
try out.appendSlice(b.a, "<a class=\"");
try out.appendSlice(b.a, cls);
try out.appendSlice(b.a, "\" href=\"");
} else try out.appendSlice(b.a, "<a href=\"");
try he.put(b.a, out, b.path(u));
try out.appendSlice(b.a, "\">");
try he.put(b.a, out, b.i18n.get(lang, key) orelse dflt);
try out.appendSlice(b.a, "</a>");
}
const R = struct { b: *bc.Bld, lang: []const u8, comp: cr.Comp };
fn partialHook(ctx: *anyopaque, name: []const u8) anyerror!?ti.Src {
const r: *R = @ptrCast(@alignCast(ctx));
return r.b.tpl.get("partials", name);
}
fn stringHook(ctx: *anyopaque, key: []const u8) ?[]const u8 {
const r: *R = @ptrCast(@alignCast(ctx));
return r.b.i18n.get(r.lang, key);
}
fn compHook(ctx: *anyopaque, name: []const u8, args: []const ti.Arg, body: ?[]const u8, err: *ti.Err) anyerror![]const u8 {
const r: *R = @ptrCast(@alignCast(ctx));
return cr.render(&r.comp, name, args, body, err);
}
pub fn render(b: *bc.Bld, p: Page) ![]const u8 {
const a = b.a;
var text = p.text;
var file = p.file;
if (p.layout.len > 0) {
const src = (try b.tpl.get("templates", p.layout)) orelse return b.fail("layout '{s}' not found (source/templates or kit/templates)", .{p.layout});
text = src.text;
file = src.file;
}
var r = R{ .b = b, .lang = p.lang, .comp = .{ .io = b.io, .a = a, .tpl = &b.tpl, .post_dir = p.post_dir, .toc_html = p.toc_html } };
var vars: std.ArrayListUnmanaged(ti.Var) = .empty;
try vars.appendSlice(a, b.vars.items);
try vars.appendSlice(a, try common(b, p.lang));
try vars.appendSlice(a, p.vars);
var err = ti.Err{};
const j = ti.Job{ .a = a, .vars = vars.items, .hooks = .{ .ctx = &r, .partial = partialHook, .string = stringHook, .comp = compHook, .has_body = cr.hasBody }, .err = &err, .src_text = if (p.layout.len > 0) "" else p.src_text };
return ti.inject(j, text, file, 0) catch |e| {
if (e == ti.TokErro.Token) return b.fail("{s}:{d}: {s}: {s}", .{ err.file, err.line + (if (p.layout.len == 0 and std.mem.eql(u8, err.file, p.file)) p.line_base else 0), err.msg, err.token });
return e;
};
}
pub fn common(b: *bc.Bld, lang: []const u8) ![]const ti.Var {
const a = b.a;
var v: std.ArrayListUnmanaged(ti.Var) = .empty;
try v.append(a, .{ .k = "page.lang", .v = lang });
try v.append(a, .{ .k = "page.dir", .v = b.i18n.infoOf(lang).dir });
try v.append(a, .{ .k = "page.home_url", .v = b.path(try std.mem.concat(a, u8, &.{ b.homePrefix(lang), "/" })) });
try v.append(a, .{ .k = "page.blog_url", .v = b.path(try std.mem.concat(a, u8, &.{ b.blogPrefix(lang), "/", b.postsPath(), "/" })) });
try v.append(a, .{ .k = "page.tags_url", .v = b.path(try std.mem.concat(a, u8, &.{ b.blogPrefix(lang), "/tags/" })) });
var pn: std.ArrayListUnmanaged(u8) = .empty;
if (b.pagesPrefix(lang)) |pp| {
try pn.appendSlice(a, "<a href=\"");
try he.put(a, &pn, b.path(try std.mem.concat(a, u8, &.{ pp, "/pages/" })));
try pn.appendSlice(a, "\">");
try he.put(a, &pn, b.i18n.get(lang, "nav.pages") orelse "Pages");
try pn.appendSlice(a, "</a>");
}
try v.append(a, .{ .k = "page.pages_nav", .v = pn.items, .raw = true });
var pb: std.ArrayListUnmanaged(u8) = .empty;
const ct = b.site.contact;
if (ct.phone.len > 0) {
const label = b.i18n.get(lang, "contact.phone") orelse "Call";
var tel: std.ArrayListUnmanaged(u8) = .empty;
for (if (ct.tel.len > 0) ct.tel else ct.phone) |ch| if (ch == '+' or std.ascii.isDigit(ch)) try tel.append(a, ch);
try pb.appendSlice(a, "<a class=\"k-btn k-cta\" href=\"tel:");
try he.put(a, &pb, tel.items);
try pb.appendSlice(a, "\" aria-label=\"");
try he.put(a, &pb, label);
try pb.appendSlice(a, "\" title=\"");
try he.put(a, &pb, ct.phone);
try pb.appendSlice(a, "\"><svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><path d=\"M13.832 16.568a1 1 0 0 0 1.213-.303l.355-.465A2 2 0 0 1 17 15h3a2 2 0 0 1 2 2v3a2 2 0 0 1-2 2A18 18 0 0 1 2 4a2 2 0 0 1 2-2h3a2 2 0 0 1 2 2v3a2 2 0 0 1-.8 1.6l-.468.351a1 1 0 0 0-.292 1.233 14 14 0 0 0 6.392 6.384\"/></svg><svg class=\"k-cta-ar\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><path d=\"m9 18 6-6-6-6\"/></svg><span class=\"k-cta-t\">");
try he.put(a, &pb, ct.phone);
try pb.appendSlice(a, "</span></a>");
}
try v.append(a, .{ .k = "page.phone_btn", .v = pb.items, .raw = true });
const share_html = try sm.build(a, ct.social, ct.email, .{ .google = ct.review_url, .facebook = ct.reviews.facebook, .trustpilot = ct.reviews.trustpilot, .yelp = ct.reviews.yelp }, .{
.email = b.i18n.get(lang, "contact.email") orelse "Email",
.title = b.i18n.get(lang, "share.title") orelse "Share",
.follow = b.i18n.get(lang, "share.follow") orelse "Follow",
.review = b.i18n.get(lang, "footer.review") orelse "Review",
.copied = b.i18n.get(lang, "share.copied") orelse "Link copied",
.more = b.i18n.get(lang, "share.more") orelse "More...",
});
try v.append(a, .{ .k = "page.share_menu", .v = share_html, .raw = true });
try v.append(a, .{ .k = "page.form", .v = try fb.html(b, lang), .raw = true });
try v.append(a, .{ .k = "page.sidebar", .v = b.sidebars.get(lang) orelse "", .raw = true });
var fn_: std.ArrayListUnmanaged(u8) = .empty;
if (b.site.contact.review_url.len > 0) try fn_.appendSlice(a, try sm.reviewFoot(a, .{ .google = ct.review_url, .facebook = ct.reviews.facebook, .trustpilot = ct.reviews.trustpilot, .yelp = ct.reviews.yelp }, b.i18n.get(lang, "footer.review") orelse "Review"));
try footPage(b, &fn_, lang, "contact", "footer.contact", "Contact", "");
try footPage(b, &fn_, lang, "privacy", "footer.privacy", "Privacy", "k-wide");
try fn_.appendSlice(a, "<a class=\"k-top\" href=\"#\" aria-label=\"");
try he.put(a, &fn_, b.i18n.get(lang, "footer.top") orelse "Back to top");
try fn_.appendSlice(a, "\" title=\"");
try he.put(a, &fn_, b.i18n.get(lang, "footer.top") orelse "Back to top");
try fn_.appendSlice(a, "\"><svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><path d=\"m18 15-6-6-6 6\"/></svg></a>");
try footPage(b, &fn_, lang, "terms", "footer.terms", "Terms", "k-wide");
try footPage(b, &fn_, lang, "about", "footer.about", "About", "");
var yb: [10]u8 = undefined;
try fn_.appendSlice(a, "<a class=\"k-foot-brand\" href=\"");
try he.put(a, &fn_, b.path(try std.mem.concat(a, u8, &.{ b.homePrefix(lang), "/" })));
try fn_.appendSlice(a, "\">&copy; ");
try fn_.appendSlice(a, clock.day(&yb, @divFloor(clock.nowMs(b.io), 1000))[0..4]);
try fn_.append(a, ' ');
try he.put(a, &fn_, if (b.site.domain.name.len > 0) b.site.domain.name else b.site.domain.brand);
try fn_.appendSlice(a, "</a>");
try v.append(a, .{ .k = "page.footer_nav", .v = fn_.items, .raw = true });
try v.append(a, .{ .k = "page.scripts", .v = try scripts(b, lang), .raw = true });
const feed = if (b.site.seo.feeds) try std.mem.concat(a, u8, &.{ "<p><a href=\"", b.path(try std.mem.concat(a, u8, &.{ b.blogPrefix(lang), "/feed.xml" })), "\">Atom feed</a></p>" }) else "";
try v.append(a, .{ .k = "page.feed_link", .v = feed, .raw = true });
inline for (.{ "page.langs", "page.head", "page.content", "page.toc", "page.meta", "page.cover", "page.breadcrumbs", "page.tags", "page.share", "page.prev_next", "page.related", "page.list", "page.pager" }) |k| try v.append(a, .{ .k = k, .v = "", .raw = true });
try v.append(a, .{ .k = "page.title", .v = b.site.domain.brand });
try v.append(a, .{ .k = "page.description", .v = b.site.seo.description });
return v.toOwnedSlice(a);
}
fn scripts(b: *bc.Bld, lang: []const u8) ![]const u8 {
const a = b.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
for (b.site.base_js) |name| {
const key = try std.mem.concat(a, u8, &.{ "asset.", name });
const v = ti.lookup(b.vars.items, key) orelse return b.fail("base_js names {s} but there is no such asset (kit/assets or source/assets)", .{name});
try out.appendSlice(a, "<script src=\"");
try out.appendSlice(a, v.v);
try out.appendSlice(a, "\"");
if (std.mem.eql(u8, name, "main.js")) {
try out.appendSlice(a, " data-search-index=\"");
try out.appendSlice(a, b.path(try std.mem.concat(a, u8, &.{ "/search/", lang, "/" })));
try out.appendSlice(a, "\"");
}
try out.appendSlice(a, " defer></script>\n");
}
if (needsLangPick(b)) {
if (ti.lookup(b.vars.items, "asset.lang-pick.js")) |lp| {
var others: std.ArrayListUnmanaged(u8) = .empty;
for (b.i18n.langs[1..], 0..) |l, i| {
if (i > 0) try others.append(a, ',');
try others.appendSlice(a, l);
}
try out.print(a, "<script src=\"{s}\" data-langs=\"{s}\" data-default=\"{s}\" data-base=\"{s}\" defer></script>\n", .{ lp.v, try he.esc(a, others.items), try he.esc(a, b.site.langs.default), try he.esc(a, b.base) });
}
}
return out.toOwnedSlice(a);
}
pub fn needsLangPick(b: *const bc.Bld) bool {
if (b.i18n.langs.len < 2) return false;
return !(std.mem.eql(u8, b.target, "pages") or std.mem.eql(u8, b.target, "workers"));
}
pub fn switcher(b: *bc.Bld, cur: []const u8, alts: []const Alt) ![]const u8 {
if (alts.len < 2) return "";
const a = b.a;
var out: std.ArrayListUnmanaged(u8) = .empty;
try out.appendSlice(a, "<nav class=\"langs\" aria-label=\"");
try he.put(a, &out, b.i18n.get(cur, "lang.label") orelse "Language");
try out.appendSlice(a, "\">");
for (alts) |al| {
try out.appendSlice(a, "<a href=\"");
try he.put(a, &out, b.path(al.path));
try out.appendSlice(a, "\" hreflang=\"");
try he.put(a, &out, al.lang);
try out.appendSlice(a, "\" lang=\"");
try he.put(a, &out, al.lang);
try out.appendSlice(a, "\"");
if (std.mem.eql(u8, al.lang, cur)) try out.appendSlice(a, " aria-current=\"true\"");
try out.appendSlice(a, ">");
try he.put(a, &out, b.i18n.infoOf(al.lang).name);
try out.appendSlice(a, "</a>");
}
try out.appendSlice(a, "</nav>");
return out.toOwnedSlice(a);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
