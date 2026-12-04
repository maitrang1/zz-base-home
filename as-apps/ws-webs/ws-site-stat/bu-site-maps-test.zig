// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-site-maps.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-site-maps.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-site-maps.zig");
const bc = zsrc.bc;
const he = zsrc.he;
const fa = zsrc.fa;
const sr = zsrc.sr;
const CF = zsrc.CF;
const rowLess = zsrc.rowLess;
const sortedRows = zsrc.sortedRows;
const entry = zsrc.entry;
const run = zsrc.run;
const robots = zsrc.robots;
const UrlFile = zsrc.UrlFile;
const saveUrls = zsrc.saveUrls;
const loadUrls = zsrc.loadUrls;
test "hreflang groups list every version and x-default; a split keeps both limits" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var site = @import("cf-site-conf.zig").Site{};
site.domain.primary = "a.com";
var msg: []const u8 = "";
var cfg = @import("cf-conf-load.zig").Config{};
cfg.limits.sitemap_urls = 2;
var b = try bc.init(std.testing.io, a, cfg, site, "/nonexistent-website-root", "a.com", .{}, &msg);
try b.urls.append(a, .{ .path = "/blogs/x/", .url = "https://a.com/blogs/x/", .lang = "en", .kind = "post", .key = "post:x" });
try b.urls.append(a, .{ .path = "/vi/blogs/x/", .url = "https://a.com/vi/blogs/x/", .lang = "vi", .kind = "post", .key = "post:x" });
try b.urls.append(a, .{ .path = "/", .url = "https://a.com/", .lang = "en", .kind = "home", .key = "home" });
try run(&b);
const idx = b.outs.get("sitemap.xml").?.data.?;
try std.testing.expect(std.mem.indexOf(u8, idx, "<sitemapindex") != null);
const s1 = b.outs.get("sitemap-1.xml").?.data.?;
try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, s1, "<url>"));
try std.testing.expectEqual(@as(usize, 3), std.mem.count(u8, s1, "xhtml:link"));
try std.testing.expectEqual(@as(usize, 3), std.mem.count(u8, b.outs.get("sitemap-2.xml").?.data.?, "xhtml:link"));
try std.testing.expect(std.mem.indexOf(u8, s1, "hreflang=\"x-default\" href=\"https://a.com/blogs/x/\"") != null);
try b.urls.append(a, .{ .path = "/vi/blogs/y/", .url = "u", .lang = "vi", .kind = "post", .key = "post:x" });
b.outs = .{ .a = a };
try std.testing.expectError(error.Build, run(&b));
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
