// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for command-line parsing
// Flo: command and flags are read > every way to be wrong is BadUsage
// I/O: ct-ctrl-args.zig only
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command and flags are read" { const a = try targ.argsRead(&.{ "audit", "--only", "q3", "--site", "foody", "--json", "--conf", "c.json", "--live" }); try std.testing.expectEqualStrings("audit", a.cmdz); try std.testing.expectEqualStrings("q3", a.only); try std.testing.expectEqualStrings("foody", a.site); try std.testing.expect(a.json and a.live and !a.dryz); try std.testing.expectEqualStrings("c.json", a.conf); const b = try targ.argsRead(&.{ "hist", "--limit", "5", "--dry-run" }); try std.testing.expectEqual(@as(?u32, 5), b.limz); try std.testing.expect(b.dryz); }
test "no words is fine, help flags set helz" { const a = try targ.argsRead(&.{}); try std.testing.expectEqualStrings("", a.cmdz); try std.testing.expect((try targ.argsRead(&.{"--help"})).helz); try std.testing.expect((try targ.argsRead(&.{"-h"})).helz); }
test "every way to be wrong is BadUsage" { const bads = [_][]const []const u8{ &.{"--bogus"}, &.{ "audit", "--conf" }, &.{ "audit", "--only" }, &.{ "audit", "--site" }, &.{ "hist", "--limit", "x" }, &.{ "hist", "--limit", "-1" }, &.{ "audit", "--dry-run", "--live" }, &.{ "audit", "--as", "sent" }, &.{ "audit", "--now", "5" }, &.{ "a", "b" }, &.{"-x"} }; for (bads) |argv| { try std.testing.expectError(error.BadUsage, targ.argsRead(argv)); } }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
