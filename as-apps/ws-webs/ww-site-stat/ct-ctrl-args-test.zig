// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Unit tests for ct-ctrl-args.zig
// Flo: alias every decl of the source > run its tests
// I/O: ct-ctrl-args.zig (read only) > pass or fail
// ===================================================================
const std = @import("std");
const zsrc = @import("ct-ctrl-args.zig");
const Pair = zsrc.Pair;
const Parsed = zsrc.Parsed;
const ArgErro = zsrc.ArgErro;
const inList = zsrc.inList;
const firstUnknown = zsrc.firstUnknown;
const hasSwitch = zsrc.hasSwitch;
const firstDash = zsrc.firstDash;
const countPos = zsrc.countPos;
const parse = zsrc.parse;
test "hasSwitch: a flag counts, the same word as a value does not" {
const vf = [_][]const u8{"slug"};
try std.testing.expect(hasSwitch(&.{ "--site", "--live" }, &vf, "--live"));
try std.testing.expect(!hasSwitch(&.{ "--slug", "--live" }, &vf, "--live"));
try std.testing.expect(!hasSwitch(&.{ "--slug", "-h" }, &vf, "-h"));
try std.testing.expect(hasSwitch(&.{ "--slug", "x", "-h" }, &vf, "-h"));
try std.testing.expect(!hasSwitch(&.{ "--", "--live" }, &vf, "--live"));
}
test "firstUnknown: typo caught, flag-looking value skipped, switch=value refused" {
const sw = [_][]const u8{ "live", "json" };
const vf = [_][]const u8{ "slug", "site" };
try std.testing.expectEqual(@as(?[]const u8, null), firstUnknown(&.{ "build", "--live", "--slug", "--hello", "--site=a.com", "--json" }, &sw, &vf));
try std.testing.expectEqualStrings("--lve", firstUnknown(&.{ "build", "--lve" }, &sw, &vf).?);
try std.testing.expectEqualStrings("--dry-rn", firstUnknown(&.{ "--slug", "x", "--dry-rn" }, &sw, &vf).?);
try std.testing.expectEqualStrings("--live=1", firstUnknown(&.{"--live=1"}, &sw, &vf).?);
try std.testing.expectEqual(@as(?[]const u8, null), firstUnknown(&.{ "--", "--plain" }, &sw, &vf));
}
test "firstDash and countPos: typos and extra words are found, flag values skipped" {
const vf = [_][]const u8{"site"};
try std.testing.expectEqualStrings("-dry-run", firstDash(&.{ "-q", "-dry-run" }, &vf).?);
try std.testing.expectEqual(@as(?[]const u8, null), firstDash(&.{ "--site", "-x", "-q" }, &vf));
try std.testing.expectEqualStrings("shop.com", countPos(&.{ "shop.com", "--live" }, &vf, 0).?);
try std.testing.expectEqual(@as(?[]const u8, null), countPos(&.{ "--site", "a.com", "-q", "b.com" }, &vf, 1));
try std.testing.expectEqualStrings("c", countPos(&.{ "a", "--", "b", "c" }, &vf, 2).?);
}
test "positionals, pairs, repeated pairs, switches, -- ends options" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
var bad: []const u8 = "";
const p = try parse(ar.allocator(), &.{ "a.com", "--lang", "vi", "--lang=fr", "--all", "--slug", "s1", "--", "--x" }, &.{ "lang", "slug" }, &bad);
try std.testing.expectEqual(@as(usize, 2), p.pos.len);
try std.testing.expectEqualStrings("--x", p.pos[1]);
try std.testing.expectEqualStrings("fr", p.get("lang").?);
try std.testing.expectEqual(@as(usize, 2), (try p.all(ar.allocator(), "lang")).len);
try std.testing.expect(p.has("all"));
try std.testing.expect(!p.has("live"));
}
test "a value flag at the end, or before another value flag, is an error naming it" {
var ar = std.heap.ArenaAllocator.init(std.testing.allocator);
defer ar.deinit();
var bad: []const u8 = "";
try std.testing.expectError(ArgErro.MissingValue, parse(ar.allocator(), &.{"--site"}, &.{"site"}, &bad));
try std.testing.expectEqualStrings("site", bad);
try std.testing.expectError(ArgErro.MissingValue, parse(ar.allocator(), &.{ "--site", "--config", "c.json" }, &.{ "site", "config" }, &bad));
const p = try parse(ar.allocator(), &.{ "--slug", "--hello" }, &.{"slug"}, &bad);
try std.testing.expectEqualStrings("--hello", p.get("slug").?);
}
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
