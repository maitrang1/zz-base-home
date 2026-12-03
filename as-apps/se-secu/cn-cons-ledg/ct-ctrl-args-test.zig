// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: commands, flags, values, typed usage errors
// Flo: argv samples > assert Args fields or BadUsage
// I/O: string arrays (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and every flag" { const argz = [_][]const u8{ "grant", "--cont", "u1", "--chan", "zalo_oa", "--purp", "mark", "--src", "web_form", "--word", "I agree", "--live", "--json", "--conf", "c.json" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("grant", args.cmdz); try std.testing.expectEqualStrings("u1", args.cont.?); try std.testing.expectEqualStrings("zalo_oa", args.chan.?); try std.testing.expectEqualStrings("mark", args.purp.?); try std.testing.expectEqualStrings("web_form", args.srcz.?); try std.testing.expectEqualStrings("I agree", args.word.?); try std.testing.expect(args.live and args.json); try std.testing.expectEqualStrings("c.json", args.conf); }
test "empty word value is kept, not missing" { const argz = [_][]const u8{ "revoke", "--word", "" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("", args.word.?); }
test "help switches and dry-run" { const argz = [_][]const u8{ "chek", "-h", "--dry-run" }; const args = try targ.argsRead(&argz); try std.testing.expect(args.helz and args.dryz); const arg2 = [_][]const u8{ "--help" }; try std.testing.expect((try targ.argsRead(&arg2)).helz); }
test "usage errors: unknown flag, missing value, second word, live with dry-run" { const bads = [_][]const []const u8{ &.{ "grant", "--bogus" }, &.{ "grant", "--cont" }, &.{ "grant", "--word" }, &.{ "stat", "extra" }, &.{ "grant", "--live", "--dry-run" }, &.{ "grant", "--ai" }, &.{ "grant", "--text", "x" } }; for (bads) |bad| { try std.testing.expectError(error.BadUsage, targ.argsRead(bad)); } }
test "no args gives an empty command" { const args = try targ.argsRead(&.{}); try std.testing.expectEqual(@as(usize, 0), args.cmdz.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
