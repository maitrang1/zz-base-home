// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for rl-rule-page.zig
// Flo: alias every decl of the source > run its tests
// I/O: rl-rule-page.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("rl-rule-page.zig");
const bc = zsrc.bc;
const rm = zsrc.rm;
const headersText = zsrc.headersText;
const redirectsText = zsrc.redirectsText;
const bulkCsv = zsrc.bulkCsv;
const wrangler = zsrc.wrangler;
const render = zsrc.render;
test "headers and redirects text, bulk CSV rows in one-hop order" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
const a = ar.allocator();
const hdr = [_]rm.Header{.{ .name = "X-Content-Type-Options", .value = "nosniff" }};
const m = rm.Model{ .headers = &.{.{ .path = "/*", .headers = &hdr }}, .asset_cache = "", .media_cache = "", .html_cache = "", .redirects = &.{.{ .from = "/old", .to = "/new" }}, .hosts = &.{.{ .host = "www.a.com", .to_origin = "https://a.com" }}, .direct = &.{.{ .host = "www.a.com", .path = "/old", .to = "https://a.com/new" }}, .primary_host = "a.com", .origin = "https://a.com", .stage = false };
try std.testing.expectEqualStrings("/*\n  X-Content-Type-Options: nosniff\n", try headersText(a, m));
try std.testing.expectEqualStrings("/old /new 301\n", try redirectsText(a, m));
const csv = try bulkCsv(a, m);
try std.testing.expect(std.mem.indexOf(u8, csv, "www.a.com/old,https://a.com/new,301,true,false,false,false\nwww.a.com/,https://a.com/,301,true,false,true,true\n") != null);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
