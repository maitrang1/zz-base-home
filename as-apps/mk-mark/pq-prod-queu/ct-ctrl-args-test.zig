// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Tests for the command line reader: flags in any order, show code, mark code + status, list filters, refusals
// Flo: argv > argsRead > Args or BadUsage
// I/O: none (pure)
// Run: zig build test -Dfile=ct-ctrl-args-test.zig
// ===================================================================
const std = @import("std"); const targ = @import("ct-ctrl-args.zig"); const tt = std.testing;
test "flags in any order; runz live; list filters" { const one = try targ.argsRead(&.{ "--live", "runz", "--nich", "cars", "--json" }); try tt.expectEqualStrings("runz", one.cmdz); try tt.expect(one.live and one.json); const two = try targ.argsRead(&.{ "list", "--stat", "redy", "--chan", "shor", "--max", "7", "--nich", "cars" }); try tt.expectEqualStrings("redy", two.stat); try tt.expectEqualStrings("shor", two.chan); try tt.expectEqual(@as(?u32, 7), two.maxz); }
test "show takes a code; mark a code and a status" { const shw = try targ.argsRead(&.{ "show", "cars_K3M9_QXH7", "--nich", "cars" }); try tt.expectEqualStrings("cars_K3M9_QXH7", shw.code); const mrk = try targ.argsRead(&.{ "mark", "cars k3m9 qxh7", "sent", "--chan", "shor", "--nich", "cars", "--live" }); try tt.expectEqualStrings("sent", mrk.toto); try tt.expectEqualStrings("shor", mrk.chan); }
test "refused: unknown flag, missing value, bad niche or channel, bad --max, extra words, dry-run with live, long code" { for ([_][]const []const u8{ &.{ "runz", "--fast" }, &.{ "runz", "--nich" }, &.{ "runz", "--nich", "CARS" }, &.{ "list", "--chan", "fb" }, &.{ "list", "--max", "0" }, &.{ "runz", "extra" }, &.{ "show", "a", "b" }, &.{ "mark", "a", "sent", "x" }, &.{ "runz", "--live", "--dry-run" } }) |argv| try tt.expectError(error.BadUsage, targ.argsRead(argv)); const long: [65]u8 = @splat('a'); try tt.expectError(error.BadUsage, targ.argsRead(&.{ "show", &long })); }
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
