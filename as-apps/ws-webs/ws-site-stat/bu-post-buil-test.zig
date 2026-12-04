// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-post-buil.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-post-buil.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-post-buil.zig");
const bc = zsrc.bc;
const fa = zsrc.fa;
const sc = zsrc.sc;
const mf = zsrc.mf;
const mh = zsrc.mh;
const ti = zsrc.ti;
const pr = zsrc.pr;
const ha = zsrc.ha;
const ip = zsrc.ip;
const he = zsrc.he;
const si = zsrc.si;
const sm = zsrc.sm;
const lj = zsrc.lj;
const clk = zsrc.clk;
const ot = zsrc.ot;
const CF = zsrc.CF;
const Post = zsrc.Post;
const month = zsrc.month;
const tagSlug = zsrc.tagSlug;
const rfc = zsrc.rfc;
const dayText = zsrc.dayText;
const loadOne = zsrc.loadOne;
const setText = zsrc.setText;
const rank = zsrc.rank;
const Sorter = zsrc.Sorter;
const postLess = zsrc.postLess;
const load = zsrc.load;
const ofLang = zsrc.ofLang;
const LinkCtx = zsrc.LinkCtx;
const fixLink = zsrc.fixLink;
const coverUrl = zsrc.coverUrl;
const tocHtml = zsrc.tocHtml;
const tocOf = zsrc.tocOf;
const enc = zsrc.enc;
const shareHtml = zsrc.shareHtml;
const linkTo = zsrc.linkTo;
const crumbsHtml = zsrc.crumbsHtml;
const fillAll = zsrc.fillAll;
const renderAll = zsrc.renderAll;
test "tag slugs and post order" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("xe-dien-2026", try tagSlug(a, "Xe Điện  2026!"));
try std.testing.expectEqualStrings("", try tagSlug(a, "!!"));
var ps = [_]Post{ undefined, undefined, undefined };
inline for (.{ .{ "b", 10 }, .{ "a", 20 }, .{ "c", 5 } }, 0..) |x, i| {
ps[i].slug = x[0];
ps[i].date_s = x[1];
ps[i].lang = "en";
}
std.mem.sort(Post, &ps, Sorter{ .order = &.{"c"} }, postLess);
try std.testing.expectEqualStrings("c", ps[0].slug);
try std.testing.expectEqualStrings("a", ps[1].slug);
try std.testing.expectEqualStrings("b", ps[2].slug);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
