// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Build the Review, Share and Follow header buttons
// Flo: contact.social + labels > button + popup html (10 networks in a fixed order); the script (main.js) opens one popup at a time, shares and copies
// I/O: Social (contact.social), Text (the five translated labels) > html strings; brand names are never translated
// ===================================================================
pub const std = @import("std");
pub const sc = @import("cf-site-conf.zig");
pub const he = @import("ec-html-esca.zig");
pub const Review = struct { google: []const u8, facebook: []const u8, trustpilot: []const u8, yelp: []const u8 };
pub const Text = struct { email: []const u8, title: []const u8, follow: []const u8, review: []const u8, copied: []const u8, more: []const u8 };
pub const Net = struct {
key: []const u8,
home: []const u8,
name: []const u8,
full: []const u8 = "",
share: []const u8,
icon: []const u8,
};
pub const NETS = [_]Net{
.{ .key = "email", .home = "mailto:", .name = "Email", .share = "mailto:?subject={t}&body={u}", .icon = "<path d=\"m22 7-8.991 5.727a2 2 0 0 1-2.009 0L2 7\"/><rect x=\"2\" y=\"4\" width=\"20\" height=\"16\" rx=\"2\"/>" },
.{ .key = "facebook", .home = "https://www.facebook.com/", .name = "Facebook", .share = "https://www.facebook.com/sharer/sharer.php?u={u}", .icon = "<path d=\"M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z\"/>" },
.{ .key = "zalo", .home = "https://zalo.me/", .name = "Zalo", .share = "", .icon = "<path d=\"M12 3C7 3 3 6.5 3 11c0 2.4 1.1 4.5 2.9 6L5 21l3.600-1.800c1 .3 2.200.5 3.400.5 5 0 9-3.500 9-8.200S17 3 12 3z\"/><path d=\"M8.500 9h6l-6 6h6.500\"/>" },
.{ .key = "tiktok", .home = "https://www.tiktok.com/", .name = "TikTok", .share = "", .icon = "<path d=\"M9 12a4 4 0 1 0 4 4V4a5 5 0 0 0 5 5\"/>" },
.{ .key = "youtube", .home = "https://www.youtube.com/", .name = "YouTube", .share = "", .icon = "<path d=\"M2.500 17a24.120 24.120 0 0 1 0-10 2 2 0 0 1 1.400-1.400 49.560 49.560 0 0 1 16.200 0A2 2 0 0 1 21.500 7a24.120 24.120 0 0 1 0 10 2 2 0 0 1-1.400 1.400 49.550 49.550 0 0 1-16.200 0A2 2 0 0 1 2.500 17\"/><path d=\"m10 15 5-3-5-3z\"/>" },
.{ .key = "messenger", .home = "https://www.messenger.com/", .name = "Messenger", .share = "", .icon = "<path d=\"M12 3C6.900 3 3 6.800 3 11.500c0 2.600 1.200 4.900 3.100 6.400V21l3-1.700c.9.200 1.900.4 2.900.4 5.100 0 9-3.800 9-8.700S17.100 3 12 3z\"/><path d=\"m7 13.500 3.500-4 2.500 2.500L17 9\"/>" },
.{ .key = "instagram", .home = "https://www.instagram.com/", .name = "Instagram", .share = "", .icon = "<rect width=\"20\" height=\"20\" x=\"2\" y=\"2\" rx=\"5\" ry=\"5\"/><path d=\"M16 11.370A4 4 0 1 1 12.630 8 4 4 0 0 1 16 11.370z\"/><path d=\"M17.500 6.500h.01\"/>" },
.{ .key = "x", .home = "https://x.com/", .name = "X.com", .share = "https://twitter.com/intent/tweet?url={u}&text={t}", .icon = "<path d=\"M4 4h4l12 16h-4z\"/><path d=\"m4 20 6.500-7.500M20 4l-6.500 7.500\"/>" },
.{ .key = "telegram", .home = "https://telegram.org/", .name = "Telegram", .share = "https://t.me/share/url?url={u}&text={t}", .icon = "<path d=\"M14.536 21.686a.5.5 0 0 0 .937-.024l6.500-19a.496.496 0 0 0-.635-.635l-19 6.500a.5.5 0 0 0-.024.937l7.930 3.180a2 2 0 0 1 1.112 1.110z\"/><path d=\"m21.854 2.147-10.940 10.939\"/>" },
.{ .key = "pinterest", .home = "https://www.pinterest.com/", .name = "Pinterest", .share = "https://www.pinterest.com/pin/create/button/?url={u}&description={t}", .icon = "<circle cx=\"12\" cy=\"12\" r=\"10\"/><path d=\"m10.500 21 2-9.500\"/><path d=\"M9 11.500c-.5-3 1.500-5 3.700-5 2 0 3.300 1.500 3.300 3.300s-1.200 3.700-3.200 3.700c-.9 0-1.500-.4-1.800-1\"/>" },
.{ .key = "linkedin", .home = "https://www.linkedin.com/", .name = "LinkedIn", .share = "https://www.linkedin.com/sharing/share-offsite/?url={u}", .icon = "<path d=\"M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z\"/><rect width=\"4\" height=\"12\" x=\"2\" y=\"9\"/><circle cx=\"4\" cy=\"4\" r=\"2\"/>" },
.{ .key = "snapchat", .home = "https://www.snapchat.com/", .name = "Snapchat", .share = "https://www.snapchat.com/scan?attachmentUrl={u}", .icon = "<path d=\"M9 10h.01\"/><path d=\"M15 10h.01\"/><path d=\"M12 2a8 8 0 0 0-8 8v12l3-3 2.500 2.500L12 19l2.500 2.500L17 19l3 3V10a8 8 0 0 0-8-8z\"/>" },
};
pub const REVIEWS = [_]Net{
.{ .key = "google", .home = "https://www.google.com/maps", .name = "ggMaps", .full = "Google Maps", .share = "", .icon = "<path d=\"M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z\"/><circle cx=\"12\" cy=\"10\" r=\"3\"/>" },
.{ .key = "facebook", .home = "https://www.facebook.com/", .name = "fbPage", .full = "Facebook Page", .share = "", .icon = "<path d=\"M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z\"/>" },
.{ .key = "trustpilot", .home = "https://www.trustpilot.com/", .name = "Trustp", .full = "Trustpilot", .share = "", .icon = "<polygon points=\"12 2 15.090 8.260 22 9.270 17 14.140 18.180 21.020 12 17.770 5.820 21.020 7 14.140 2 9.270 8.910 8.260 12 2\"/>" },
.{ .key = "yelp", .home = "https://www.yelp.com/", .name = "Yelp", .full = "Yelp", .share = "", .icon = "<path d=\"M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z\"/>" },
};
pub const SVG_OPEN = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">";
pub const SHARE_ICON = SVG_OPEN ++ "<circle cx=\"18\" cy=\"5\" r=\"3\"/><circle cx=\"6\" cy=\"12\" r=\"3\"/><circle cx=\"18\" cy=\"19\" r=\"3\"/><line x1=\"8.590\" x2=\"15.420\" y1=\"13.510\" y2=\"17.490\"/><line x1=\"15.410\" x2=\"8.590\" y1=\"6.510\" y2=\"10.490\"/></svg>";
pub const REVIEW_ICON = SVG_OPEN ++ "<path d=\"M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.122 2.122 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.122 2.122 0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z\"/></svg>";
pub const FOLLOW_ICON = SVG_OPEN ++ "<path d=\"M10.268 21a2 2 0 0 0 3.464 0\"/><path d=\"M3.262 15.326A1 1 0 0 0 4 17h16a1 1 0 0 0 .74-1.673C19.41 13.956 18 12.499 18 8A6 6 0 0 0 6 8c0 4.499-1.411 5.956-2.738 7.326\"/></svg>";
pub fn urlOf(soc: sc.Social, key: []const u8) []const u8 {
inline for (@typeInfo(sc.Social).@"struct".field_names) |nm| if (std.mem.eql(u8, nm, key)) return @field(soc, nm);
return "";
}
pub fn tile(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), n: Net, name: []const u8) !void {
try o.appendSlice(a, "<span class=\"k-ico\">" ++ SVG_OPEN);
try o.appendSlice(a, n.icon);
try o.appendSlice(a, "</svg></span><span class=\"k-nm\">");
try he.put(a, o, name);
try o.appendSlice(a, "</span>");
}
pub fn nameOf(n: Net, t: Text) []const u8 {
return if (std.mem.eql(u8, n.key, "email")) t.email else n.name;
}
pub fn shareUrl(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), tpl: []const u8, u: []const u8, t: []const u8) !void {
var rest = tpl;
while (rest.len > 0) {
if (std.mem.startsWith(u8, rest, "{u}")) {
try he.put(a, o, u);
rest = rest[3..];
} else if (std.mem.startsWith(u8, rest, "{t}")) {
try he.put(a, o, t);
rest = rest[3..];
} else {
try he.put(a, o, rest[0..1]);
rest = rest[1..];
}
}
}
pub fn open(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), cls: []const u8, toggle: []const u8, icon: []const u8, title: []const u8) !void {
try o.appendSlice(a, "<div class=\"");
try o.appendSlice(a, cls);
try o.appendSlice(a, "\"><button class=\"k-btn\" type=\"button\" ");
try o.appendSlice(a, toggle);
try o.appendSlice(a, " aria-haspopup=\"true\" aria-expanded=\"false\" aria-label=\"");
try he.put(a, o, title);
try o.appendSlice(a, "\" title=\"");
try he.put(a, o, title);
try o.appendSlice(a, "\" hidden>");
try o.appendSlice(a, icon);
try o.appendSlice(a, "</button>\n<div class=\"k-share-pop\" role=\"dialog\" aria-label=\"");
try he.put(a, o, title);
try o.appendSlice(a, "\" hidden>\n<div class=\"k-share-grid\">");
}
pub fn anchor(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), n: Net, name: []const u8, own: []const u8) !void {
const is_mail = std.mem.eql(u8, n.key, "email");
try o.appendSlice(a, if (is_mail) "<a class=\"k-soc\" title=\"" else "<a class=\"k-soc\" target=\"_blank\" rel=\"noopener noreferrer\" title=\"");
try he.put(a, o, if (n.full.len > 0) n.full else name);
try o.appendSlice(a, "\" href=\"");
if (own.len > 0) {
if (is_mail) try o.appendSlice(a, "mailto:");
try he.put(a, o, own);
} else try he.put(a, o, n.home);
try o.appendSlice(a, "\">");
try tile(a, o, n, name);
try o.appendSlice(a, "</a>");
}
pub fn reviewFoot(a: std.mem.Allocator, rev: Review, label: []const u8) ![]u8 {
var o: std.ArrayListUnmanaged(u8) = .empty;
try o.appendSlice(a, "<div class=\"k-share k-foot-review\"><a href=\"");
try he.put(a, &o, rev.google);
try o.appendSlice(a, "\" target=\"_blank\" rel=\"noopener\" data-share-toggle aria-haspopup=\"true\" aria-expanded=\"false\">");
try he.put(a, &o, label);
try o.appendSlice(a, "</a>\n<div class=\"k-share-pop\" role=\"dialog\" data-up aria-label=\"");
try he.put(a, &o, label);
try o.appendSlice(a, "\" hidden>\n<div class=\"k-share-grid\">");
for (REVIEWS, [_][]const u8{ rev.google, rev.facebook, rev.trustpilot, rev.yelp }) |n, own| try anchor(a, &o, n, n.name, own);
try o.appendSlice(a, "</div>\n</div></div>");
return o.toOwnedSlice(a);
}
pub fn build(a: std.mem.Allocator, soc: sc.Social, email: []const u8, rev: Review, t: Text) ![]u8 {
var o: std.ArrayListUnmanaged(u8) = .empty;
try open(a, &o, "k-share k-review", "data-share-toggle", REVIEW_ICON, t.review);
for (REVIEWS, [_][]const u8{ rev.google, rev.facebook, rev.trustpilot, rev.yelp }) |n, own| try anchor(a, &o, n, n.name, own);
try o.appendSlice(a, "</div>\n</div></div>\n");
try open(a, &o, "k-share k-follow", "data-share-toggle", FOLLOW_ICON, t.follow);
for (NETS) |n| try anchor(a, &o, n, nameOf(n, t), if (std.mem.eql(u8, n.key, "email")) email else urlOf(soc, n.key));
try o.appendSlice(a, "</div>\n</div></div>\n");
try open(a, &o, "k-share", "data-share-toggle", SHARE_ICON, t.title);
for (NETS) |n| {
try o.appendSlice(a, "<button type=\"button\" class=\"k-soc\" title=\"");
try he.put(a, &o, nameOf(n, t));
try o.appendSlice(a, "\" ");
if (n.share.len > 0) {
try o.appendSlice(a, "data-share-url=\"");
try he.put(a, &o, n.share);
try o.appendSlice(a, "\"");
} else try o.appendSlice(a, "data-share-copy");
try o.appendSlice(a, ">");
try tile(a, &o, n, nameOf(n, t));
try o.appendSlice(a, "</button>");
}
try o.appendSlice(a, "</div>\n<button type=\"button\" class=\"k-share-more\" data-share-native hidden>");
try he.put(a, &o, t.more);
try o.appendSlice(a, "</button>\n<p class=\"k-share-note\" role=\"status\" hidden>");
try he.put(a, &o, t.copied);
try o.appendSlice(a, "</p>\n</div></div>");
return o.toOwnedSlice(a);
}
pub fn textLink(a: std.mem.Allocator, o: *std.ArrayListUnmanaged(u8), n: Net, name: []const u8, u: []const u8, t: []const u8) !void {
if (n.share.len > 0) {
const web = !std.mem.startsWith(u8, n.share, "mailto:");
try o.appendSlice(a, if (web) "<a rel=\"noopener\" target=\"_blank\" href=\"" else "<a href=\"");
try shareUrl(a, o, n.share, u, t);
try o.appendSlice(a, "\">");
try he.put(a, o, name);
try o.appendSlice(a, "</a>");
} else {
try o.appendSlice(a, "<button type=\"button\" class=\"k-lnk\" data-share-copy>");
try he.put(a, o, name);
try o.appendSlice(a, "</button>");
}
}
pub const zside1 = @import("bu-shar-side.zig");
pub const sideReview = zside1.sideReview;
pub const MORE_ICON = zside1.MORE_ICON;
pub const sideFollow = zside1.sideFollow;
pub const RowText = zside1.RowText;
pub const pageLink = zside1.pageLink;
pub const SHOWN_POST = zside1.SHOWN_POST;
pub const group = zside1.group;
pub const moreOpen = zside1.moreOpen;
pub const row = zside1.row;
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
