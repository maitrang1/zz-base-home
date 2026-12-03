// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: words, flags, numbers, refusals
// Flo: argv arrays > argsRead > assert fields or typed error
// I/O: in-memory values (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command, selector and every flag" { const got = try targ.argsRead(&.{ "move", "12", "--to", "ship", "--carr", "ghn", "--trak", "GH1234", "--note", "hi", "--time", "2026-11-01", "--stat", "ship", "--limit", "5", "--skip", "10", "--format", "csv", "--batch", "7", "--conf", "c.json", "--json", "--live", "--late", "--full" }); try std.testing.expectEqualStrings("move", got.cmdz); try std.testing.expectEqualStrings("12", got.sele); try std.testing.expectEqualStrings("ship", got.to); try std.testing.expectEqualStrings("ghn", got.carr); try std.testing.expectEqualStrings("GH1234", got.trak); try std.testing.expectEqualStrings("hi", got.note); try std.testing.expectEqualStrings("2026-11-01", got.time); try std.testing.expectEqualStrings("ship", got.stat); try std.testing.expectEqual(@as(?u32, 5), got.limz); try std.testing.expectEqual(@as(u32, 10), got.skip); try std.testing.expectEqual(@as(?u32, 7), got.batc); try std.testing.expectEqualStrings("c.json", got.conf); try std.testing.expect(got.json and got.live and got.late and got.full and !got.dryz); }
test "empty argv is a valid empty command; -h sets help" { const none = try targ.argsRead(&.{}); try std.testing.expectEqualStrings("", none.cmdz); const hlp = try targ.argsRead(&.{"-h"}); try std.testing.expect(hlp.helz); }
test "unknown flag, third word, missing value, bad number, and --dry-run with --live are usage errors" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--force" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "view", "a", "b" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "move", "--to" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit", "x" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit", "-1" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "move", "--dry-run", "--live" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
