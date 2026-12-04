// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for command-line parsing
// Flo: good command lines > every flag > each way to be wrong exits as BadUsage
// I/O: ct-ctrl-args.zig only
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command, key and flags are read" { const a = try targ.argsRead(&.{ "upload", "--only", "tet", "--json", "--conf", "c.json", "--limit", "5" }); try std.testing.expectEqualStrings("upload", a.cmdz); try std.testing.expectEqualStrings("tet", a.only); try std.testing.expect(a.json); try std.testing.expectEqualStrings("c.json", a.conf); try std.testing.expectEqual(@as(?u32, 5), a.limz); const b = try targ.argsRead(&.{ "sett", "main:a", "--as", "sent", "--live" }); try std.testing.expectEqualStrings("main:a", b.sele); try std.testing.expectEqualStrings("sent", b.asaz); try std.testing.expect(b.live); }
test "preview flags parse without --live" { const a = try targ.argsRead(&.{ "upload", "--day", "2027-01-10", "--now", "1000000000000" }); try std.testing.expectEqualStrings("2027-01-10", a.day); try std.testing.expectEqual(@as(?i64, 1000000000000), a.nowz); }
test "no words is fine, help flags set helz" { const a = try targ.argsRead(&.{}); try std.testing.expectEqualStrings("", a.cmdz); try std.testing.expect((try targ.argsRead(&.{"--help"})).helz); try std.testing.expect((try targ.argsRead(&.{"-h"})).helz); }
test "every way to be wrong is BadUsage" { const bads = [_][]const []const u8{ &.{"--bogus"}, &.{ "upload", "--conf" }, &.{ "upload", "--limit", "x" }, &.{ "upload", "--limit", "-1" }, &.{ "upload", "--now", "1.5" }, &.{ "upload", "--dry-run", "--live" }, &.{ "upload", "--live", "--now", "5" }, &.{ "upload", "--live", "--day", "2027-01-01" }, &.{ "a", "b", "c" }, &.{"-x"} }; for (bads) |argv| { try std.testing.expectError(error.BadUsage, targ.argsRead(argv)); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
