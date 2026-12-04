// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: commands, flags, values, typed usage errors
// Flo: argv samples > assert Args fields or BadUsage
// I/O: string arrays (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and every chek flag" { const argz = [_][]const u8{ "chek", "--camp", "tet26", "--kocz", "linh", "--post", "https://x/1", "--plat", "tiktok", "--date", "2026-01-12", "--labl", "--text", "hi", "--live", "--json", "--conf", "c.json" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("chek", args.cmdz); try std.testing.expectEqualStrings("tet26", args.camp); try std.testing.expectEqualStrings("linh", args.kocz); try std.testing.expectEqualStrings("https://x/1", args.post); try std.testing.expectEqualStrings("tiktok", args.plat); try std.testing.expectEqualStrings("2026-01-12", args.date); try std.testing.expectEqualStrings("hi", args.text.?); try std.testing.expect(args.live and args.json and args.labl and !args.dryz); try std.testing.expectEqualStrings("c.json", args.conf); try std.testing.expect(args.file == null); }
test "empty text value is kept, not missing; defaults are empty" { const argz = [_][]const u8{ "chek", "--text", "" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("", args.text.?); try std.testing.expectEqualStrings("", args.camp); try std.testing.expect(!args.labl); }
test "after/limit and help switches" { const argz = [_][]const u8{ "hist", "--after", "5", "--limit", "20", "-h" }; const args = try targ.argsRead(&argz); try std.testing.expectEqual(@as(u64, 5), args.after); try std.testing.expectEqual(@as(usize, 20), args.limz); try std.testing.expect(args.helz); const arg2 = [_][]const u8{"--help"}; try std.testing.expect((try targ.argsRead(&arg2)).helz); }
test "usage errors: unknown flag, missing value, second word, bad combos, bad number" { const bads = [_][]const []const u8{ &.{ "chek", "--bogus" }, &.{ "chek", "--text" }, &.{ "chek", "--camp" }, &.{ "chek", "--post" }, &.{ "stat", "extra" }, &.{ "chek", "--live", "--dry-run" }, &.{ "chek", "--text", "a", "--file", "b" }, &.{"--ai=1"}, &.{ "hist", "--after", "x" } }; for (bads) |argz| try std.testing.expectError(error.BadUsage, targ.argsRead(argz)); }
test "no args gives an empty command" { const args = try targ.argsRead(&.{}); try std.testing.expectEqual(@as(usize, 0), args.cmdz.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
