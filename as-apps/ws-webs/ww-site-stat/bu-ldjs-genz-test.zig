// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for bu-ldjs-genz.zig
// Flo: alias every decl of the source > run its tests
// I/O: bu-ldjs-genz.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("bu-ldjs-genz.zig");
const bc = zsrc.bc;
const he = zsrc.he;
const CF = zsrc.CF;
const Crumb = zsrc.Crumb;
const Kind = zsrc.Kind;
const Ld = zsrc.Ld;
const js = zsrc.js;
const kv = zsrc.kv;
const raw = zsrc.raw;
const graph = zsrc.graph;
test "home graph has Organization and WebSite; post graph has BlogPosting and breadcrumbs" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
var site = @import("cf-site-conf.zig").Site{};
site.domain.primary = "a.com";
site.domain.brand = "A \"Shop\"";
var msg: []const u8 = "";
var b = try bc.init(std.testing.io, a, .{}, site, "/nonexistent-website-root", "a.com", .{}, &msg);
const h = try graph(&b, .{ .kind = .home, .url = "https://a.com/", .lang = "en" });
try std.testing.expect(std.mem.indexOf(u8, h, "\"@type\":\"Organization\",\"@id\":\"https://a.com/#org\",\"name\":\"A \\\"Shop\\\"\"") != null);
const p = try graph(&b, .{ .kind = .post, .url = "https://a.com/blogs/x/", .title = "X</script>", .published = "2026-10-01T00:00:00Z", .lang = "en", .crumbs = &.{ .{ .name = "Home", .url = "https://a.com/" }, .{ .name = "X", .url = "https://a.com/blogs/x/" } } });
try std.testing.expect(std.mem.indexOf(u8, p, "BlogPosting") != null and std.mem.indexOf(u8, p, "BreadcrumbList") != null);
try std.testing.expect(std.mem.indexOf(u8, p, "</script>") == null);
_ = try std.json.parseFromSliceLeaky(std.json.Value, a, p, .{});
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
