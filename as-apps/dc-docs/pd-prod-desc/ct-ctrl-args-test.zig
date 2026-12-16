// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line reader: flags in any order, show code, list filters, refusals
// Flo: argv > argsRead > Args or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const tt = std.testing;
test "flags in any order; draf live; list filters" { const one = try targ.argsRead(&.{ "--live", "draf", "--nich", "cars", "--json", "--max", "5" }); try tt.expectEqualStrings("draf", one.cmdz); try tt.expect(one.live and one.json); try tt.expectEqualStrings("cars", one.nich); try tt.expectEqual(@as(?u32, 5), one.maxz); const two = try targ.argsRead(&.{ "list", "--chan", "shor", "--nich", "cars", "--conf", "c.json" }); try tt.expectEqualStrings("shor", two.chan); try tt.expectEqualStrings("c.json", two.conf); }
test "--from belongs to scrb only" { const got = try targ.argsRead(&.{ "scrb", "--from", "pa_x1:a000/b000/c000" }); try tt.expectEqualStrings("pa_x1:a000/b000/c000", got.from); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "draf", "--from", "pa_x1:a000/b000/c000" })); }
test "show takes one code" { const shw = try targ.argsRead(&.{ "show", "cars_K3M9_QXH7", "--nich", "cars" }); try tt.expectEqualStrings("cars_K3M9_QXH7", shw.code); }
test "refused: unknown flag, missing value, bad niche or channel, bad --max, extra words, dry-run with live, long code" { for ([_][]const []const u8{ &.{ "draf", "--fast" }, &.{ "draf", "--nich" }, &.{ "draf", "--nich", "CARS" }, &.{ "list", "--chan", "fb" }, &.{ "list", "--max", "0" }, &.{ "list", "--max", "x" }, &.{ "draf", "extra" }, &.{ "show", "a", "b" }, &.{ "draf", "--live", "--dry-run" } }) |argv| try tt.expectError(error.BadUsage, targ.argsRead(argv)); const long: [65]u8 = @splat('a'); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", &long })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
