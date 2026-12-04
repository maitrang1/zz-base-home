// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-mark-page.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-mark-page.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-mark-page.zig");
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
const lj = zsrc.lj;
const pb = zsrc.pb;
const clk = zsrc.clk;
const ot = zsrc.ot;
const CF = zsrc.CF;
const Ver = zsrc.Ver;
const slugs = zsrc.slugs;
const loadOne = zsrc.loadOne;
const load = zsrc.load;
const scan = zsrc.scan;
const LinkCtx = zsrc.LinkCtx;
const fixLink = zsrc.fixLink;
const excerpt = zsrc.excerpt;
const run = zsrc.run;
test "an excerpt is cut at the limit and marked" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
try std.testing.expectEqualStrings("short", try excerpt(a, "short"));
const long: [400]u8 = @splat('x');
const e = try excerpt(a, &long);
try std.testing.expect(std.mem.endsWith(u8, e, "...") and e.len <= CF.excerpt + 3);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
