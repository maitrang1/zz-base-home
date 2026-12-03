// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for command-line parsing
// Flo: command, key and flags read > every way to be wrong is BadUsage
// I/O: ct-ctrl-args.zig only
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command, key and flags are read" { const a = try targ.argsRead(&.{ "sync", "--only", "main", "--json", "--conf", "c.json", "--limit", "5" }); try std.testing.expectEqualStrings("sync", a.cmdz); try std.testing.expectEqualStrings("main", a.only); try std.testing.expect(a.json); try std.testing.expectEqualStrings("c.json", a.conf); try std.testing.expectEqual(@as(?u32, 5), a.limz); const b = try targ.argsRead(&.{ "sett", "main:regu", "--as", "sent", "--live" }); try std.testing.expectEqualStrings("main:regu", b.sele); try std.testing.expectEqualStrings("sent", b.asaz); try std.testing.expect(b.live); }
test "the preview clock parses without --live" { const a = try targ.argsRead(&.{ "sync", "--now", "1000000000000" }); try std.testing.expectEqual(@as(?i64, 1000000000000), a.nowz); }
test "no words is fine, help flags set helz" { const a = try targ.argsRead(&.{}); try std.testing.expectEqualStrings("", a.cmdz); try std.testing.expect((try targ.argsRead(&.{"--help"})).helz); try std.testing.expect((try targ.argsRead(&.{"-h"})).helz); }
test "every way to be wrong is BadUsage" { const bads = [_][]const []const u8{ &.{"--bogus"}, &.{ "sync", "--conf" }, &.{ "sync", "--limit", "x" }, &.{ "sync", "--limit", "-1" }, &.{ "sync", "--now", "1.5" }, &.{ "sync", "--dry-run", "--live" }, &.{ "sync", "--live", "--now", "5" }, &.{ "sync", "--day", "2027-01-01" }, &.{ "a", "b", "c" }, &.{"-x"} }; for (bads) |argv| { try std.testing.expectError(error.BadUsage, targ.argsRead(argv)); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
