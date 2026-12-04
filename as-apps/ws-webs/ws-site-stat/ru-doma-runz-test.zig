// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ru-doma-runz.zig
// Flo: alias every decl of the source > run its tests
// I/O: ru-doma-runz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ru-doma-runz.zig");
const ctxm = zsrc.ctxm;
const out = zsrc.out;
const cl = zsrc.cl;
const sc = zsrc.sc;
const sr = zsrc.sr;
const jl = zsrc.jl;
const fa = zsrc.fa;
const dm = zsrc.dm;
const br = zsrc.br;
const dnsLines = zsrc.dnsLines;
const printDns = zsrc.printDns;
const moveErr = zsrc.moveErr;
const rebuild = zsrc.rebuild;
const run = zsrc.run;
test "dns lines fill host and project from the limits table" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
var s = sc.Site{};
s.host.project = "shop";
const l = try dnsLines(ar.allocator(), .{}, s, "shop.com");
try std.testing.expectEqualStrings("CNAME shop.com shop.pages.dev", l[0]);
s.host.target = "github-pages";
try std.testing.expectEqual(@as(usize, 4), (try dnsLines(ar.allocator(), .{}, s, "x.com")).len);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
