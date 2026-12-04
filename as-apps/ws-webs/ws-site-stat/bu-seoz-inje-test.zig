// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-seoz-inje.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-seoz-inje.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-seoz-inje.zig");
const bc = zsrc.bc;
const he = zsrc.he;
const ti = zsrc.ti;
const THEME_JS = zsrc.THEME_JS;
const Head = zsrc.Head;
const tag = zsrc.tag;
const absUrl = zsrc.absUrl;
const head = zsrc.head;
const findIgnoreCase = zsrc.findIgnoreCase;
const dropOwn = zsrc.dropOwn;
const intoPage = zsrc.intoPage;
test "head has one canonical, escaped values, og image absolute" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var site = @import("cf-site-conf.zig").Site{};
site.domain.primary = "a.com";
site.domain.brand = "Brand";
var msg: []const u8 = "";
var b = try bc.init(std.testing.io, a, .{}, site, "/nonexistent-website-root", "a.com", .{}, &msg);
const h = try head(&b, .{ .title = "Hi <you>", .description = "D \"q\"", .path = "/blogs/hi/", .lang = "pt-br", .og_image = "/media/og.png" });
try std.testing.expect(std.mem.indexOf(u8, h, "<title>Hi &lt;you&gt; | Brand</title>") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "<link rel=\"canonical\" href=\"https://a.com/blogs/hi/\">") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "content=\"https://a.com/media/og.png\"") != null);
try std.testing.expect(std.mem.indexOf(u8, h, "content=\"pt_br\"") != null);
try std.testing.expectEqual(@as(usize, 1), std.mem.count(u8, h, "rel=\"canonical\""));
}
test "base_css links come after main.css, only for pages with the kit css" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var site = @import("cf-site-conf.zig").Site{};
site.domain.primary = "a.com";
site.base_css = &.{"brand.css"};
var msg: []const u8 = "";
var b = try bc.init(std.testing.io, a, .{}, site, "/nonexistent-website-root", "a.com", .{}, &msg);
try b.vars.append(a, .{ .k = "asset.main.css", .v = "/assets/main.1.css" });
try b.vars.append(a, .{ .k = "asset.brand.css", .v = "/assets/brand.2.css" });
const h = try head(&b, .{ .title = "T", .path = "/", .lang = "en" });
const m = std.mem.indexOf(u8, h, "/assets/main.1.css").?;
try std.testing.expect(std.mem.indexOf(u8, h, "/assets/brand.2.css").? > m);
const n = try head(&b, .{ .title = "T", .path = "/", .lang = "en", .css = false });
try std.testing.expect(std.mem.indexOf(u8, n, "brand.2.css") == null);
}
test "landing page: own title and description replaced, rest of its head kept" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const page = "<html><head>\n<title>Old</title>\n<meta name=\"description\" content=\"old\">\n<link rel=\"stylesheet\" href=\"s.css\">\n</head><body>x</body></html>";
const r = (try intoPage(a, page, "<title>New</title>\n")).?;
try std.testing.expectEqualStrings("<html><head>\n<link rel=\"stylesheet\" href=\"s.css\">\n<title>New</title>\n</head><body>x</body></html>", r);
try std.testing.expect((try intoPage(a, "<p>no head</p>", "x")) == null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
