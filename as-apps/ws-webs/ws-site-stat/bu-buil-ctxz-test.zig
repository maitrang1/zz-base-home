// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-buil-ctxz.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-buil-ctxz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-buil-ctxz.zig");
const cl = zsrc.cl;
const sc = zsrc.sc;
const sr = zsrc.sr;
const os = zsrc.os;
const ti = zsrc.ti;
const tl = zsrc.tl;
const il = zsrc.il;
const fa = zsrc.fa;
const PageItem = zsrc.PageItem;
const UrlRow = zsrc.UrlRow;
const Opts = zsrc.Opts;
const Bld = zsrc.Bld;
const init = zsrc.init;
test "paths with and without a base path; stage origin" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var site = sc.Site{};
site.domain.primary = "a.com";
site.host.base_path = "/blog/";
site.stage = .{ .enabled = true, .domain = "stage.a.com" };
var msg: []const u8 = "";
var b = try init(std.testing.io, a, .{}, site, "/nonexistent-website-root", "a.com", .{}, &msg);
try std.testing.expectEqualStrings("/blog/x/", b.path("/x/"));
try std.testing.expectEqualStrings("https://a.com/blog/x/", b.abs("/x/"));
const st = try init(std.testing.io, a, .{}, site, "/nonexistent-website-root", "a.com", .{ .stage = true }, &msg);
try std.testing.expectEqualStrings("https://stage.a.com", st.origin);
b.core = true;
try std.testing.expect(b.ignored("media") and !b.ignored("posts"));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
