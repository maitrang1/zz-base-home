// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: flags, values, errors
// Flo: argv list > Args or BadUsage
// I/O: argv slices (tests) > pass or fail
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command, selector and every flag" { const got = try targ.argsRead(&.{ "list", "KOC1", "--stat", "act", "--plat", "tiktok", "--hand", "ann", "--note", "hi", "--limit", "5", "--skip", "10", "--format", "csv", "--batch", "7", "--conf", "c.json", "--json", "--live" }); try std.testing.expectEqualStrings("list", got.cmdz); try std.testing.expectEqualStrings("KOC1", got.sele); try std.testing.expectEqualStrings("act", got.stat); try std.testing.expectEqualStrings("tiktok", got.plat); try std.testing.expectEqualStrings("ann", got.hand); try std.testing.expectEqualStrings("hi", got.note); try std.testing.expectEqualStrings("csv", got.fmtz); try std.testing.expectEqualStrings("c.json", got.conf); try std.testing.expectEqual(@as(?u32, 5), got.limz); try std.testing.expectEqual(@as(u32, 10), got.skip); try std.testing.expectEqual(@as(?u32, 7), got.batc); try std.testing.expect(got.json and got.live and !got.dryz); }
test "empty argv is a valid empty command; -h sets help" { const none = try targ.argsRead(&.{}); try std.testing.expectEqualStrings("", none.cmdz); const hlp = try targ.argsRead(&.{"-h"}); try std.testing.expect(hlp.helz); }
test "bad usage: unknown flag, missing value, not a number, extra word, --dry-run with --live" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--bogus" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--stat" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit", "x" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "view", "a", "b" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "outb", "--dry-run", "--live" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--late" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
