// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: words, flags, numbers, refusals
// Flo: argv arrays > argsRead > assert fields or typed error
// I/O: in-memory values (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command, selector and every flag" { const got = try targ.argsRead(&.{ "list", "x", "--brief", "b1", "--stat", "shor", "--min", "60", "--limit", "5", "--skip", "10", "--format", "csv", "--batch", "7", "--conf", "c.json", "--json", "--live" }); try std.testing.expectEqualStrings("list", got.cmdz); try std.testing.expectEqualStrings("x", got.sele); try std.testing.expectEqualStrings("b1", got.brie); try std.testing.expectEqualStrings("shor", got.stat); try std.testing.expectEqual(@as(?i64, 60), got.minz); try std.testing.expectEqual(@as(?u32, 5), got.limz); try std.testing.expectEqual(@as(u32, 10), got.skip); try std.testing.expectEqual(@as(?u32, 7), got.batc); try std.testing.expectEqualStrings("c.json", got.conf); try std.testing.expect(got.json and got.live and !got.dryz); }
test "empty argv is a valid empty command; -h sets help" { const none = try targ.argsRead(&.{}); try std.testing.expectEqualStrings("", none.cmdz); const hlp = try targ.argsRead(&.{"-h"}); try std.testing.expect(hlp.helz); }
test "unknown flag, third word, missing value, bad number, and --dry-run with --live are usage errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--force" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "view", "a", "b" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--brief" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit", "x" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit", "-1" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "shor", "--dry-run", "--live" })); }
test "a negative --min is accepted as a number; range is checked by the command" { const got = try targ.argsRead(&.{ "list", "--min", "-5" }); try std.testing.expectEqual(@as(?i64, -5), got.minz); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
