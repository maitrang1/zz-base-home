// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-shar-menu.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-shar-menu.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-shar-menu.zig");
const sc = zsrc.sc;
const he = zsrc.he;
const Review = zsrc.Review;
const Text = zsrc.Text;
const Net = zsrc.Net;
const NETS = zsrc.NETS;
const REVIEWS = zsrc.REVIEWS;
const SVG_OPEN = zsrc.SVG_OPEN;
const SHARE_ICON = zsrc.SHARE_ICON;
const REVIEW_ICON = zsrc.REVIEW_ICON;
const FOLLOW_ICON = zsrc.FOLLOW_ICON;
const urlOf = zsrc.urlOf;
const tile = zsrc.tile;
const nameOf = zsrc.nameOf;
const shareUrl = zsrc.shareUrl;
const open = zsrc.open;
const anchor = zsrc.anchor;
const reviewFoot = zsrc.reviewFoot;
const build = zsrc.build;
const textLink = zsrc.textLink;
const sideReview = zsrc.sideReview;
const MORE_ICON = zsrc.MORE_ICON;
const sideFollow = zsrc.sideFollow;
const RowText = zsrc.RowText;
const pageLink = zsrc.pageLink;
const SHOWN_POST = zsrc.SHOWN_POST;
const group = zsrc.group;
const moreOpen = zsrc.moreOpen;
const row = zsrc.row;
test "share menu: 12 tiles in each popup in the fixed order, unset follow tiles are inert, links carry the url" {
var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
defer arena.deinit();
const a = arena.allocator();
const h = try build(a, .{ .facebook = "https://fb.com/x", .x = "https://x.com/x" }, "a@b.com", .{ .google = "https://g.page/r/x", .facebook = "", .trustpilot = "", .yelp = "" }, .{ .email = "Email", .title = "Share", .follow = "Follow", .review = "Review", .copied = "Copied", .more = "More" });
try std.testing.expectEqual(@as(usize, 16), std.mem.count(u8, h, "<a class=\"k-soc\""));
try std.testing.expectEqual(@as(usize, 0), std.mem.count(u8, h, "k-soc off"));
try std.testing.expect(std.mem.indexOf(u8, h, "href=\"https://www.tiktok.com/\"") != null);
try std.testing.expectEqual(@as(usize, 12), std.mem.count(u8, h, "<button type=\"button\" class=\"k-soc\""));
try std.testing.expectEqual(@as(usize, 7), std.mem.count(u8, h, "data-share-url="));
try std.testing.expect(std.mem.indexOf(u8, h, "title=\"Email\"").? < std.mem.indexOf(u8, h, "title=\"Facebook\"").?);
try std.testing.expect(std.mem.indexOf(u8, h, "href=\"mailto:a@b.com\"") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "title=\"LinkedIn\"").? < std.mem.indexOf(u8, h, "title=\"Snapchat\"").?);
try std.testing.expect(std.mem.indexOf(u8, h, "Pinterest").? < std.mem.indexOf(u8, h, "LinkedIn").?);
try std.testing.expect(std.mem.indexOf(u8, h, "href=\"https://fb.com/x\"") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "X.com") != null);
try std.testing.expectEqual(@as(usize, 3), std.mem.count(u8, h, "data-share-toggle"));
try std.testing.expect(std.mem.indexOf(u8, h, "href=\"https://g.page/r/x\"") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "href=\"https://www.yelp.com/\"") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "title=\"Google Maps\"").? < std.mem.indexOf(u8, h, "title=\"Yelp\"").?);
try std.testing.expect(std.mem.indexOf(u8, h, "class=\"k-share k-follow\"").? < std.mem.indexOf(u8, h, "class=\"k-share\"").?);
try std.testing.expect(std.mem.indexOf(u8, h, "k-share-tabs") == null);
const fr = try reviewFoot(a, .{ .google = "https://g.page/r/x", .facebook = "", .trustpilot = "", .yelp = "" }, "Review");
try std.testing.expectEqual(@as(usize, 5), std.mem.count(u8, fr, "href=\""));
try std.testing.expect(std.mem.indexOf(u8, fr, "k-foot-review") != null and std.mem.indexOf(u8, fr, "data-up") != null);
const r = try row(a, .{ .facebook = "https://fb.com/x" }, "a@b.com", .{ .google = "https://g.page/r/x", .facebook = "", .trustpilot = "", .yelp = "" }, "https%3A%2F%2Fa.com%2Fp", "Hi%20you", .{ .review = "Review", .follow = "Follow", .share = "Share", .email = "Email", .copied = "Copied", .more = "More...", .less = "Less" });
try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, r, "data-post-more"));
try std.testing.expectEqual(@as(usize, 5), std.mem.count(u8, r, "data-share-copy"));
try std.testing.expect(std.mem.indexOf(u8, r, ">Google Maps</a>").? < std.mem.indexOf(u8, r, ">Facebook Page</a>").?);
try std.testing.expect(std.mem.indexOf(u8, r, ">Trustpilot</a>").? < std.mem.indexOf(u8, r, ">Yelp</a>").?);
try std.testing.expect(std.mem.indexOf(u8, r, "Review</span>").? < std.mem.indexOf(u8, r, "Follow</span>").? and std.mem.indexOf(u8, r, "Follow</span>").? < std.mem.indexOf(u8, r, "Share</span>").?);
try std.testing.expect(std.mem.indexOf(u8, r, "href=\"https://fb.com/x\"") != null);
try std.testing.expect(std.mem.indexOf(u8, r, "sharer.php?u=https%3A%2F%2Fa.com%2Fp") != null);
try std.testing.expect(std.mem.indexOf(u8, r, "mailto:?subject=Hi%20you&amp;body=https%3A%2F%2Fa.com%2Fp") != null);
try std.testing.expect(std.mem.indexOf(u8, r, "k-ico") == null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
