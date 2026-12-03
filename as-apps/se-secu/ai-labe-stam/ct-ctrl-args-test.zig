// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: commands, flags, values, typed usage errors
// Flo: argv samples > assert Args fields or BadUsage
// I/O: string arrays (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and every flag" { const argz = [_][]const u8{ "stam", "--chan", "zalo_oa", "--kind", "mesg", "--lang", "engl", "--ai", "--text", "hi", "--live", "--json", "--conf", "c.json" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("stam", args.cmdz); try std.testing.expectEqualStrings("zalo_oa", args.chan.?); try std.testing.expectEqualStrings("mesg", args.kind.?); try std.testing.expectEqualStrings("engl", args.lang.?); try std.testing.expectEqualStrings("hi", args.text.?); try std.testing.expect(args.aiii and args.live and args.json and !args.dryz); try std.testing.expectEqualStrings("c.json", args.conf); try std.testing.expect(args.file == null); }
test "empty text value is kept, not missing" { const argz = [_][]const u8{ "stam", "--text", "" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("", args.text.?); }
test "file flag and help switches" { const argz = [_][]const u8{ "chek", "--file", "-", "-h" }; const args = try targ.argsRead(&argz); try std.testing.expectEqualStrings("-", args.file.?); try std.testing.expect(args.helz); const arg2 = [_][]const u8{"--help"}; try std.testing.expect((try targ.argsRead(&arg2)).helz); }
test "usage errors: unknown flag, missing value, second word, bad combos" { const bads = [_][]const []const u8{ &.{ "stam", "--bogus" }, &.{ "stam", "--chan" }, &.{ "stam", "--text" }, &.{ "stat", "extra" }, &.{ "stam", "--live", "--dry-run" }, &.{ "stam", "--text", "a", "--file", "b" }, &.{ "stam", "--ai=1" } }; for (bads) |argz| try std.testing.expectError(error.BadUsage, targ.argsRead(argz)); }
test "no args gives an empty command" { const args = try targ.argsRead(&.{}); try std.testing.expectEqual(@as(usize, 0), args.cmdz.len); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
