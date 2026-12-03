// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: commands, flags, values, typed usage errors
// Flo: argv samples > assert Args fields or BadUsage
// I/O: string arrays (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and every flag" { const argz = [_][]const u8{ "send", "--idem", "k1", "--chan", "email", "--cont", "u1", "--purp", "mark", "--kind", "mesg", "--text", "hi", "--as", "sent", "--live", "--json", "--conf", "c.json" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("send", args.cmdz); try std.testing.expectEqualStrings("k1", args.idem.?); try std.testing.expectEqualStrings("email", args.chan.?); try std.testing.expectEqualStrings("u1", args.cont.?); try std.testing.expectEqualStrings("mark", args.purp.?); try std.testing.expectEqualStrings("mesg", args.kind.?); try std.testing.expectEqualStrings("hi", args.text.?); try std.testing.expectEqualStrings("sent", args.asst.?); try std.testing.expect(args.live and args.json); try std.testing.expectEqualStrings("c.json", args.conf); }
test "empty text value is kept, not missing" { const argz = [_][]const u8{ "send", "--text", "" }; try std.testing.expectEqualStrings("", (try targ.argsRead(&argz)).text.?); }
test "file flag and help switches" { const argz = [_][]const u8{ "send", "--file", "-", "-h" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("-", args.file.?); try std.testing.expect(args.helz); const arg2 = [_][]const u8{"--help"}; try std.testing.expect((try targ.argsRead(&arg2)).helz); }
test "usage errors: unknown flag, missing value, second word, bad combos" { const bads = [_][]const []const u8{ &.{ "send", "--bogus" }, &.{ "send", "--idem" }, &.{ "send", "--text" }, &.{ "stat", "extra" }, &.{ "send", "--live", "--dry-run" }, &.{ "send", "--text", "a", "--file", "b" }, &.{ "send", "--ai" } }; for (bads) |bad| { try std.testing.expectError(error.BadUsage, targ.argsRead(bad)); } }
test "no args gives an empty command" { const args = try targ.argsRead(&.{}); try std.testing.expectEqual(@as(usize, 0), args.cmdz.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
