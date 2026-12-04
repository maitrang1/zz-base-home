// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Sidebar review and follow rows
// Flo: contact.social + labels > button + popup html (10 networks in a fixed order); the script (main.js) opens one popup at a time, shares and copies
// I/O: Social (contact.social), Text (the five translated labels) > html strings; brand names are never translated
// ===================================================================
pub const std = @import("std");
pub const sc = @import("cf-site-conf.zig");
pub const he = @import("ec-html-esca.zig");
const zhome = @import("bu-shar-menu.zig");
const Review = zhome.Review;
const Text = zhome.Text;
const Net = zhome.Net;
const NETS = zhome.NETS;
const REVIEWS = zhome.REVIEWS;
const SVG_OPEN = zhome.SVG_OPEN;
const urlOf = zhome.urlOf;
const nameOf = zhome.nameOf;
const anchor = zhome.anchor;
const textLink = zhome.textLink;
pub fn sideReview(a: std.mem.Allocator, rev: Review) ![]u8 {
var o: std.ArrayListUnmanaged(u8) = .empty;
try o.appendSlice(a, "<div class=\"k-share-grid k-side-grid\">");
for (REVIEWS, [_][]const u8{ rev.google, rev.facebook, rev.trustpilot, rev.yelp }) |n, own| try anchor(a, &o, n, n.name, own);
try o.appendSlice(a, "</div>");
return o.toOwnedSlice(a);
}
pub const MORE_ICON = SVG_OPEN ++ "<circle cx=\"12\" cy=\"12\" r=\"1\"/><circle cx=\"19\" cy=\"12\" r=\"1\"/><circle cx=\"5\" cy=\"12\" r=\"1\"/></svg>";
pub fn sideFollow(a: std.mem.Allocator, soc: sc.Social, email: []const u8, t: Text) ![]u8 {
const SHOWN = 3;
var o: std.ArrayListUnmanaged(u8) = .empty;
try o.appendSlice(a, "<div class=\"k-share k-side-follow\"><div class=\"k-share-grid k-side-grid\">");
for (NETS[0..SHOWN]) |n| try anchor(a, &o, n, nameOf(n, t), if (std.mem.eql(u8, n.key, "email")) email else urlOf(soc, n.key));
try o.appendSlice(a, "<button type=\"button\" class=\"k-soc\" data-share-toggle aria-haspopup=\"true\" aria-expanded=\"false\" title=\"");
try he.put(a, &o, t.more);
try o.appendSlice(a, "\" hidden><span class=\"k-ico\">" ++ MORE_ICON ++ "</span><span class=\"k-nm\">");
try he.put(a, &o, t.more);
try o.appendSlice(a, "</span></button></div>\n<div class=\"k-share-pop\" data-inline hidden><div class=\"k-share-grid k-side-grid\">");
for (NETS[SHOWN..]) |n| try anchor(a, &o, n, nameOf(n, t), urlOf(soc, n.key));
try o.appendSlice(a, "</div></div></div>");
return o.toOwnedSlice(a);
}
pub const RowText = struct { review: []const u8, follow: []const u8, share: []const u8, email: []const u8, copied: []const u8, more: []const u8, less: []const u8 };
pub fn pageLink(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), n: Net, name: []const u8, own: []const u8) !void {
const is_mail = std.mem.eql(u8, n.key, "email");
try o.appendSlice(a, if (is_mail) "<a href=\"" else "<a rel=\"noopener\" target=\"_blank\" href=\"");
if (own.len > 0) {
if (is_mail) try o.appendSlice(a, "mailto:");
try he.put(a, o, own);
} else try he.put(a, o, n.home);
try o.appendSlice(a, "\">");
try he.put(a, o, name);
try o.appendSlice(a, "</a>");
}
pub const SHOWN_POST = 3;
pub fn group(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), label: []const u8) !void {
try o.appendSlice(a, "<span class=\"k-pg\"><span class=\"k-pl\">");
try he.put(a, o, label);
try o.appendSlice(a, "</span>");
}
pub fn moreOpen(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), t: RowText) !void {
try o.appendSlice(a, "<button type=\"button\" class=\"k-lnk\" data-post-more aria-expanded=\"false\" data-more=\"");
try he.put(a, o, t.more);
try o.appendSlice(a, "\" data-less=\"");
try he.put(a, o, t.less);
try o.appendSlice(a, "\">");
try he.put(a, o, t.more);
try o.appendSlice(a, "</button><span class=\"k-pmore\" hidden>");
}
pub fn row(a: std.mem.Allocator, soc: sc.Social, mail: []const u8, rev: Review, u: []const u8, t: []const u8, x: RowText) ![]u8 {
var o: std.ArrayListUnmanaged(u8) = .empty;
try o.appendSlice(a, "<div class=\"share k-post-share\">");
try group(a, &o, x.review);
for (REVIEWS, [_][]const u8{ rev.google, rev.facebook, rev.trustpilot, rev.yelp }) |n, own| try pageLink(a, &o, n, n.full, own);
try o.appendSlice(a, "</span>");
try group(a, &o, x.follow);
for (NETS, 0..) |n, i| {
if (i == SHOWN_POST) try moreOpen(a, &o, x);
try pageLink(a, &o, n, if (std.mem.eql(u8, n.key, "email")) x.email else n.name, if (std.mem.eql(u8, n.key, "email")) mail else urlOf(soc, n.key));
}
try o.appendSlice(a, "</span></span>");
try group(a, &o, x.share);
for (NETS, 0..) |n, i| {
if (i == SHOWN_POST) try moreOpen(a, &o, x);
try textLink(a, &o, n, if (std.mem.eql(u8, n.key, "email")) x.email else n.name, u, t);
}
try o.appendSlice(a, "</span></span><span class=\"k-share-note\" role=\"status\" hidden>");
try he.put(a, &o, x.copied);
try o.appendSlice(a, "</span></div>");
return o.toOwnedSlice(a);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
