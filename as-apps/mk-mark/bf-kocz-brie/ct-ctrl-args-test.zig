// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for ct-ctrl-args: every flag, empty argv, bad usage
// Flo: argv slices > Args or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig");
test "command, selector and every flag" { const got = try targ.argsRead(&.{ "list", "tiktok:ann", "--plat", "tiktok", "--camp", "tet26", "--stat", "redy", "--to", "sign", "--limit", "5", "--skip", "10", "--format", "csv", "--batch", "7", "--conf", "c.json", "--json", "--live" }); try std.testing.expectEqualStrings("list", got.cmdz); try std.testing.expectEqualStrings("tiktok:ann", got.sele); try std.testing.expectEqualStrings("tiktok", got.plat); try std.testing.expectEqualStrings("tet26", got.camp); try std.testing.expectEqualStrings("redy", got.stat); try std.testing.expectEqualStrings("sign", got.to); try std.testing.expectEqual(@as(?u32, 5), got.limz); try std.testing.expectEqual(@as(u32, 10), got.skip); try std.testing.expectEqualStrings("csv", got.fmtz); try std.testing.expectEqual(@as(?u32, 7), got.batc); try std.testing.expectEqualStrings("c.json", got.conf); try std.testing.expect(got.json and got.live and !got.dryz); }
test "empty argv is a valid empty command; -h sets help" { const none = try targ.argsRead(&.{}); try std.testing.expectEqualStrings("", none.cmdz); try std.testing.expect(none.limz == null); const hlp = try targ.argsRead(&.{"-h"}); try std.testing.expect(hlp.helz); const hl2 = try targ.argsRead(&.{"--help"}); try std.testing.expect(hl2.helz); }
test "bad usage: unknown flag, missing value, not a number, extra word, --dry-run with --live" { try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "stat", "--bogus" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--limit", "x" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "list", "--skip", "-1" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "view", "a:b", "extra" })); try std.testing.expectError(error.BadUsage, targ.argsRead(&.{ "impo", "f.csv", "--dry-run", "--live" })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
