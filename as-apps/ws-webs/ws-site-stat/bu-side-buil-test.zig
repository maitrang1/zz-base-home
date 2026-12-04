// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-side-buil.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-side-buil.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-side-buil.zig");
const bc = zsrc.bc;
const pb = zsrc.pb;
const he = zsrc.he;
const sm = zsrc.sm;
const fb = zsrc.fb;
const TagCount = zsrc.TagCount;
const heading = zsrc.heading;
const lbl = zsrc.lbl;
const link = zsrc.link;
const tagLess = zsrc.tagLess;
const has = zsrc.has;
const open = zsrc.open;
const run = zsrc.run;
const wrap = zsrc.wrap;
const recent = zsrc.recent;
const pages = zsrc.pages;
const archive = zsrc.archive;
const chips = zsrc.chips;
const contact = zsrc.contact;
const custom = zsrc.custom;
const tagBlock = zsrc.tagBlock;
const pageLess = zsrc.pageLess;
const rank = zsrc.rank;
test "pages sort by pages_order, then newest date, then folder name" {
const order = [_][]const u8{"zeta"};
const p = [_]bc.PageItem{
.{ .slug = "alpha", .lang = "en", .path = "", .title = "", .desc = "" },
.{ .slug = "zeta", .lang = "en", .path = "", .title = "", .desc = "" },
.{ .slug = "beta", .lang = "en", .path = "", .title = "", .desc = "", .date_s = 100 },
};
var rows = p;
std.mem.sort(bc.PageItem, &rows, @as([]const []const u8, &order), pageLess);
try std.testing.expectEqualStrings("zeta", rows[0].slug);
try std.testing.expectEqualStrings("beta", rows[1].slug);
try std.testing.expectEqualStrings("alpha", rows[2].slug);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
