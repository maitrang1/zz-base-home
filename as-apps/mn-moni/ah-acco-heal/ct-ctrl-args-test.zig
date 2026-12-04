// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: commands, flags, values, typed usage errors
// Flo: argv samples > assert Args fields or BadUsage
// I/O: string arrays (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and every flag" { const argz = [_][]const u8{ "chek", "--plat", "meta", "--acco", "act_1", "--file", "s.jsonl", "--live", "--json", "--conf", "c.json", "--after", "5", "--limit", "20" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("chek", args.cmdz); try std.testing.expectEqualStrings("meta", args.plat); try std.testing.expectEqualStrings("act_1", args.acco); try std.testing.expectEqualStrings("s.jsonl", args.file.?); try std.testing.expect(args.live and args.json and !args.dryz); try std.testing.expectEqualStrings("c.json", args.conf); try std.testing.expectEqual(@as(u64, 5), args.after); try std.testing.expectEqual(@as(usize, 20), args.limz); }
test "defaults are empty; help switches" { const args = try targ.argsRead(&.{"stat"}); try std.testing.expect(args.file == null and args.plat.len == 0 and !args.live); try std.testing.expectEqual(@as(usize, 100), args.limz); try std.testing.expect((try targ.argsRead(&.{"-h"})).helz); try std.testing.expect((try targ.argsRead(&.{"--help"})).helz); }
test "usage errors: unknown flag, missing value, second word, bad combo, bad number" { const bads = [_][]const []const u8{ &.{ "chek", "--bogus" }, &.{ "load", "--file" }, &.{ "chek", "--plat" }, &.{ "drop", "--acco" }, &.{ "stat", "extra" }, &.{ "chek", "--live", "--dry-run" }, &.{ "outb", "--after", "x" }, &.{ "outb", "--limit", "-1" } }; for (bads) |argz| try std.testing.expectError(error.BadUsage, targ.argsRead(argz)); }
test "no args gives an empty command" { const args = try targ.argsRead(&.{}); try std.testing.expectEqual(@as(usize, 0), args.cmdz.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
